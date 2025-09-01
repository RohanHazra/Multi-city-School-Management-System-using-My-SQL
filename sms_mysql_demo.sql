CREATE DATABASE IF NOT EXISTS sms_mysql_demo
  CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;
USE sms_mysql_demo;

CREATE TABLE cities (
  city_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  state VARCHAR(150),
  country VARCHAR(100) NOT NULL DEFAULT 'India',
  UNIQUE KEY uq_city (name, state, country)
) ENGINE=InnoDB;

CREATE TABLE schools (
  school_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  city_id BIGINT NOT NULL,
  name VARCHAR(255) NOT NULL,
  code VARCHAR(50) NOT NULL UNIQUE,
  address TEXT,
  contact_email VARCHAR(255),
  contact_phone VARCHAR(50),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_schools_city FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE buildings (
  building_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id BIGINT NOT NULL,
  name VARCHAR(200) NOT NULL,
  UNIQUE KEY uq_building (school_id, name),
  CONSTRAINT fk_building_school FOREIGN KEY (school_id) REFERENCES schools(school_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE rooms (
  room_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  building_id BIGINT NOT NULL,
  room_number VARCHAR(100) NOT NULL,
  capacity INT UNSIGNED,
  room_type VARCHAR(100) DEFAULT 'Classroom',
  UNIQUE KEY uq_room (building_id, room_number),
  CONSTRAINT fk_room_building FOREIGN KEY (building_id) REFERENCES buildings(building_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE staff (
  staff_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id BIGINT NOT NULL,
  first_name VARCHAR(150) NOT NULL,
  last_name VARCHAR(150) NOT NULL,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(50),
  role ENUM('Teacher','Principal','Admin','Support') NOT NULL,
  hire_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_staff_school FOREIGN KEY (school_id) REFERENCES schools(school_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE students (
  student_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id BIGINT NOT NULL,
  first_name VARCHAR(150) NOT NULL,
  last_name VARCHAR(150) NOT NULL,
  dob DATE NOT NULL,
  gender ENUM('Male','Female','Other'),
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(50),
  admission_date DATE NOT NULL DEFAULT CURRENT_DATE,
  status ENUM('Active','Transferred','Graduated','Suspended') NOT NULL DEFAULT 'Active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_students_school FOREIGN KEY (school_id) REFERENCES schools(school_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE guardians (
  guardian_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(150) NOT NULL,
  last_name VARCHAR(150) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(50)
) ENGINE=InnoDB;

CREATE TABLE student_guardians (
  student_id BIGINT NOT NULL,
  guardian_id BIGINT NOT NULL,
  relation VARCHAR(100) NOT NULL,
  PRIMARY KEY (student_id, guardian_id),
  CONSTRAINT fk_sg_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT fk_sg_guardian FOREIGN KEY (guardian_id) REFERENCES guardians(guardian_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE departments (
  department_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id BIGINT NOT NULL,
  name VARCHAR(200) NOT NULL,
  UNIQUE KEY uq_dept (school_id, name),
  CONSTRAINT fk_dept_school FOREIGN KEY (school_id) REFERENCES schools(school_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE subjects (
  subject_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id BIGINT NOT NULL,
  code VARCHAR(50) NOT NULL,
  name VARCHAR(200) NOT NULL,
  credits DECIMAL(3,1) NOT NULL DEFAULT 1.0,
  grade_level INT CHECK (grade_level BETWEEN 1 AND 12),
  department_id BIGINT,
  UNIQUE KEY uq_subj_school_code (school_id, code),
  CONSTRAINT fk_subjects_school FOREIGN KEY (school_id) REFERENCES schools(school_id) ON DELETE CASCADE,
  CONSTRAINT fk_subjects_dept FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE classes (
  class_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id BIGINT NOT NULL,
  academic_year VARCHAR(20) NOT NULL,
  grade_level INT NOT NULL,
  section VARCHAR(20) NOT NULL,
  homeroom_teacher_id BIGINT,
  UNIQUE KEY uq_class (school_id, academic_year, grade_level, section),
  CONSTRAINT fk_classes_school FOREIGN KEY (school_id) REFERENCES schools(school_id) ON DELETE CASCADE,
  CONSTRAINT fk_classes_teacher FOREIGN KEY (homeroom_teacher_id) REFERENCES staff(staff_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE course_offerings (
  offering_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  class_id BIGINT NOT NULL,
  subject_id BIGINT NOT NULL,
  teacher_id BIGINT NOT NULL,
  room_id BIGINT,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  schedule JSON,
  UNIQUE KEY uq_offering (class_id, subject_id, teacher_id),
  CONSTRAINT fk_offering_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE,
  CONSTRAINT fk_offering_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE RESTRICT,
  CONSTRAINT fk_offering_teacher FOREIGN KEY (teacher_id) REFERENCES staff(staff_id) ON DELETE RESTRICT,
  CONSTRAINT fk_offering_room FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE enrollments (
  enrollment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  class_id BIGINT NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'Enrolled',
  enrolled_on DATE NOT NULL DEFAULT CURRENT_DATE,
  UNIQUE KEY uq_enrollment (student_id, class_id),
  CONSTRAINT fk_enroll_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT fk_enroll_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE timetable_slots (
  slot_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  offering_id BIGINT NOT NULL,
  day_of_week TINYINT NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  CONSTRAINT chk_slot_time CHECK (start_time < end_time),
  UNIQUE KEY uq_slot (offering_id, day_of_week, start_time),
  CONSTRAINT fk_slot_offering FOREIGN KEY (offering_id) REFERENCES course_offerings(offering_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE exams (
  exam_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id BIGINT NOT NULL,
  name VARCHAR(200) NOT NULL,
  term VARCHAR(100),
  start_date DATE,
  end_date DATE,
  CONSTRAINT fk_exam_school FOREIGN KEY (school_id) REFERENCES schools(school_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE exam_components (
  component_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  exam_id BIGINT NOT NULL,
  subject_id BIGINT NOT NULL,
  max_marks DECIMAL(7,2) NOT NULL,
  weight DECIMAL(4,2) NOT NULL, -- 0..1
  CONSTRAINT fk_comp_exam FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
  CONSTRAINT fk_comp_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE grades (
  grade_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  component_id BIGINT NOT NULL,
  marks DECIMAL(7,2) NOT NULL,
  graded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  graded_by BIGINT,
  UNIQUE KEY uq_grade (student_id, component_id),
  CONSTRAINT fk_grade_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT fk_grade_component FOREIGN KEY (component_id) REFERENCES exam_components(component_id) ON DELETE CASCADE,
  CONSTRAINT fk_grade_by FOREIGN KEY (graded_by) REFERENCES staff(staff_id) ON DELETE SET NULL
) ENGINE=InnoDB;


CREATE TABLE attendance (
  attendance_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  offering_id BIGINT NOT NULL,
  student_id BIGINT NOT NULL,
  attended_on DATE NOT NULL,
  status ENUM('Present','Absent','Late','Excused') NOT NULL,
  recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  recorded_by BIGINT,
  UNIQUE KEY uq_attendance (offering_id, student_id, attended_on),
  CONSTRAINT fk_att_offering FOREIGN KEY (offering_id) REFERENCES course_offerings(offering_id) ON DELETE CASCADE,
  CONSTRAINT fk_att_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT fk_att_recorded_by FOREIGN KEY (recorded_by) REFERENCES staff(staff_id) ON DELETE SET NULL
) ENGINE=InnoDB;


CREATE INDEX idx_students_school ON students(school_id);
CREATE INDEX idx_staff_school ON staff(school_id);
CREATE INDEX idx_enroll_class ON enrollments(class_id);
CREATE INDEX idx_offerings_teacher ON course_offerings(teacher_id);
CREATE INDEX idx_attendance_student_date ON attendance(student_id, attended_on);
CREATE INDEX idx_grades_student ON grades(student_id);


CREATE OR REPLACE VIEW v_student_profile AS
SELECT s.student_id,
       CONCAT(s.first_name, ' ', s.last_name) AS student_name,
       s.email,
       s.phone,
       s.status,
       sc.name AS school_name,
       c.academic_year,
       CONCAT('Grade ', c.grade_level, ' - ', c.section) AS class_name,
       (SELECT GROUP_CONCAT(CONCAT(g.first_name,' ',g.last_name,' (',sg.relation,')') SEPARATOR '; ')
        FROM student_guardians sg JOIN guardians g ON g.guardian_id = sg.guardian_id
        WHERE sg.student_id = s.student_id) AS guardians
FROM students s
LEFT JOIN schools sc ON sc.school_id = s.school_id
LEFT JOIN enrollments e ON e.student_id = s.student_id
LEFT JOIN classes c ON c.class_id = e.class_id;


CREATE OR REPLACE VIEW v_teacher_load AS
SELECT st.staff_id,
       CONCAT(st.first_name,' ',st.last_name) AS teacher_name,
       st.role,
       sc.name AS school_name,
       COUNT(DISTINCT co.offering_id) AS offerings,
       COUNT(ts.slot_id) AS weekly_slots
FROM staff st
JOIN schools sc ON sc.school_id = st.school_id
LEFT JOIN course_offerings co ON co.teacher_id = st.staff_id
LEFT JOIN timetable_slots ts ON ts.offering_id = co.offering_id
WHERE st.role = 'Teacher'
GROUP BY st.staff_id, teacher_name, st.role, sc.name;


DELIMITER $$

CREATE TRIGGER trg_staff_before_insert
BEFORE INSERT ON staff
FOR EACH ROW
BEGIN
 

  
  IF NEW.email IS NULL THEN
    DECLARE scode VARCHAR(50);
    SELECT code INTO scode FROM schools WHERE school_id = NEW.school_id LIMIT 1;
    IF scode IS NULL THEN
      SET NEW.email = CONCAT(LOWER(NEW.first_name),'.',LOWER(NEW.last_name),'@school.local');
    ELSE
      SET NEW.email = CONCAT(LOWER(NEW.first_name),'.',LOWER(NEW.last_name),'@',LOWER(scode),'.edu');
    END IF;
  END IF;
END$$

DELIMITER ;


DELIMITER $$


CREATE PROCEDURE add_student(
  IN p_school_id BIGINT,
  IN p_first VARCHAR(150),
  IN p_last VARCHAR(150),
  IN p_dob DATE,
  IN p_gender ENUM('Male','Female','Other'),
  IN p_email VARCHAR(255),
  IN p_phone VARCHAR(50)
)
BEGIN
  INSERT INTO students (school_id, first_name, last_name, dob, gender, email, phone)
  VALUES (p_school_id, p_first, p_last, p_dob, p_gender, p_email, p_phone);
  SELECT LAST_INSERT_ID() AS new_student_id;
END$$


CREATE PROCEDURE enroll_student(
  IN p_student_id BIGINT,
  IN p_class_id BIGINT
)
BEGIN
  DECLARE _enroll_id BIGINT;
  IF EXISTS (SELECT 1 FROM enrollments WHERE student_id = p_student_id AND class_id = p_class_id) THEN
    SELECT enrollment_id AS enrollment_id FROM enrollments WHERE student_id = p_student_id AND class_id = p_class_id;
  ELSE
    INSERT INTO enrollments (student_id, class_id) VALUES (p_student_id, p_class_id);
    SELECT LAST_INSERT_ID() AS enrollment_id;
  END IF;
END$$

CREATE PROCEDURE record_attendance(
  IN p_offering_id BIGINT,
  IN p_student_id BIGINT,
  IN p_date DATE,
  IN p_status ENUM('Present','Absent','Late','Excused'),
  IN p_recorded_by BIGINT
)
BEGIN
  INSERT INTO attendance (offering_id, student_id, attended_on, status, recorded_by)
  VALUES (p_offering_id, p_student_id, p_date, p_status, p_recorded_by)
  ON DUPLICATE KEY UPDATE status = VALUES(status), recorded_at = CURRENT_TIMESTAMP, recorded_by = VALUES(recorded_by);
  SELECT LAST_INSERT_ID() AS attendance_id;
END$$


CREATE PROCEDURE record_grade(
  IN p_student_id BIGINT,
  IN p_component_id BIGINT,
  IN p_marks DECIMAL(7,2),
  IN p_grader BIGINT
)
BEGIN
  INSERT INTO grades (student_id, component_id, marks, graded_by)
  VALUES (p_student_id, p_component_id, p_marks, p_grader)
  ON DUPLICATE KEY UPDATE marks = VALUES(marks), graded_at = CURRENT_TIMESTAMP, graded_by = VALUES(graded_by);
  SELECT LAST_INSERT_ID() AS grade_id;
END$$


CREATE PROCEDURE search_students(
  IN p_school_id BIGINT,
  IN p_query VARCHAR(255)
)
BEGIN
  SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS name, s.status,
         sc.name AS school_name
  FROM students s
  JOIN schools sc ON sc.school_id = s.school_id
  WHERE s.school_id = p_school_id
    AND (s.first_name LIKE CONCAT('%', p_query, '%') OR s.last_name LIKE CONCAT('%', p_query, '%'));
END$$

DELIMITER ;


INSERT INTO cities (name, state, country) VALUES
  ('Pune', 'Maharashtra', 'India'),
  ('Bengaluru', 'Karnataka', 'India');


INSERT INTO schools (city_id, name, code, address, contact_email, contact_phone)
VALUES
  ((SELECT city_id FROM cities WHERE name='Pune'), 'Greenfield Public School', 'GPS01', 'Baner, Pune', 'contact@gps.edu', '+91-20-1234-5678'),
  ((SELECT city_id FROM cities WHERE name='Bengaluru'), 'Lakeside High School', 'LHS01', 'HSR Layout, Bengaluru', 'hello@lhs.edu', '+91-80-9876-5432');


INSERT INTO buildings (school_id, name)
VALUES
  ((SELECT school_id FROM schools WHERE code='GPS01'), 'Main Block'),
  ((SELECT school_id FROM schools WHERE code='GPS01'), 'Science Block'),
  ((SELECT school_id FROM schools WHERE code='LHS01'), 'North Wing');


INSERT INTO rooms (building_id, room_number, capacity)
SELECT b.building_id, vals.room_number, vals.capacity FROM (
  SELECT 'GPS01' AS scode, '101' AS room_number, 40 AS capacity UNION ALL
  SELECT 'GPS01', 'Lab-1', 30 UNION ALL
  SELECT 'LHS01', 'A-201', 45
) vals
JOIN schools s ON s.code = vals.scode
JOIN buildings b ON b.school_id = s.school_id AND (b.name LIKE '%Main Block%' OR b.name LIKE '%Science Block%' OR b.name LIKE '%North Wing%')
LIMIT 3;


INSERT INTO staff (school_id, first_name, last_name, role)
SELECT s.school_id, v.first_name, v.last_name, v.role FROM (
  SELECT 'GPS01' AS scode, 'Asha' AS first_name, 'Kulkarni' AS last_name, 'Teacher' AS role UNION ALL
  SELECT 'GPS01','Rohit','Sharma','Teacher' UNION ALL
  SELECT 'GPS01','Meera','Iyer','Principal' UNION ALL
  SELECT 'LHS01','Anil','Rao','Teacher' UNION ALL
  SELECT 'LHS01','Priya','Nair','Admin'
) v
JOIN schools s ON s.code = v.scode;


INSERT INTO departments (school_id, name)
SELECT school_id, dept FROM schools s CROSS JOIN (SELECT 'Mathematics' AS dept UNION ALL SELECT 'Science' UNION ALL SELECT 'Languages') d;


INSERT INTO subjects (school_id, code, name, credits, grade_level, department_id)
SELECT s.school_id, t.code, t.name, t.credits, t.grade_level, d.department_id
FROM schools s
JOIN (
  SELECT 'GPS01' AS scode, 'MTH6' AS code, 'Mathematics VI' AS name, 1.0 AS credits, 6 AS grade_level, 'Mathematics' AS dept UNION ALL
  SELECT 'GPS01','SCI6','Science VI',1.0,6,'Science' UNION ALL
  SELECT 'LHS01','MTH9','Mathematics IX',1.0,9,'Mathematics'
) t ON s.code = t.scode
JOIN departments d ON d.school_id = s.school_id AND d.name = t.dept;


INSERT INTO classes (school_id, academic_year, grade_level, section, homeroom_teacher_id)
SELECT s.school_id, '2025-26', t.grade_level, t.section, st.staff_id
FROM schools s
JOIN (SELECT 'GPS01' AS scode, 6 AS grade_level, 'A' AS section, 'Asha' AS tf, 'Kulkarni' AS tl UNION ALL SELECT 'LHS01',9,'B','Anil','Rao') t ON s.code = t.scode
LEFT JOIN staff st ON st.school_id = s.school_id AND st.first_name = t.tf AND st.last_name = t.tl;

INSERT INTO course_offerings (class_id, subject_id, teacher_id, room_id, start_date, end_date, schedule)
SELECT c.class_id, sub.subject_id, co_teacher.staff_id, r.room_id, '2025-06-01', '2026-03-15', JSON_ARRAY()
FROM classes c
JOIN schools s ON s.school_id = c.school_id AND s.code='GPS01' AND c.grade_level = 6 AND c.section = 'A'
JOIN subjects sub ON sub.school_id = s.school_id AND sub.code = 'MTH6'
JOIN staff co_teacher ON co_teacher.school_id = s.school_id AND co_teacher.role = 'Teacher' LIMIT 1
JOIN rooms r ON r.building_id IN (SELECT building_id FROM buildings WHERE school_id = s.school_id) LIMIT 1;


INSERT INTO timetable_slots (offering_id, day_of_week, start_time, end_time)
SELECT offering_id, 1, '10:00', '10:45' FROM course_offerings LIMIT 1;
INSERT INTO timetable_slots (offering_id, day_of_week, start_time, end_time)
SELECT offering_id, 3, '10:00', '10:45' FROM course_offerings LIMIT 1;


INSERT INTO students (school_id, first_name, last_name, dob, gender, email)
SELECT s.school_id, v.fn, v.ln, v.dob, v.gender, CONCAT(LOWER(v.fn),'.',LOWER(v.ln),'@student.', LOWER(s.code), '.edu') FROM (
  SELECT 'GPS01' AS scode, 'Aarav' AS fn, 'Patil' AS ln, '2014-05-10' AS dob, 'Male' AS gender UNION ALL
  SELECT 'GPS01','Siya','Deshmukh','2014-08-22','Female' UNION ALL
  SELECT 'LHS01','Rohan','Verma','2010-12-02','Male'
) v
JOIN schools s ON s.code = v.scode;


INSERT INTO guardians (first_name, last_name, email, phone)
VALUES ('Neelam','Patil','neelam.p@example.com','9000000001'), ('Vikas','Deshmukh','vikas.d@example.com','9000000002');


INSERT INTO student_guardians (student_id, guardian_id, relation)
VALUES
 ((SELECT student_id FROM students WHERE first_name='Aarav' AND last_name='Patil'),
  (SELECT guardian_id FROM guardians WHERE first_name='Neelam' AND last_name='Patil'),'Mother'),
 ((SELECT student_id FROM students WHERE first_name='Siya' AND last_name='Deshmukh'),
  (SELECT guardian_id FROM guardians WHERE first_name='Vikas' AND last_name='Deshmukh'),'Father');


INSERT INTO enrollments (student_id, class_id)
SELECT s.student_id, c.class_id
FROM students s
JOIN schools sc ON sc.school_id = s.school_id AND sc.code = 'GPS01'
JOIN classes c ON c.school_id = sc.school_id AND c.grade_level = 6 AND c.section = 'A';


INSERT INTO exams (school_id, name, term, start_date, end_date)
SELECT school_id, 'Term 1', 'T1', '2025-09-01', '2025-09-15' FROM schools WHERE code = 'GPS01';


INSERT INTO exam_components (exam_id, subject_id, max_marks, weight)
SELECT e.exam_id, sub.subject_id, 100, 1.0
FROM exams e
JOIN schools s ON s.school_id = e.school_id AND s.code='GPS01'
JOIN subjects sub ON sub.school_id = s.school_id AND sub.code='MTH6';


INSERT INTO attendance (offering_id, student_id, attended_on, status, recorded_by)
SELECT (SELECT offering_id FROM course_offerings LIMIT 1), s.student_id, CURDATE(), 'Present', (SELECT staff_id FROM staff WHERE role='Teacher' LIMIT 1)
FROM students s WHERE s.school_id = (SELECT school_id FROM schools WHERE code='GPS01') LIMIT 2;
