-- ====================================================================
-- BLACKSTONE BARBERSHOP - MIGRASI PENGEMBANGAN
-- Jalankan file ini pada database yang SUDAH ADA (jangan reset data).
-- Aman diulang beberapa kali.
-- ====================================================================

USE `blackstone_db`;

-- 1. Metode pembayaran baru: EWALLET dan COD.
--   _values_ di bawah hanya berisi nilai ENUM lama sehingga perintah ini
--    tidak merusak data yang sudah tersimpan.
SET @payment_method_definition = 'ENUM(''QRIS'',''BANK_TRANSFER_VA'',''EWALLET'',''CASH'',''COD'')';

SET @column_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'orders'
      AND COLUMN_NAME = 'payment_method'
);

SET @sql = IF(@column_exists = 0,
    'ALTER TABLE `orders` ADD COLUMN `payment_method` ' || @payment_method_definition || ' DEFAULT ''QRIS''',
    'ALTER TABLE `orders` MODIFY COLUMN `payment_method` ' || @payment_method_definition || ' DEFAULT ''QRIS''');

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2. Hibernate maps membership_tier as a String, so keep its SQL type VARCHAR.
ALTER TABLE `users`
    MODIFY COLUMN `membership_tier` VARCHAR(30) DEFAULT 'REGULAR';

-- 3. Jadwal barber demo dihitung relatif terhadap hari ini.
--    Menghapus hanya slot demo (barber_id = 1) agar tidak menyentuh data asli.
DELETE FROM `barber_schedules` WHERE `barber_id` = 1;

INSERT INTO `barber_schedules` (`barber_id`, `schedule_date`, `start_time`, `end_time`, `service_type`, `status`) VALUES
(1, CURDATE(),                  '09:00:00', '10:00:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE(),                  '10:30:00', '11:30:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE(),                  '12:00:00', '13:00:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE(),                  '14:00:00', '15:00:00', 'HOME_SERVICE', 'BOOKED'),
(1, CURDATE() + INTERVAL 1 DAY, '10:30:00', '11:30:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE() + INTERVAL 1 DAY, '14:30:00', '15:00:00', 'IN_STORE',     'BOOKED'),
(1, CURDATE() + INTERVAL 1 DAY, '16:00:00', '17:00:00', 'HOME_SERVICE', 'BOOKED'),
(1, CURDATE() + INTERVAL 2 DAY, '09:00:00', '10:00:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE() + INTERVAL 3 DAY, '10:30:00', '11:30:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE() + INTERVAL 4 DAY, '13:00:00', '14:00:00', 'IN_STORE',     'AVAILABLE'),
(1, CURDATE() + INTERVAL 5 DAY, '09:30:00', '10:30:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE() + INTERVAL 6 DAY, '15:00:00', '16:00:00', 'HOME_SERVICE', 'AVAILABLE');

-- 4. Password akun demo masih berupa placeholder "samplehash".
--    Backend (DemoAccountPasswordBootstrap) akan menggantinya dengan hash BCrypt
--    saat APP_AUTH_DEMO_MODE=true. Baris di bawah hanya memverifikasi kondisinya.
SELECT `id`, `full_name`, `phone_number`,
       CASE WHEN `password_hash` LIKE '%samplehash%'
            THEN 'PERLU di-repair (aktifkan APP_AUTH_DEMO_MODE)'
            ELSE 'OK' END AS `status_password`
FROM `users`
ORDER BY `id`;