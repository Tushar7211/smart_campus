-- Smart Campus Management System
-- schema.sql

CREATE DATABASE IF NOT EXISTS smart_campus;
USE smart_campus;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin','faculty','student') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    building VARCHAR(100) DEFAULT 'Main Block',
    floor INT DEFAULT 1,
    capacity INT DEFAULT 30,
    occupancy INT DEFAULT 0,
    health_status ENUM('Normal','Wastage','Alert') DEFAULT 'Normal',
    assigned_faculty_id INT DEFAULT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE devices (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    type ENUM('light','ac','fan','water_point') NOT NULL,
    status ENUM('ON','OFF') DEFAULT 'OFF',
    power_watts INT DEFAULT 0,
    last_toggled TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE
);

CREATE TABLE usage_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    device_id INT DEFAULT NULL,
    energy_kwh DECIMAL(10,4) DEFAULT 0,
    water_liters DECIMAL(10,2) DEFAULT 0,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
    FOREIGN KEY (device_id) REFERENCES devices(id) ON DELETE SET NULL
);

CREATE TABLE alerts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT DEFAULT NULL,
    message TEXT NOT NULL,
    severity ENUM('low','medium','high','critical') DEFAULT 'medium',
    type VARCHAR(50) DEFAULT 'general',
    is_resolved TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE SET NULL
);

CREATE TABLE maintenance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT DEFAULT NULL,
    device_id INT DEFAULT NULL,
    issue TEXT NOT NULL,
    reported_by INT DEFAULT NULL,
    assigned_to INT DEFAULT NULL,
    status ENUM('Open','In Progress','Resolved') DEFAULT 'Open',
    priority ENUM('Low','Medium','High') DEFAULT 'Medium',
    alert_id INT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE SET NULL,
    FOREIGN KEY (reported_by) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (assigned_to) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE complaints (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT DEFAULT NULL,
    reported_by INT NOT NULL,
    description TEXT NOT NULL,
    status ENUM('Pending','Acknowledged','Resolved') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE SET NULL,
    FOREIGN KEY (reported_by) REFERENCES users(id) ON DELETE CASCADE
);

-- SEED DATA (password for all: password123)
INSERT INTO users (name, email, password, role) VALUES
('Admin User',    'admin@campus.edu',    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin'),
('Dr. Priya Rao', 'faculty@campus.edu',  '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'faculty'),
('Rahul Kumar',   'student@campus.edu',  '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student'),
('Dr. Arjun Nair','faculty2@campus.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'faculty');

INSERT INTO rooms (name, building, floor, capacity, occupancy, health_status, assigned_faculty_id) VALUES
('CS Lab 101',      'Tech Block',    1, 40, 0,  'Wastage', 2),
('Lecture Hall A',  'Main Block',    1, 80, 25, 'Normal',  2),
('Physics Lab 201', 'Science Block', 2, 30, 0,  'Normal',  3),
('Seminar Room B',  'Admin Block',   2, 50, 0,  'Alert',   NULL),
('Library Reading', 'Library',       1, 60, 12, 'Normal',  NULL),
('Server Room',     'Tech Block',    0, 5,  2,  'Normal',  NULL);

INSERT INTO devices (room_id, type, status, power_watts) VALUES
(1,'light','ON',120),(1,'ac','ON',1500),(1,'fan','OFF',75),
(2,'light','ON',200),(2,'ac','ON',2000),(2,'fan','ON',150),
(3,'light','OFF',120),(3,'ac','OFF',1200),(3,'fan','OFF',75),(3,'water_point','ON',0),
(4,'light','ON',200),(4,'ac','ON',1800),(4,'fan','ON',150),
(5,'light','ON',150),(5,'ac','ON',1200),(5,'fan','ON',100),
(6,'ac','ON',3000),(6,'light','ON',60);

INSERT INTO usage_logs (room_id, device_id, energy_kwh, water_liters, logged_at) VALUES
(1,1,2.40,0,NOW()-INTERVAL 1 DAY),(1,2,36.00,0,NOW()-INTERVAL 1 DAY),
(2,4,4.80,0,NOW()-INTERVAL 1 DAY),(2,5,48.00,0,NOW()-INTERVAL 1 DAY),
(3,10,0,120,NOW()-INTERVAL 1 DAY),
(4,11,4.80,0,NOW()-INTERVAL 2 DAY),(4,12,43.20,0,NOW()-INTERVAL 2 DAY),
(1,1,2.40,0,NOW()-INTERVAL 2 DAY),(1,2,36.00,0,NOW()-INTERVAL 2 DAY),
(5,14,3.60,0,NOW()-INTERVAL 1 DAY),(6,16,72.00,0,NOW()-INTERVAL 1 DAY);

INSERT INTO alerts (room_id, message, severity, type, is_resolved) VALUES
(1,'CS Lab 101: Devices ON with zero occupancy — energy wastage detected.','high','idle_wastage',0),
(4,'Seminar Room B: Activity detected outside working hours (after 8 PM).','medium','after_hours',0),
(4,'Seminar Room B: Abnormal energy spike — 43 kWh in single session.','critical','energy_spike',0),
(1,'CS Lab 101: AC running for 8+ hours with no occupancy.','high','idle_wastage',0);

INSERT INTO maintenance (room_id, device_id, issue, reported_by, assigned_to, status, priority, alert_id) VALUES
(1,2,'AC auto-shutoff sensor malfunction — device stays ON despite no occupancy.',1,NULL,'Open','High',1),
(4,12,'AC unit making unusual noise — suspected refrigerant leak.',1,NULL,'In Progress','High',3),
(3,10,'Water point dripping — needs valve inspection.',2,NULL,'Open','Medium',NULL);

INSERT INTO complaints (room_id, reported_by, description, status) VALUES
(1,3,'Lights in CS Lab 101 flicker frequently during evening sessions.','Pending'),
(2,3,'AC in Lecture Hall A is too cold — no way to adjust.','Acknowledged');
