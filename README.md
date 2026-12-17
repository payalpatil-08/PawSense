# PawSense – AI Dog Collar for Health, Location & Behavior Tracking

## About the Project

PawSense is an IoT-based smart dog collar project designed to monitor a dog's health, physical activity, geographical location, and surrounding air quality.

The system uses sensors connected to an ESP32 microcontroller to collect monitoring data. The collected information is intended to be made accessible through a mobile application and web platform, helping pet owners stay informed about their dog's well-being and safety.

## Project Objectives

- Monitor a dog's heart rate and SpO₂ levels.
- Track physical activity and movement patterns.
- Monitor surrounding air quality.
- Track geographical location using GPS.
- Provide a centralized platform for pet information.
- Maintain vaccination records and reminders.
- Help pet owners stay informed about their dog's health and safety.

## Key Features

- **Pet Profile Management:** Maintain individual pet information.
- **Health Monitoring:** Display heart rate, SpO₂, and air-quality information.
- **Activity Tracking:** Monitor movement and physical activity.
- **Live Location Tracking:** Track the dog's geographical location using GPS.
- **Vaccination Management:** Maintain vaccination records and upcoming due dates.
- **Alerts and Notifications:** Provide relevant pet and device notifications.
- **Collar Management:** Manage collar-related settings and device information.
- **AI Chatbot Interface:** Provide an interactive interface for pet-related assistance.

*Note: Some features are under development. Certain application screens currently use sample data; live sensor integration is planned.*

## Technologies Used

### Software Technologies

- Flutter and Dart – Mobile Application
- React – Web Application
- Python and FastAPI – Backend Development
- PostgreSQL – Database Management
- GitHub – Version Control and Project Collaboration

### Hardware Components

| Component | Purpose |
|---|---|
| ESP32 | Main microcontroller |
| MAX30102 | Heart rate and SpO₂ sensing |
| MPU6050 | Motion and orientation sensing |
| MQ-135 | Air-quality sensing |
| NEO-6M GPS | Location tracking |
| SIM800L | Cellular communication |
| TP4056 | Battery charging |
| 3.7V LiPo Battery | Power supply |

## System Architecture

The planned system follows this data flow:

```text
Health & Motion Sensors
          ↓
    ESP32 Controller
          ↓
 Communication Module
          ↓
    FastAPI Backend
          ↓
  PostgreSQL Database
          ↓
  ┌───────────────┐
  ↓               ↓
Flutter App    React Web App
```

## Project Structure

```text
PawSense/
│
├── Flutter Mobile Application
│   ├── android/
│   ├── assets/
│   ├── ios/
│   ├── lib/
│   ├── linux/
│   ├── macos/
│   ├── test/
│   ├── web/
│   └── windows/
│
├── backend/
│   ├── core/
│   ├── database/
│   ├── models/
│   ├── routers/
│   ├── schemas/
│   ├── main.py
│   └── requirements.txt
│
└── README.md
```

##  Development Status

| Project Component | Status |
|---|---|
| Flutter Mobile Application | Initial development completed |
| Backend Development | Initial structure completed |
| PostgreSQL Database | Initial schema created |
| ESP32 Programming | In progress |
| Sensor Integration | In progress |
| React Web Application | In development |
| Live Data Integration | Pending |

## Project Team

1. Payal Patil
2. Samiksha Patil
3. Aqsa Pathan

## Project Guide
Mr. Ganesh B. Koravi

## Project Vision

To develop an intelligent and accessible pet-monitoring solution that supports pet owners in understanding their dog's health, activity, location, and overall well-being.



**Project Name:** PawSense: AI Dog Collar

**Project Domain:** Internet of Things (IoT), Artificial Intelligence, Mobile Application Development, and Pet Technology
