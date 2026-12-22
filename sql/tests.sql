/* ============================================================================
   E-Learning Platform - Business Rule Tests
   Each test runs inside a rolled-back transaction so database state is
   preserved. Failures raise an error (run with sqlcmd -b in CI).
   ============================================================================ */

USE elearning_db;
GO

SET QUOTED_IDENTIFIER ON;
GO

SET NOCOUNT ON;

DECLARE @id INT, @serial VARCHAR(30), @amount DECIMAL(10,2), @ok BIT;

-- Test 1: a learner cannot enroll before completing the prerequisites
SET @ok = 0;
BEGIN TRY
    EXEC dbo.usp_enroll_learner @learner_id = 11, @course_code = 'C11', @enrollment_id = @id OUTPUT;
END TRY
BEGIN CATCH
    IF ERROR_MESSAGE() LIKE N'%prerequisites%' SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 1 - prerequisites are enforced'; END
ELSE BEGIN THROW 51000, N'FAIL 1 - prerequisite rule did not fire', 1; END;

-- Test 2: a course that is not published cannot be enrolled in
SET @ok = 0;
BEGIN TRANSACTION;
UPDATE dbo.course SET status = 'Draft' WHERE course_code = 'C07';
BEGIN TRY
    EXEC dbo.usp_enroll_learner @learner_id = 11, @course_code = 'C07', @enrollment_id = @id OUTPUT;
END TRY
BEGIN CATCH
    IF ERROR_MESSAGE() LIKE N'%not published%' SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 2 - unpublished courses are blocked'; END
ELSE BEGIN THROW 51000, N'FAIL 2 - unpublished course was accepted', 1; END;

-- Test 3: a seat package cannot be over-used
SET @ok = 0;
BEGIN TRANSACTION;
UPDATE dbo.seat_package SET seats = 3, expiry_date = '2099-12-31' WHERE account_id = 2 AND package_no = 1;   -- 3 seats already used
BEGIN TRY
    EXEC dbo.usp_enroll_learner @learner_id = 2, @course_code = 'C01', @account_id = 2, @package_no = 1,
                                @enrollment_id = @id OUTPUT;
END TRY
BEGIN CATCH
    IF ERROR_MESSAGE() LIKE N'%no free seats%' SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 3 - seat capacity is enforced'; END
ELSE BEGIN THROW 51000, N'FAIL 3 - seat capacity was not enforced', 1; END;

-- Test 4: a learner cannot use another company's seat package
SET @ok = 0;
BEGIN TRY
    EXEC dbo.usp_enroll_learner @learner_id = 11, @course_code = 'C04', @account_id = 1, @package_no = 1,
                                @enrollment_id = @id OUTPUT;
END TRY
BEGIN CATCH
    IF ERROR_MESSAGE() LIKE N'%does not belong%' SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 4 - seat ownership is enforced'; END
ELSE BEGIN THROW 51000, N'FAIL 4 - foreign seat package was accepted', 1; END;

-- Test 5: coupon usage limit
SET @ok = 0;
BEGIN TRANSACTION;
UPDATE dbo.coupon SET valid_from = '2000-01-01', valid_to = '2099-12-31', usage_limit = 1 WHERE code = 'SAVE01';  -- already used once
BEGIN TRY
    EXEC dbo.usp_enroll_learner @learner_id = 11, @course_code = 'C02', @coupon_code = 'SAVE01',
                                @enrollment_id = @id OUTPUT;
END TRY
BEGIN CATCH
    IF ERROR_MESSAGE() LIKE N'%usage limit%' SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 5 - coupon usage limit is enforced'; END
ELSE BEGIN THROW 51000, N'FAIL 5 - coupon usage limit was not enforced', 1; END;

-- Test 6: happy path - a 10 % coupon on a 600 course costs 540
SET @amount = NULL;
BEGIN TRANSACTION;
UPDATE dbo.coupon SET valid_from = '2000-01-01', valid_to = '2099-12-31' WHERE code = 'SAVE02';
EXEC dbo.usp_enroll_learner @learner_id = 11, @course_code = 'C02', @coupon_code = 'SAVE02',
                            @enrollment_id = @id OUTPUT;
SELECT @amount = amount_paid FROM dbo.enrollment WHERE enrollment_id = @id;
ROLLBACK TRANSACTION;
IF @amount = 540.00 BEGIN PRINT 'PASS 6 - enrollment price with coupon is correct'; END
ELSE BEGIN THROW 51000, N'FAIL 6 - wrong price computed for coupon enrollment', 1; END;

-- Test 7: certificates are issued only for completed enrollments
SET @ok = 0;
BEGIN TRY
    EXEC dbo.usp_issue_certificate @enrollment_id = 32, @serial_no = @serial OUTPUT;   -- not completed
END TRY
BEGIN CATCH
    IF ERROR_MESSAGE() LIKE N'%not completed%' SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 7 - certificate requires completion'; END
ELSE BEGIN THROW 51000, N'FAIL 7 - certificate issued for incomplete enrollment', 1; END;

-- Test 8: certificate serial numbers continue the sequence
SET @serial = NULL;
BEGIN TRANSACTION;
UPDATE dbo.enrollment SET completion_date = CAST(GETDATE() AS DATE) WHERE enrollment_id = 31;
EXEC dbo.usp_issue_certificate @enrollment_id = 31, @serial_no = @serial OUTPUT;
ROLLBACK TRANSACTION;
IF @serial LIKE 'CERT-%-0021' BEGIN PRINT 'PASS 8 - certificate serial generated'; END
ELSE BEGIN THROW 51000, N'FAIL 8 - unexpected certificate serial', 1; END;

-- Test 9: a quiz score cannot exceed the quiz maximum
SET @ok = 0;
BEGIN TRY
    INSERT INTO dbo.quiz_attempt (enrollment_id, course_code, section_no, lesson_no, attempt_no, score, attempt_date)
    VALUES (31, 'C01', 1, 2, 1, 150, '2026-06-05');
END TRY
BEGIN CATCH
    IF ERROR_MESSAGE() LIKE N'%exceeds%' SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 9 - quiz score limit is enforced'; END
ELSE BEGIN THROW 51000, N'FAIL 9 - quiz score above maximum was accepted', 1; END;

-- Test 10: a course can have only one lead instructor
SET @ok = 0;
BEGIN TRY
    INSERT INTO dbo.course_instructor (course_code, instructor_id, is_lead, share_pct)
    VALUES ('C01', 23, 1, 0);
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 2601 SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 10 - single lead instructor per course'; END
ELSE BEGIN THROW 51000, N'FAIL 10 - second lead instructor was accepted', 1; END;

-- Test 11: only enrolled learners can review a course
SET @ok = 0;
BEGIN TRY
    INSERT INTO dbo.review (learner_id, course_code, rating, comment, review_date)
    VALUES (11, 'C05', 5, 'Never enrolled', '2026-06-05');
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 11 - reviews require an enrollment'; END
ELSE BEGIN THROW 51000, N'FAIL 11 - review without enrollment was accepted', 1; END;

-- Test 12: an assignment grade cannot exceed the assignment maximum
SET @ok = 0;
BEGIN TRY
    INSERT INTO dbo.submission (submission_id, enrollment_id, course_code, section_no, lesson_no, submission_date, grade, ta_id)
    VALUES (21, 31, 'C01', 1, 3, '2026-06-05', 120, 41);
END TRY
BEGIN CATCH
    IF ERROR_MESSAGE() LIKE N'%exceeds%' SET @ok = 1;
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
IF @ok = 1 BEGIN PRINT 'PASS 12 - assignment grade limit is enforced'; END
ELSE BEGIN THROW 51000, N'FAIL 12 - assignment grade above maximum was accepted', 1; END;

PRINT 'All tests passed.';
GO
