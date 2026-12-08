-- ====================================================================
-- BLACKSTONE BARBERSHOP - DATABASE RELATIONAL SCHEMA (MySQL 8.0+)
-- Platform D2C Booking & On-Demand Home Service Barbershop
-- ====================================================================

CREATE DATABASE IF NOT EXISTS `blackstone_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `blackstone_db`;

-- Set foreign key checks
SET FOREIGN_KEY_CHECKS = 0;

-- 1. USERS TABLE (Pelanggan & Tukang Cukur)
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `full_name` VARCHAR(150) NOT NULL,
    `email` VARCHAR(150) UNIQUE,
    `phone_number` VARCHAR(30) UNIQUE NOT NULL,
    `password_hash` VARCHAR(255) NOT NULL,
    `role` ENUM('ROLE_CUSTOMER', 'ROLE_BARBER', 'ROLE_ADMIN') DEFAULT 'ROLE_CUSTOMER',
    `profile_image_url` VARCHAR(500),
    `membership_tier` VARCHAR(30) DEFAULT 'REGULAR',
    `fcm_token` VARCHAR(255),
    `is_active` BOOLEAN DEFAULT TRUE,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_users_phone` (`phone_number`),
    INDEX `idx_users_role` (`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. BARBERS DETAIL TABLE
DROP TABLE IF EXISTS `barbers`;
CREATE TABLE `barbers` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT NOT NULL UNIQUE,
    `title` VARCHAR(100) DEFAULT 'Senior Stylist',
    `experience_years` INT DEFAULT 5,
    `rating` DECIMAL(3, 2) DEFAULT 5.00,
    `total_reviews` INT DEFAULT 0,
    `total_jobs_completed` INT DEFAULT 0,
    `is_online` BOOLEAN DEFAULT TRUE,
    `is_home_service_ready` BOOLEAN DEFAULT TRUE,
    `transport_fee_base` DECIMAL(12, 2) DEFAULT 25000.00,
    `current_latitude` DECIMAL(10, 8),
    `current_longitude` DECIMAL(11, 8),
    `last_location_updated_at` TIMESTAMP NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    INDEX `idx_barber_location` (`current_latitude`, `current_longitude`),
    INDEX `idx_barber_online` (`is_online`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. SERVICES TABLE (Katalog Layanan Barbershop)
DROP TABLE IF EXISTS `services`;
CREATE TABLE `services` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `description` TEXT,
    `category` ENUM('HAIRCUT', 'SHAVING', 'COLORING', 'TREATMENT', 'PACKAGE') DEFAULT 'HAIRCUT',
    `price` DECIMAL(12, 2) NOT NULL,
    `estimated_duration_minutes` INT NOT NULL DEFAULT 45,
    `is_home_service_available` BOOLEAN DEFAULT TRUE,
    `icon_url` VARCHAR(255),
    `is_active` BOOLEAN DEFAULT TRUE,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_service_cat` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. BARBER SCHEDULE SLOTS (Manajemen Slot Waktu & Jadwal Barber)
DROP TABLE IF EXISTS `barber_schedules`;
CREATE TABLE `barber_schedules` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `barber_id` BIGINT NOT NULL,
    `schedule_date` DATE NOT NULL,
    `start_time` TIME NOT NULL,
    `end_time` TIME NOT NULL,
    `service_type` ENUM('HOME_SERVICE', 'IN_STORE', 'BOTH') DEFAULT 'BOTH',
    `status` ENUM('AVAILABLE', 'BOOKED', 'BLOCKED', 'REST') DEFAULT 'AVAILABLE',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`barber_id`) REFERENCES `barbers`(`id`) ON DELETE CASCADE,
    UNIQUE KEY `unique_barber_slot` (`barber_id`, `schedule_date`, `start_time`),
    INDEX `idx_schedule_date` (`schedule_date`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. ORDERS TABLE (Pemesanan Layanan Home Service / In-Store)
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `order_code` VARCHAR(50) UNIQUE NOT NULL,
    `customer_id` BIGINT NOT NULL,
    `barber_id` BIGINT NOT NULL,
    `service_type` ENUM('HOME_SERVICE', 'IN_STORE') DEFAULT 'HOME_SERVICE',
    `booking_date` DATE NOT NULL,
    `booking_time` TIME NOT NULL,
    
    -- Alamat dan Geolocation Antar
    `delivery_address_title` VARCHAR(150),
    `delivery_address_details` TEXT,
    `delivery_latitude` DECIMAL(10, 8),
    `delivery_longitude` DECIMAL(11, 8),
    
    -- AI Style Recommendation
    `ai_detected_face_shape` VARCHAR(50),
    `ai_selected_style_name` VARCHAR(100),
    `ai_match_percentage` INT DEFAULT 0,
    `ai_style_notes` TEXT,
    
    -- Rincian Biaya
    `service_subtotal` DECIMAL(12, 2) NOT NULL,
    `transport_fee` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    `platform_fee` DECIMAL(12, 2) NOT NULL DEFAULT 2000.00,
    `total_amount` DECIMAL(12, 2) NOT NULL,
    
    -- Status Pemesanan & Pembayaran
    `order_status` ENUM(
        'PENDING_PAYMENT',
        'PAID',
        'BARBER_ASSIGNED',
        'ON_THE_WAY',
        'ARRIVED',
        'IN_PROGRESS',
        'COMPLETED',
        'CANCELLED'
    ) DEFAULT 'PENDING_PAYMENT',
    `payment_method` ENUM('QRIS', 'BANK_TRANSFER_VA', 'EWALLET', 'CASH', 'COD') DEFAULT 'QRIS',
    `payment_status` ENUM('UNPAID', 'PAID', 'EXPIRED', 'FAILED', 'REFUNDED') DEFAULT 'UNPAID',
    `payment_reference` VARCHAR(100),
    `qris_url` TEXT,
    `virtual_account_number` VARCHAR(50),
    
    -- Navigasi & Live Tracking Data
    `travel_distance_km` DECIMAL(5, 2) DEFAULT 0.00,
    `travel_duration_minutes` INT DEFAULT 0,
    `navigation_started_at` TIMESTAMP NULL,
    `arrived_at` TIMESTAMP NULL,
    `completed_at` TIMESTAMP NULL,
    
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`customer_id`) REFERENCES `users`(`id`),
    FOREIGN KEY (`barber_id`) REFERENCES `barbers`(`id`),
    INDEX `idx_order_status` (`order_status`),
    INDEX `idx_order_date` (`booking_date`),
    INDEX `idx_orders_barber_status_created` (`barber_id`, `order_status`, `created_at`),
    INDEX `idx_orders_customer_status_created` (`customer_id`, `order_status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. ORDER ITEMS (Rincian Layanan per Pesanan)
DROP TABLE IF EXISTS `order_items`;
CREATE TABLE `order_items` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `order_id` BIGINT NOT NULL,
    `service_id` BIGINT NOT NULL,
    `service_name` VARCHAR(100) NOT NULL,
    `price` DECIMAL(12, 2) NOT NULL,
    `quantity` INT DEFAULT 1,
    `is_ai_recommended` BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`service_id`) REFERENCES `services`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. BARBER LIVE TRACKING LOGS (Perekaman Koordinat Setiap 10 Detik)
DROP TABLE IF EXISTS `barber_location_logs`;
CREATE TABLE `barber_location_logs` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `order_id` BIGINT NOT NULL,
    `barber_id` BIGINT NOT NULL,
    `latitude` DECIMAL(10, 8) NOT NULL,
    `longitude` DECIMAL(11, 8) NOT NULL,
    `heading` DECIMAL(5, 2) DEFAULT 0.0,
    `speed_kph` DECIMAL(5, 2) DEFAULT 0.0,
    `remaining_distance_meters` INT,
    `estimated_time_seconds` INT,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`barber_id`) REFERENCES `barbers`(`id`) ON DELETE CASCADE,
    INDEX `idx_tracking_order` (`order_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. BARBER WALLET & TRANSACTIONS (Dompet & Riwayat Pendapatan Barber)
DROP TABLE IF EXISTS `barber_wallets`;
CREATE TABLE `barber_wallets` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `barber_id` BIGINT NOT NULL UNIQUE,
    `balance` DECIMAL(14, 2) DEFAULT 0.00,
    `today_earnings` DECIMAL(12, 2) DEFAULT 0.00,
    `monthly_earnings` DECIMAL(14, 2) DEFAULT 0.00,
    `total_withdrawn` DECIMAL(14, 2) DEFAULT 0.00,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`barber_id`) REFERENCES `barbers`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `wallet_transactions`;
CREATE TABLE `wallet_transactions` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `barber_id` BIGINT NOT NULL,
    `order_id` BIGINT NULL,
    `transaction_type` ENUM('EARNING', 'WITHDRAWAL', 'BONUS', 'ADJUSTMENT') DEFAULT 'EARNING',
    `amount` DECIMAL(12, 2) NOT NULL,
    `status` ENUM('COMPLETED', 'PENDING', 'REJECTED') DEFAULT 'COMPLETED',
    `customer_name` VARCHAR(150),
    `description` VARCHAR(255),
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`barber_id`) REFERENCES `barbers`(`id`) ON DELETE CASCADE,
    INDEX `idx_wallet_barber` (`barber_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SET FOREIGN_KEY_CHECKS = 1;
