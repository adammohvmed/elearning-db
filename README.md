# E-Learning Platform Database

[![CI](https://github.com/adammohvmed/elearning-db/actions/workflows/ci.yml/badge.svg)](https://github.com/adammohvmed/elearning-db/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-MIT%20%7C%20Apache--2.0%20%7C%20BSD--3--Clause%20%7C%20Unlicense-blue.svg)](#license)

Relational database schema, T-SQL programmability, analytical queries, and automated tests for an online learning platform running on Microsoft SQL Server (2016+).

## Architecture Overview

- **Course hierarchy**: Self-referencing `category` tree resolved via recursive CTE (`vw_category_path`), many-to-many `course_prerequisite` dependencies, and `section` / `lesson` content structures.
- **Lesson supertype/subtype model**: `lesson` defines `lesson_type` (`Video`, `Quiz`, `Assignment`) and uses a composite unique key (`UQ_lesson_type`) so `video`, `quiz`, and `assignment` tables enforce type alignment via foreign keys.
- **User role specialization**: Shared primary key inheritance from `app_user` to `learner`, `instructor`, and `teaching_assistant`, allowing a single account to hold multiple roles.
- **Instructor revenue sharing**: `course_instructor` supports co-instructors with percentage splits while `UX_course_instructor_one_lead` enforces at most one lead instructor per course.
- **Individual and corporate billing**: `enrollment` supports individual purchases (optionally discounted via `coupon`) or company-funded enrollments via `seat_package`, with mutual-exclusion and zero-charge checks enforced at the schema level.
- **Assessment and completion**: Enforces up to three `quiz_attempt` entries per quiz, graded `submission` records assigned to teaching assistants, `certificate` generation for completed enrollments, and `review` entries restricted to enrolled learners.
- **Role-based security**: `sql/admin.sql` provisions `content_admin` (schema/data/procedure execution) and `analytics_view` (read-only access with column-level `DENY` on `instructor.bank_account`).

## Entity-Relationship Diagram

```mermaid
erDiagram
    category ||--o{ category : "parent"
    category ||--o{ course : contains
    course ||--o{ course_prerequisite : "requires"
    course ||--o{ section : has
    section ||--o{ lesson : has
    lesson ||--o| video : "is a"
    lesson ||--o| quiz : "is a"
    lesson ||--o| assignment : "is a"
    app_user ||--o| learner : "can be"
    app_user ||--o| instructor : "can be"
    app_user ||--o| teaching_assistant : "can be"
    corporate_account ||--o{ learner : employs
    corporate_account ||--o{ seat_package : purchases
    instructor ||--o{ course_instructor : teaches
    course ||--o{ course_instructor : "taught by"
    learner ||--o{ enrollment : places
    course ||--o{ enrollment : "enrolled in"
    coupon ||--o{ enrollment : discounts
    seat_package ||--o{ enrollment : funds
    enrollment ||--o{ quiz_attempt : records
    quiz ||--o{ quiz_attempt : "attempted in"
    enrollment ||--o{ submission : submits
    assignment ||--o{ submission : receives
    teaching_assistant ||--o{ submission : grades
    enrollment ||--o| certificate : earns
    enrollment ||--o| review : allows
```

## Relational Mapping

```mermaid
erDiagram
    category {
        int category_id PK
        varchar name
        int parent_id FK
    }
    course {
        varchar course_code PK
        varchar title
        varchar level
        varchar language
        decimal price
        varchar status
        int category_id FK
    }
    course_prerequisite {
        varchar course_code PK, FK
        varchar prereq_code PK, FK
    }
    section {
        varchar course_code PK, FK
        int section_no PK
    }
    lesson {
        varchar course_code PK, FK
        int section_no PK, FK
        int lesson_no PK
        varchar lesson_type
    }
    video {
        varchar course_code PK, FK
        int section_no PK, FK
        int lesson_no PK, FK
        varchar lesson_type FK
        int duration_min
        varchar file_url
    }
    quiz {
        varchar course_code PK, FK
        int section_no PK, FK
        int lesson_no PK, FK
        varchar lesson_type FK
        int num_questions
        decimal max_score
    }
    assignment {
        varchar course_code PK, FK
        int section_no PK, FK
        int lesson_no PK, FK
        varchar lesson_type FK
        decimal max_score
        varchar due_rule
    }
    app_user {
        int user_id PK
        varchar name
        varchar email UK
        varchar country
    }
    corporate_account {
        int account_id PK
        varchar company_name UK
        varchar contact_email
    }
    learner {
        int user_id PK, FK
        date registration_date
        int account_id FK
    }
    instructor {
        int user_id PK, FK
        varchar bio
        varchar bank_account
    }
    teaching_assistant {
        int user_id PK, FK
        decimal pay_rate
    }
    course_instructor {
        varchar course_code PK, FK
        int instructor_id PK, FK
        bit is_lead
        decimal share_pct
    }
    seat_package {
        int account_id PK, FK
        int package_no PK
        int seats
        decimal price
        date expiry_date
    }
    coupon {
        varchar code PK
        decimal discount_pct
        date valid_from
        date valid_to
        int usage_limit
    }
    enrollment {
        int enrollment_id PK
        int learner_id FK
        varchar course_code FK
        date enroll_date
        decimal amount_paid
        date completion_date
        varchar coupon_code FK
        int account_id FK
        int package_no FK
    }
    quiz_attempt {
        int enrollment_id PK, FK
        varchar course_code PK, FK
        int section_no PK, FK
        int lesson_no PK, FK
        int attempt_no PK
        decimal score
        date attempt_date
    }
    submission {
        int submission_id PK
        int enrollment_id FK
        varchar course_code FK
        int section_no FK
        int lesson_no FK
        date submission_date
        decimal grade
        int ta_id FK
    }
    certificate {
        varchar serial_no PK
        int enrollment_id FK, UK
        date issue_date
    }
    review {
        int learner_id PK, FK
        varchar course_code PK, FK
        int rating
        varchar comment
        date review_date
    }

    category ||--o{ category : "parent"
    category ||--o{ course : contains
    course ||--o{ course_prerequisite : "requires"
    course ||--o{ section : has
    section ||--o{ lesson : has
    lesson ||--o| video : "is a"
    lesson ||--o| quiz : "is a"
    lesson ||--o| assignment : "is a"
    app_user ||--o| learner : "can be"
    app_user ||--o| instructor : "can be"
    app_user ||--o| teaching_assistant : "can be"
    corporate_account ||--o{ learner : employs
    corporate_account ||--o{ seat_package : purchases
    instructor ||--o{ course_instructor : teaches
    course ||--o{ course_instructor : "taught by"
    learner ||--o{ enrollment : places
    course ||--o{ enrollment : "enrolled in"
    coupon ||--o{ enrollment : discounts
    seat_package ||--o{ enrollment : funds
    enrollment ||--o{ quiz_attempt : records
    quiz ||--o{ quiz_attempt : "attempted in"
    enrollment ||--o{ submission : submits
    assignment ||--o{ submission : receives
    teaching_assistant ||--o{ submission : grades
    enrollment ||--o| certificate : earns
    enrollment ||--o| review : allows
```

See [docs/relational-mapping.md](docs/relational-mapping.md) for the table-by-table key reference and [docs/relational-mapping.svg](docs/relational-mapping.svg) for the standalone diagram.

## Repository Structure

```text
.
├── .github/workflows/ci.yml   SQL Server 2022 Docker CI pipeline
├── docs/
│   ├── relational-mapping.svg Visual relational schema mapping diagram
│   └── relational-mapping.md  Textual relational mapping and key reference
├── sql/
│   ├── schema.sql             Idempotent DDL for database, tables, constraints, and indexes
│   ├── programmability.sql    Views, stored procedures, and validation triggers
│   ├── sample_data.sql        Seed dataset validated by constraints and triggers
│   ├── install.sql            SQLCMD entry point executing schema, programmability, and seed scripts
│   ├── queries.sql            Reporting, analytics, and data-integrity queries
│   ├── tests.sql              Rolled-back transaction test suite for business rules
│   └── admin.sql              Login/user provisioning, permission verification, and backup
├── .gitattributes             Line-ending normalization and T-SQL Linguist override
├── .gitignore                 Ignored database binaries, IDE files, and local secrets
├── LICENSE                    MIT License
├── LICENSE-APACHE-2.0.txt     Apache License, Version 2.0
├── LICENSE-BSD-3-Clause.txt   BSD 3-Clause License
├── UNLICENSE.txt              The Unlicense (public domain dedication)
└── README.md
```

## Getting Started

### Prerequisites

- Microsoft SQL Server 2016 or later (or Docker)
- `sqlcmd` or SQL Server Management Studio (SSMS)

### Local Installation (Windows / SQLCMD)

Run from inside `sql/` so `:r` directives in `install.sql` resolve relative paths:

```bash
cd sql
sqlcmd -S .\SQLEXPRESS -E -I -b -i install.sql
sqlcmd -S .\SQLEXPRESS -E -I -b -i tests.sql
sqlcmd -S .\SQLEXPRESS -E -I -b -i queries.sql
```

`-I` enables `QUOTED_IDENTIFIER` (required for filtered indexes) and `-b` halts execution on errors. In SSMS, open `sql/install.sql` with **Query > SQLCMD Mode** enabled.

### Docker (SQL Server 2022)

```bash
docker run -d --name mssql -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD='<strong-password>' -p 1433:1433 mcr.microsoft.com/mssql/server:2022-latest

cd sql
sqlcmd -S localhost -U sa -P '<strong-password>' -C -I -b -i install.sql
sqlcmd -S localhost -U sa -P '<strong-password>' -C -I -b -i tests.sql
```

## Enforced Business Rules

| Rule | Enforcement |
|------|-------------|
| Only published courses accept enrollments | `trg_enrollment_rules`, `usp_enroll_learner` |
| Course prerequisites must be completed prior to enrollment | `trg_enrollment_rules` |
| Corporate seats require matching company, valid expiry, and capacity | `trg_enrollment_rules` |
| Coupons must be active on enrollment date and within usage limits | `trg_enrollment_rules` |
| Coupons cannot be combined with corporate seat packages | `CK_enrollment_seat_or_coupon` |
| Corporate seat enrollments have zero direct charge (`amount_paid = 0`) | `CK_enrollment_seat_amount` |
| Quiz attempts capped at 3; scores and dates bounded by quiz/enrollment | `CK_quiz_attempt_no`, `trg_quiz_attempt_rules` |
| Assignment grades cannot exceed `max_score` or predate enrollment | `trg_submission_rules` |
| Certificates require completed enrollment and valid issue date | `trg_certificate_rules`, `usp_issue_certificate` |
| At most one lead instructor per course | `UX_course_instructor_one_lead` |
| Course reviews restricted to enrolled learners | `FK_review_enrollment` |

## Views and Stored Procedures

| Object | Description |
|--------|-------------|
| `dbo.vw_category_path` | Recursive category tree with `full_path` and `depth` |
| `dbo.vw_course_catalog` | Course listing with category path, lead instructor, enrollment count, and average rating |
| `dbo.vw_instructor_revenue` | Revenue and share earnings per instructor and course |
| `dbo.vw_learner_progress` | Enrollment status, best quiz score, average assignment grade, and certificate serial |
| `dbo.vw_corporate_seat_usage` | Purchased, consumed, and remaining seats per corporate package |
| `dbo.usp_enroll_learner` | Validates course status/discounts, calculates price, allocates ID, and inserts enrollment |
| `dbo.usp_issue_certificate` | Generates sequential `CERT-<year>-<nnnn>` serials for completed enrollments |

### Usage Example

```sql
DECLARE @id INT;
EXEC dbo.usp_enroll_learner
    @learner_id    = 11,
    @course_code   = 'C02',
    @enrollment_id = @id OUTPUT;

SELECT * FROM dbo.vw_learner_progress WHERE enrollment_id = @id;
```

## Queries and Tests

- `sql/queries.sql` demonstrates multi-table joins, `HAVING` aggregation, recursive CTE views, `NOT EXISTS` and `EXCEPT` set operations, `RANK() OVER` windowing, monthly enrollment/revenue reporting, completion rates, and zero-row integrity checks.
- `sql/tests.sql` executes 12 isolated tests wrapped in rolled-back transactions, verifying constraints, triggers, stored procedure pricing, and certificate numbering without mutating sample data.

## Administration

`sql/admin.sql` creates least-privilege database users, validates denied permissions via `EXECUTE AS`, and verifies a checksummed database backup. Credentials and backup path are supplied at runtime via `sqlcmd` variables:

```bash
cd sql
sqlcmd -S .\SQLEXPRESS -E -I -b -i admin.sql -v content_admin_password="<pw1>" analytics_view_password="<pw2>" backup_file="C:\Backups\elearning_db.bak"
```

## Sample Data

`sql/sample_data.sql` seeds 21 categories, 20 courses, 60 users (`1-20` learners, `21-40` instructors, `41-60` teaching assistants), 20 corporate accounts with seat packages, 20 coupons, 40 enrollments, quiz attempts, graded submissions, 20 certificates, and 20 course reviews.

## License

This repository is multi-licensed under any of the following licenses, at your option:

- [MIT License](LICENSE) (`MIT`)
- [Apache License, Version 2.0](LICENSE-APACHE-2.0.txt) (`Apache-2.0`)
- [BSD 3-Clause License](LICENSE-BSD-3-Clause.txt) (`BSD-3-Clause`)
- [The Unlicense](UNLICENSE.txt) (`Unlicense`)
