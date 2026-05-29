# 🖥️ G.One Admin Dashboard — Flutter

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-6DB33F?style=for-the-badge&logo=spring-boot&logoColor=white)

**The admin-facing Flutter dashboard for G.One waste management platform**

</div>

---

## 📌 Overview

The G.One Admin Dashboard is a separate Flutter application for administrators to manage the entire waste management system. Admins can view and action citizen reports, manage users and their points, oversee pickup requests, assign drivers, and publish training content — all in real time, synced with the same backend as the citizen app.

---

## ✨ Features

### 📋 Reports Management
- View all citizen-submitted reports in real time
- Filter by status: Pending / In-Progress / Resolved
- Open report → view photo, description, GPS location
- Assign worker/team to a report
- Set priority: Low / Medium / High
- Update status → system automatically awards points to citizen

### 👥 User Management
- View all registered citizen users
- Check individual profile: points, level, streak
- View full report and pickup history per user
- Enable or disable user accounts
- Manually adjust user points if needed

### 🚛 Pickups & Route Management
- View all citizen pickup requests
- Filter by area, date, or status
- Assign driver and collection vehicle
- Define pickup collection route
- Update pickup status: Assigned → In-Progress → Completed

### 🎓 Training Module Management
- View all existing training modules
- Upload new video modules with title and description
- Publish or unpublish modules (controls citizen visibility)
- Track completion percentage per module

### 📊 Overview / Home Screen
- Total reports count
- Total pickup requests
- Total registered users
- Total points distributed across all users

---

## 🏗️ Architecture

```
lib/
├── services/
│   └── admin_api_service.dart   # All admin HTTP calls with JWT headers
├── pages/
│   ├── admin_login_page.dart
│   ├── admin_home_page.dart
│   ├── reports_page.dart
│   ├── users_page.dart
│   ├── pickups_page.dart
│   └── training_page.dart
└── main.dart
```

---

## 🔐 Authentication

- Admin logs in via the same `/api/auth/login` endpoint
- JWT token stored in memory, attached to every request
- Admin-only endpoints (`/api/admin/**`) protected by `ROLE_ADMIN` on backend

---

## ⚙️ Tech Stack

- Flutter 3.x / Dart
- Provider state management
- `http` — REST API calls with JWT Bearer token
- Material Design UI components

---

## 🚀 Running Locally

**Prerequisites:** Flutter SDK, Android Studio or VS Code

```bash
# Clone the repo
git clone https://github.com/GOne-App/gone-admin
cd gone-admin

# Install dependencies
flutter pub get

# Update baseUrl in lib/services/admin_api_service.dart
# Android emulator:  http://10.0.2.2:8080/api
# Physical device:   http://<YOUR_PC_IP>:8080/api
# Web/Chrome:        http://localhost:8080/api

# Run
flutter run
```

> Make sure the [backend](../gone-backend) is running before starting the dashboard.

---

## 🔗 Related Repositories

- [gone-backend](../gone-backend) — Spring Boot REST API
- [gone-citizen](../gone-citizen) — Citizen Flutter app
