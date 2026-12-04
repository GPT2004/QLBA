# EHR System – Electronic Health Records Management

A web application for managing **Electronic Health Records (EHR)** in a clinic. It connects patients, doctors, and administrators on one platform: appointments, medical records, lab tests, and prescriptions.

## Features

### Patients
- Register, log in, change password
- Book appointments, contact doctors, and track appointment status
- View health records: medical records, lab results, prescriptions

### Doctors
- Dashboard with the day's appointments and patients
- Manage patient list
- Create and update medical records
- Order lab tests and enter results
- Write prescriptions

### Administrators
- Manage users and doctors
- Monitor activity and system logs
- Statistical reports and system settings

### Security
- **JWT** authentication, passwords hashed with **bcrypt**
- Role-based access control: `patient`, `doctor`, `admin`
- Input validation with `express-validator` and `Joi`

## Tech Stack

| Layer | Technologies |
|---|---|
| Frontend | React, React Router, Ant Design, Tailwind CSS, Axios, React Icons |
| Backend | Node.js, Express, Sequelize ORM, JWT, bcrypt, Multer |
| Database | PostgreSQL |

## Data Model

Main tables (Sequelize models in `backend/models/`):

`User` · `Patient` · `Doctor` · `Appointment` · `MedicalRecord` · `MedicalHistory` · `VitalSigns` · `LabTest` · `Prescription` · `PatientDocument` · `Activity` · `SystemLog` · `SystemSettings` · `UserPreference`

## REST API

The backend runs at `http://localhost:5000/api`. Endpoint groups:

| Group | Description |
|---|---|
| `/auth` | Register, log in |
| `/patients` | Patient information |
| `/doctors`, `/doctor` | Doctor information and dashboard |
| `/appointments` | Appointments |
| `/medical-records` | Medical records |
| `/lab-tests` | Lab tests |
| `/prescriptions` | Prescriptions |
| `/preferences` | User preferences |
| `/admin` | System administration |

## Getting Started

**Requirements:** Node.js ≥ 16, PostgreSQL

### 1. Database
Create a PostgreSQL database. You can import the schema and sample data from `db.sql` or `backend/init-db.sql`. The backend also syncs tables with Sequelize on startup.

### 2. Backend
```bash
cd backend
npm install
```

Create `backend/.env`:
```
PORT=5000
DB_HOST=localhost
DB_PORT=5432
DB_NAME=qlba
DB_USER=postgres
DB_PASSWORD=your_password
JWT_SECRET=your_secret
JWT_EXPIRE=7d
CORS_ORIGIN=http://localhost:3000
```

```bash
npm run seed     # (optional) sample data
npm run dev
```

### 3. Frontend
```bash
cd frontend
npm install
npm start
```

Open `http://localhost:3000`.

## Project Structure

```
├── backend/
│   ├── config/         # PostgreSQL connection (Sequelize)
│   ├── controllers/
│   ├── middleware/     # JWT authentication, authorization
│   ├── models/         # Sequelize models
│   ├── routes/         # REST API
│   ├── scripts/        # Seed and data utility scripts
│   └── server.js
├── frontend/src/
│   ├── api/            # API calls
│   ├── components/
│   ├── context/        # Auth context
│   └── pages/          # Patient, doctor, and admin pages
└── db.sql              # Schema and sample data
```
