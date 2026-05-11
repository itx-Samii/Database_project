DROP DATABASE IF EXISTS fee_management_db;
CREATE DATABASE fee_management_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE fee_management_db;

CREATE TABLE DEPARTMENT (
    department_id   INT          PRIMARY KEY AUTO_INCREMENT,
    dept_name       VARCHAR(100) NOT NULL,
    dept_code       VARCHAR(10)  NOT NULL UNIQUE
);

CREATE TABLE PROGRAM (
    program_id      INT            PRIMARY KEY AUTO_INCREMENT,
    program_name    VARCHAR(100)   NOT NULL,
    program_code    VARCHAR(20)    NOT NULL UNIQUE,
    department_id   INT            NOT NULL,
    total_semesters INT            NOT NULL DEFAULT 8,
    total_fee       DECIMAL(12,2)  NOT NULL,
    CONSTRAINT fk_prog_dept FOREIGN KEY (department_id) REFERENCES DEPARTMENT(department_id)
);

CREATE TABLE STUDENT (
    student_id    INT          PRIMARY KEY AUTO_INCREMENT,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    phone         VARCHAR(20),
    department_id INT          NOT NULL,
    program_id    INT          NOT NULL,
    batch_year    CHAR(4)      NOT NULL,
    status        ENUM('Active','Graduated','Suspended','Dropped') NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_stu_dept FOREIGN KEY (department_id) REFERENCES DEPARTMENT(department_id),
    CONSTRAINT fk_stu_prog FOREIGN KEY (program_id)    REFERENCES PROGRAM(program_id)
);

CREATE TABLE FEE_STRUCTURE (
    fee_structure_id INT           PRIMARY KEY AUTO_INCREMENT,
    program_id       INT           NOT NULL,
    semester_no      TINYINT       NOT NULL,
    fee_type         VARCHAR(50)   NOT NULL,
    amount           DECIMAL(10,2) NOT NULL,
    academic_year    CHAR(9)       NOT NULL,
    CONSTRAINT fk_fs_prog FOREIGN KEY (program_id) REFERENCES PROGRAM(program_id)
);

CREATE TABLE SCHOLARSHIP (
    scholarship_id   INT            PRIMARY KEY AUTO_INCREMENT,
    scholarship_name VARCHAR(100)   NOT NULL UNIQUE,
    discount_amount  DECIMAL(10,2)  NOT NULL,
    discount_type    ENUM('Fixed','Percentage') NOT NULL DEFAULT 'Fixed',
    criteria         TEXT
);

CREATE TABLE STUDENT_SCHOLARSHIP (
    ss_id          INT        PRIMARY KEY AUTO_INCREMENT,
    student_id     INT        NOT NULL,
    scholarship_id INT        NOT NULL,
    academic_year  CHAR(9)    NOT NULL,
    approved_by    VARCHAR(100),
    approved_date  DATE,
    CONSTRAINT fk_ss_stu FOREIGN KEY (student_id)     REFERENCES STUDENT(student_id),
    CONSTRAINT fk_ss_sch FOREIGN KEY (scholarship_id) REFERENCES SCHOLARSHIP(scholarship_id)
);

CREATE TABLE FEE_INVOICE (
    invoice_id       INT            PRIMARY KEY AUTO_INCREMENT,
    student_id       INT            NOT NULL,
    fee_structure_id INT            NOT NULL,
    semester_no      TINYINT        NOT NULL,
    amount_due       DECIMAL(10,2)  NOT NULL,
    amount_paid      DECIMAL(10,2)  NOT NULL DEFAULT 0,
    balance          DECIMAL(10,2)  GENERATED ALWAYS AS (amount_due - amount_paid) STORED,
    due_date         DATE           NOT NULL,
    status           ENUM('Pending','Partial','Paid','Overdue','Waived') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_inv_stu FOREIGN KEY (student_id)       REFERENCES STUDENT(student_id),
    CONSTRAINT fk_inv_fs  FOREIGN KEY (fee_structure_id) REFERENCES FEE_STRUCTURE(fee_structure_id)
);

CREATE TABLE PAYMENT (
    payment_id      INT            PRIMARY KEY AUTO_INCREMENT,
    invoice_id      INT            NOT NULL,
    student_id      INT            NOT NULL,
    amount          DECIMAL(10,2)  NOT NULL,
    payment_date    DATE           NOT NULL DEFAULT (CURRENT_DATE),
    payment_method  ENUM('Cash','Bank Transfer','Online','Cheque','Card') NOT NULL,
    transaction_ref VARCHAR(100),
    CONSTRAINT fk_pay_inv FOREIGN KEY (invoice_id) REFERENCES FEE_INVOICE(invoice_id),
    CONSTRAINT fk_pay_stu FOREIGN KEY (student_id) REFERENCES STUDENT(student_id)
);

CREATE TABLE FINE (
    fine_id     INT            PRIMARY KEY AUTO_INCREMENT,
    student_id  INT            NOT NULL,
    fine_type   VARCHAR(50)    NOT NULL,
    fine_amount DECIMAL(10,2)  NOT NULL,
    issued_date DATE           NOT NULL DEFAULT (CURRENT_DATE),
    status      ENUM('Pending','Paid','Waived') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_fine_stu FOREIGN KEY (student_id) REFERENCES STUDENT(student_id)
);

INSERT INTO DEPARTMENT (dept_name, dept_code) VALUES
('Computer Science','CS'),('Business Administration','BA'),('Electrical Engineering','EE');

INSERT INTO PROGRAM (program_name, program_code, department_id, total_semesters, total_fee) VALUES
('BS Computer Science','BSCS',1,8,480000.00),
('BBA','BBA',2,8,400000.00),
('BS Electrical Engineering','BSEE',3,8,520000.00);

INSERT INTO STUDENT (first_name, last_name, email, phone, department_id, program_id, batch_year) VALUES
('Ali','Hassan','ali.hassan@uni.edu.pk','0300-1234567',1,1,'2022'),
('Sara','Khan','sara.khan@uni.edu.pk','0311-2345678',1,1,'2022'),
('Umar','Farooq','umar.farooq@uni.edu.pk','0321-3456789',2,2,'2023'),
('Hina','Malik','hina.malik@uni.edu.pk','0333-4567890',3,3,'2022'),
('Ahmed','Raza','ahmed.raza@uni.edu.pk','0345-5678901',1,1,'2021');

INSERT INTO FEE_STRUCTURE (program_id, semester_no, fee_type, amount, academic_year) VALUES
(1,1,'Tuition',50000,'2024-2025'),(1,1,'Exam',5000,'2024-2025'),(1,1,'Lab',8000,'2024-2025'),
(1,2,'Tuition',50000,'2024-2025'),(1,2,'Exam',5000,'2024-2025'),
(2,1,'Tuition',45000,'2024-2025'),(2,1,'Exam',5000,'2024-2025'),
(3,1,'Tuition',55000,'2024-2025'),(3,1,'Lab',10000,'2024-2025');

INSERT INTO SCHOLARSHIP (scholarship_name, discount_amount, discount_type, criteria) VALUES
('Merit Scholarship',20000,'Fixed','GPA >= 3.5'),
('Need-Based Grant',15000,'Fixed','Family income < 50,000/month'),
('Sports Scholarship',10000,'Fixed','National-level athlete'),
('50% Fee Waiver',50,'Percentage','Special cases approved by rector');

INSERT INTO STUDENT_SCHOLARSHIP (student_id, scholarship_id, academic_year, approved_by, approved_date) VALUES
(1,1,'2024-2025','Dr. Imran Ahmed','2024-09-01'),
(2,2,'2024-2025','Dr. Imran Ahmed','2024-09-01'),
(5,1,'2024-2025','Dr. Imran Ahmed','2024-09-01');

INSERT INTO FEE_INVOICE (student_id, fee_structure_id, semester_no, amount_due, amount_paid, due_date, status) VALUES
(1,1,1,63000,43000,'2024-10-15','Partial'),(2,1,1,63000,63000,'2024-10-15','Paid'),
(3,6,1,50000,0,'2024-10-15','Overdue'),(4,8,1,65000,65000,'2024-10-15','Paid'),
(5,1,1,63000,20000,'2024-10-15','Partial');

INSERT INTO PAYMENT (invoice_id, student_id, amount, payment_date, payment_method, transaction_ref) VALUES
(1,1,43000,'2024-10-10','Bank Transfer','TXN-00101'),
(2,2,63000,'2024-10-05','Online','TXN-00102'),
(4,4,65000,'2024-10-08','Bank Transfer','TXN-00104'),
(5,5,20000,'2024-10-12','Cash',NULL);

INSERT INTO FINE (student_id, fine_type, fine_amount, issued_date, status) VALUES
(3,'Late Payment',1000,'2024-10-20','Pending'),
(5,'Late Payment',1000,'2024-10-20','Pending'),
(1,'Library',200,'2024-11-01','Paid');

CREATE OR REPLACE VIEW vw_outstanding_invoices AS
SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS student_name,
       p.program_name, fi.invoice_id, fi.semester_no,
       fi.amount_due, fi.amount_paid, fi.balance, fi.due_date, fi.status
FROM FEE_INVOICE fi
JOIN STUDENT s ON fi.student_id = s.student_id
JOIN PROGRAM p ON s.program_id  = p.program_id
WHERE fi.status IN ('Pending','Partial','Overdue');

CREATE OR REPLACE VIEW vw_student_payment_summary AS
SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS student_name,
       d.dept_name, p.program_name,
       SUM(fi.amount_due) AS total_due, SUM(fi.amount_paid) AS total_paid, SUM(fi.balance) AS total_balance
FROM STUDENT s
JOIN DEPARTMENT  d  ON s.department_id = d.department_id
JOIN PROGRAM     p  ON s.program_id    = p.program_id
JOIN FEE_INVOICE fi ON fi.student_id   = s.student_id
GROUP BY s.student_id, s.first_name, s.last_name, d.dept_name, p.program_name;

CREATE OR REPLACE VIEW vw_scholarship_recipients AS
SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS student_name,
       sc.scholarship_name, sc.discount_type, sc.discount_amount,
       ss.academic_year, ss.approved_by, ss.approved_date
FROM STUDENT_SCHOLARSHIP ss
JOIN STUDENT     s  ON ss.student_id     = s.student_id
JOIN SCHOLARSHIP sc ON ss.scholarship_id = sc.scholarship_id;
