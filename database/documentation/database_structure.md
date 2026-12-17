# PawSense Database Structure

## 1. Overview

PawSense uses **PostgreSQL** as its relational database to store and manage information related to pet owners, pets, smart collar devices, health monitoring, activity tracking, and vaccination records.

The database is named `pawsense_db`.

## 2. Database Tables

The database currently contains six tables:

| No. | Table Name | Purpose |
|---|---|---|
| 1 | `users` | Stores pet owner account information. |
| 2 | `pets` | Stores pet profile details. |
| 3 | `collar_devices` | Stores smart collar device information. |
| 4 | `health_records` | Stores health monitoring records. |
| 5 | `activity_records` | Stores pet activity and movement records. |
| 6 | `vaccinations` | Stores vaccination details and upcoming due dates. |

## 3. Table Descriptions

### 3.1 users

Stores pet owner account information.

**Main columns:**
- `user_id` – Unique user ID (Primary Key).
- `full_name` – Full name of the user.
- `email` – User's email address (Unique).
- `password_hash` – Hashed password.
- `created_at` – Account creation timestamp.

### 3.2 pets

Stores pet profile information.

**Main columns:**
- `pet_id` – Unique pet ID (Primary Key).
- `owner_id` – References the pet owner in the users table.
- `name` – Pet name.
- `species` – Animal species (default: Dog).
- `breed` – Pet breed.
- `sex` – Pet sex.
- `date_of_birth` – Pet date of birth.
- `weight_kg` – Pet weight in kilograms.
- `created_at` – Record creation timestamp.

### 3.3 collar_devices

Stores information about smart collar devices assigned to pets.

**Main columns:**
- `device_id` – Unique device ID (Primary Key).
- `pet_id` – References the pets table.
- `device_name` – Name of the collar device.
- `device_serial_number` – Unique device serial number.
- `firmware_version` – Firmware version.
- `device_status` – Current device status.
- `assigned_at` – Device assignment timestamp.
- `created_at` – Record creation timestamp.

### 3.4 health_records

Stores health monitoring information received from collar devices.

**Main columns:**
- `record_id` – Unique health record ID (Primary Key).
- `device_id` – References the collar_devices table.
- `heart_rate` – Recorded heart rate.
- `spo2` – Blood oxygen saturation reading.
- `air_quality_value` – Recorded air quality sensor value.
- `recorded_at` – Date and time of the reading.

### 3.5 activity_records

Stores pet activity and movement information.

**Main columns:**
- `activity_id` – Unique activity record ID (Primary Key).
- `device_id` – References the collar_devices table.
- `activity_type` – Type of activity.
- `movement_value` – Recorded movement value.
- `activity_duration_seconds` – Activity duration in seconds.
- `recorded_at` – Date and time of the activity record.

### 3.6 vaccinations

Stores pet vaccination information.

**Main columns:**
- `vaccination_id` – Unique vaccination ID (Primary Key).
- `pet_id` – References the pets table.
- `vaccine_name` – Name of the vaccine.
- `administered_on` – Vaccination date.
- `next_due_on` – Next vaccination due date.
- `veterinarian` – Veterinarian information.
- `notes` – Additional notes.
- `created_at` – Record creation timestamp.

## 4. Table Relationships

The database uses foreign keys to maintain relationships between tables.

| Parent Table | Child Table | Relationship |
|---|---|---|
| users | pets | One user can have multiple pets. |
| pets | collar_devices | A pet can have one collar device record. |
| collar_devices | health_records | One device can have multiple health records. |
| collar_devices | activity_records | One device can have multiple activity records. |
| pets | vaccinations | One pet can have multiple vaccination records. |

## 5. Database Constraints

The database uses the following constraints:

- **Primary Keys:** Uniquely identify records in each table.
- **Foreign Keys:** Maintain relationships between related tables.
- **Unique Constraints:** Prevent duplicate user email addresses, collar serial numbers, and collar assignments to the same pet.
- **NOT NULL Constraints:** Ensure required fields contain values.
- **CHECK Constraint:** Ensures pet weight is positive when provided.
- **Identity Columns:** Automatically generate primary key values.
- **ON DELETE CASCADE:** Maintains referential integrity when related parent records are deleted.

## 6. Database Technology

- **DBMS:** PostgreSQL
- **Database Name:** `pawsense_db`
- **Database Administration Tool:** pgAdmin 4
- **Schema Export Format:** SQL

## 7. Database Schema File

The SQL schema export is available in:

`database/schemas/pawsense_db.sql`

It contains table definitions, columns, data types, identity sequences, constraints, indexes, and relationships.

**Note:** This file contains the database structure only, not actual database records.

## 8. Development Status

The initial database structure has been created with six tables and their primary and foreign key relationships.

Database integration and validation with the backend APIs and ESP32 collar hardware are part of the ongoing development process.

---

**Project:** PawSense – AI Dog Collar for Health, Location, and Behavior Tracking

**Database:** PostgreSQL
