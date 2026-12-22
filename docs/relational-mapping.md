# Relational Mapping (`elearning_db`)

Relational schema mapping corresponding to [sql/schema.sql](../sql/schema.sql).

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

## Relations

Notation: **PK** = primary key, *FK* = foreign key, ***PK/FK*** = composite/inherited primary & foreign key.

### 1. Course Content

- **category** (**category_id**, name, *parent_id*)
  - `FK`: `parent_id` → `category(category_id)`
  - `UQ`: `(parent_id, name)`
- **course** (**course_code**, title, level, language, price, status, *category_id*)
  - `FK`: `category_id` → `category(category_id)`
- **course_prerequisite** (***course_code***, ***prereq_code***)
  - `FK`: `course_code` → `course(course_code)`
  - `FK`: `prereq_code` → `course(course_code)`
- **section** (***course_code***, **section_no**)
  - `FK`: `course_code` → `course(course_code)`
- **lesson** (***course_code***, ***section_no***, **lesson_no**, lesson_type)
  - `FK`: `(course_code, section_no)` → `section(course_code, section_no)`
  - `UQ`: `(course_code, section_no, lesson_no, lesson_type)`
- **video** (***course_code***, ***section_no***, ***lesson_no***, *lesson_type*, duration_min, file_url)
  - `FK`: `(course_code, section_no, lesson_no, lesson_type)` → `lesson(course_code, section_no, lesson_no, lesson_type)`
- **quiz** (***course_code***, ***section_no***, ***lesson_no***, *lesson_type*, num_questions, max_score)
  - `FK`: `(course_code, section_no, lesson_no, lesson_type)` → `lesson(course_code, section_no, lesson_no, lesson_type)`
- **assignment** (***course_code***, ***section_no***, ***lesson_no***, *lesson_type*, max_score, due_rule)
  - `FK`: `(course_code, section_no, lesson_no, lesson_type)` → `lesson(course_code, section_no, lesson_no, lesson_type)`

### 2. People & Roles

- **app_user** (**user_id**, name, email, country)
  - `UQ`: `email`
- **corporate_account** (**account_id**, company_name, contact_email)
  - `UQ`: `company_name`
- **learner** (***user_id***, registration_date, *account_id*)
  - `FK`: `user_id` → `app_user(user_id)`
  - `FK`: `account_id` → `corporate_account(account_id)`
- **instructor** (***user_id***, bio, bank_account)
  - `FK`: `user_id` → `app_user(user_id)`
- **teaching_assistant** (***user_id***, pay_rate)
  - `FK`: `user_id` → `app_user(user_id)`
- **course_instructor** (***course_code***, ***instructor_id***, is_lead, share_pct)
  - `FK`: `course_code` → `course(course_code)`
  - `FK`: `instructor_id` → `instructor(user_id)`
  - `UX`: `(course_code)` where `is_lead = 1` (`UX_course_instructor_one_lead`)

### 3. Commerce

- **seat_package** (***account_id***, **package_no**, seats, price, expiry_date)
  - `FK`: `account_id` → `corporate_account(account_id)`
- **coupon** (**code**, discount_pct, valid_from, valid_to, usage_limit)
- **enrollment** (**enrollment_id**, *learner_id*, *course_code*, enroll_date, amount_paid, completion_date, *coupon_code*, *account_id*, *package_no*)
  - `FK`: `learner_id` → `learner(user_id)`
  - `FK`: `course_code` → `course(course_code)`
  - `FK`: `coupon_code` → `coupon(code)`
  - `FK`: `(account_id, package_no)` → `seat_package(account_id, package_no)`
  - `UQ`: `(enrollment_id, course_code)`, `(learner_id, course_code)`

### 4. Learning Activity

- **quiz_attempt** (***enrollment_id***, ***course_code***, ***section_no***, ***lesson_no***, **attempt_no**, score, attempt_date)
  - `FK`: `(enrollment_id, course_code)` → `enrollment(enrollment_id, course_code)`
  - `FK`: `(course_code, section_no, lesson_no)` → `quiz(course_code, section_no, lesson_no)`
- **submission** (**submission_id**, *enrollment_id*, *course_code*, *section_no*, *lesson_no*, submission_date, grade, *ta_id*)
  - `FK`: `(enrollment_id, course_code)` → `enrollment(enrollment_id, course_code)`
  - `FK`: `(course_code, section_no, lesson_no)` → `assignment(course_code, section_no, lesson_no)`
  - `FK`: `ta_id` → `teaching_assistant(user_id)`
  - `UQ`: `(enrollment_id, course_code, section_no, lesson_no)`
- **certificate** (**serial_no**, *enrollment_id*, issue_date)
  - `FK`: `enrollment_id` → `enrollment(enrollment_id)`
  - `UQ`: `enrollment_id`
- **review** (***learner_id***, ***course_code***, rating, comment, review_date)
  - `FK`: `(learner_id, course_code)` → `enrollment(learner_id, course_code)`
