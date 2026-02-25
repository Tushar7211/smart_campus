# 🏛️ Smart Campus Management System

A production-grade, simulation-ready campus intelligence platform built for college hackathons — demonstrating full-stack engineering with real-world IoT-readiness.

---

## 🎯 Problem Statement

Modern campuses waste significant energy and water due to:
- Lights and ACs left ON in empty rooms
- No centralized visibility into device and room status
- Manual, slow maintenance workflows
- No data-driven sustainability reporting

**Smart Campus** solves this by digitally modelling every room, device, and occupancy state — detecting inefficiencies in real-time, automating alerts, and guiding maintenance workflows.

---

## 🧱 Tech Stack

| Layer       | Technology                        |
|-------------|-----------------------------------|
| Backend     | PHP (REST-style APIs, JSON only)  |
| Database    | MySQL                             |
| Frontend    | HTML, CSS, JavaScript             |
| Server      | XAMPP                             |
| Auth        | PHP Sessions                      |
| Hardware    | Simulated                         |

---

## 📁 Project Structure

```
smart-campus/
├── api/
│   ├── rooms.php          # Room status + occupancy control
│   ├── devices.php        # Device toggle + status
│   ├── alerts.php         # Alert CRUD
│   ├── maintenance.php    # Ticket lifecycle
│   ├── complaints.php     # User-submitted complaints
│   ├── rules.php          # Rule evaluation engine
│   └── analytics.php      # Sustainability metrics
├── auth/
│   ├── login.php          # Session-based auth
│   ├── logout.php
│   └── me.php             # Current user info
├── config/
│   ├── db.php             # DB connection
│   └── session.php        # Auth helpers
├── frontend/
│   ├── login.html         # Unified login page
│   ├── style.css          # Shared design system
│   ├── admin/dashboard.html
│   ├── faculty/dashboard.html
│   └── student/dashboard.html
├── database/
│   └── schema.sql         # Full schema + seed data
└── README.md
```

---

## 👥 Role-Based Dashboards

### 🔴 Admin
- Full campus overview with live stats
- Room status board (all rooms)
- Device control panel — toggle any device ON/OFF
- Alerts management — view, resolve, filter
- Maintenance ticket workflow — assign, update status
- Complaints management
- Analytics: energy, CO₂, efficiency score

### 🟡 Faculty
- View only assigned rooms
- See device/occupancy status per room
- Report issues → creates complaint + maintenance ticket
- View and resolve campus complaints

### 🟢 Student
- Submit complaints (light, AC, fan, water, other)
- Track complaint status (Pending → Acknowledged → Resolved)
- Read-only campus status overview

---

## 🧩 Smart Features

### 1. Idle Room Detection
- If `occupancy = 0` AND any device is `ON` → room flagged as **Wastage**
- Computed live on every rooms API call
- Visually highlighted in red on all dashboards

### 2. Rule Engine (`api/rules.php`)
Evaluates all rooms on demand and auto-generates:
- `idle_wastage` — room empty but devices on
- `after_hours` — devices on past 8 PM with occupants
- `weekend_activity` — occupancy detected on Saturday/Sunday
- `energy_spike` — room consumed > 40 kWh in 24 hours

Each triggered rule auto-creates a maintenance ticket.

### 3. Time-Based Automation
- Rule engine uses `date('H')` and `date('N')` for working hours / weekend detection
- Designed to be triggered by a cron job in production

### 4. Auto Maintenance Tickets
- Rule engine results → maintenance record with `alert_id` FK
- Tickets progress: **Open → In Progress → Resolved**

### 5. Device Toggle Simulation
- Admin can toggle any device ON/OFF via toggle switch
- Room health status recalculates instantly
- Usage log entry created on each toggle

### 6. Sustainability Metrics
- Energy consumed (kWh, 7-day)
- Estimated energy saved (30% baseline)
- CO₂ avoided (0.82 kg/kWh grid factor)
- Efficiency score (% healthy rooms)

---

## 🗄️ Database Schema

| Table         | Purpose                                  |
|---------------|------------------------------------------|
| `users`       | Auth + roles (admin/faculty/student)     |
| `rooms`       | Room metadata, occupancy, health status  |
| `devices`     | Device type, status, power draw per room |
| `usage_logs`  | Time-series energy & water consumption   |
| `alerts`      | System-generated + manual alerts         |
| `maintenance` | Ticket lifecycle with FK to alerts       |
| `complaints`  | User-submitted issues                    |

---

## ▶️ Installation & Running

### Prerequisites
- XAMPP or WAMP installed
- PHP 7.4+, MySQL 5.7+

### Steps

```bash
1. Copy project to: C:\xampp\htdocs\smart-campus\
2. Start Apache + MySQL in XAMPP Control Panel
3. Open: http://localhost/phpmyadmin
4. Run: smart-campus/database/schema.sql
5. Open: http://localhost/smart-campus/frontend/login.html
```

### Demo Credentials (password: `password`)
| Role    | Email                  |
|---------|------------------------|
| Admin   | admin@campus.edu       |
| Faculty | faculty@campus.edu     |
| Student | student@campus.edu     |

---

## 🎬 Demo Flow (for judges)

1. **Login as Admin** → Overview shows alerts, wastage rooms, efficiency score
2. Go to **Rooms** → CS Lab 101 shown in red (Wastage: devices ON, zero occupancy)
3. Go to **Devices** → Toggle CS Lab 101's AC OFF → room health updates to Normal
4. Go to **Alerts** → See 4 pre-seeded alerts with severities
5. Click **Run Rule Engine** → System evaluates all rooms and generates new alerts
6. Go to **Maintenance** → Auto-generated tickets from rule engine visible
7. **Login as Faculty** → Only assigned rooms shown, no global access
8. Faculty uses **Report Issue** → Complaint + ticket created instantly
9. **Login as Student** → Submit complaint, track status in My Complaints

---

## 🌐 Real-World / IoT Deployment Mapping

| Simulation Component     | Production Equivalent               |
|--------------------------|-------------------------------------|
| Manual occupancy toggle  | PIR motion sensors / BLE beacons    |
| Device toggle button     | Smart relays / MQTT actuators        |
| Rule engine (manual run) | Cron job / event-driven trigger      |
| Simulated usage logs     | Smart meters pushing to API          |
| Session-based auth       | JWT + OAuth2 for mobile apps         |
| Localhost MySQL          | Cloud RDS / managed database         |

The API layer is intentionally kept thin and RESTful — plugging in real IoT data requires only adding sensor endpoints that POST to `usage_logs`.

---

## Some Highlights

- **Modular**: Each feature is independently deployable
- **Role-isolated**: Role checks enforced server-side, not just UI
- **Production-ready architecture**: No hardcoded frontend values, all data from APIs
- **Decision-making focus**: System doesn't just collect data — it interprets, alerts, and acts
- **Sustainability-first**: Every metric ties back to real-world impact (CO₂, kWh saved)

---


