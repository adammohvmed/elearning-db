/* ============================================================================
   E-Learning Platform - Schema
   Target : Microsoft SQL Server 2016 or later
   Notes  : Re-runnable. Creates elearning_db if missing, then drops and
            recreates all dbo objects in dependency order.
   ============================================================================ */

IF DB_ID(N'elearning_db') IS NULL
    CREATE DATABASE elearning_db;
GO

USE elearning_db;
GO

SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;   -- required by the filtered indexes below
GO

/* ----------------------------------------------------------------------------
   Drop existing objects (views, procedures, then tables in child-first order)
   ---------------------------------------------------------------------------- */
DROP VIEW IF EXISTS dbo.vw_corporate_seat_usage;
DROP VIEW IF EXISTS dbo.vw_learner_progress;
DROP VIEW IF EXISTS dbo.vw_instructor_revenue;
DROP VIEW IF EXISTS dbo.vw_course_catalog;
DROP VIEW IF EXISTS dbo.vw_category_path;

DROP PROCEDURE IF EXISTS dbo.usp_issue_certificate;
DROP PROCEDURE IF EXISTS dbo.usp_enroll_learner;

DROP TABLE IF EXISTS dbo.review;
DROP TABLE IF EXISTS dbo.certificate;
DROP TABLE IF EXISTS dbo.submission;
DROP TABLE IF EXISTS dbo.quiz_attempt;
DROP TABLE IF EXISTS dbo.enrollment;
DROP TABLE IF EXISTS dbo.coupon;
DROP TABLE IF EXISTS dbo.seat_package;
DROP TABLE IF EXISTS dbo.course_instructor;
DROP TABLE IF EXISTS dbo.teaching_assistant;
DROP TABLE IF EXISTS dbo.instructor;
DROP TABLE IF EXISTS dbo.learner;
DROP TABLE IF EXISTS dbo.corporate_account;
DROP TABLE IF EXISTS dbo.app_user;
DROP TABLE IF EXISTS dbo.assignment;
DROP TABLE IF EXISTS dbo.quiz;
DROP TABLE IF EXISTS dbo.video;
DROP TABLE IF EXISTS dbo.lesson;
DROP TABLE IF EXISTS dbo.section;
DROP TABLE IF EXISTS dbo.course_prerequisite;
DROP TABLE IF EXISTS dbo.course;
DROP TABLE IF EXISTS dbo.category;
GO

/* ============================================================================
   1. Course content
   ============================================================================ */

-- Category tree (self-referencing: parent_id NULL = top-level category)
CREATE TABLE dbo.category (
    category_id INT         NOT NULL,
    name        VARCHAR(50) NOT NULL,
    parent_id   INT         NULL,
    CONSTRAINT PK_category PRIMARY KEY (category_id),
    CONSTRAINT UQ_category_parent_name UNIQUE (parent_id, name),
    CONSTRAINT FK_category_parent FOREIGN KEY (parent_id) REFERENCES dbo.category (category_id),
    CONSTRAINT CK_category_not_own_parent CHECK (parent_id IS NULL OR parent_id <> category_id)
);

CREATE TABLE dbo.course (
    course_code VARCHAR(20)   NOT NULL,
    title       VARCHAR(100)  NOT NULL,
    level       VARCHAR(20)   NOT NULL,
    language    VARCHAR(30)   NOT NULL,
    price       DECIMAL(10,2) NOT NULL,
    status      VARCHAR(20)   NOT NULL CONSTRAINT DF_course_status DEFAULT ('Draft'),
    category_id INT           NOT NULL,
    CONSTRAINT PK_course PRIMARY KEY (course_code),
    CONSTRAINT CK_course_level  CHECK (level IN ('Beginner', 'Intermediate', 'Advanced')),
    CONSTRAINT CK_course_price  CHECK (price >= 0),
    CONSTRAINT CK_course_status CHECK (status IN ('Draft', 'Published', 'Retired')),
    CONSTRAINT FK_course_category FOREIGN KEY (category_id) REFERENCES dbo.category (category_id)
);

-- Many-to-many: a course can require several other courses
CREATE TABLE dbo.course_prerequisite (
    course_code VARCHAR(20) NOT NULL,
    prereq_code VARCHAR(20) NOT NULL,
    CONSTRAINT PK_course_prerequisite PRIMARY KEY (course_code, prereq_code),
    CONSTRAINT CK_course_prerequisite_not_self CHECK (course_code <> prereq_code),
    CONSTRAINT FK_course_prerequisite_course FOREIGN KEY (course_code) REFERENCES dbo.course (course_code),
    CONSTRAINT FK_course_prerequisite_prereq FOREIGN KEY (prereq_code) REFERENCES dbo.course (course_code)
);

CREATE TABLE dbo.section (
    course_code VARCHAR(20) NOT NULL,
    section_no  INT         NOT NULL,
    CONSTRAINT PK_section PRIMARY KEY (course_code, section_no),
    CONSTRAINT CK_section_no CHECK (section_no > 0),
    CONSTRAINT FK_section_course FOREIGN KEY (course_code) REFERENCES dbo.course (course_code)
);

-- Lesson is a supertype: each lesson is exactly one of Video / Quiz / Assignment.
-- The UNIQUE key including lesson_type lets each subtype table prove (through a
-- composite foreign key) that it only attaches to a lesson of its own type.
CREATE TABLE dbo.lesson (
    course_code VARCHAR(20) NOT NULL,
    section_no  INT         NOT NULL,
    lesson_no   INT         NOT NULL,
    lesson_type VARCHAR(20) NOT NULL,
    CONSTRAINT PK_lesson PRIMARY KEY (course_code, section_no, lesson_no),
    CONSTRAINT UQ_lesson_type UNIQUE (course_code, section_no, lesson_no, lesson_type),
    CONSTRAINT CK_lesson_no CHECK (lesson_no > 0),
    CONSTRAINT CK_lesson_type CHECK (lesson_type IN ('Video', 'Quiz', 'Assignment')),
    CONSTRAINT FK_lesson_section FOREIGN KEY (course_code, section_no) REFERENCES dbo.section (course_code, section_no)
);

CREATE TABLE dbo.video (
    course_code  VARCHAR(20)  NOT NULL,
    section_no   INT          NOT NULL,
    lesson_no    INT          NOT NULL,
    lesson_type  VARCHAR(20)  NOT NULL CONSTRAINT DF_video_type DEFAULT ('Video'),
    duration_min INT          NOT NULL,
    file_url     VARCHAR(255) NOT NULL,
    CONSTRAINT PK_video PRIMARY KEY (course_code, section_no, lesson_no),
    CONSTRAINT CK_video_type CHECK (lesson_type = 'Video'),
    CONSTRAINT CK_video_duration CHECK (duration_min > 0),
    CONSTRAINT FK_video_lesson FOREIGN KEY (course_code, section_no, lesson_no, lesson_type)
        REFERENCES dbo.lesson (course_code, section_no, lesson_no, lesson_type)
);

CREATE TABLE dbo.quiz (
    course_code   VARCHAR(20)   NOT NULL,
    section_no    INT           NOT NULL,
    lesson_no     INT           NOT NULL,
    lesson_type   VARCHAR(20)   NOT NULL CONSTRAINT DF_quiz_type DEFAULT ('Quiz'),
    num_questions INT           NOT NULL,
    max_score     DECIMAL(6,2)  NOT NULL,
    CONSTRAINT PK_quiz PRIMARY KEY (course_code, section_no, lesson_no),
    CONSTRAINT CK_quiz_type CHECK (lesson_type = 'Quiz'),
    CONSTRAINT CK_quiz_questions CHECK (num_questions > 0),
    CONSTRAINT CK_quiz_max_score CHECK (max_score > 0),
    CONSTRAINT FK_quiz_lesson FOREIGN KEY (course_code, section_no, lesson_no, lesson_type)
        REFERENCES dbo.lesson (course_code, section_no, lesson_no, lesson_type)
);

CREATE TABLE dbo.assignment (
    course_code VARCHAR(20)  NOT NULL,
    section_no  INT          NOT NULL,
    lesson_no   INT          NOT NULL,
    lesson_type VARCHAR(20)  NOT NULL CONSTRAINT DF_assignment_type DEFAULT ('Assignment'),
    max_score   DECIMAL(6,2) NOT NULL,
    due_rule    VARCHAR(100) NULL,
    CONSTRAINT PK_assignment PRIMARY KEY (course_code, section_no, lesson_no),
    CONSTRAINT CK_assignment_type CHECK (lesson_type = 'Assignment'),
    CONSTRAINT CK_assignment_max_score CHECK (max_score > 0),
    CONSTRAINT FK_assignment_lesson FOREIGN KEY (course_code, section_no, lesson_no, lesson_type)
        REFERENCES dbo.lesson (course_code, section_no, lesson_no, lesson_type)
);

/* ============================================================================
   2. People
   ============================================================================ */

CREATE TABLE dbo.app_user (
    user_id INT          NOT NULL,
    name    VARCHAR(100) NOT NULL,
    email   VARCHAR(100) NOT NULL,
    country VARCHAR(60)  NULL,
    CONSTRAINT PK_app_user PRIMARY KEY (user_id),
    CONSTRAINT UQ_app_user_email UNIQUE (email),
    CONSTRAINT CK_app_user_email CHECK (email LIKE '_%@_%._%')
);

CREATE TABLE dbo.corporate_account (
    account_id    INT          NOT NULL,
    company_name  VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100) NOT NULL,
    CONSTRAINT PK_corporate_account PRIMARY KEY (account_id),
    CONSTRAINT UQ_corporate_account_name UNIQUE (company_name),
    CONSTRAINT CK_corporate_account_email CHECK (contact_email LIKE '_%@_%._%')
);

-- Role tables share the primary key of app_user (a user may hold several roles)
CREATE TABLE dbo.learner (
    user_id           INT  NOT NULL,
    registration_date DATE NOT NULL CONSTRAINT DF_learner_registration DEFAULT (CAST(GETDATE() AS DATE)),
    account_id        INT  NULL,   -- NULL = individual learner, otherwise employee of a corporate account
    CONSTRAINT PK_learner PRIMARY KEY (user_id),
    CONSTRAINT FK_learner_user FOREIGN KEY (user_id) REFERENCES dbo.app_user (user_id),
    CONSTRAINT FK_learner_account FOREIGN KEY (account_id) REFERENCES dbo.corporate_account (account_id)
);

CREATE TABLE dbo.instructor (
    user_id      INT          NOT NULL,
    bio          VARCHAR(500) NULL,
    bank_account VARCHAR(34)  NOT NULL,
    CONSTRAINT PK_instructor PRIMARY KEY (user_id),
    CONSTRAINT FK_instructor_user FOREIGN KEY (user_id) REFERENCES dbo.app_user (user_id)
);

CREATE TABLE dbo.teaching_assistant (
    user_id  INT          NOT NULL,
    pay_rate DECIMAL(8,2) NOT NULL,
    CONSTRAINT PK_teaching_assistant PRIMARY KEY (user_id),
    CONSTRAINT CK_teaching_assistant_pay CHECK (pay_rate >= 0),
    CONSTRAINT FK_teaching_assistant_user FOREIGN KEY (user_id) REFERENCES dbo.app_user (user_id)
);

-- Revenue sharing: shares of one course should add up to 100 (see vw_instructor_revenue)
CREATE TABLE dbo.course_instructor (
    course_code   VARCHAR(20)  NOT NULL,
    instructor_id INT          NOT NULL,
    is_lead       BIT          NOT NULL CONSTRAINT DF_course_instructor_lead DEFAULT (0),
    share_pct     DECIMAL(5,2) NOT NULL,
    CONSTRAINT PK_course_instructor PRIMARY KEY (course_code, instructor_id),
    CONSTRAINT CK_course_instructor_share CHECK (share_pct >= 0 AND share_pct <= 100),
    CONSTRAINT FK_course_instructor_course FOREIGN KEY (course_code) REFERENCES dbo.course (course_code),
    CONSTRAINT FK_course_instructor_instructor FOREIGN KEY (instructor_id) REFERENCES dbo.instructor (user_id)
);

-- At most one lead instructor per course
CREATE UNIQUE INDEX UX_course_instructor_one_lead
    ON dbo.course_instructor (course_code)
    WHERE is_lead = 1;

/* ============================================================================
   3. Commerce
   ============================================================================ */

CREATE TABLE dbo.seat_package (
    account_id  INT           NOT NULL,
    package_no  INT           NOT NULL,
    seats       INT           NOT NULL,
    price       DECIMAL(10,2) NOT NULL,
    expiry_date DATE          NOT NULL,
    CONSTRAINT PK_seat_package PRIMARY KEY (account_id, package_no),
    CONSTRAINT CK_seat_package_seats CHECK (seats > 0),
    CONSTRAINT CK_seat_package_price CHECK (price >= 0),
    CONSTRAINT FK_seat_package_account FOREIGN KEY (account_id) REFERENCES dbo.corporate_account (account_id)
);

CREATE TABLE dbo.coupon (
    code         VARCHAR(20)  NOT NULL,
    discount_pct DECIMAL(5,2) NOT NULL,
    valid_from   DATE         NOT NULL,
    valid_to     DATE         NOT NULL,
    usage_limit  INT          NOT NULL,
    CONSTRAINT PK_coupon PRIMARY KEY (code),
    CONSTRAINT CK_coupon_discount CHECK (discount_pct > 0 AND discount_pct <= 100),
    CONSTRAINT CK_coupon_limit CHECK (usage_limit > 0),
    CONSTRAINT CK_coupon_dates CHECK (valid_to >= valid_from)
);

-- An enrollment is paid either individually (optionally with a coupon)
-- or by a corporate seat package (amount_paid = 0, no coupon).
CREATE TABLE dbo.enrollment (
    enrollment_id   INT           NOT NULL,
    learner_id      INT           NOT NULL,
    course_code     VARCHAR(20)   NOT NULL,
    enroll_date     DATE          NOT NULL CONSTRAINT DF_enrollment_date DEFAULT (CAST(GETDATE() AS DATE)),
    amount_paid     DECIMAL(10,2) NOT NULL,
    completion_date DATE          NULL,
    coupon_code     VARCHAR(20)   NULL,
    account_id      INT           NULL,
    package_no      INT           NULL,
    CONSTRAINT PK_enrollment PRIMARY KEY (enrollment_id),
    CONSTRAINT UQ_enrollment_id_course UNIQUE (enrollment_id, course_code),
    CONSTRAINT UQ_enrollment_learner_course UNIQUE (learner_id, course_code),
    CONSTRAINT CK_enrollment_amount CHECK (amount_paid >= 0),
    CONSTRAINT CK_enrollment_completion CHECK (completion_date IS NULL OR completion_date >= enroll_date),
    CONSTRAINT CK_enrollment_package_pair CHECK (
        (account_id IS NULL AND package_no IS NULL) OR (account_id IS NOT NULL AND package_no IS NOT NULL)),
    CONSTRAINT CK_enrollment_seat_or_coupon CHECK (NOT (coupon_code IS NOT NULL AND account_id IS NOT NULL)),
    CONSTRAINT CK_enrollment_seat_amount CHECK (account_id IS NULL OR amount_paid = 0),
    CONSTRAINT FK_enrollment_learner FOREIGN KEY (learner_id) REFERENCES dbo.learner (user_id),
    CONSTRAINT FK_enrollment_course FOREIGN KEY (course_code) REFERENCES dbo.course (course_code),
    CONSTRAINT FK_enrollment_coupon FOREIGN KEY (coupon_code) REFERENCES dbo.coupon (code),
    CONSTRAINT FK_enrollment_package FOREIGN KEY (account_id, package_no) REFERENCES dbo.seat_package (account_id, package_no)
);

/* ============================================================================
   4. Learning activity
   ============================================================================ */

CREATE TABLE dbo.quiz_attempt (
    enrollment_id INT          NOT NULL,
    course_code   VARCHAR(20)  NOT NULL,
    section_no    INT          NOT NULL,
    lesson_no     INT          NOT NULL,
    attempt_no    INT          NOT NULL,
    score         DECIMAL(6,2) NOT NULL,
    attempt_date  DATE         NOT NULL,
    CONSTRAINT PK_quiz_attempt PRIMARY KEY (enrollment_id, course_code, section_no, lesson_no, attempt_no),
    CONSTRAINT CK_quiz_attempt_no CHECK (attempt_no BETWEEN 1 AND 3),
    CONSTRAINT CK_quiz_attempt_score CHECK (score >= 0),
    CONSTRAINT FK_quiz_attempt_enrollment FOREIGN KEY (enrollment_id, course_code)
        REFERENCES dbo.enrollment (enrollment_id, course_code),
    CONSTRAINT FK_quiz_attempt_quiz FOREIGN KEY (course_code, section_no, lesson_no)
        REFERENCES dbo.quiz (course_code, section_no, lesson_no)
);

CREATE TABLE dbo.submission (
    submission_id   INT          NOT NULL,
    enrollment_id   INT          NOT NULL,
    course_code     VARCHAR(20)  NOT NULL,
    section_no      INT          NOT NULL,
    lesson_no       INT          NOT NULL,
    submission_date DATE         NOT NULL,
    grade           DECIMAL(6,2) NULL,
    ta_id           INT          NOT NULL,
    CONSTRAINT PK_submission PRIMARY KEY (submission_id),
    CONSTRAINT UQ_submission_once UNIQUE (enrollment_id, course_code, section_no, lesson_no),
    CONSTRAINT CK_submission_grade CHECK (grade IS NULL OR grade >= 0),
    CONSTRAINT FK_submission_enrollment FOREIGN KEY (enrollment_id, course_code)
        REFERENCES dbo.enrollment (enrollment_id, course_code),
    CONSTRAINT FK_submission_assignment FOREIGN KEY (course_code, section_no, lesson_no)
        REFERENCES dbo.assignment (course_code, section_no, lesson_no),
    CONSTRAINT FK_submission_ta FOREIGN KEY (ta_id) REFERENCES dbo.teaching_assistant (user_id)
);

CREATE TABLE dbo.certificate (
    serial_no     VARCHAR(30) NOT NULL,
    enrollment_id INT         NOT NULL,
    issue_date    DATE        NOT NULL,
    CONSTRAINT PK_certificate PRIMARY KEY (serial_no),
    CONSTRAINT UQ_certificate_enrollment UNIQUE (enrollment_id),
    CONSTRAINT FK_certificate_enrollment FOREIGN KEY (enrollment_id) REFERENCES dbo.enrollment (enrollment_id)
);

-- A review must come from a learner who is enrolled in the course
CREATE TABLE dbo.review (
    learner_id  INT          NOT NULL,
    course_code VARCHAR(20)  NOT NULL,
    rating      INT          NOT NULL,
    comment     VARCHAR(500) NULL,
    review_date DATE         NOT NULL CONSTRAINT DF_review_date DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT PK_review PRIMARY KEY (learner_id, course_code),
    CONSTRAINT CK_review_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT FK_review_enrollment FOREIGN KEY (learner_id, course_code)
        REFERENCES dbo.enrollment (learner_id, course_code)
);
GO

/* ============================================================================
   5. Indexes on foreign keys / common lookups
   ============================================================================ */
CREATE INDEX IX_category_parent          ON dbo.category (parent_id);
CREATE INDEX IX_course_category          ON dbo.course (category_id);
CREATE INDEX IX_course_prerequisite_pre  ON dbo.course_prerequisite (prereq_code);
CREATE INDEX IX_learner_account          ON dbo.learner (account_id);
CREATE INDEX IX_course_instructor_inst   ON dbo.course_instructor (instructor_id);
CREATE INDEX IX_enrollment_course        ON dbo.enrollment (course_code);
CREATE INDEX IX_enrollment_coupon        ON dbo.enrollment (coupon_code) WHERE coupon_code IS NOT NULL;
CREATE INDEX IX_enrollment_package       ON dbo.enrollment (account_id, package_no) WHERE account_id IS NOT NULL;
CREATE INDEX IX_quiz_attempt_quiz        ON dbo.quiz_attempt (course_code, section_no, lesson_no);
CREATE INDEX IX_submission_assignment    ON dbo.submission (course_code, section_no, lesson_no);
CREATE INDEX IX_submission_ta            ON dbo.submission (ta_id);
CREATE INDEX IX_review_course            ON dbo.review (course_code);
GO
