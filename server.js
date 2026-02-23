const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');
const bodyParser = require('body-parser');
const path = require('path');

const app = express();
const port = 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(express.static(path.join(__dirname, 'public')));

// Database connection pool
// For local Postgres installed via Brew, default auth uses OS credentials
const pool = new Pool({
  host: 'localhost',
  database: 'hospital',
  port: 5432,
});

pool.connect((err) => {
  if (err) {
    console.error('Error connecting to the database. Did you create the database and run schema.sql?', err.stack);
  } else {
    console.log('Connected to PostgreSQL Database.');
  }
});

// ==========================================
// Routes for Application Connectivity (CRUD)
// ==========================================

// 1. GET all patients
app.get('/api/patients', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM Patient ORDER BY PatientID');
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 2. INSERT a patient
app.post('/api/patients', async (req, res) => {
  const { PatientID, f_name, l_name, age, gender, phone, Street, City, State } = req.body;
  try {
    const result = await pool.query(
      'INSERT INTO Patient (PatientID, f_name, l_name, age, gender, phone, Street, City, State) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9) RETURNING *',
      [PatientID, f_name, l_name, age, gender, phone, Street, City, State]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 3. UPDATE a patient
app.put('/api/patients/:id', async (req, res) => {
  const id = req.params.id;
  const { phone, Street, City, State } = req.body;
  try {
    const result = await pool.query(
      'UPDATE Patient SET phone = $1, Street = $2, City = $3, State = $4 WHERE PatientID = $5 RETURNING *',
      [phone, Street, City, State, id]
    );
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 4. DELETE a patient
app.delete('/api/patients/:id', async (req, res) => {
  const id = req.params.id;
  try {
    // Delete their appointments first due to FK constraints
    await pool.query('DELETE FROM Appointment WHERE PatientID = $1', [id]);
    await pool.query('DELETE FROM Patient WHERE PatientID = $1', [id]);
    res.json({ message: 'Patient deleted successfully' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ==========================================
// User Module Routes
// ==========================================
// GET available rooms
app.get('/api/rooms', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM Room WHERE Status = $1', ['Available']);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST book appointment
app.post('/api/appointments', async (req, res) => {
  const { AppointmentID, PatientID, DoctorID, RoomID, ApptDate, ApptTime, Notes } = req.body;
  try {
    const result = await pool.query(
      'INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, RoomID, ApptDate, ApptTime, Status, Notes) VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING *',
      [AppointmentID, PatientID, DoctorID, RoomID, ApptDate, ApptTime, 'Scheduled', Notes]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET user appointments
app.get('/api/appointments/patient/:id', async (req, res) => {
  const id = req.params.id;
  try {
    const result = await pool.query(
      `SELECT a.AppointmentID, d.f_name AS DoctorName, a.ApptDate, a.ApptTime, r.RoomType, a.Status
       FROM Appointment a
       JOIN Doctor d ON a.DoctorID = d.DoctorID
       JOIN Room r ON a.RoomID = r.RoomID
       WHERE a.PatientID = $1`, [id]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ==========================================
// Reports Module Routes (Aggregate Queries)
// ==========================================
app.get('/api/reports', async (req, res) => {
  try {
    const totalPatients = await pool.query('SELECT COUNT(*) FROM Patient');
    const totalDoctors = await pool.query('SELECT COUNT(*) FROM Doctor');
    const avgSalary = await pool.query('SELECT AVG(Salary) FROM Doctor');
    const patientsByCity = await pool.query('SELECT City, COUNT(*) AS count FROM Patient GROUP BY City HAVING COUNT(*) > 0 ORDER BY count DESC');

    // Demonstrate Cursor Function invocation
    const cursorReport = await pool.query('SELECT generate_doctor_report() AS report');

    res.json({
      totalPatients: totalPatients.rows[0].count,
      totalDoctors: totalDoctors.rows[0].count,
      avgDoctorSalary: parseFloat(avgSalary.rows[0].avg).toFixed(2),
      patientsByCity: patientsByCity.rows,
      cursorReport: cursorReport.rows[0].report
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Catch-all to serve the frontend for other routes
app.use((req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// Start Server
app.listen(port, () => {
  console.log(`Hospital API Server running at http://localhost:${port}`);
});
