-- ==========================================
-- DBMS Mini Project: Hospital Management System
-- Database: PostgreSQL
-- Requirements: DDL, DML, DCL, TCL, Clauses, Joins, Views, Triggers, Cursors, Aggregates, String/Date functions
-- ==========================================

-- ==========================================
-- 1. DDL Commands (CREATE TABLE, ALTER TABLE, DROP TABLE, TRUNCATE)
-- ==========================================
CREATE TABLE Department (
    DeptID INT PRIMARY KEY,
    DeptName VARCHAR(100) NOT NULL,
    Building VARCHAR(50),
    Floor INT,
    Location VARCHAR(100),
    HeadOfDept INT, -- Self Join mapping to Doctor
    Phone VARCHAR(15)
);

CREATE TABLE Doctor (
    DoctorID INT PRIMARY KEY,
    f_name VARCHAR(50) NOT NULL,
    l_name VARCHAR(50) NOT NULL,
    Specialty VARCHAR(100),
    Experience INT,
    Phone VARCHAR(15),
    DeptID INT,
    SupervisingDoctorID INT, -- For Self Join requirement
    Salary DECIMAL(10,2),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID),
    FOREIGN KEY (SupervisingDoctorID) REFERENCES Doctor(DoctorID)
);

-- Altering Department table to add the FK constrain for HeadOfDept later to avoid circular dependency
ALTER TABLE Department ADD CONSTRAINT FK_HeadOfDept FOREIGN KEY (HeadOfDept) REFERENCES Doctor(DoctorID);

CREATE TABLE Nurse (
    NurseID INT PRIMARY KEY,
    f_name VARCHAR(50) NOT NULL,
    l_name VARCHAR(50) NOT NULL,
    Phone VARCHAR(15),
    Shift VARCHAR(20),
    Qualification VARCHAR(100),
    DeptID INT,
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Patient (
    PatientID INT PRIMARY KEY,
    f_name VARCHAR(50) NOT NULL,
    l_name VARCHAR(50) NOT NULL,
    age INT,
    gender VARCHAR(10),
    phone VARCHAR(15),
    Street VARCHAR(100),
    City VARCHAR(50),
    State VARCHAR(50)
);

CREATE TABLE Room (
    RoomID INT PRIMARY KEY,
    RoomType VARCHAR(50),
    Floor INT,
    Capacity INT,
    Status VARCHAR(20)
);

CREATE TABLE Appointment (
    AppointmentID INT PRIMARY KEY,
    PatientID INT,
    DoctorID INT,
    RoomID INT,
    ApptDate DATE,
    ApptTime TIME,
    Status VARCHAR(20),
    Notes TEXT,
    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID),
    FOREIGN KEY (RoomID) REFERENCES Room(RoomID)
);

CREATE TABLE PatientAudit (
    AuditID SERIAL PRIMARY KEY,
    PatientID INT,
    DeletedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Demonstrating DDL: ALTER, TRUNCATE, DROP
CREATE TABLE TempTable (
    ID INT PRIMARY KEY,
    Val VARCHAR(10)
);
ALTER TABLE TempTable ADD COLUMN NewCol VARCHAR(20);

INSERT INTO TempTable (ID, Val) VALUES (1, 'A');
TRUNCATE TABLE TempTable;
DROP TABLE TempTable;

-- ==========================================
-- 2. DML Commands (INSERT, UPDATE, DELETE, SELECT)
-- ==========================================
INSERT INTO Patient (PatientID, f_name, l_name, age, gender, phone, Street, City, State) VALUES
(1, 'John', 'Doe', 45, 'Male', '1234567890', '123 Main St', 'New York', 'NY'),
(2, 'Jane', 'Smith', 30, 'Female', '0987654321', '456 Elm St', 'Los Angeles', 'CA'),
(3, 'Alice', 'Johnson', 25, 'Female', '1112223333', '789 Oak St', 'Chicago', 'IL');

INSERT INTO Department (DeptID, DeptName, Building, Floor, Location, Phone) VALUES
(101, 'Cardiology', 'Building A', 2, 'Main Campus', '555-0101'),
(102, 'Neurology', 'Building B', 3, 'North Wing', '555-0102'),
(103, 'Pediatrics', 'Building A', 1, 'Main Campus', '555-0103');

INSERT INTO Doctor (DoctorID, f_name, l_name, Specialty, Experience, Phone, DeptID, SupervisingDoctorID, Salary) VALUES
(201, 'Gregory', 'House', 'Diagnostic Medicine', 20, '444-1111', 101, NULL, 150000.00),
(202, 'Allison', 'Cameron', 'Immunology', 5, '444-2222', 101, 201, 80000.00),
(203, 'Derek', 'Shepherd', 'Neurosurgery', 15, '444-3333', 102, NULL, 180000.00);

UPDATE Department SET HeadOfDept = 201 WHERE DeptID = 101;
UPDATE Department SET HeadOfDept = 203 WHERE DeptID = 102;

INSERT INTO Nurse (NurseID, f_name, l_name, Phone, Shift, Qualification, DeptID) VALUES
(301, 'Carla', 'Espinosa', '333-1111', 'Morning', 'BSN', 101),
(302, 'Abby', 'Lockhart', '333-2222', 'Night', 'RN', 102);

INSERT INTO Room (RoomID, RoomType, Floor, Capacity, Status) VALUES
(401, 'Consultation', 2, 2, 'Available'),
(402, 'ICU', 3, 1, 'Available'),
(403, 'General Ward', 1, 10, 'Full');

INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, RoomID, ApptDate, ApptTime, Status, Notes) VALUES
(501, 1, 201, 401, '2023-10-15', '10:00:00', 'Completed', 'Routine checkup'),
(502, 2, 203, 402, '2023-11-20', '14:30:00', 'Scheduled', 'MRI Followup'),
(503, 3, 202, 401, '2023-12-05', '09:00:00', 'Cancelled', 'Patient sick');

UPDATE Patient SET phone = '9998887777' WHERE PatientID = 1;
DELETE FROM Patient WHERE PatientID = 3; -- Ensure trigger fires if appointment deleted cascade, actually patient 3 has an appointment. So first delete appointment.
DELETE FROM Appointment WHERE AppointmentID = 503;

-- ==========================================
-- 3. DCL Commands (GRANT, REVOKE)
-- ==========================================
-- (Assuming standard public role, typically we create users)
GRANT SELECT ON Patient TO public;
REVOKE SELECT ON Patient FROM public;

-- ==========================================
-- 4. TCL Commands (COMMIT, ROLLBACK, SAVEPOINT)
-- ==========================================
BEGIN;
INSERT INTO Patient (PatientID, f_name, l_name, age, gender, phone, Street, City, State) VALUES (4, 'Test', 'User', 50, 'Male', '000', 'None', 'None', 'None');
SAVEPOINT sp1;
UPDATE Patient SET age = 51 WHERE PatientID = 4;
ROLLBACK TO sp1; -- Reverts the UPDATE
COMMIT; -- Commits the INSERT

-- ==========================================
-- 5. SQL Clauses (WHERE, GROUP BY, HAVING, ORDER BY, DISTINCT, LIKE, IN / BETWEEN)
-- ==========================================
SELECT * FROM Patient WHERE age BETWEEN 20 AND 40;
SELECT * FROM Doctor WHERE l_name LIKE 'S%';
SELECT * FROM Room WHERE Status IN ('Available', 'Maintenance');
SELECT DeptID, COUNT(*) FROM Doctor GROUP BY DeptID HAVING COUNT(*) > 0 ORDER BY DeptID DESC;
SELECT DISTINCT RoomType FROM Room;

-- ==========================================
-- 6. Joins
-- ==========================================
-- INNER JOIN
SELECT p.f_name, d.f_name, a.ApptDate FROM Appointment a INNER JOIN Patient p ON a.PatientID = p.PatientID INNER JOIN Doctor d ON a.DoctorID = d.DoctorID;
-- LEFT JOIN
SELECT d.f_name, a.AppointmentID FROM Doctor d LEFT JOIN Appointment a ON d.DoctorID = a.DoctorID;
-- RIGHT JOIN
SELECT a.AppointmentID, r.RoomType FROM Appointment a RIGHT JOIN Room r ON a.RoomID = r.RoomID;
-- FULL JOIN
SELECT d.f_name, n.f_name FROM Doctor d FULL OUTER JOIN Nurse n ON d.DeptID = n.DeptID;
-- SELF JOIN
SELECT d1.f_name AS Employee, d2.f_name AS SupervisingDoctor FROM Doctor d1 JOIN Doctor d2 ON d1.SupervisingDoctorID = d2.DoctorID;

-- ==========================================
-- 7. Views
-- ==========================================
CREATE VIEW PatientAppointments AS 
SELECT p.f_name AS PatientName, d.f_name AS DoctorName, a.ApptDate 
FROM Patient p JOIN Appointment a ON p.PatientID = a.PatientID JOIN Doctor d ON a.DoctorID = d.DoctorID;

-- Updatable View (Simple view without joins is updatable in PostgreSQL)
CREATE VIEW DoctorSalaries AS SELECT DoctorID, Salary FROM Doctor;
UPDATE DoctorSalaries SET Salary = 160000.00 WHERE DoctorID = 201;

-- ==========================================
-- 8. Triggers (BEFORE INSERT/AFTER INSERT & BEFORE UPDATE/AFTER DELETE)
-- ==========================================
-- Trigger 1: BEFORE INSERT checks Room capacity
CREATE OR REPLACE FUNCTION check_room_capacity() RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT Status FROM Room WHERE RoomID = NEW.RoomID) = 'Full' THEN
        RAISE EXCEPTION 'Room is full';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_before_insert_appt
BEFORE INSERT ON Appointment
FOR EACH ROW EXECUTE FUNCTION check_room_capacity();

-- Trigger 2: AFTER DELETE logs deletion to PatientAudit table
CREATE OR REPLACE FUNCTION log_patient_deletion() RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO PatientAudit(PatientID) VALUES (OLD.PatientID);
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_after_delete_patient
AFTER DELETE ON Patient
FOR EACH ROW EXECUTE FUNCTION log_patient_deletion();

-- ==========================================
-- 9. Cursors (Row-by-row processing generating a report)
-- ==========================================
CREATE OR REPLACE FUNCTION generate_doctor_report() RETURNS TEXT AS $$
DECLARE
    doc_rec RECORD;
    doc_cursor CURSOR FOR SELECT f_name, l_name, Specialty FROM Doctor;
    report TEXT DEFAULT 'Doctor Report:\n';
BEGIN
    OPEN doc_cursor;
    LOOP
        FETCH doc_cursor INTO doc_rec;
        EXIT WHEN NOT FOUND;
        report := report || doc_rec.f_name || ' ' || doc_rec.l_name || ' - ' || doc_rec.Specialty || E'\n';
    END LOOP;
    CLOSE doc_cursor;
    RETURN report;
END;
$$ LANGUAGE plpgsql;

SELECT generate_doctor_report();

-- ==========================================
-- 10. Aggregate Functions
-- ==========================================
SELECT COUNT(*) FROM Patient;
SELECT SUM(Salary) FROM Doctor;
SELECT AVG(age) FROM Patient;
SELECT MAX(Experience) FROM Doctor;
SELECT MIN(Floor) FROM Room;

-- ==========================================
-- 11. String Functions
-- ==========================================
SELECT UPPER(f_name), LOWER(l_name) FROM Patient;
SELECT SUBSTRING(phone FROM 1 FOR 3) FROM Patient;
SELECT LENGTH(notes) FROM Appointment WHERE notes IS NOT NULL;
SELECT CONCAT(f_name, ' ', l_name) AS FullName FROM Nurse;
SELECT TRIM('  spaces  ');

-- ==========================================
-- 12. Date Functions
-- ==========================================
SELECT CURRENT_DATE;
SELECT ApptDate + INTERVAL '1 month' AS AddMonths FROM Appointment; -- Equivalent to ADD_MONTHS
SELECT CURRENT_DATE - ApptDate AS DateDiff FROM Appointment; -- Equivalent to DATEDIFF
SELECT EXTRACT(MONTH FROM ApptDate) AS ApptMonth, EXTRACT(YEAR FROM ApptDate) AS ApptYear FROM Appointment;
