CREATE TABLE Student
(
    StudentID VARCHAR(50)     PRIMARY KEY,
    StudentName VARCHAR(50)
);	

CREATE TABLE Teacher
(
    TeacherID VARCHAR(50) PRIMARY KEY,
    TeacherName VARCHAR(50),
    Department VARCHAR(50)
);

CREATE TABLE Course
(
    CourseCode VARCHAR(50) PRIMARY KEY,
    CourseName VARCHAR(50)
);

CREATE TABLE Enrollment
(
    EnrollmentKey INT IDENTITY(1,1) PRIMARY KEY,

    StudentID VARCHAR(50) NOT NULL,
    TeacherKey VARCHAR(50) NOT NULL,
    CourseKey VARCHAR(50) NOT NULL,

    EnrollmentDate DATE,
    Grade VARCHAR(2),

);


SELECT * FROM Student
SELECT * FROM Course
SELECT * FROM Teacher
SELECT * FROM Enrollment
