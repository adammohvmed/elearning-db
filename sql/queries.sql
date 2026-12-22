/* ============================================================================
   E-Learning Platform - Analytical & Integrity Queries
   Joins, aggregation, CTEs, set logic, and window functions.
   ============================================================================ */

USE elearning_db;
GO

-- 1. Enrollments with learner, course, category path, lead instructor, and coupon
SELECT e.enrollment_id,
       u.name        AS learner_name,
       c.title       AS course_title,
       cp.full_path  AS category,
       lead_u.name   AS lead_instructor,
       e.coupon_code
FROM dbo.enrollment AS e
JOIN dbo.app_user AS u            ON u.user_id = e.learner_id
JOIN dbo.course   AS c            ON c.course_code = e.course_code
JOIN dbo.vw_category_path AS cp   ON cp.category_id = c.category_id
JOIN dbo.course_instructor AS ci  ON ci.course_code = c.course_code AND ci.is_lead = 1
JOIN dbo.app_user AS lead_u       ON lead_u.user_id = ci.instructor_id
ORDER BY e.enrollment_id;

-- 2. Courses with at least 2 reviews: enrollments and average rating
--    (aggregated separately first, so the join does not inflate the numbers)
WITH enr AS (
    SELECT course_code, COUNT(*) AS enrollments
    FROM dbo.enrollment
    GROUP BY course_code
),
rev AS (
    SELECT course_code, COUNT(*) AS reviews, AVG(rating * 1.0) AS avg_rating
    FROM dbo.review
    GROUP BY course_code
    HAVING COUNT(*) >= 2
)
SELECT enr.course_code,
       enr.enrollments,
       rev.reviews,
       CAST(rev.avg_rating AS DECIMAL(3,2)) AS avg_rating
FROM enr
JOIN rev ON rev.course_code = enr.course_code
ORDER BY avg_rating DESC, enr.course_code;

-- 3. Integrity check: enrolled learners missing a completed prerequisite
--    (expected: 0 rows; enforced by trg_enrollment_rules)
SELECT e.enrollment_id, u.name AS learner_name, e.course_code, p.prereq_code AS missing_prerequisite
FROM dbo.enrollment AS e
JOIN dbo.app_user AS u              ON u.user_id = e.learner_id
JOIN dbo.course_prerequisite AS p   ON p.course_code = e.course_code
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.enrollment AS d
    WHERE d.learner_id = e.learner_id
      AND d.course_code = p.prereq_code
      AND d.completion_date IS NOT NULL
);

-- 4. Number of courses per sub-category together with its parent category
SELECT child.name  AS category,
       parent.name AS parent_category,
       COUNT(c.course_code) AS courses
FROM dbo.category AS child
JOIN dbo.category AS parent ON parent.category_id = child.parent_id
LEFT JOIN dbo.course AS c   ON c.category_id = child.category_id
GROUP BY child.category_id, child.name, parent.name
ORDER BY parent.name, child.name;

-- 5. Courses per top-level category, including all descendants (recursive CTE view)
SELECT LEFT(cp.full_path, CHARINDEX(' > ', cp.full_path + ' > ') - 1) AS top_level_category,
       COUNT(c.course_code) AS courses
FROM dbo.vw_category_path AS cp
LEFT JOIN dbo.course AS c ON c.category_id = cp.category_id
GROUP BY LEFT(cp.full_path, CHARINDEX(' > ', cp.full_path + ' > ') - 1)
ORDER BY courses DESC, top_level_category;

-- 6. Instructor earnings (revenue share per course)
SELECT instructor_name, course_code, course_title, share_pct, course_revenue, instructor_earnings
FROM dbo.vw_instructor_revenue
WHERE course_revenue > 0
ORDER BY instructor_earnings DESC;

-- 7. Monthly enrollments and direct revenue
SELECT DATEFROMPARTS(YEAR(enroll_date), MONTH(enroll_date), 1) AS month_start,
       COUNT(*)         AS enrollments,
       SUM(amount_paid) AS revenue
FROM dbo.enrollment
GROUP BY DATEFROMPARTS(YEAR(enroll_date), MONTH(enroll_date), 1)
ORDER BY month_start;

-- 8. Quiz improvement between the first and second attempt
SELECT a1.enrollment_id,
       a1.course_code,
       a1.score AS first_attempt,
       a2.score AS second_attempt,
       a2.score - a1.score AS improvement
FROM dbo.quiz_attempt AS a1
JOIN dbo.quiz_attempt AS a2
  ON  a2.enrollment_id = a1.enrollment_id
  AND a2.course_code   = a1.course_code
  AND a2.section_no    = a1.section_no
  AND a2.lesson_no     = a1.lesson_no
WHERE a1.attempt_no = 1 AND a2.attempt_no = 2
ORDER BY improvement DESC, a1.enrollment_id;

-- 9. Course revenue ranked inside its category (window function)
WITH course_rev AS (
    SELECT c.course_code, c.title, cp.full_path AS category,
           ISNULL(SUM(e.amount_paid), 0) AS revenue
    FROM dbo.course AS c
    JOIN dbo.vw_category_path AS cp ON cp.category_id = c.category_id
    LEFT JOIN dbo.enrollment AS e   ON e.course_code = c.course_code
    GROUP BY c.course_code, c.title, cp.full_path
)
SELECT category, course_code, title, revenue,
       RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rank_in_category
FROM course_rev
ORDER BY category, rank_in_category, course_code;

-- 10. Completion rate per course
SELECT c.course_code,
       c.title,
       COUNT(*)                AS enrollments,
       COUNT(e.completion_date) AS completed,
       CAST(100.0 * COUNT(e.completion_date) / COUNT(*) AS DECIMAL(5,1)) AS completion_pct
FROM dbo.course AS c
JOIN dbo.enrollment AS e ON e.course_code = c.course_code
GROUP BY c.course_code, c.title
ORDER BY completion_pct DESC, c.course_code;

-- 11. Corporate seat utilization
SELECT company_name, package_no, seats, seats_used, seats_left, expiry_date
FROM dbo.vw_corporate_seat_usage
WHERE seats_used > 0
ORDER BY seats_used DESC, company_name;

-- 12. Teaching assistant workload and grading
SELECT u.name                             AS teaching_assistant,
       COUNT(s.grade)                     AS graded_submissions,
       CAST(AVG(s.grade) AS DECIMAL(5,1)) AS avg_grade_given,
       ta.pay_rate
FROM dbo.submission AS s
JOIN dbo.teaching_assistant AS ta ON ta.user_id = s.ta_id
JOIN dbo.app_user AS u            ON u.user_id = ta.user_id
WHERE s.grade IS NOT NULL
GROUP BY u.name, ta.pay_rate
ORDER BY graded_submissions DESC, teaching_assistant;

-- 13. Integrity check: course revenue shares must total 100% (expected: 0 rows)
SELECT course_code, SUM(share_pct) AS total_share
FROM dbo.course_instructor
GROUP BY course_code
HAVING SUM(share_pct) <> 100;

-- 14. Courses without reviews yet (set difference)
SELECT course_code FROM dbo.course
EXCEPT
SELECT course_code FROM dbo.review
ORDER BY course_code;
GO
