-- College On-Duty (OD) & Attendance Analytics Database
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE,
    hod_name VARCHAR(100) NOT NULL
);

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    register_no VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    dept_id INT NOT NULL,
    batch_year INT NOT NULL,
    CONSTRAINT fk_student_dept FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY,
    faculty_name VARCHAR(100) NOT NULL,
    dept_id INT NOT NULL,
    designation VARCHAR(50) NOT NULL,
    CONSTRAINT fk_faculty_dept FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE od_requests (
    request_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    approved_by INT,
    event_name VARCHAR(150) NOT NULL,
    event_type VARCHAR(50) CHECK (event_type IN ('Hackathon', 'Symposium', 'Sports', 'Workshop', 'Internship')),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'Pending' CHECK (status IN ('Pending', 'Approved', 'Rejected')),
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_od_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_od_faculty FOREIGN KEY (approved_by) REFERENCES faculty(faculty_id),
    CONSTRAINT chk_valid_dates CHECK (end_date >= start_date)
);

-- Indexes for frequent filtering and join columns
CREATE INDEX idx_od_student_status ON od_requests(student_id, status);
CREATE INDEX idx_od_dates ON od_requests(start_date, end_date);

-- Sample Seed Data
INSERT INTO departments VALUES
(1, 'Artificial Intelligence & Data Science', 'Dr. R. Karthik'),
(2, 'Computer Science & Engineering', 'Dr. S. Meenakshi'),
(3, 'Electronics & Communication Engineering', 'Dr. V. Rajesh');

INSERT INTO students VALUES
(101, '2023AD014', 'Arun Kumar', 1, 2027),
(102, '2023AD029', 'Priya Dharshini', 1, 2027),
(103, '2023CS041', 'Vikram S', 2, 2027),
(104, '2023EC018', 'Divya Bharathi', 3, 2027);

INSERT INTO faculty VALUES
(201, 'Prof. M. Anand', 1, 'Associate Professor'),
(202, 'Prof. K. Lavanya', 2, 'Assistant Professor'),
(203, 'Prof. T. Suresh', 3, 'Professor');

INSERT INTO od_requests VALUES
(1001, 101, 201, 'Smart India Hackathon', 'Hackathon', '2026-09-10', '2026-09-12', 'Approved', '2026-09-01 10:15:00'),
(1002, 101, 201, 'National AI Summit', 'Symposium', '2026-10-05', '2026-10-06', 'Approved', '2026-09-28 14:20:00'),
(1003, 102, 201, 'IEEE ML Workshop', 'Workshop', '2026-10-12', '2026-10-12', 'Approved', '2026-10-08 09:45:00'),
(1004, 103, 202, 'Inter-College Coding Fest', 'Hackathon', '2026-10-15', '2026-10-16', 'Pending', '2026-10-10 16:00:00'),
(1005, 104, 203, 'State Athletics Meet', 'Sports', '2026-11-02', '2026-11-04', 'Rejected', '2026-10-25 11:30:00');
