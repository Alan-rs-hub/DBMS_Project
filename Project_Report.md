# Hospital Management System
## DBMS Mini Project Report

---

*Note: Please copy this content into MS Word and apply the following formatting:*
*Page Setup: Left Margin 1.25", Right Margin 1", Top 0.75", Bottom 0.75"*
*Font: Times New Roman*
*Headings: Bold, Content: Justified, Line Spacing: 1.5*
*Add Page Numbers!*

---

## 1. Introduction
The Hospital Management System is a database-driven application designed to streamline the operations of a healthcare facility. It provides comprehensive management of doctors, patients, nurses, rooms, and appointments. The system bridges a Node.js web frontend with a PostgreSQL backend, demonstrating robust relational database concepts.

## 2. Database Design Concepts

### 2.1 Entity Relationship (ER) Diagram
*(Insert the provided ER Diagram image here)*

The conceptual model consists of the following entities:
- **ROOM** (RoomID, RoomType, Floor, Capacity, Status)
- **DEPARTMENT** (DeptID, DeptName, Building, Floor, Location, HeadOfDept, Phone)
- **DOCTOR** (DoctorID, Name (f_name, l_name), Specialty, Experience, Phone, SupervisingDoctorID)
- **NURSE** (NurseID, Name (f_name, l_name), Phone, Shift, Qualification)
- **PATIENT** (PatientID, Name (f_name, l_name), Age, Gender, Phone, Address (Street, City, State))
- **APPOINTMENT** (AppointmentID, Date, Time, Status, Notes)

### 2.2 Schema Diagram
```mermaid
erDiagram
    DEPARTMENT ||--o{ DOCTOR : "HeadOfDept (FK) / Works in"
    DEPARTMENT ||--o{ NURSE : "Assigned To"
    ROOM ||--o{ APPOINTMENT : "Occurs In"
    DOCTOR ||--o{ APPOINTMENT : "Conducts"
    PATIENT ||--o{ APPOINTMENT : "Makes"
    DOCTOR ||--o{ DOCTOR : "SupervisingDoctorID (Self Join)"
```

### 2.3 Data Flow Diagram / System Flowchart
```mermaid
graph TD
    User([User/Admin/Patient]) -->|HTTP Requests| WebUI[Frontend UI HTML/CSS]
    WebUI -->|REST API| NodeServer[Node.js Express Backend]
    NodeServer -->|pg connection| DB[(PostgreSQL Database)]
    DB -->|SQL Results| NodeServer
    NodeServer -->|JSON Res| WebUI
    WebUI -->|Visual Data| User
```

## 3. Mandatory DBMS Concepts Demonstrated
*The full source code for these queries is available in `schema.sql`.*

### 3.1 DDL Commands
Demonstrated the creation of relational tables (`CREATE TABLE`), altering structures (`ALTER TABLE` to add foreign keys post-creation), removing data (`TRUNCATE`), and dropping entities (`DROP TABLE TempTable`).

### 3.2 DML Commands
Implemented `INSERT` multiple records, `UPDATE` patient information, `DELETE` cancelled appointments and patients (triggering cascaded/audited processes), and `SELECT` to fetch application data.

### 3.3 DCL Commands
Permissions were controlled using `GRANT SELECT ON Patient TO public` and `REVOKE SELECT`.

### 3.4 TCL Commands
Wrapped critical data mutations in a transaction using `BEGIN`, `SAVEPOINT`, `ROLLBACK TO`, and `COMMIT` to ensure atomic updates.

### 3.5 SQL Clauses
Utilized advanced filtering in the report modules:
- `WHERE age BETWEEN 20 AND 40`
- `GROUP BY DeptID HAVING COUNT(*) > 0`
- `ORDER BY DeptID DESC`
- `DISTINCT RoomType`
- `LIKE 'S%'` and `IN ('Available', 'Maintenance')`.

### 3.6 Joins
- **Inner Join**: Fetching full appointment details.
- **Left/Right Join**: Finding doctors without appointments and rooms without schedules.
- **Full Join**: Combining all clinic staff (Doctors and Nurses).
- **Self Join**: Mapping doctors to their Supervising Chief Doctor.

### 3.7 Views
Created `PatientAppointments` for quick data retrieval and `DoctorSalaries` which is an **updatable view** used to modify salaries directly.

### 3.8 Triggers
1. **Before Insert Trigger**: Validated room capacity on appointments; exceptions raised if full.
2. **After Delete Trigger**: Logged deleted patients into a `PatientAudit` historical table.

### 3.9 Cursors
Implemented a PL/pgSQL function traversing doctor records **row-by-row** (Cursor) to dynamically generate and format a cohesive multiline text report returned to the frontend.

### 3.10 Aggregate & Scalar Functions
- **Aggregates**: `COUNT(*)`, `SUM(Salary)`, `AVG(Age)`, `MAX(Experience)`, `MIN(Floor)` all integrated into the frontend Report Module.
- **Strings**: Executed `UPPER`, `LOWER`, `SUBSTRING`, `LENGTH`, `CONCAT`, and `TRIM` to format output names and phones.
- **Dates**: Mastered temporal tracking via `CURRENT_DATE`, interval math (`+ INTERVAL '1 month'`), structural differences (`CURRENT_DATE - ApptDate`), and `EXTRACT(MONTH)`.

## 4. Frontend & Backend Connectivity
The system architecture includes:
- **Admin Module**: Dashboard to perform full CRUD on patient records.
- **User Module**: Workflow for patients to view available rooms and book appointments dynamically.
- **Reports Module**: Complex dashboard synthesizing Aggregate SQL queries and cursor execution responses from the database.
- **Design**: Fully styled responsive Vanilla CSS with a glassmorphism aesthetic. No external UI frameworks were used.

*(Insert Screenshots Here: Table Creation, Data Insertion, Query/Trigger/Cursor Executions from PGAdmin/Terminal, and Application UI pages)*
