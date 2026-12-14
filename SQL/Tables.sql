-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Server version:               8.4.3 - MySQL Community Server - GPL
-- Server OS:                    Win64
-- HeidiSQL Version:             12.8.0.6908
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Dumping database structure for dinklage_db
CREATE DATABASE IF NOT EXISTS `dinklage_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `dinklage_db`;

-- Dumping structure for table dinklage_db.audit_logs
CREATE TABLE IF NOT EXISTS `audit_logs` (
  `id` int NOT NULL AUTO_INCREMENT,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `user_email` varchar(100) NOT NULL,
  `action` varchar(255) NOT NULL,
  `category` enum('Login','Booking','Edit','Delete','Security') NOT NULL,
  `result` enum('SUCCESS','FAILED') NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table dinklage_db.audit_logs: ~0 rows (approximately)
INSERT INTO `audit_logs` (`id`, `created_at`, `user_email`, `action`, `category`, `result`) VALUES
	(1, '2026-12-14 19:50:09', 'admin@dinklage.test', 'Created new account', 'Login', 'SUCCESS'),
	(2, '2026-12-14 19:50:21', 'staff@dinklage.test', 'Created new account', 'Login', 'SUCCESS'),
	(3, '2026-12-14 19:50:31', 'player@dinklage.test', 'Created new account', 'Login', 'SUCCESS');

-- Dumping structure for table dinklage_db.courts
CREATE TABLE IF NOT EXISTS `courts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `court_name` varchar(100) NOT NULL,
  `hourly_rate` decimal(10,2) NOT NULL DEFAULT '250.00',
  `status` enum('Available','Maintenance') NOT NULL DEFAULT 'Available',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table dinklage_db.courts: ~3 rows (approximately)
INSERT INTO `courts` (`id`, `court_name`, `hourly_rate`, `status`) VALUES
	(1, 'Court 1 - Indoor', 250.00, 'Available'),
	(2, 'Court 2 - Indoor', 250.00, 'Available'),
	(3, 'Court 3 - Indoor', 250.00, 'Available');

-- Dumping structure for table dinklage_db.intrusion_alerts
CREATE TABLE IF NOT EXISTS `intrusion_alerts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `target_email` varchar(100) NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `attempt_count` int NOT NULL,
  `description` varchar(255) NOT NULL,
  `status` enum('Active','Resolved') NOT NULL DEFAULT 'Active',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table dinklage_db.intrusion_alerts: ~0 rows (approximately)

-- Dumping structure for table dinklage_db.reservations
CREATE TABLE IF NOT EXISTS `reservations` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `court_id` int NOT NULL,
  `booking_date` date NOT NULL,
  `time_slot` varchar(50) NOT NULL,
  `contact_encrypted` text NOT NULL,
  `notes_encrypted` text,
  `status` enum('Confirmed','Cancelled') NOT NULL DEFAULT 'Confirmed',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `court_id` (`court_id`),
  CONSTRAINT `reservations_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `reservations_ibfk_2` FOREIGN KEY (`court_id`) REFERENCES `courts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table dinklage_db.reservations: ~0 rows (approximately)

-- Dumping structure for table dinklage_db.roles
CREATE TABLE IF NOT EXISTS `roles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `role_type` varchar(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `role_type` (`role_type`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table dinklage_db.roles: ~3 rows (approximately)
INSERT INTO `roles` (`id`, `role_type`) VALUES
	(1, 'Admin'),
	(3, 'Player'),
	(2, 'Staff');

-- Dumping structure for table dinklage_db.users
CREATE TABLE IF NOT EXISTS `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role_id` int NOT NULL,
  `failed_attempts` int DEFAULT '0',
  `locked_until` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `role_id` (`role_id`),
  CONSTRAINT `users_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Dumping data for table dinklage_db.users: ~0 rows (approximately)
INSERT INTO `users` (`id`, `full_name`, `email`, `password_hash`, `role_id`, `failed_attempts`, `locked_until`, `created_at`) VALUES
	(1, 'admin dinklage', 'admin@dinklage.test', '$2y$10$3QWHDQ6cf5z2gUKDOcPukuneXmHUJW2Gvvasr5EO/h72dexYtTrH2', 1, 0, NULL, '2026-12-14 19:50:09'),
	(2, 'Staff Dinklage', 'staff@dinklage.test', '$2y$10$BqVG.fRdUCAz9xF8MgMG4uUW1I.Ew5iSd9lJuWJb.Dsyl.UhODUVu', 2, 0, NULL, '2026-12-14 19:50:21'),
	(3, 'player dinklage', 'player@dinklage.test', '$2y$10$uUtBJrScsDSYI9IEbX3wLuiA39VpA/csB9ib0h/YZppOe8edye3U.', 3, 0, NULL, '2026-12-14 19:50:31');

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
