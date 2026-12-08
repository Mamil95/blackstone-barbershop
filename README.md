# 💈 BLACKSTONE BARBERSHOP - PLATFORM D2C ON-DEMAND GROOMING

Aplikasi platform D2C (Direct-to-Consumer) yang menghubungkan pelanggan dengan tukang cukur profesional, baik untuk layanan potong rambut di tempat (*In-Store*) maupun layanan panggil ke rumah (*Home Service* on-demand), dilengkapi dengan pemindaian bentuk wajah berbasis AI (*AI Face Shape Scanner*) dan pelacakan GPS real-time tukang cukur.

---

## 📱 Daftar Layar & Implementasi Berdasarkan Desain

| No | Nama Layar | Deskripsi & File Implementasi | Screenshot |
|:---|:---|:---|:---|
| 1 | **Home Service Booking** | Layar formulir alamat, pemilih jadwal horizontal, profil Marco Veratti & rincian biaya (`flutter_app/lib/screens/customer/home_service_booking_screen.dart`) | Page 2 |
| 2 | **AI Face Scanner** | Viewfinder kamera, deteksi wajah Oval, rekomendasi French Crop 98%, Pompadour 92%, Undercut 85% (`flutter_app/lib/screens/customer/ai_scanner_screen.dart`) | Page 1 |
| 3 | **Checkout & QRIS** | Order summary, Dynamic QRIS code Midtrans, Virtual Account, estimasi tiba 12 menit (`flutter_app/lib/screens/customer/checkout_screen.dart`) | Page 3 |
| 4 | **Customer Home** | Peta Sudirman bertema gelap, selektor "Pangkas Di Tempat" vs "Home Service" (`flutter_app/lib/screens/customer/customer_home_screen.dart`) | Page 4 |
| 5 | **Barber Partner Dashboard** | Profil Marco Veratti, toggle status kehadiran, pendapatan Rp 845.000, pesanan aktif Siska Amelia (`flutter_app/lib/screens/barber/barber_dashboard_screen.dart`) | Page 5 |
| 6 | **Detail Pesanan Barber** | Detail pesanan Siska Amelia, alamat Sudirman Tower, AI Style requirement, rincian Rp 200.000 (`flutter_app/lib/screens/barber/order_detail_screen.dart`) | Page 6 |
| 7 | **Live Tracking & Navigasi** | Rute navigasi Sudirman, 8 MIN, Next turn 200m, slider "GESER JIKA SUDAH TIBA >" (`flutter_app/lib/screens/barber/barber_navigation_screen.dart`) | Page 7 |
| 8 | **Dompet Barber** | Total pendapatan Rp 845.000, Bulan ini Rp 12.4M, tombol Tarik Dana, riwayat transaksi (`flutter_app/lib/screens/barber/barber_wallet_screen.dart`) | Page 8 |
| 9 | **Jadwal Barber** | Manajemen slot waktu harian (14:00, 15:00, 16:00, 17:00), penanda In-Store & Home Service (`flutter_app/lib/screens/barber/barber_schedule_screen.dart`) | Page 9 |

---

## 🏗️ Struktur Proyek Keseluruhan

```text
Blackstone_Babershop/
├── flutter_app/                        # Frontend Mobile (Flutter - MVVM & GetX)
│   ├── pubspec.yaml
│   └── lib/
│       ├── main.dart                   # Role Switcher (Pelanggan / Barber Partner)
│       ├── config/
│       │   ├── theme.dart              # Blackstone Dark & Gold luxury theme
│       │   ├── constants.dart          # Base URL & GPS intervals
│       │   └── map_styles.dart         # Google Maps dark mode JSON style
│       ├── models/
│       │   ├── barber_model.dart       # Profil tukang cukur (Marco Veratti)
│       │   ├── service_model.dart      # Gentleman Cut, Beard Trim, Pompadour
│       │   ├── schedule_model.dart     # Kalender & time slot
│       │   └── ai_style_model.dart     # Model style & match percentage
│       ├── services/
│       │   ├── api_service.dart        # Integrasi REST API Spring Boot & AI
│       │   └── location_service.dart   # Geolocator & ping GPS tiap 10 detik (Fase 3)
│       ├── controllers/
│       │   ├── booking_controller.dart # State kalkulasi harga, tanggal & slot
│       │   ├── ai_scanner_controller.dart # State scan wajah & style selection
│       │   └── tracking_controller.dart # State live map, ETA & navigasi
│       ├── screens/
│       │   ├── customer/               # Customer Mobile Screens
│       │   │   ├── customer_main_screen.dart
│       │   │   ├── customer_home_screen.dart
│       │   │   ├── ai_scanner_screen.dart
│       │   │   ├── home_service_booking_screen.dart # (Fase 1: Tugas Pertama)
│       │   │   └── checkout_screen.dart
│       │   └── barber/                 # Barber Partner Screens
│       │       ├── barber_main_screen.dart
│       │       ├── barber_dashboard_screen.dart
│       │       ├── order_detail_screen.dart
│       │       ├── barber_navigation_screen.dart    # (Fase 3: Tugas Ketiga)
│       │       ├── barber_wallet_screen.dart
│       │       └── barber_schedule_screen.dart
│       └── widgets/
│           ├── barber_card.dart        # Card Marco Veratti bersudut melengkung
│           ├── schedule_calendar_picker.dart # Kalender horizontal & time slot
│           ├── delivery_address_card.dart    # Komponen alamat Sudirman
│           └── swipe_slider.dart       # Geser jika sudah tiba slider
│
├── backend_spring/                     # Core Backend (Java 17 + Spring Boot 3 + JPA)
│   ├── pom.xml
│   ├── Dockerfile
│   └── src/main/java/com/blackstone/barbershop/
│       ├── BlackstoneBarbershopApplication.java
│       ├── config/
│       │   └── SecurityConfig.java     # Spring Security & CORS config
│       ├── controllers/
│       │   ├── OrderController.java          # REST API CreateOrder (Fase 2)
│       │   ├── BarberScheduleController.java  # REST API GetBarberSchedule (Fase 2)
│       │   ├── TrackingController.java        # REST API Ping GPS 10s & Live ETA
│       │   └── PaymentWebhookController.java  # Webhook Midtrans QRIS
│       ├── dto/
│       │   ├── CreateOrderRequest.java
│       │   ├── OrderResponse.java
│       │   ├── BarberScheduleResponse.java
│       │   ├── LocationPingRequest.java
│       │   ├── EtaResponse.java
│       │   └── ApiResponse.java
│       ├── models/                     # JPA Entities (MySQL Relasional)
│       │   ├── User.java
│       │   ├── Barber.java
│       │   ├── ServiceItem.java
│       │   ├── BarberSchedule.java
│       │   ├── Order.java
│       │   ├── OrderItem.java
│       │   ├── BarberLocationLog.java
│       │   ├── BarberWallet.java
│       │   └── WalletTransaction.java
│       ├── repositories/               # Spring Data JPA Repositories
│       └── services/
│           ├── OrderService.java
│           ├── BarberScheduleService.java
│           ├── TrackingService.java
│           ├── PaymentService.java
│           └── PushNotificationService.java # Firebase Cloud Messaging
│
├── backend_ai/                         # AI Vision Engine (Python FastAPI)
│   ├── app.py                          # Face shape detector & hairstyle matching
│   ├── requirements.txt
│   └── Dockerfile
│
├── database/                           # Relational Database (MySQL 8.0)
│   ├── schema.sql                      # DDL lengkap entitas (Fase 2)
│   └── seed_data.sql                   # Data awal (Marco Veratti, Siska Amelia, dll)
│
├── web_showcase/                       # Interactive Web Simulator & Test Console
│   └── index.html                      # Preview seluruh 9 layar & simulasi API
│
└── docker-compose.yml                  # One-click deployment (MySQL + Spring + AI)
```

---

## 📌 Rincian Penyelesaian Tugas Per Fase

### 🌟 FASE 1: Struktur Proyek Frontend (Flutter) & Tugas Pertama
- **Struktur Folder:** Dipisahkan secara modular ke dalam `screens/`, `widgets/`, `models/`, `services/`, dan `controllers/` dengan arsitektur **MVVM** dan **GetX**.
- **Tugas Pertama (Home Service Booking Screen):**
  - Diimplementasikan pada file [home_service_booking_screen.dart](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/flutter_app/lib/screens/customer/home_service_booking_screen.dart).
  - Dilengkapi formulir **Delivery Address** ("Apartemen Sudirman Tower, Lantai 12, Unit 4B...").
  - **Horizontal Scroll Calendar:** Komponen [schedule_calendar_picker.dart](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/flutter_app/lib/widgets/schedule_calendar_picker.dart) menampilkan hari (Today 12, Mon 13, Tue 14, Wed 15) dan slot waktu chip (09:00, 10:30, 12:00, 14:00).
  - **Card Profil Barber (Marco Veratti):** Komponen [barber_card.dart](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/flutter_app/lib/widgets/barber_card.dart) bersudut melengkung (*rounded corners* 20px), foto profil, status online, badge *"RECOMMENDED"*, rating 4.9 (450+ Home Services), dan rincian *Transport Fee* Rp 25.000 (~15 mins away).
  - Rincian layanan otomatis menghitung Gentleman Cut (Rp 150.000) + Pompadour Styling (Included) = Total Payment Rp 175.000, mengarah ke tombol *"GO TO CHECKOUT >"*.

---

### 🗄️ FASE 2: Integrasi Backend & Database (MySQL) & Tugas Kedua
- **Skema Database Relasional (DDL MySQL):**
  - Tersimpan di [database/schema.sql](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/database/schema.sql) dan seed data di [database/seed_data.sql](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/database/seed_data.sql).
  - Memuat entitas: `users`, `barbers`, `services`, `barber_schedules`, `orders`, `order_items`, `barber_location_logs`, `barber_wallets`, dan `wallet_transactions`.
- **Tugas Kedua (REST API Controller):**
  - **`CreateOrder`**: Diimplementasikan pada [OrderController.java](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/backend_spring/src/main/java/com/blackstone/barbershop/controllers/OrderController.java) endpoint `POST /api/orders/create`. Menghitung subtotal servis, biaya transport, biaya platform Rp 2.000, mengunci slot jadwal tukang cukur, serta men-generate kode QRIS dinamis dan Virtual Account.
  - **`GetBarberSchedule`**: Diimplementasikan pada [BarberScheduleController.java](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/backend_spring/src/main/java/com/blackstone/barbershop/controllers/BarberScheduleController.java) endpoint `GET /api/barbers/{barberId}/schedule?date=yyyy-MM-dd`. Mengembalikan slot kosong (*available*) dan slot terisi (*booked*).
  - **Webhook Midtrans & Push Notification FCM:** Diimplementasikan pada [PaymentWebhookController.java](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/backend_spring/src/main/java/com/blackstone/barbershop/controllers/PaymentWebhookController.java) dan [PushNotificationService.java](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/backend_spring/src/main/java/com/blackstone/barbershop/services/PushNotificationService.java).

---

### 🛰️ FASE 3: Logic Navigasi & Live Tracking & Tugas Ketiga
- **Package:** Menggunakan `geolocator: ^10.1.0` dan `google_maps_flutter: ^2.5.3`.
- **Tugas Ketiga (Ping Lokasi 10 Detik & ETA Dinamis):**
  - Diimplementasikan di Flutter pada [location_service.dart](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/flutter_app/lib/services/location_service.dart) melalui metode `startBarberNavigationTracking()`.
  - Mengirim koordinat GPS barber ke backend endpoint `POST /api/tracking/ping` secara berkala setiap 10 detik (`Timer.periodic`).
  - Backend [TrackingService.java](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/backend_spring/src/main/java/com/blackstone/barbershop/services/TrackingService.java) menghitung jarak tersisa (*Haversine distance*) dan ETA dinamis ke Apartemen Sudirman Tower secara real-time.
  - Tampilan navigasi di [barber_navigation_screen.dart](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/flutter_app/lib/screens/barber/barber_navigation_screen.dart) menampilkan petunjuk belokan (*Next Turn 200m*), polyline rute emas, dan slider *"GESER JIKA SUDAH TIBA >"* menggunakan komponen [swipe_slider.dart](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/flutter_app/lib/widgets/swipe_slider.dart).

---

## 🚀 Panduan Menjalankan Aplikasi

### 1. Menjalankan Seluruh Backend via Docker Compose (Rekomendasi)
```bash
docker compose up -d
```
Layanan yang aktif:
- **MySQL 8.0**: Port `3306` (Database `blackstone_db` otomatis terisi DDL & Seed)
- **Spring Boot Core API**: Port `8080` (Endpoint REST API, Booking, Tracking, Midtrans)
- **FastAPI Python AI Vision**: Port `5000` (Face shape scan & hairstyle match)

### 2. Rilis Android melalui VPS

Untuk penggunaan publik, siapkan VPS Ubuntu dengan Docker Compose, domain, dan dua DNS `A` record yang mengarah ke IP VPS:
- `api.domain-anda.com`
- `ai.domain-anda.com`

Buka port `80` dan `443` pada firewall VPS. Di folder proyek pada VPS, salin `.env.production.example` menjadi `.env.production`, lalu isi password database, `JWT_SECRET` minimal 32 karakter, dan domain API/AI. Jangan unggah atau membagikan file `.env.production`.

Jalankan layanan produksi dengan HTTPS otomatis dari Caddy:
```bash
docker compose --env-file .env.production -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```
Compose produksi hanya mengekspos port `80/443`; MySQL, API, dan AI tetap berada di jaringan internal Docker.

Setelah backend dapat diakses melalui HTTPS, buat APK release dari folder `flutter_app`. Siapkan keystore Android release dan Google Maps API key yang dibatasi untuk aplikasi Android ini. Gradle memerlukan environment `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, dan `GOOGLE_MAPS_API_KEY`.

Ganti kedua domain contoh dengan domain milik Anda:
```bash
flutter build apk --release \
  --dart-define=CORE_API_BASE_URL=https://api.domain-anda.com/api \
  --dart-define=AI_API_BASE_URL=https://ai.domain-anda.com/api/ai
```
APK hasil build berada di `build/app/outputs/flutter-apk/app-release.apk`. Simpan keystore dan password-nya dengan aman; pembaruan APK berikutnya harus menggunakan keystore yang sama.

### 3. Menjalankan Backend Secara Mandiri

#### A. Backend AI (Python FastAPI):
```bash
cd backend_ai
pip install -r requirements.txt
python app.py
```
Akses dokumentasi Swagger UI: `http://localhost:5000/docs`

#### B. Backend Core (Java Spring Boot):
```bash
cd backend_spring
mvn spring-boot:run
```
Akses API Base: `http://localhost:8080/api`

### 4. Menjalankan Aplikasi Frontend Mobile (Flutter)
```bash
cd flutter_app
flutter pub get
flutter run
```
*Catatan: Tombol "Pelanggan / Barber Partner" di bagian atas aplikasi memungkinkan Anda beralih instan antara Customer App dan Barber Partner App tanpa perlu login ulang.*

### 4. Menjalankan Interactive Web Showcase Simulator
Buka file [web_showcase/index.html](file:///c:/Users/Lenovo/Downloads/Blackstone_Babershop/web_showcase/index.html) di browser Google Chrome / Edge untuk langsung menguji kesembilan layar mockup, menjalankan simulasi 10-second GPS ping, pengujian CreateOrder, dan Midtrans Webhook.
