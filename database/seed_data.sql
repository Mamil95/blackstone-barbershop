-- ====================================================================
-- BLACKSTONE BARBERSHOP - SEED DATA
-- Matches exact UI Screen Mockups (Marco Veratti, Siska Amelia, etc.)
-- ====================================================================

USE `blackstone_db`;

-- 1. SEED USERS
INSERT INTO `users` (`id`, `full_name`, `email`, `phone_number`, `password_hash`, `role`, `profile_image_url`, `membership_tier`) VALUES
(1, 'Marco Veratti', 'marco.veratti@blackstone.com', '+628119876543', '$2a$10$w3qW5eI7p...samplehash', 'ROLE_BARBER', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80', 'PREMIUM'),
(2, 'Siska Amelia', 'siska.amelia@gmail.com', '+628123456789', '$2a$10$w3qW5eI7p...samplehash', 'ROLE_CUSTOMER', 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80', 'PREMIUM'),
(3, 'Budi Santoso', 'budi.santoso@yahoo.com', '+628131122334', '$2a$10$w3qW5eI7p...samplehash', 'ROLE_CUSTOMER', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80', 'REGULAR'),
(4, 'Kevin Wijaya', 'kevin.wijaya@outlook.com', '+628159988776', '$2a$10$w3qW5eI7p...samplehash', 'ROLE_CUSTOMER', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80', 'GOLD'),
(5, 'Ahmad Fauzi', 'ahmad.fauzi@gmail.com', '+628170011223', '$2a$10$w3qW5eI7p...samplehash', 'ROLE_CUSTOMER', 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?auto=format&fit=crop&w=400&q=80', 'SILVER');

-- 2. SEED BARBER PROFILE
INSERT INTO `barbers` (`id`, `user_id`, `title`, `experience_years`, `rating`, `total_reviews`, `total_jobs_completed`, `is_online`, `is_home_service_ready`, `transport_fee_base`, `current_latitude`, `current_longitude`) VALUES
(1, 1, 'Senior Stylist', 8, 4.90, 450, 680, TRUE, TRUE, 25000.00, -6.21500000, 106.82000000);

-- 3. SEED SERVICES
INSERT INTO `services` (`id`, `name`, `description`, `category`, `price`, `estimated_duration_minutes`, `is_home_service_available`, `icon_url`) VALUES
(1, 'Gentleman Cut', 'Premium cut, hair wash, scalp massage & hot towel', 'HAIRCUT', 150000.00, 45, TRUE, 'content_cut'),
(2, 'Beard Trim & Shape', 'Beard trimming, shaping, razor sharp finish & beard balm', 'SHAVING', 50000.00, 20, TRUE, 'face'),
(3, 'Pompadour Styling', 'Professional styling tailored to face shape using premium pomade', 'TREATMENT', 35000.00, 15, TRUE, 'auto_fix_high'),
(4, 'Hair Coloring', 'Organic ammonia-free hair coloring with custom toners', 'COLORING', 180000.00, 60, TRUE, 'palette'),
(5, 'Full Grooming Package', 'Complete gentleman haircut, beard styling, facial mask & ear candle', 'PACKAGE', 225000.00, 75, TRUE, 'spa');

-- 4. SEED BARBER SCHEDULE (7 hari ke depan, dihitung relatif terhadap hari ini)
INSERT INTO `barber_schedules` (`barber_id`, `schedule_date`, `start_time`, `end_time`, `service_type`, `status`) VALUES
(1, CURDATE(),               '09:00:00', '10:00:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE(),               '10:30:00', '11:30:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE(),               '12:00:00', '13:00:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE(),               '14:00:00', '15:00:00', 'HOME_SERVICE', 'BOOKED'),
(1, CURDATE() + INTERVAL 1 DAY, '10:30:00', '11:30:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE() + INTERVAL 1 DAY, '14:30:00', '15:00:00', 'IN_STORE',     'BOOKED'),
(1, CURDATE() + INTERVAL 1 DAY, '16:00:00', '17:00:00', 'HOME_SERVICE', 'BOOKED'),
(1, CURDATE() + INTERVAL 2 DAY, '09:00:00', '10:00:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE() + INTERVAL 3 DAY, '10:30:00', '11:30:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE() + INTERVAL 4 DAY, '13:00:00', '14:00:00', 'IN_STORE',     'AVAILABLE'),
(1, CURDATE() + INTERVAL 5 DAY, '09:30:00', '10:30:00', 'HOME_SERVICE', 'AVAILABLE'),
(1, CURDATE() + INTERVAL 6 DAY, '15:00:00', '16:00:00', 'HOME_SERVICE', 'AVAILABLE');

-- 5. SEED ORDERS
INSERT INTO `orders` (
    `id`, `order_code`, `customer_id`, `barber_id`, `service_type`, `booking_date`, `booking_time`,
    `delivery_address_title`, `delivery_address_details`, `delivery_latitude`, `delivery_longitude`,
    `ai_detected_face_shape`, `ai_selected_style_name`, `ai_match_percentage`, `ai_style_notes`,
    `service_subtotal`, `transport_fee`, `platform_fee`, `total_amount`,
    `order_status`, `payment_method`, `payment_status`, `payment_reference`,
    `travel_distance_km`, `travel_duration_minutes`
) VALUES
(1, 'BS-DEMO-0001', 2, 1, 'HOME_SERVICE', CURDATE(), '10:30:00',
 'Apartemen Sudirman Tower', 'Lantai 12, Unit 4B, Jl. Jend Sudirman No. 12, Jakarta Selatan', -6.22050000, 106.82200000,
 'Oval', 'Pompadour', 92, 'Sesuaikan dengan bentuk wajah oval, berikan sedikit tekstur pada bagian atas.',
 150000.00, 25000.00, 2000.00, 177000.00,
 'ON_THE_WAY', 'QRIS', 'PAID', 'MID-QRIS-99281312',
 1.2, 8);

-- Order Items
INSERT INTO `order_items` (`order_id`, `service_id`, `service_name`, `price`, `quantity`, `is_ai_recommended`) VALUES
(1, 1, 'Gentleman Cut', 150000.00, 1, FALSE),
(1, 3, 'Pompadour Styling', 0.00, 1, TRUE);

-- 6. SEED BARBER WALLET
INSERT INTO `barber_wallets` (`barber_id`, `balance`, `today_earnings`, `monthly_earnings`, `total_withdrawn`) VALUES
(1, 4850000.00, 845000.00, 12400000.00, 7550000.00);

-- Wallet Transactions (History displayed in Dompet screen)
INSERT INTO `wallet_transactions` (`barber_id`, `order_id`, `transaction_type`, `amount`, `status`, `customer_name`, `description`) VALUES
(1, NULL, 'EARNING', 150000.00, 'COMPLETED', 'Ahmad Fauzi', 'Gentleman Cut • 10:30'),
(1, NULL, 'EARNING', 120000.00, 'COMPLETED', 'Rian Pratama', 'Classic Cut • 12:00'),
(1, NULL, 'EARNING', 225000.00, 'COMPLETED', 'Dimas Seto', 'Full Grooming • 13:45'),
(1, 1, 'EARNING', 200000.00, 'PENDING', 'Siska Amelia', 'Home Service Booking • Ongoing');
