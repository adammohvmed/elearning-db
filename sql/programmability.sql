/* ============================================================================
   E-Learning Platform - Views, Stored Procedures, and Triggers
   Run after schema.sql and before sample_data.sql.
   ============================================================================ */

USE elearning_db;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ============================================================================
   VIEWS
   ============================================================================ */

-- Every category with its full path, e.g. "Technology > Networking > Cybersecurity"
CREATE OR ALTER VIEW dbo.vw_category_path
AS
WITH tree AS (
    SELECT category_id, name, parent_id,
           CAST(name AS VARCHAR(400)) AS full_path,
           0 AS depth
    FROM dbo.category
    WHERE parent_id IS NULL
    UNION ALL
    SELECT c.category_id, c.name, c.parent_id,
           CAST(t.full_path + ' > ' + c.name AS VARCHAR(400)),
           t.depth + 1
    FROM dbo.category AS c
    JOIN tree AS t ON c.parent_id = t.category_id
)
SELECT category_id, name, parent_id, full_path, depth
FROM tree;
GO

-- Course catalog: category path, lead instructor, enrollments and rating
CREATE OR ALTER VIEW dbo.vw_course_catalog
AS
SELECT c.course_code,
       c.title,
       c.level,
       c.language,
       c.price,
       c.status,
       cp.full_path               AS category_path,
       lead_ins.name              AS lead_instructor,
       ISNULL(enr.enrollments, 0) AS enrollments,
       ISNULL(rev.review_count, 0) AS review_count,
       rev.avg_rating
FROM dbo.course AS c
JOIN dbo.vw_category_path AS cp ON cp.category_id = c.category_id
LEFT JOIN (
    SELECT ci.course_code, u.name
    FROM dbo.course_instructor AS ci
    JOIN dbo.app_user AS u ON u.user_id = ci.instructor_id
    WHERE ci.is_lead = 1
) AS lead_ins ON lead_ins.course_code = c.course_code
LEFT JOIN (
    SELECT course_code, COUNT(*) AS enrollments
    FROM dbo.enrollment
    GROUP BY course_code
) AS enr ON enr.course_code = c.course_code
LEFT JOIN (
    SELECT course_code,
           COUNT(*) AS review_count,
           CAST(AVG(rating * 1.0) AS DECIMAL(3,2)) AS avg_rating
    FROM dbo.review
    GROUP BY course_code
) AS rev ON rev.course_code = c.course_code;
GO

-- Instructor earnings = revenue of the course * share_pct.
-- Seat-package enrollments pay 0 individually (the company pays for the package).
CREATE OR ALTER VIEW dbo.vw_instructor_revenue
AS
SELECT u.user_id AS instructor_id,
       u.name    AS instructor_name,
       ci.course_code,
       c.title   AS course_title,
       ci.share_pct,
       ISNULL(SUM(e.amount_paid), 0) AS course_revenue,
       CAST(ISNULL(SUM(e.amount_paid), 0) * ci.share_pct / 100.0 AS DECIMAL(12,2)) AS instructor_earnings
FROM dbo.course_instructor AS ci
JOIN dbo.app_user AS u ON u.user_id = ci.instructor_id
JOIN dbo.course   AS c ON c.course_code = ci.course_code
LEFT JOIN dbo.enrollment AS e ON e.course_code = ci.course_code
GROUP BY u.user_id, u.name, ci.course_code, c.title, ci.share_pct;
GO

-- One row per enrollment with progress indicators
CREATE OR ALTER VIEW dbo.vw_learner_progress
AS
SELECT e.enrollment_id,
       u.user_id AS learner_id,
       u.name    AS learner_name,
       c.course_code,
       c.title   AS course_title,
       e.enroll_date,
       e.completion_date,
       CASE WHEN e.completion_date IS NULL THEN 'In progress' ELSE 'Completed' END AS progress_status,
       q.best_quiz_score,
       s.avg_assignment_grade,
       cert.serial_no AS certificate_no
FROM dbo.enrollment AS e
JOIN dbo.app_user AS u ON u.user_id = e.learner_id
JOIN dbo.course   AS c ON c.course_code = e.course_code
LEFT JOIN (
    SELECT enrollment_id, MAX(score) AS best_quiz_score
    FROM dbo.quiz_attempt
    GROUP BY enrollment_id
) AS q ON q.enrollment_id = e.enrollment_id
LEFT JOIN (
    SELECT enrollment_id, AVG(grade) AS avg_assignment_grade
    FROM dbo.submission
    WHERE grade IS NOT NULL
    GROUP BY enrollment_id
) AS s ON s.enrollment_id = e.enrollment_id
LEFT JOIN dbo.certificate AS cert ON cert.enrollment_id = e.enrollment_id;
GO

-- Seats bought vs. seats used for every corporate package
CREATE OR ALTER VIEW dbo.vw_corporate_seat_usage
AS
SELECT sp.account_id,
       ca.company_name,
       sp.package_no,
       sp.seats,
       COUNT(e.enrollment_id)             AS seats_used,
       sp.seats - COUNT(e.enrollment_id)  AS seats_left,
       sp.expiry_date
FROM dbo.seat_package AS sp
JOIN dbo.corporate_account AS ca ON ca.account_id = sp.account_id
LEFT JOIN dbo.enrollment AS e
       ON e.account_id = sp.account_id AND e.package_no = sp.package_no
GROUP BY sp.account_id, ca.company_name, sp.package_no, sp.seats, sp.expiry_date;
GO

/* ============================================================================
   STORED PROCEDURES
   ============================================================================ */

-- Enroll a learner in a course. Computes the price (coupon / seat package),
-- allocates the next enrollment_id and inserts. All business rules are
-- enforced by trg_enrollment_rules.
CREATE OR ALTER PROCEDURE dbo.usp_enroll_learner
    @learner_id    INT,
    @course_code   VARCHAR(20),
    @coupon_code   VARCHAR(20) = NULL,
    @account_id    INT         = NULL,
    @package_no    INT         = NULL,
    @enrollment_id INT         OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @price DECIMAL(10,2), @discount DECIMAL(5,2), @amount DECIMAL(10,2);

    SELECT @price = price
    FROM dbo.course
    WHERE course_code = @course_code AND status = 'Published';

    IF @price IS NULL
    BEGIN
        THROW 50001, N'Course does not exist or is not published.', 1;
    END;

    IF @coupon_code IS NOT NULL AND @account_id IS NOT NULL
    BEGIN
        THROW 50002, N'A coupon cannot be combined with a corporate seat.', 1;
    END;

    IF (@account_id IS NULL AND @package_no IS NOT NULL)
       OR (@account_id IS NOT NULL AND @package_no IS NULL)
    BEGIN
        THROW 50004, N'Both account_id and package_no must be provided for a corporate seat enrollment.', 1;
    END;

    IF @coupon_code IS NOT NULL
    BEGIN
        SELECT @discount = discount_pct
        FROM dbo.coupon
        WHERE code = @coupon_code
          AND CAST(GETDATE() AS DATE) BETWEEN valid_from AND valid_to;

        IF @discount IS NULL
        BEGIN
            THROW 50003, N'Coupon is invalid or expired.', 1;
        END;
    END;

    SET @amount = CASE
                      WHEN @account_id IS NOT NULL THEN 0
                      ELSE ROUND(@price * (1 - ISNULL(@discount, 0) / 100.0), 2)
                  END;

    BEGIN TRANSACTION;

        SELECT @enrollment_id = ISNULL(MAX(enrollment_id), 0) + 1
        FROM dbo.enrollment WITH (UPDLOCK, HOLDLOCK);

        INSERT INTO dbo.enrollment
            (enrollment_id, learner_id, course_code, enroll_date, amount_paid, coupon_code, account_id, package_no)
        VALUES
            (@enrollment_id, @learner_id, @course_code, CAST(GETDATE() AS DATE), @amount, @coupon_code, @account_id, @package_no);

    COMMIT TRANSACTION;
END;
GO

-- Issue a certificate for a completed enrollment (serial: CERT-<year>-<nnnn>)
CREATE OR ALTER PROCEDURE dbo.usp_issue_certificate
    @enrollment_id INT,
    @serial_no     VARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.enrollment
                   WHERE enrollment_id = @enrollment_id AND completion_date IS NOT NULL)
    BEGIN
        THROW 50010, N'Enrollment not found or not completed.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.certificate WHERE enrollment_id = @enrollment_id)
    BEGIN
        THROW 50011, N'A certificate was already issued for this enrollment.', 1;
    END;

    DECLARE @n INT;

    BEGIN TRANSACTION;

        SELECT @n = ISNULL(MAX(CAST(SUBSTRING(serial_no, 11, 20) AS INT)), 0) + 1
        FROM dbo.certificate WITH (UPDLOCK, HOLDLOCK);

        SET @serial_no = 'CERT-' + CAST(YEAR(GETDATE()) AS CHAR(4)) + '-'
                       + CASE
                             WHEN @n < 10000 THEN RIGHT('0000' + CAST(@n AS VARCHAR(10)), 4)
                             ELSE CAST(@n AS VARCHAR(10))
                         END;

        INSERT INTO dbo.certificate (serial_no, enrollment_id, issue_date)
        VALUES (@serial_no, @enrollment_id, CAST(GETDATE() AS DATE));

    COMMIT TRANSACTION;
END;
GO

/* ============================================================================
   TRIGGERS (business rules that a CHECK constraint cannot express)
   ============================================================================ */

-- Enrollment rules: published course, prerequisites completed, seat package
-- ownership / expiry / capacity, coupon validity / usage limit.
CREATE OR ALTER TRIGGER dbo.trg_enrollment_rules
ON dbo.enrollment
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg NVARCHAR(200) = NULL;

    -- 1. Only published courses can be enrolled in
    IF @msg IS NULL AND EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.course AS c ON c.course_code = i.course_code
        WHERE c.status <> 'Published')
        SET @msg = N'Course is not published.';

    -- 2. Every prerequisite must have been completed before enrolling
    IF @msg IS NULL AND EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.course_prerequisite AS p ON p.course_code = i.course_code
        WHERE NOT EXISTS (
            SELECT 1
            FROM dbo.enrollment AS d
            WHERE d.learner_id = i.learner_id
              AND d.course_code = p.prereq_code
              AND d.completion_date IS NOT NULL
              AND d.completion_date <= i.enroll_date))
        SET @msg = N'Learner has not completed all prerequisites for this course.';

    -- 3. A seat can only be used by an employee of the account that owns the package
    IF @msg IS NULL AND EXISTS (
        SELECT 1
        FROM inserted AS i
        LEFT JOIN dbo.learner AS l ON l.user_id = i.learner_id
        WHERE i.account_id IS NOT NULL
          AND ISNULL(l.account_id, -1) <> i.account_id)
        SET @msg = N'Learner does not belong to the corporate account.';

    -- 4. The package must not be expired
    IF @msg IS NULL AND EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.seat_package AS sp
          ON sp.account_id = i.account_id AND sp.package_no = i.package_no
        WHERE i.enroll_date > sp.expiry_date)
        SET @msg = N'Seat package has expired.';

    -- 5. ...and must have free seats
    IF @msg IS NULL AND EXISTS (
        SELECT 1
        FROM dbo.seat_package AS sp
        WHERE EXISTS (SELECT 1 FROM inserted AS i
                      WHERE i.account_id = sp.account_id AND i.package_no = sp.package_no)
          AND (SELECT COUNT(*) FROM dbo.enrollment AS e
               WHERE e.account_id = sp.account_id AND e.package_no = sp.package_no) > sp.seats)
        SET @msg = N'Seat package has no free seats.';

    -- 6. Coupon must be valid on the enrollment date
    IF @msg IS NULL AND EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.coupon AS cp ON cp.code = i.coupon_code
        WHERE i.enroll_date NOT BETWEEN cp.valid_from AND cp.valid_to)
        SET @msg = N'Coupon is not valid on the enrollment date.';

    -- 7. ...and its usage limit must not be exceeded
    IF @msg IS NULL AND EXISTS (
        SELECT 1
        FROM dbo.coupon AS cp
        WHERE EXISTS (SELECT 1 FROM inserted AS i WHERE i.coupon_code = cp.code)
          AND (SELECT COUNT(*) FROM dbo.enrollment AS e WHERE e.coupon_code = cp.code) > cp.usage_limit)
        SET @msg = N'Coupon usage limit exceeded.';

    IF @msg IS NOT NULL
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50020, @msg, 1;
    END;
END;
GO

-- A certificate can only be issued for a completed enrollment
CREATE OR ALTER TRIGGER dbo.trg_certificate_rules
ON dbo.certificate
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.enrollment AS e ON e.enrollment_id = i.enrollment_id
        WHERE e.completion_date IS NULL OR i.issue_date < e.completion_date)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50030, N'Certificate requires a completed enrollment and cannot predate completion.', 1;
    END;
END;
GO

-- Quiz score must not exceed the quiz maximum and cannot predate enrollment
CREATE OR ALTER TRIGGER dbo.trg_quiz_attempt_rules
ON dbo.quiz_attempt
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.quiz AS q
          ON q.course_code = i.course_code AND q.section_no = i.section_no AND q.lesson_no = i.lesson_no
        WHERE i.score > q.max_score)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50040, N'Quiz score exceeds the maximum score.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.enrollment AS e ON e.enrollment_id = i.enrollment_id
        WHERE i.attempt_date < e.enroll_date)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50041, N'Quiz attempt cannot predate the enrollment.', 1;
    END;
END;
GO

-- Assignment grade must not exceed the assignment maximum and cannot predate enrollment
CREATE OR ALTER TRIGGER dbo.trg_submission_rules
ON dbo.submission
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.assignment AS a
          ON a.course_code = i.course_code AND a.section_no = i.section_no AND a.lesson_no = i.lesson_no
        WHERE i.grade > a.max_score)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50050, N'Grade exceeds the maximum score of the assignment.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.enrollment AS e ON e.enrollment_id = i.enrollment_id
        WHERE i.submission_date < e.enroll_date)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50051, N'Submission cannot predate the enrollment.', 1;
    END;
END;
GO
