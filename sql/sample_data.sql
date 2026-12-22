/* ============================================================================
   E-Learning Platform - Sample Data
   Run after schema.sql and programmability.sql. Triggers validate all inserts.

   User ID ranges:
     1-20   Learners (even IDs belong to a corporate account)
     21-40  Instructors
     41-60  Teaching assistants
   ============================================================================ */

USE elearning_db;
GO

SET NOCOUNT ON;
GO

/* ---------------------------------------------------------------- Categories */
INSERT INTO dbo.category (category_id, name, parent_id) VALUES
(1,  'Technology',           NULL),
(2,  'Business',             NULL),
(3,  'Design',               NULL),
(4,  'Languages',            NULL),
(5,  'Science',              NULL),
(6,  'Programming',          1),
(7,  'Databases',            1),
(8,  'Networking',           1),
(9,  'Management',           2),
(10, 'Marketing',            2),
(11, 'Accounting',           2),
(12, 'Graphic Design',       3),
(13, 'Data Science',         1),
(14, 'English',              4),
(15, 'Arabic',               4),
(16, 'French',               4),
(17, 'Mathematics',          5),
(18, 'Physics',              5),
(19, 'Electronics',          1),
(20, 'Cybersecurity',        8),
(21, 'Computer-Aided Design', 3);

/* ------------------------------------------------------------------- Courses */
INSERT INTO dbo.course (course_code, title, level, language, price, status, category_id) VALUES
('C01', 'Python Basics',       'Beginner', 'English',  500.00, 'Published', 6),
('C02', 'SQL Basics',          'Beginner', 'English',  600.00, 'Published', 7),
('C03', 'Networking Basics',   'Beginner', 'Spanish',  700.00, 'Published', 8),
('C04', 'Management Basics',   'Beginner', 'English',  400.00, 'Published', 9),
('C05', 'Marketing Basics',    'Beginner', 'French',   450.00, 'Published', 10),
('C06', 'Accounting Basics',   'Beginner', 'Arabic',   500.00, 'Published', 11),
('C07', 'Design Basics',       'Beginner', 'English',  300.00, 'Published', 12),
('C08', 'English Basics',      'Beginner', 'English',  350.00, 'Published', 14),
('C09', 'Coding Basics',       'Beginner', 'Arabic',   550.00, 'Published', 6),
('C10', 'Circuits Basics',     'Beginner', 'English',  650.00, 'Published', 19),
('C11', 'Advanced Python',     'Advanced', 'English', 1200.00, 'Published', 6),
('C12', 'Advanced SQL',        'Advanced', 'Arabic',  1300.00, 'Published', 7),
('C13', 'Network Security',    'Advanced', 'English', 1500.00, 'Published', 20),
('C14', 'Project Management',  'Advanced', 'English', 1100.00, 'Published', 9),
('C15', 'Digital Marketing',   'Advanced', 'Arabic',  1000.00, 'Published', 10),
('C16', 'Data Analysis',       'Advanced', 'English', 1400.00, 'Published', 13),
('C17', 'Computer Design',     'Advanced', 'English', 1250.00, 'Published', 21),
('C18', 'Business English',    'Advanced', 'Arabic',   900.00, 'Published', 14),
('C19', 'Linear Algebra',      'Advanced', 'English', 1600.00, 'Published', 17),
('C20', 'Digital Electronics', 'Advanced', 'English', 1800.00, 'Published', 19);

INSERT INTO dbo.course_prerequisite (course_code, prereq_code) VALUES
('C11', 'C01'), ('C11', 'C02'),
('C12', 'C02'), ('C12', 'C03'),
('C13', 'C03'), ('C13', 'C04'),
('C14', 'C04'), ('C14', 'C05'),
('C15', 'C05'), ('C15', 'C06'),
('C16', 'C06'), ('C16', 'C07'),
('C17', 'C07'), ('C17', 'C08'),
('C18', 'C08'), ('C18', 'C09'),
('C19', 'C09'), ('C19', 'C10'),
('C20', 'C10'), ('C20', 'C01');

/* ------------------------------------------------- Sections, lessons, content */
INSERT INTO dbo.section (course_code, section_no) VALUES
('C01', 1), ('C02', 1), ('C03', 1), ('C04', 1), ('C05', 1),
('C06', 1), ('C07', 1), ('C08', 1), ('C09', 1), ('C10', 1),
('C11', 1), ('C12', 1), ('C13', 1), ('C14', 1), ('C15', 1),
('C16', 1), ('C17', 1), ('C18', 1), ('C19', 1), ('C20', 1);

-- Every course has one section with: lesson 1 = Video, 2 = Quiz, 3 = Assignment
INSERT INTO dbo.lesson (course_code, section_no, lesson_no, lesson_type) VALUES
('C01', 1, 1, 'Video'), ('C01', 1, 2, 'Quiz'), ('C01', 1, 3, 'Assignment'),
('C02', 1, 1, 'Video'), ('C02', 1, 2, 'Quiz'), ('C02', 1, 3, 'Assignment'),
('C03', 1, 1, 'Video'), ('C03', 1, 2, 'Quiz'), ('C03', 1, 3, 'Assignment'),
('C04', 1, 1, 'Video'), ('C04', 1, 2, 'Quiz'), ('C04', 1, 3, 'Assignment'),
('C05', 1, 1, 'Video'), ('C05', 1, 2, 'Quiz'), ('C05', 1, 3, 'Assignment'),
('C06', 1, 1, 'Video'), ('C06', 1, 2, 'Quiz'), ('C06', 1, 3, 'Assignment'),
('C07', 1, 1, 'Video'), ('C07', 1, 2, 'Quiz'), ('C07', 1, 3, 'Assignment'),
('C08', 1, 1, 'Video'), ('C08', 1, 2, 'Quiz'), ('C08', 1, 3, 'Assignment'),
('C09', 1, 1, 'Video'), ('C09', 1, 2, 'Quiz'), ('C09', 1, 3, 'Assignment'),
('C10', 1, 1, 'Video'), ('C10', 1, 2, 'Quiz'), ('C10', 1, 3, 'Assignment'),
('C11', 1, 1, 'Video'), ('C11', 1, 2, 'Quiz'), ('C11', 1, 3, 'Assignment'),
('C12', 1, 1, 'Video'), ('C12', 1, 2, 'Quiz'), ('C12', 1, 3, 'Assignment'),
('C13', 1, 1, 'Video'), ('C13', 1, 2, 'Quiz'), ('C13', 1, 3, 'Assignment'),
('C14', 1, 1, 'Video'), ('C14', 1, 2, 'Quiz'), ('C14', 1, 3, 'Assignment'),
('C15', 1, 1, 'Video'), ('C15', 1, 2, 'Quiz'), ('C15', 1, 3, 'Assignment'),
('C16', 1, 1, 'Video'), ('C16', 1, 2, 'Quiz'), ('C16', 1, 3, 'Assignment'),
('C17', 1, 1, 'Video'), ('C17', 1, 2, 'Quiz'), ('C17', 1, 3, 'Assignment'),
('C18', 1, 1, 'Video'), ('C18', 1, 2, 'Quiz'), ('C18', 1, 3, 'Assignment'),
('C19', 1, 1, 'Video'), ('C19', 1, 2, 'Quiz'), ('C19', 1, 3, 'Assignment'),
('C20', 1, 1, 'Video'), ('C20', 1, 2, 'Quiz'), ('C20', 1, 3, 'Assignment');

INSERT INTO dbo.video (course_code, section_no, lesson_no, duration_min, file_url) VALUES
('C01', 1, 1, 11, 'https://example.com/videos/C01.mp4'),
('C02', 1, 1, 12, 'https://example.com/videos/C02.mp4'),
('C03', 1, 1, 13, 'https://example.com/videos/C03.mp4'),
('C04', 1, 1, 14, 'https://example.com/videos/C04.mp4'),
('C05', 1, 1, 15, 'https://example.com/videos/C05.mp4'),
('C06', 1, 1, 16, 'https://example.com/videos/C06.mp4'),
('C07', 1, 1, 17, 'https://example.com/videos/C07.mp4'),
('C08', 1, 1, 18, 'https://example.com/videos/C08.mp4'),
('C09', 1, 1, 19, 'https://example.com/videos/C09.mp4'),
('C10', 1, 1, 20, 'https://example.com/videos/C10.mp4'),
('C11', 1, 1, 21, 'https://example.com/videos/C11.mp4'),
('C12', 1, 1, 22, 'https://example.com/videos/C12.mp4'),
('C13', 1, 1, 23, 'https://example.com/videos/C13.mp4'),
('C14', 1, 1, 24, 'https://example.com/videos/C14.mp4'),
('C15', 1, 1, 25, 'https://example.com/videos/C15.mp4'),
('C16', 1, 1, 26, 'https://example.com/videos/C16.mp4'),
('C17', 1, 1, 27, 'https://example.com/videos/C17.mp4'),
('C18', 1, 1, 28, 'https://example.com/videos/C18.mp4'),
('C19', 1, 1, 29, 'https://example.com/videos/C19.mp4'),
('C20', 1, 1, 30, 'https://example.com/videos/C20.mp4');

INSERT INTO dbo.quiz (course_code, section_no, lesson_no, num_questions, max_score) VALUES
('C01', 1, 2, 10, 100), ('C02', 1, 2, 20, 100), ('C03', 1, 2, 15, 100), ('C04', 1, 2, 12, 100),
('C05', 1, 2, 13, 100), ('C06', 1, 2, 30, 100), ('C07', 1, 2,  5, 100), ('C08', 1, 2, 11, 100),
('C09', 1, 2, 15, 100), ('C10', 1, 2, 11, 100), ('C11', 1, 2, 12, 100), ('C12', 1, 2, 20, 100),
('C13', 1, 2, 19, 100), ('C14', 1, 2, 13, 100), ('C15', 1, 2, 10, 100), ('C16', 1, 2, 11, 100),
('C17', 1, 2, 15, 100), ('C18', 1, 2, 15, 100), ('C19', 1, 2, 12, 100), ('C20', 1, 2, 16, 100);

INSERT INTO dbo.assignment (course_code, section_no, lesson_no, max_score, due_rule) VALUES
('C01', 1, 3, 100, '7 days after enrollment'), ('C02', 1, 3, 100, '7 days after enrollment'),
('C03', 1, 3, 100, '7 days after enrollment'), ('C04', 1, 3, 100, '7 days after enrollment'),
('C05', 1, 3, 100, '7 days after enrollment'), ('C06', 1, 3, 100, '7 days after enrollment'),
('C07', 1, 3, 100, '7 days after enrollment'), ('C08', 1, 3, 100, '7 days after enrollment'),
('C09', 1, 3, 100, '7 days after enrollment'), ('C10', 1, 3, 100, '7 days after enrollment'),
('C11', 1, 3, 100, '7 days after enrollment'), ('C12', 1, 3, 100, '7 days after enrollment'),
('C13', 1, 3, 100, '7 days after enrollment'), ('C14', 1, 3, 100, '7 days after enrollment'),
('C15', 1, 3, 100, '7 days after enrollment'), ('C16', 1, 3, 100, '7 days after enrollment'),
('C17', 1, 3, 100, '7 days after enrollment'), ('C18', 1, 3, 100, '7 days after enrollment'),
('C19', 1, 3, 100, '7 days after enrollment'), ('C20', 1, 3, 100, '7 days after enrollment');

/* -------------------------------------------------------------------- Users */
INSERT INTO dbo.app_user (user_id, name, email, country) VALUES
-- learners (1-20)
(1,  'Ahmed Samir',    'user1@example.com',  'Russia'),
(2,  'Mona Adel',      'user2@example.com',  'Japan'),
(3,  'Omar Khalil',    'user3@example.com',  'Spain'),
(4,  'Sara Nabil',     'user4@example.com',  'Norway'),
(5,  'Youssef Fathy',  'user5@example.com',  'Ukraine'),
(6,  'Nour Hossam',    'user6@example.com',  'Egypt'),
(7,  'Karim Said',     'user7@example.com',  'Morocco'),
(8,  'Laila Mansour',  'user8@example.com',  'Egypt'),
(9,  'Hassan Aziz',    'user9@example.com',  'Jordan'),
(10, 'Dina Farouk',    'user10@example.com', 'Saudi Arabia'),
(11, 'Ali Mahmoud',    'user11@example.com', 'Kuwait'),
(12, 'Hana Walid',     'user12@example.com', 'United Arab Emirates'),
(13, 'Mostafa Gamal',  'user13@example.com', 'United Arab Emirates'),
(14, 'Salma Reda',     'user14@example.com', 'Russia'),
(15, 'Tarek Ismail',   'user15@example.com', 'Spain'),
(16, 'Rana Sherif',    'user16@example.com', 'France'),
(17, 'Amr Tawfik',     'user17@example.com', 'Italy'),
(18, 'Farida Magdy',   'user18@example.com', 'South Korea'),
(19, 'Khaled Zaki',    'user19@example.com', 'Nigeria'),
(20, 'Mariam Essam',   'user20@example.com', 'Egypt'),
-- instructors (21-40)
(21, 'Adel Ramzy',     'user21@example.com', 'Spain'),
(22, 'Mona Hegazy',    'user22@example.com', 'Spain'),
(23, 'Omar Sabry',     'user23@example.com', 'France'),
(24, 'Sara Kamel',     'user24@example.com', 'United Kingdom'),
(25, 'Kenzy Anwar',    'user25@example.com', 'Brazil'),
(26, 'Nour Eldin',     'user26@example.com', 'Switzerland'),
(27, 'Jody Mills',     'user27@example.com', 'United States'),
(28, 'Laila Hamdy',    'user28@example.com', 'Egypt'),
(29, 'Maya Haddad',    'user29@example.com', 'Palestine'),
(30, 'Dina Rashed',    'user30@example.com', 'United Kingdom'),
(31, 'Ali Barakat',    'user31@example.com', 'Morocco'),
(32, 'Hana Yilmaz',    'user32@example.com', 'Turkey'),
(33, 'Mostafa Nagy',   'user33@example.com', 'Japan'),
(34, 'Salma Fouad',    'user34@example.com', 'Saudi Arabia'),
(35, 'Tarek Lamine',   'user35@example.com', 'Morocco'),
(36, 'Rana Abbas',     'user36@example.com', 'Egypt'),
(37, 'Amr Saleh',      'user37@example.com', 'Yemen'),
(38, 'Farida Osman',   'user38@example.com', 'Sudan'),
(39, 'Khaled Berrada', 'user39@example.com', 'Morocco'),
(40, 'Mariam Ortega',  'user40@example.com', 'Spain'),
-- teaching assistants (41-60)
(41, 'Youssef Hany',   'user41@example.com', 'Egypt'),
(42, 'Habiba Salah',   'user42@example.com', 'Egypt'),
(43, 'Ziad Mostafa',   'user43@example.com', 'Egypt'),
(44, 'Yara Emad',      'user44@example.com', 'Egypt'),
(45, 'Seif Ashraf',    'user45@example.com', 'Egypt'),
(46, 'Malak Tamer',    'user46@example.com', 'Egypt'),
(47, 'Adham Nasser',   'user47@example.com', 'Jordan'),
(48, 'Jana Wael',      'user48@example.com', 'Egypt'),
(49, 'Marwan Fekry',   'user49@example.com', 'Egypt'),
(50, 'Lina Sobhy',     'user50@example.com', 'Lebanon'),
(51, 'Hazem Ayman',    'user51@example.com', 'Egypt'),
(52, 'Reem Diab',      'user52@example.com', 'Lebanon'),
(53, 'Bassem Yousry',  'user53@example.com', 'Egypt'),
(54, 'Nada Shawky',    'user54@example.com', 'Egypt'),
(55, 'Tamer Gaber',    'user55@example.com', 'Egypt'),
(56, 'Aya Mokhtar',    'user56@example.com', 'Egypt'),
(57, 'Wael Soliman',   'user57@example.com', 'Egypt'),
(58, 'Heba Nour',      'user58@example.com', 'Egypt'),
(59, 'Sameh Younes',   'user59@example.com', 'Egypt'),
(60, 'Doaa Kassem',    'user60@example.com', 'Egypt');

INSERT INTO dbo.corporate_account (account_id, company_name, contact_email) VALUES
(1,  'Nile Systems',      'contact1@example.com'),
(2,  'Delta Software',    'contact2@example.com'),
(3,  'Pyramid Analytics', 'contact3@example.com'),
(4,  'Cairo Logistics',   'contact4@example.com'),
(5,  'Alex Marine Group', 'contact5@example.com'),
(6,  'Giza Consulting',   'contact6@example.com'),
(7,  'Sphinx Media',      'contact7@example.com'),
(8,  'Red Sea Travel',    'contact8@example.com'),
(9,  'Sinai Energy',      'contact9@example.com'),
(10, 'Luxor Hospitality', 'contact10@example.com'),
(11, 'Aswan Power',       'contact11@example.com'),
(12, 'Horus Retail',      'contact12@example.com'),
(13, 'Anubis Security',   'contact13@example.com'),
(14, 'Ra Solar',          'contact14@example.com'),
(15, 'Osiris Pharma',     'contact15@example.com'),
(16, 'Isis Textiles',     'contact16@example.com'),
(17, 'Thoth Education',   'contact17@example.com'),
(18, 'Maat Legal',        'contact18@example.com'),
(19, 'Bastet Foods',      'contact19@example.com'),
(20, 'Sobek Capital',     'contact20@example.com');

-- Odd learners are individuals; even learners are employees of account = their id
INSERT INTO dbo.learner (user_id, registration_date, account_id) VALUES
(1,  '2026-01-01', NULL), (2,  '2026-01-02', 2),
(3,  '2026-01-03', NULL), (4,  '2026-01-04', 4),
(5,  '2026-01-05', NULL), (6,  '2026-01-06', 6),
(7,  '2026-01-07', NULL), (8,  '2026-01-08', 8),
(9,  '2026-01-09', NULL), (10, '2026-01-01', 10),
(11, '2026-01-02', NULL), (12, '2026-01-03', 12),
(13, '2026-01-04', NULL), (14, '2026-01-05', 14),
(15, '2026-01-06', NULL), (16, '2026-01-07', 16),
(17, '2026-01-08', NULL), (18, '2026-01-09', 18),
(19, '2026-01-01', NULL), (20, '2026-01-02', 20);

INSERT INTO dbo.instructor (user_id, bio, bank_account) VALUES
(21, 'Software engineer focusing on Python automation and scripting.',          'BANK000021'),
(22, 'Database architect specializing in T-SQL and relational design.',          'BANK000022'),
(23, 'Network engineer with enterprise routing and switching experience.',       'BANK000023'),
(24, 'Operations consultant teaching agile and team leadership.',                'BANK000024'),
(25, 'Brand strategist covering market positioning and campaign planning.',       'BANK000025'),
(26, 'Chartered accountant focusing on financial reporting and bookkeeping.',    'BANK000026'),
(27, 'Visual designer specializing in typography, layout, and branding.',        'BANK000027'),
(28, 'ESL instructor focused on grammar, fluency, and everyday communication.',  'BANK000028'),
(29, 'Computer science lecturer teaching foundational problem solving.',         'BANK000029'),
(30, 'Electrical engineer covering analog circuits and lab fundamentals.',       'BANK000030'),
(31, 'Senior backend developer teaching async Python and packaging.',            'BANK000031'),
(32, 'Data engineer focused on query tuning, window functions, and indexing.',   'BANK000032'),
(33, 'Security architect specializing in firewalls, VPNs, and threat defense.',  'BANK000033'),
(34, 'Program manager teaching risk control, scheduling, and delivery.',         'BANK000034'),
(35, 'Performance marketer covering SEO, analytics, and paid acquisition.',      'BANK000035'),
(36, 'Applied data scientist teaching exploratory analysis and visualization.',   'BANK000036'),
(37, 'CAD specialist focused on 2D drafting and 3D parametric modeling.',        'BANK000037'),
(38, 'Corporate trainer teaching executive writing and presentations.',          'BANK000038'),
(39, 'Mathematics professor covering vector spaces, eigenvalues, and proofs.',   'BANK000039'),
(40, 'Hardware engineer teaching logic gates, sequential circuits, and FPGAs.',  'BANK000040');

INSERT INTO dbo.teaching_assistant (user_id, pay_rate) VALUES
(41, 121), (42, 122), (43, 123), (44, 124), (45, 125),
(46, 126), (47, 127), (48, 128), (49, 129), (50, 130),
(51, 131), (52, 132), (53, 133), (54, 134), (55, 135),
(56, 136), (57, 137), (58, 138), (59, 139), (60, 140);

-- C01-C05 are co-taught (70 / 30 split); the rest have a single instructor (100)
INSERT INTO dbo.course_instructor (course_code, instructor_id, is_lead, share_pct) VALUES
('C01', 21, 1, 70), ('C01', 22, 0, 30),
('C02', 22, 1, 70), ('C02', 23, 0, 30),
('C03', 23, 1, 70), ('C03', 24, 0, 30),
('C04', 24, 1, 70), ('C04', 25, 0, 30),
('C05', 25, 1, 70), ('C05', 26, 0, 30),
('C06', 26, 1, 100), ('C07', 27, 1, 100), ('C08', 28, 1, 100), ('C09', 29, 1, 100),
('C10', 30, 1, 100), ('C11', 31, 1, 100), ('C12', 32, 1, 100), ('C13', 33, 1, 100),
('C14', 34, 1, 100), ('C15', 35, 1, 100), ('C16', 36, 1, 100), ('C17', 37, 1, 100),
('C18', 38, 1, 100), ('C19', 39, 1, 100), ('C20', 40, 1, 100);

INSERT INTO dbo.seat_package (account_id, package_no, seats, price, expiry_date) VALUES
(1,  1, 5, 2000, '2027-12-31'), (2,  1, 5, 2000, '2027-12-31'),
(3,  1, 5, 2000, '2027-12-31'), (4,  1, 5, 2000, '2027-12-31'),
(5,  1, 5, 2000, '2027-12-31'), (6,  1, 5, 2000, '2027-12-31'),
(7,  1, 5, 2000, '2027-12-31'), (8,  1, 5, 2000, '2027-12-31'),
(9,  1, 5, 2000, '2027-12-31'), (10, 1, 5, 2000, '2027-12-31'),
(11, 1, 5, 2000, '2027-12-31'), (12, 1, 5, 2000, '2027-12-31'),
(13, 1, 5, 2000, '2027-12-31'), (14, 1, 5, 2000, '2027-12-31'),
(15, 1, 5, 2000, '2027-12-31'), (16, 1, 5, 2000, '2027-12-31'),
(17, 1, 5, 2000, '2027-12-31'), (18, 1, 5, 2000, '2027-12-31'),
(19, 1, 5, 2000, '2027-12-31'), (20, 1, 5, 2000, '2027-12-31');

INSERT INTO dbo.coupon (code, discount_pct, valid_from, valid_to, usage_limit) VALUES
('SAVE01', 10, '2026-01-01', '2027-12-31', 5), ('SAVE02', 10, '2026-01-01', '2027-12-31', 5),
('SAVE03', 10, '2026-01-01', '2027-12-31', 5), ('SAVE04', 10, '2026-01-01', '2027-12-31', 5),
('SAVE05', 10, '2026-01-01', '2027-12-31', 5), ('SAVE06', 10, '2026-01-01', '2027-12-31', 5),
('SAVE07', 10, '2026-01-01', '2027-12-31', 5), ('SAVE08', 10, '2026-01-01', '2027-12-31', 5),
('SAVE09', 10, '2026-01-01', '2027-12-31', 5), ('SAVE10', 10, '2026-01-01', '2027-12-31', 5),
('SAVE11', 10, '2026-01-01', '2027-12-31', 5), ('SAVE12', 10, '2026-01-01', '2027-12-31', 5),
('SAVE13', 10, '2026-01-01', '2027-12-31', 5), ('SAVE14', 10, '2026-01-01', '2027-12-31', 5),
('SAVE15', 10, '2026-01-01', '2027-12-31', 5), ('SAVE16', 10, '2026-01-01', '2027-12-31', 5),
('SAVE17', 10, '2026-01-01', '2027-12-31', 5), ('SAVE18', 10, '2026-01-01', '2027-12-31', 5),
('SAVE19', 10, '2026-01-01', '2027-12-31', 5), ('SAVE20', 10, '2026-01-01', '2027-12-31', 5);

/* -------------------------------------------------------------- Enrollments
   Individuals pay price (minus 10% with a coupon); corporate learners use a
   seat from their company's package and pay 0.
   Advanced courses are only taken after both prerequisites are completed.   */
INSERT INTO dbo.enrollment
    (enrollment_id, learner_id, course_code, enroll_date, amount_paid, completion_date, coupon_code, account_id, package_no)
VALUES
-- January: basic courses, completed in March
(1,  1,  'C01', '2026-01-10',  450.00, '2026-03-10', 'SAVE01', NULL, NULL),
(2,  2,  'C02', '2026-01-10',    0.00, '2026-03-10', NULL,     2,    1),
(3,  3,  'C03', '2026-01-10',  630.00, '2026-03-10', 'SAVE03', NULL, NULL),
(4,  4,  'C04', '2026-01-10',    0.00, '2026-03-10', NULL,     4,    1),
(5,  5,  'C05', '2026-01-10',  405.00, '2026-03-10', 'SAVE05', NULL, NULL),
(6,  6,  'C06', '2026-01-10',    0.00, '2026-03-10', NULL,     6,    1),
(7,  7,  'C07', '2026-01-10',  270.00, '2026-03-10', 'SAVE07', NULL, NULL),
(8,  8,  'C08', '2026-01-10',    0.00, '2026-03-10', NULL,     8,    1),
(9,  9,  'C09', '2026-01-10',  495.00, '2026-03-10', 'SAVE09', NULL, NULL),
(10, 10, 'C10', '2026-01-10',    0.00, '2026-03-10', NULL,     10,   1),
-- March: second basic course, completed in May
(11, 1,  'C02', '2026-03-15',  540.00, '2026-05-15', 'SAVE11', NULL, NULL),
(12, 2,  'C03', '2026-03-15',    0.00, '2026-05-15', NULL,     2,    1),
(13, 3,  'C04', '2026-03-15',  360.00, '2026-05-15', 'SAVE13', NULL, NULL),
(14, 4,  'C05', '2026-03-15',    0.00, '2026-05-15', NULL,     4,    1),
(15, 5,  'C06', '2026-03-15',  450.00, '2026-05-15', 'SAVE15', NULL, NULL),
(16, 6,  'C07', '2026-03-15',    0.00, '2026-05-15', NULL,     6,    1),
(17, 7,  'C08', '2026-03-15',  315.00, '2026-05-15', 'SAVE17', NULL, NULL),
(18, 8,  'C09', '2026-03-15',    0.00, '2026-05-15', NULL,     8,    1),
(19, 9,  'C10', '2026-03-15',  585.00, '2026-05-15', 'SAVE19', NULL, NULL),
(20, 10, 'C01', '2026-03-15',    0.00, '2026-05-15', NULL,     10,   1),
-- June: advanced courses for learners 1-10 (in progress)
(21, 1,  'C11', '2026-06-01', 1200.00, NULL, NULL, NULL, NULL),
(22, 2,  'C12', '2026-06-01',    0.00, NULL, NULL, 2,    1),
(23, 3,  'C13', '2026-06-01', 1500.00, NULL, NULL, NULL, NULL),
(24, 4,  'C14', '2026-06-01',    0.00, NULL, NULL, 4,    1),
(25, 5,  'C15', '2026-06-01', 1000.00, NULL, NULL, NULL, NULL),
(26, 6,  'C16', '2026-06-01',    0.00, NULL, NULL, 6,    1),
(27, 7,  'C17', '2026-06-01', 1250.00, NULL, NULL, NULL, NULL),
(28, 8,  'C18', '2026-06-01',    0.00, NULL, NULL, 8,    1),
(29, 9,  'C19', '2026-06-01', 1600.00, NULL, NULL, NULL, NULL),
(30, 10, 'C20', '2026-06-01',    0.00, NULL, NULL, 10,   1),
-- June: new learners 11-20 start a basic course (in progress)
(31, 11, 'C01', '2026-06-01',  500.00, NULL, NULL, NULL, NULL),
(32, 12, 'C02', '2026-06-01',    0.00, NULL, NULL, 12,   1),
(33, 13, 'C03', '2026-06-01',  700.00, NULL, NULL, NULL, NULL),
(34, 14, 'C04', '2026-06-01',    0.00, NULL, NULL, 14,   1),
(35, 15, 'C05', '2026-06-01',  450.00, NULL, NULL, NULL, NULL),
(36, 16, 'C06', '2026-06-01',    0.00, NULL, NULL, 16,   1),
(37, 17, 'C07', '2026-06-01',  300.00, NULL, NULL, NULL, NULL),
(38, 18, 'C08', '2026-06-01',    0.00, NULL, NULL, 18,   1),
(39, 19, 'C09', '2026-06-01',  550.00, NULL, NULL, NULL, NULL),
(40, 20, 'C10', '2026-06-01',    0.00, NULL, NULL, 20,   1);

INSERT INTO dbo.quiz_attempt (enrollment_id, course_code, section_no, lesson_no, attempt_no, score, attempt_date) VALUES
(1,  'C01', 1, 2, 1, 66, '2026-01-20'), (1,  'C01', 1, 2, 2, 76, '2026-01-21'),
(2,  'C02', 1, 2, 1, 67, '2026-01-20'),
(3,  'C03', 1, 2, 1, 68, '2026-01-20'), (3,  'C03', 1, 2, 2, 78, '2026-01-21'),
(4,  'C04', 1, 2, 1, 69, '2026-01-20'),
(5,  'C05', 1, 2, 1, 70, '2026-01-20'), (5,  'C05', 1, 2, 2, 80, '2026-01-21'),
(6,  'C06', 1, 2, 1, 71, '2026-01-20'),
(7,  'C07', 1, 2, 1, 72, '2026-01-20'), (7,  'C07', 1, 2, 2, 82, '2026-01-21'),
(8,  'C08', 1, 2, 1, 73, '2026-01-20'),
(9,  'C09', 1, 2, 1, 74, '2026-01-20'), (9,  'C09', 1, 2, 2, 84, '2026-01-21'),
(10, 'C10', 1, 2, 1, 75, '2026-01-20'),
(11, 'C02', 1, 2, 1, 76, '2026-03-20'), (11, 'C02', 1, 2, 2, 86, '2026-03-21'),
(12, 'C03', 1, 2, 1, 77, '2026-03-20'),
(13, 'C04', 1, 2, 1, 78, '2026-03-20'), (13, 'C04', 1, 2, 2, 88, '2026-03-21'),
(14, 'C05', 1, 2, 1, 79, '2026-03-20'),
(15, 'C06', 1, 2, 1, 80, '2026-03-20'), (15, 'C06', 1, 2, 2, 90, '2026-03-21'),
(16, 'C07', 1, 2, 1, 81, '2026-03-20'),
(17, 'C08', 1, 2, 1, 82, '2026-03-20'), (17, 'C08', 1, 2, 2, 92, '2026-03-21'),
(18, 'C09', 1, 2, 1, 83, '2026-03-20'),
(19, 'C10', 1, 2, 1, 84, '2026-03-20'), (19, 'C10', 1, 2, 2, 94, '2026-03-21'),
(20, 'C01', 1, 2, 1, 85, '2026-03-20');

-- Teaching assistants 41-60 grade enrollments 1-20
INSERT INTO dbo.submission (submission_id, enrollment_id, course_code, section_no, lesson_no, submission_date, grade, ta_id) VALUES
(1,  1,  'C01', 1, 3, '2026-01-16', 71, 41),
(2,  2,  'C02', 1, 3, '2026-01-16', 72, 42),
(3,  3,  'C03', 1, 3, '2026-01-16', 73, 43),
(4,  4,  'C04', 1, 3, '2026-01-16', 74, 44),
(5,  5,  'C05', 1, 3, '2026-01-16', 75, 45),
(6,  6,  'C06', 1, 3, '2026-01-16', 76, 46),
(7,  7,  'C07', 1, 3, '2026-01-16', 77, 47),
(8,  8,  'C08', 1, 3, '2026-01-16', 78, 48),
(9,  9,  'C09', 1, 3, '2026-01-16', 79, 49),
(10, 10, 'C10', 1, 3, '2026-01-16', 80, 50),
(11, 11, 'C02', 1, 3, '2026-03-20', 81, 51),
(12, 12, 'C03', 1, 3, '2026-03-20', 82, 52),
(13, 13, 'C04', 1, 3, '2026-03-20', 83, 53),
(14, 14, 'C05', 1, 3, '2026-03-20', 84, 54),
(15, 15, 'C06', 1, 3, '2026-03-20', 85, 55),
(16, 16, 'C07', 1, 3, '2026-03-20', 86, 56),
(17, 17, 'C08', 1, 3, '2026-03-20', 87, 57),
(18, 18, 'C09', 1, 3, '2026-03-20', 88, 58),
(19, 19, 'C10', 1, 3, '2026-03-20', 89, 59),
(20, 20, 'C01', 1, 3, '2026-03-20', 90, 60);

INSERT INTO dbo.certificate (serial_no, enrollment_id, issue_date) VALUES
('CERT-2026-0001', 1,  '2026-03-10'), ('CERT-2026-0002', 2,  '2026-03-10'),
('CERT-2026-0003', 3,  '2026-03-10'), ('CERT-2026-0004', 4,  '2026-03-10'),
('CERT-2026-0005', 5,  '2026-03-10'), ('CERT-2026-0006', 6,  '2026-03-10'),
('CERT-2026-0007', 7,  '2026-03-10'), ('CERT-2026-0008', 8,  '2026-03-10'),
('CERT-2026-0009', 9,  '2026-03-10'), ('CERT-2026-0010', 10, '2026-03-10'),
('CERT-2026-0011', 11, '2026-05-15'), ('CERT-2026-0012', 12, '2026-05-15'),
('CERT-2026-0013', 13, '2026-05-15'), ('CERT-2026-0014', 14, '2026-05-15'),
('CERT-2026-0015', 15, '2026-05-15'), ('CERT-2026-0016', 16, '2026-05-15'),
('CERT-2026-0017', 17, '2026-05-15'), ('CERT-2026-0018', 18, '2026-05-15'),
('CERT-2026-0019', 19, '2026-05-15'), ('CERT-2026-0020', 20, '2026-05-15');

INSERT INTO dbo.review (learner_id, course_code, rating, comment, review_date) VALUES
(1,  'C01', 4, 'Clear explanations and practical exercises.',          '2026-05-20'),
(2,  'C02', 5, 'Well-structured SQL intro with realistic examples.',   '2026-05-20'),
(3,  'C03', 3, 'Good fundamentals, though pacing feels fast.',         '2026-05-20'),
(4,  'C04', 4, 'Solid overview of core management principles.',        '2026-05-20'),
(5,  'C05', 5, 'Actionable marketing frameworks and clear case studies.', '2026-05-20'),
(6,  'C06', 3, 'Covers the basics well; could use more practice.',     '2026-05-20'),
(7,  'C07', 4, 'Helpful introduction to layout and visual hierarchy.', '2026-05-20'),
(8,  'C08', 5, 'Engaging lessons that improved my confidence.',        '2026-05-20'),
(9,  'C09', 3, 'Decent starting point for absolute beginners.',        '2026-05-20'),
(10, 'C10', 4, 'Strong circuit diagrams and step-by-step walkthroughs.', '2026-05-20'),
(1,  'C02', 5, 'Great progression from SELECT basics to joins.',       '2026-05-20'),
(2,  'C03', 3, 'Useful networking concepts, needs more lab demos.',    '2026-05-20'),
(3,  'C04', 4, 'Practical guidance I could apply at work.',            '2026-05-20'),
(4,  'C05', 5, 'Concise lessons with relevant campaign examples.',     '2026-05-20'),
(5,  'C06', 3, 'Good foundation, though some sections are brief.',     '2026-05-20'),
(6,  'C07', 4, 'Clean design tips and constructive assignment feedback.', '2026-05-20'),
(7,  'C08', 5, 'Well paced and easy to follow throughout.',            '2026-05-20'),
(8,  'C09', 3, 'Helpful concepts, would benefit from extra quizzes.',  '2026-05-20'),
(9,  'C10', 4, 'Clear explanations of voltage and current laws.',      '2026-05-20'),
(10, 'C01', 5, 'Excellent beginner Python course and assignments.',    '2026-05-20');
GO
