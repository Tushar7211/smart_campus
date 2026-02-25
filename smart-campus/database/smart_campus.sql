-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Feb 25, 2026 at 01:52 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `smart_campus`
--

-- --------------------------------------------------------

--
-- Table structure for table `alerts`
--

CREATE TABLE `alerts` (
  `id` int(11) NOT NULL,
  `room_id` int(11) DEFAULT NULL,
  `message` text NOT NULL,
  `severity` enum('low','medium','high','critical') DEFAULT 'medium',
  `type` varchar(50) DEFAULT 'general',
  `is_resolved` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `alerts`
--

INSERT INTO `alerts` (`id`, `room_id`, `message`, `severity`, `type`, `is_resolved`, `created_at`) VALUES
(1, 1, 'CS Lab 101: Devices ON with zero occupancy — energy wastage detected.', 'high', 'idle_wastage', 0, '2026-02-25 11:44:12'),
(2, 4, 'Seminar Room B: Activity detected outside working hours (after 8 PM).', 'medium', 'after_hours', 0, '2026-02-25 11:44:12'),
(3, 4, 'Seminar Room B: Abnormal energy spike — 43 kWh in single session.', 'critical', 'energy_spike', 0, '2026-02-25 11:44:12'),
(4, 1, 'CS Lab 101: AC running for 8+ hours with no occupancy.', 'high', 'idle_wastage', 0, '2026-02-25 11:44:12');

-- --------------------------------------------------------

--
-- Table structure for table `complaints`
--

CREATE TABLE `complaints` (
  `id` int(11) NOT NULL,
  `room_id` int(11) DEFAULT NULL,
  `reported_by` int(11) NOT NULL,
  `description` text NOT NULL,
  `media_path` varchar(255) DEFAULT NULL,
  `document_path` varchar(255) DEFAULT NULL,
  `reminder_count` int(11) DEFAULT 0,
  `reminder_sent_at` datetime DEFAULT NULL,
  `status` enum('Pending','Acknowledged','Resolved') DEFAULT 'Pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `complaints`
--

INSERT INTO `complaints` (`id`, `room_id`, `reported_by`, `description`, `media_path`, `document_path`, `reminder_count`, `reminder_sent_at`, `status`, `created_at`) VALUES
(1, 1, 3, 'Light not working: Lights in CS Lab 101 flicker frequently during evening sessions.', NULL, NULL, 0, NULL, 'Resolved', '2026-02-25 11:44:12'),
(2, 2, 3, 'AC issue: AC in Lecture Hall A is too cold — no way to adjust.', NULL, NULL, 0, NULL, 'Acknowledged', '2026-02-25 11:44:12'),
(3, 1, 3, 'AC issue: water leaking', 'uploads/media_3_1772019933.jpg', NULL, 0, NULL, 'Pending', '2026-02-25 11:45:33'),
(4, NULL, 3, 'Light not working: ac water leak', 'uploads/media_3_1772020114.jpg', 'uploads/doc_3_1772020114.pdf', 0, NULL, 'Pending', '2026-02-25 11:48:34'),
(5, 6, 3, 'Fan not working: no rotation', 'uploads/media_3_1772020919.jpg', 'uploads/doc_3_1772020919.pdf', 1, '2026-02-25 17:35:24', 'Pending', '2026-02-25 12:01:59'),
(6, 1, 3, 'AC issue: no cooling', 'uploads/media_3_1772023952.jpeg', NULL, 0, NULL, 'Pending', '2026-02-25 12:52:32');

-- --------------------------------------------------------

--
-- Table structure for table `devices`
--

CREATE TABLE `devices` (
  `id` int(11) NOT NULL,
  `room_id` int(11) NOT NULL,
  `type` enum('light','ac','fan','water_point') NOT NULL,
  `status` enum('ON','OFF') DEFAULT 'OFF',
  `power_watts` int(11) DEFAULT 0,
  `last_toggled` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `scheduled_off` datetime DEFAULT NULL,
  `scheduled_on` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `devices`
--

INSERT INTO `devices` (`id`, `room_id`, `type`, `status`, `power_watts`, `last_toggled`, `scheduled_off`, `scheduled_on`) VALUES
(1, 1, 'light', 'ON', 120, '2026-02-25 11:44:12', NULL, NULL),
(2, 1, 'ac', 'ON', 1500, '2026-02-25 11:44:12', NULL, NULL),
(3, 1, 'fan', 'OFF', 75, '2026-02-25 11:44:12', NULL, NULL),
(4, 2, 'light', 'ON', 200, '2026-02-25 11:44:12', NULL, NULL),
(5, 2, 'ac', 'ON', 2000, '2026-02-25 11:44:12', NULL, NULL),
(6, 2, 'fan', 'ON', 150, '2026-02-25 11:44:12', NULL, NULL),
(7, 3, 'light', 'OFF', 120, '2026-02-25 11:44:12', NULL, NULL),
(8, 3, 'ac', 'OFF', 1200, '2026-02-25 11:44:12', NULL, NULL),
(9, 3, 'fan', 'OFF', 75, '2026-02-25 11:44:12', NULL, NULL),
(10, 3, 'water_point', 'ON', 0, '2026-02-25 11:44:12', NULL, NULL),
(11, 4, 'light', 'ON', 200, '2026-02-25 11:44:12', NULL, NULL),
(12, 4, 'ac', 'ON', 1800, '2026-02-25 11:44:12', NULL, NULL),
(13, 4, 'fan', 'ON', 150, '2026-02-25 11:44:12', NULL, NULL),
(14, 5, 'light', 'ON', 150, '2026-02-25 11:44:12', NULL, NULL),
(15, 5, 'ac', 'ON', 1200, '2026-02-25 11:44:12', NULL, NULL),
(16, 5, 'fan', 'ON', 100, '2026-02-25 11:44:12', NULL, NULL),
(17, 6, 'ac', 'ON', 3000, '2026-02-25 11:44:12', NULL, NULL),
(18, 6, 'light', 'ON', 60, '2026-02-25 11:44:12', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `maintenance`
--

CREATE TABLE `maintenance` (
  `id` int(11) NOT NULL,
  `room_id` int(11) DEFAULT NULL,
  `device_id` int(11) DEFAULT NULL,
  `issue` text NOT NULL,
  `reported_by` int(11) DEFAULT NULL,
  `assigned_to` int(11) DEFAULT NULL,
  `status` enum('Open','In Progress','Resolved') DEFAULT 'Open',
  `priority` enum('Low','Medium','High') DEFAULT 'Medium',
  `alert_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `maintenance`
--

INSERT INTO `maintenance` (`id`, `room_id`, `device_id`, `issue`, `reported_by`, `assigned_to`, `status`, `priority`, `alert_id`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 'AC auto-shutoff sensor malfunction — device stays ON despite no occupancy.', 1, NULL, 'Open', 'High', 1, '2026-02-25 11:44:12', '2026-02-25 11:44:12'),
(2, 4, 12, 'AC unit making unusual noise — suspected refrigerant leak.', 1, NULL, 'In Progress', 'High', 3, '2026-02-25 11:44:12', '2026-02-25 11:44:12'),
(3, 3, 10, 'Water point dripping — needs valve inspection.', 2, NULL, 'Open', 'Medium', NULL, '2026-02-25 11:44:12', '2026-02-25 11:44:12');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `complaint_id` int(11) DEFAULT NULL,
  `message` text NOT NULL,
  `type` enum('resolved','reminder','general') DEFAULT 'general',
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `complaint_id`, `message`, `type`, `is_read`, `created_at`) VALUES
(1, 3, 2, 'Your complaint #2 has been resolved: \"AC issue: AC in Lecture Hall A is too cold — no way to adjust.\"', 'resolved', 0, '2026-02-25 11:44:12'),
(2, 3, 1, 'Your complaint #1 has been resolved: \"Light not working: Lights in CS Lab 101 flicker frequently d...\"', 'resolved', 0, '2026-02-25 11:51:39'),
(3, 1, 5, 'Reminder: Complaint #5 is still unresolved - \"Fan not working: no rotation\"', 'reminder', 0, '2026-02-25 12:05:24');

-- --------------------------------------------------------

--
-- Table structure for table `rooms`
--

CREATE TABLE `rooms` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `building` varchar(100) DEFAULT 'Main Block',
  `floor` int(11) DEFAULT 1,
  `capacity` int(11) DEFAULT 30,
  `occupancy` int(11) DEFAULT 0,
  `health_status` enum('Normal','Wastage','Alert') DEFAULT 'Normal',
  `assigned_faculty_id` int(11) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rooms`
--

INSERT INTO `rooms` (`id`, `name`, `building`, `floor`, `capacity`, `occupancy`, `health_status`, `assigned_faculty_id`, `updated_at`) VALUES
(1, 'CS Lab 101', 'Tech Block', 1, 40, 0, 'Wastage', 2, '2026-02-25 11:44:12'),
(2, 'Lecture Hall A', 'Main Block', 1, 80, 25, 'Normal', 2, '2026-02-25 11:44:12'),
(3, 'Physics Lab 201', 'Science Block', 2, 30, 0, 'Normal', 3, '2026-02-25 11:44:12'),
(4, 'Seminar Room B', 'Admin Block', 2, 50, 0, 'Alert', NULL, '2026-02-25 11:44:12'),
(5, 'Library Reading', 'Library', 1, 60, 12, 'Normal', NULL, '2026-02-25 11:44:12'),
(6, 'Server Room', 'Tech Block', 0, 5, 2, 'Normal', NULL, '2026-02-25 11:44:12');

-- --------------------------------------------------------

--
-- Table structure for table `usage_logs`
--

CREATE TABLE `usage_logs` (
  `id` int(11) NOT NULL,
  `room_id` int(11) NOT NULL,
  `device_id` int(11) DEFAULT NULL,
  `energy_kwh` decimal(10,4) DEFAULT 0.0000,
  `water_liters` decimal(10,2) DEFAULT 0.00,
  `logged_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `usage_logs`
--

INSERT INTO `usage_logs` (`id`, `room_id`, `device_id`, `energy_kwh`, `water_liters`, `logged_at`) VALUES
(1, 1, 1, 2.4000, 0.00, '2026-02-24 11:44:12'),
(2, 1, 2, 36.0000, 0.00, '2026-02-24 11:44:12'),
(3, 2, 4, 4.8000, 0.00, '2026-02-24 11:44:12'),
(4, 2, 5, 48.0000, 0.00, '2026-02-24 11:44:12'),
(5, 3, 10, 0.0000, 120.00, '2026-02-24 11:44:12'),
(6, 4, 11, 4.8000, 0.00, '2026-02-23 11:44:12'),
(7, 4, 12, 43.2000, 0.00, '2026-02-23 11:44:12'),
(8, 1, 1, 2.4000, 0.00, '2026-02-23 11:44:12'),
(9, 1, 2, 36.0000, 0.00, '2026-02-23 11:44:12'),
(10, 5, 14, 3.6000, 0.00, '2026-02-24 11:44:12'),
(11, 6, 16, 72.0000, 0.00, '2026-02-24 11:44:12');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('admin','faculty','student') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password`, `role`, `created_at`) VALUES
(1, 'Admin User', 'admin@campus.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', '2026-02-25 11:44:12'),
(2, 'Dr. Priya Rao', 'faculty@campus.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'faculty', '2026-02-25 11:44:12'),
(3, 'Rahul Kumar', 'student@campus.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student', '2026-02-25 11:44:12'),
(4, 'Dr. Arjun Nair', 'faculty2@campus.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'faculty', '2026-02-25 11:44:12');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `alerts`
--
ALTER TABLE `alerts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `room_id` (`room_id`);

--
-- Indexes for table `complaints`
--
ALTER TABLE `complaints`
  ADD PRIMARY KEY (`id`),
  ADD KEY `room_id` (`room_id`),
  ADD KEY `reported_by` (`reported_by`);

--
-- Indexes for table `devices`
--
ALTER TABLE `devices`
  ADD PRIMARY KEY (`id`),
  ADD KEY `room_id` (`room_id`);

--
-- Indexes for table `maintenance`
--
ALTER TABLE `maintenance`
  ADD PRIMARY KEY (`id`),
  ADD KEY `room_id` (`room_id`),
  ADD KEY `reported_by` (`reported_by`),
  ADD KEY `assigned_to` (`assigned_to`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `complaint_id` (`complaint_id`);

--
-- Indexes for table `rooms`
--
ALTER TABLE `rooms`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `usage_logs`
--
ALTER TABLE `usage_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `room_id` (`room_id`),
  ADD KEY `device_id` (`device_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `alerts`
--
ALTER TABLE `alerts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `complaints`
--
ALTER TABLE `complaints`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `devices`
--
ALTER TABLE `devices`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `maintenance`
--
ALTER TABLE `maintenance`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `rooms`
--
ALTER TABLE `rooms`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `usage_logs`
--
ALTER TABLE `usage_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `alerts`
--
ALTER TABLE `alerts`
  ADD CONSTRAINT `alerts_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `complaints`
--
ALTER TABLE `complaints`
  ADD CONSTRAINT `complaints_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `complaints_ibfk_2` FOREIGN KEY (`reported_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `devices`
--
ALTER TABLE `devices`
  ADD CONSTRAINT `devices_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `maintenance`
--
ALTER TABLE `maintenance`
  ADD CONSTRAINT `maintenance_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `maintenance_ibfk_2` FOREIGN KEY (`reported_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `maintenance_ibfk_3` FOREIGN KEY (`assigned_to`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notifications_ibfk_2` FOREIGN KEY (`complaint_id`) REFERENCES `complaints` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `usage_logs`
--
ALTER TABLE `usage_logs`
  ADD CONSTRAINT `usage_logs_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `usage_logs_ibfk_2` FOREIGN KEY (`device_id`) REFERENCES `devices` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
