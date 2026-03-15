-- Apex Community Clinic database setup
-- This script creates the database along with tables and some example data.

-- ensure old schema is removed so new constraints take effect
DROP DATABASE IF EXISTS apex_clinic;
CREATE DATABASE apex_clinic;
USE apex_clinic;

-- Patients table
CREATE TABLE IF NOT EXISTS patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('M','F','Other') NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_patient (first_name, last_name, date_of_birth),
    UNIQUE KEY unique_email (email),
    UNIQUE KEY unique_phone (phone)
);

-- Doctors table
CREATE TABLE IF NOT EXISTS doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    specialty VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100)
);

-- Visits table (patient visit history)
CREATE TABLE IF NOT EXISTS visits (
    visit_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    visit_date DATETIME NOT NULL,
    reason VARCHAR(255),
    notes TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

-- Appointments table
CREATE TABLE IF NOT EXISTS appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_datetime DATETIME NOT NULL,
    status ENUM('Scheduled','Completed','Cancelled','No-Show') DEFAULT 'Scheduled',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

-- Staff table
CREATE TABLE IF NOT EXISTS staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    role VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20)
);

-- Seed some sample data
INSERT INTO patients (first_name, last_name, date_of_birth, gender, phone, email, address)
VALUES
('John','Doe','1980-05-12','M','555-1234','johndoe@example.com','123 Elm St'),
('Jane','Smith','1992-11-23','F','555-5678','janesmith@example.com','456 Oak Ave'),
('Nancy','Johnson','1975-07-30','F','555-8765','nancyj@example.com','789 Pine Rd');

INSERT INTO doctors (first_name, last_name, specialty, phone, email)
VALUES
('Alice','Brown','General Practice','555-1111','alice.brown@clinic.org'),
('Bob','White','Cardiology','555-2222','bob.white@clinic.org');

INSERT INTO visits (patient_id, doctor_id, visit_date, reason, notes)
VALUES
(1,1,'2026-03-01 09:00:00','Annual check-up','All vitals normal.'),
(2,2,'2026-03-02 10:30:00','Chest pain','Referred for ECG.'),
(3,1,'2026-03-03 15:00:00','Flu symptoms','Prescribed antiviral medication.');

INSERT INTO appointments (patient_id, doctor_id, appointment_datetime, status)
VALUES
(1,1,'2026-03-15 14:00:00','Scheduled'),
(2,2,'2026-03-16 11:00:00','Scheduled');

INSERT INTO staff (first_name, last_name, role, email, phone)
VALUES
('Carol','Evans','Database Administrator','carol.evans@clinic.org','555-3333'),
('David','Green','IT Support','david.green@clinic.org','555-4444');

-- =========================================================
-- Functional Testing
-- =========================================================
-- Search patients by last name
SELECT * FROM patients
WHERE last_name LIKE '%Doe%';

-- View upcoming appointments for a given doctor
SELECT a.appointment_id, p.first_name, p.last_name, a.appointment_datetime, a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
WHERE a.doctor_id = 1 AND a.status = 'Scheduled';

-- Update a patient's phone number
UPDATE patients
SET phone = '555-9999'
WHERE patient_id = 2;
SELECT patient_id, first_name, last_name, phone FROM patients WHERE patient_id = 2;

-- Create a view for patient visit history
CREATE VIEW vw_patient_visits AS
SELECT p.patient_id, CONCAT(p.first_name,' ',p.last_name) AS patient_name,
       v.visit_date, v.reason, d.specialty
FROM visits v
JOIN patients p ON v.patient_id = p.patient_id
JOIN doctors d ON v.doctor_id = d.doctor_id;
-- Test the view
SELECT * FROM vw_patient_visits;

-- =========================================================
-- Structural Testing
-- =========================================================

-- Primary key uniqueness test (should raise duplicate key error)
INSERT INTO doctors (doctor_id, first_name, last_name)
VALUES (1, 'Duplicate', 'Doc');

-- Foreign key constraint test (should fail)
INSERT INTO visits (patient_id, doctor_id, visit_date)
VALUES (999, 999, '2026-03-10 09:00:00');

-- NOT NULL constraint test (should fail)
INSERT INTO appointments (patient_id, doctor_id)
VALUES (1, 1);

-- =========================================================
-- Performance Testing
-- =========================================================

-- Query patient visit history and measure response time (expect <1s on moderate data)
SELECT p.patient_id, CONCAT(p.first_name,' ',p.last_name) AS patient_name,
       v.visit_date, v.reason, d.specialty
FROM patients p
JOIN visits v ON p.patient_id = v.patient_id
JOIN doctors d ON v.doctor_id = d.doctor_id
WHERE p.patient_id = 1;

-- Stress-test join with appointments and visits
SELECT p.patient_id, p.first_name, p.last_name,
       COUNT(v.visit_id) AS visit_count,
       COUNT(a.appointment_id) AS appt_count
FROM patients p
LEFT JOIN visits v ON p.patient_id = v.patient_id
LEFT JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id;
