Multi-City School Management System (MySQL)

Project Overview
The Multi-City School Management System is a relational database built in MySQL to manage multiple schools across different cities.
It maintains records of students, teachers, classes, subjects, attendance, exams, results, and fees with strong relational integrity through primary keys, foreign keys, and constraints.

1) This project demonstrates:
-Database design & normalization
-Entity-relationship (ER) modeling
-Complex SQL queries
-Use of joins, constraints, and indexing

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

2)  Database Schema (Entities)

-Cities – Manage schools across different cities
-Schools – Each school belongs to a city
-Buildings – Different facilities in a school (academic, hostel, library, etc.)
-Students – Student personal & academic info
-Teachers – Teacher details with specialization
-Subjects – Courses offered by schools
-Classes – Classes managed by schools with class teacher
-Enrollments – Mapping students to classes (Many-to-Many)
-Attendance – Daily attendance tracking
-Exams – Exams conducted by schools
-Results – Exam results with marks & grades
-Fees – Student fee payment records

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

3) Sample Data (Insert Example)

INSERT INTO cities (name, state, country) 
VALUES ('Mumbai', 'Maharashtra', 'India'),
       ('Delhi', 'Delhi', 'India');

INSERT INTO schools (city_id, name, code, address, contact_email, contact_phone)
VALUES (1, 'Sunrise Public School', 'SPS001', 'Andheri, Mumbai', 'info@sps.com', '9876543210'),
       (2, 'Delhi International School', 'DIS001', 'Dwarka, Delhi', 'info@dis.com', '8765432109');

INSERT INTO students (school_id, first_name, last_name, gender, dob, admission_no, class, section)
VALUES (1, 'Rohan', 'Sharma', 'Male', '2010-05-12', 'ADM1001', '10', 'A'),
       (2, 'Priya', 'Verma', 'Female', '2011-08-20', 'ADM2001', '8', 'B');

INSERT INTO teachers (school_id, first_name, last_name, subject_specialization, email, phone, hire_date)
VALUES (1, 'Anita', 'Singh', 'Mathematics', 'anita.singh@sps.com', '9876501234', '2018-07-01'),
       (2, 'Raj', 'Kapoor', 'Science', 'raj.kapoor@dis.com', '9876512345', '2019-03-15');

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

4) Sample Queries:-

1. List all students in a given city:-
   
SELECT s.first_name, s.last_name, sc.name AS school, c.name AS city
FROM students s
JOIN schools sc ON s.school_id = sc.school_id
JOIN cities c ON sc.city_id = c.city_id
WHERE c.name = 'Mumbai';

2. Show pending fee payments:-
   
SELECT st.first_name, st.last_name, f.amount, f.due_date, f.status
FROM fees f
JOIN students st ON f.student_id = st.student_id
WHERE f.status = 'Pending';

3. Find all classes handled by a teacher:-
   
SELECT t.first_name, t.last_name, c.name AS class, c.section
FROM teachers t
JOIN classes c ON t.teacher_id = c.teacher_id
WHERE t.first_name = 'Anita';

4. Attendance report of a student:-
   
SELECT s.first_name, s.last_name, a.date, a.status
FROM attendance a
JOIN students s ON a.student_id = s.student_id
WHERE s.admission_no = 'ADM1001';

5. Exam results of a student:-
SELECT s.first_name, s.last_name, sub.name AS subject, r.marks_obtained, r.grade
FROM results r
JOIN students s ON r.student_id = s.student_id
JOIN subjects sub ON r.subject_id = sub.subject_id
WHERE s.admission_no = 'ADM1001';

6. School-wise student count
SELECT sc.name AS school, COUNT(st.student_id) AS total_students
FROM students st
JOIN schools sc ON st.school_id = sc.school_id
GROUP BY sc.name;
