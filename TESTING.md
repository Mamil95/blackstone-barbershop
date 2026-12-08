# Panduan Test Fitur — Blackstone Barbershop

Semua perintah dijalankan dari folder `C:\projek\Blackstone_Babershop`.

---

## Tahap 0 — Test Cepat Tanpa Backend (0 menit)

Showcase web adalah file statis, tidak butuh database maupun backend.

```powershell
python -m http.server 8080 --directory .\web_showcase
```

Buka **http://localhost:8080**

Kalau sudah berjalan sebelumnya, tidak perlu diulang — cek saja:
```powershell
curl.exe -s -o NUL -w "HTTP %{http_code}" http://localhost:8080/
```

Yang bisa dites di sini:

| Yang dites | Cara | Hasil yang diharapkan |
|---|---|---|
| Ringkas tanggal booking | Klik layar **1. Home Service Booking** | Chip tanggal kecil (54px), baris ringkasan `Sab, 12 Okt 2026 • 10:30` dengan tag `HARI INI`. Slot `15:30` abu-abu (disabled). |
| Scan wajah | Klik layar **2. AI Face Scanner** → tombol **PINDAI ULANG** | Teks jadi `MEMINDAI...` + border emas, 1,2 detik lalu `SHAPE: OVAL (94%)`. Terminal kanan mencatat 2 baris log AI. |
| Metode pembayaran | Klik layar **3. Checkout** → klik tiap metode | Tiap metode ganti panel detailnya sendiri: QRIS (QR), VA (nomor VA + chip bank), E-Wallet (5 chip), Tunai, COD. Tombol bawah ikut berubah teksnya. |
| Google Maps | Klik layar **4. Customer Home** | Peta asli Google Maps tampil dengan filter gelap, badge `GOOGLE MAPS LIVE`. |
| Normalisasi HP | Klik layar **10. Login & Error Database** | Lihat di bawah (bagian 1). |

### Test normalisasi nomor HP (tanpa backend)

Di layar 10, klik **ISI OTOMATIS AKUN DEMO** lalu **MASUK** → `Berhasil`, log menunjukkan `+628123456789`.

Lalu coba kegagalan:
1. Ubah nomor jadi `123` → pesan `Nomor handphone terlalu pendek. Minimal 9 digit.`
2. Nomor valid tapi sandi `salah` → `Nomor handphone atau kata sandi salah.` (HTTP 401)
3. Nomor `+628999999999` → `Nomor handphone tidak terdaftar. Periksa kembali nomor Anda.` (HTTP 401)

Nomor `0811876543` dan `+628119876543` keduanya diterima untuk akun yang sama — itu inti perbaikannya.

---

## Tahap 1 — Jalankan Backend Lengkap

### 1.1 Siapkan `.env`

```powershell
Copy-Item .env.example .env
notepad .env
```

Isi minimal:

```ini
MYSQL_ROOT_PASSWORD=root12345
DB_PASSWORD=blackstone123
JWT_SECRET=ganti-dengan-random-minimal-32-karakter-panjang-sekarang

APP_AUTH_DEMO_MODE=true
APP_AUTH_DEMO_PASSWORD=Blackstone123

GOOGLE_MAPS_API_KEY=AIza...   (opsional, tanpa ini peta pakai fallback)
MIDTRANS_SERVER_KEY=          (biarkan kosong dulu, pakai COD untuk tes)
MIDTRANS_CLIENT_KEY=
```

> `APP_AUTH_DEMO_MODE=true` itu wajib untuk akun seed. Tanpa itu, akun demo ditolak karena password-nya masih placeholder.

### 1.2 Jalankan container

```powershell
docker compose up -d --build
docker compose ps
```

> `AI_JWT_SECRET` otomatis mengikuti `JWT_SECRET` di docker-compose, jadi cukup isi satu kali. Kalau kamu mengisinya terpisah di `.env`, nilainya harus sama persis — kalau berbeda, semua request ke AI Vision Engine akan ditolak 401.

Tunggu MySQL healthy, lalu cek log API:
```powershell
docker compose logs -f blackstone-core-api
```

Yang harus terlihat di log:
```
Repaired 5 demo account password(s) from seed placeholders.
Started BlackstoneBarbershopApplication
```

Kalau muncul `Repaired 0 ...` berarti `APP_AUTH_DEMO_MODE` belum `true`.

### 1.3 Verifikasi database

```powershell
docker compose exec blackstone-mysql mysql -ublackstone -pblackstone123 blackstone_db -e "SELECT id, full_name, phone_number, LEFT(password_hash,7) AS hash_prefix, role FROM users;"
```

`hash_prefix` harus `$2a$12$` (bukan `$2a$10$w3qW5eI7p`). Ini bukti placeholder sudah terganti.

---

## Tahap 2 — Test API Backend (tanpa Flutter)

### Test login — inti perbaikan nomor 4

```powershell
curl.exe -X POST http://localhost:8080/api/auth/login `
  -H "Content-Type: application/json" `
  -d "{\"phoneNumber\":\"+628123456789\",\"password\":\"Blackstone123\",\"role\":\"CUSTOMER\"}"
```

**Harus:** HTTP 200, `success: true`, ada `token` + `userId: 2`.

```powershell
# Format lain untuk akun yang SAMA - semua harus 200
-d "{\"phoneNumber\":\"08123456789\",\"password\":\"Blackstone123\",\"role\":\"CUSTOMER\"}"
-d "{\"phoneNumber\":\"628123456789\",\"password\":\"Blackstone123\",\"role\":\"CUSTOMER\"}"
-d "{\"phoneNumber\":\"+62 812-3456-789\",\"password\":\"Blackstone123\",\"role\":\"CUSTOMER\"}"
```

```powershell
# Barber
-d "{\"phoneNumber\":\"+628119876543\",\"password\":\"Blackstone123\",\"role\":\"BARBER\"}"

# Kasus gagal - pesan harus SPESIFIK, bukan generik
-d "{\"phoneNumber\":\"+628119876543\",\"password\":\"salah\",\"role\":\"CUSTOMER\"}"
#   -> 401 "Nomor handphone atau kata sandi salah."

-d "{\"phoneNumber\":\"+628999999999\",\"password\":\"Blackstone123\",\"role\":\"CUSTOMER\"}"
#   -> 401 "Nomor handphone tidak terdaftar. Periksa kembali nomor Anda."
```

### Test error database (503)

Matikan MySQL, lalu ulangi login:
```powershell
docker compose stop blackstone-mysql
# jalankan lagi perintah login di atas
docker compose start blackstone-mysql
```

**Harus:** HTTP **503** dengan pesan `Database sedang tidak tersedia. Silakan coba lagi sebentar.` — bukan 500 opaque. Inilah fix dari `GlobalExceptionHandler`.

### Test register (normalisasi HP)

```powershell
curl.exe -X POST http://localhost:8080/api/auth/register `
  -H "Content-Type: application/json" `
  -d "{\"fullName\":\"Budi Test\",\"phoneNumber\":\"081299887766\",\"password\":\"rahasia123\"}"
```

Lalu cek: nomor harus tersimpan sebagai `+628129988776`, dan login dengan `081299887766` langsung berhasil.

### Test jadwal barber

```powershell
curl.exe -H "Authorization: Bearer <TOKEN_DARI_LOGIN>" `
  "http://localhost:8080/api/barbers/1/schedule"
```

Tanggal harus relatif terhadap hari ini (seed pakai `CURDATE()`), bukan tanggal hardcode.

### Test AI face scan (WAJIB pakai token)

Endpoint ini sudah diamankan JWT. Request tanpa token akan ditolak 401.

```powershell
# 401 - tanpa token
curl.exe -X POST http://localhost:5000/api/ai/scan-face -F "file=@foto.jpg"

# 200 - dengan token dari hasil login
curl.exe -X POST http://localhost:5000/api/ai/scan-face `
  -H "Authorization: Bearer <TOKEN>" `
  -F "file=@foto.jpg"
```

Buat file gambar uji coba dulu kalau belum punya foto:
```powershell
python -c "from PIL import Image; Image.new('RGB',(640,480),(120,90,60)).save('test.jpg')"
```

Status yang mungkin dikembalikan:
| HTTP | Arti |
|---|---|
| 200 | Berhasil, dapat `face_shape` + 5 rekomendasi |
| 401 | Token hilang, salah, atau kedaluwarsa |
| 400 | Bukan gambar valid / resolusi < 120px / file kosong |
| 413 | Ukuran melebihi 5 MB |
| 415 | Format bukan JPG/PNG/WebP |
| 503 | `AI_JWT_SECRET` belum dikonfigurasi |

Cek log AI — hanya metadata yang dicatat, tidak ada isi gambar:
```powershell
docker compose logs -f blackstone-ai
```
```
[AI] scan_face user_id=2 role=ROLE_CUSTOMER size=640x480 bytes<=5242880 took_ms=42
```

### Jalankan test keamanan otomatis

```powershell
cd .\backend_ai
python test_app.py
```

33 test yang mencakup autentikasi JWT, batas ukuran file, validasi tipe gambar, dan CORS. Semua harus `ALL TESTS PASSED`.

---

## Tahap 3 — Test Aplikasi Flutter

### 3.1 Install dependency

```powershell
cd .\flutter_app
flutter pub get   # memuat image_picker yang baru ditambahkan
```

### 3.2 Jalankan

```powershell
# Android emulator
flutter run --dart-define=CORE_API_BASE_URL=http://10.0.2.2:8080/api

# iOS simulator (localhost)
flutter run --dart-define=CORE_API_BASE_URL=http://localhost:8080/api

# Chrome
flutter run -d chrome --web-port=8081 --dart-define=CORE_API_BASE_URL=http://localhost:8080/api
```

> Chrome UI berjalan di `http://localhost:8081`, sedangkan backend tetap di `http://localhost:8080`. Pastikan `CORS_ALLOWED_ORIGINS` di `.env` mengizinkan origin frontend tersebut. Peta otomatis pakai fallback (`DemoMapFallback`) karena `google_maps_flutter` tidak didukung web. Di Android it'll Google Maps asli.

---

## Checklist Test per Fitur

### 1. Metode pembayaran
| # | Langkah | Expectasi |
|---|---|---|
| 1 | Buka Checkout | 5 metode tampil: QRIS, VA, E-Wallet, Tunai, COD |
| 2 | Pilih **QRIS** | Panel QR muncul, tombol `KONFIRMASI PEMBAYARAN` |
| 3 | Pilih **VA** | Panel nomor VA + chip BCA/BNI/BRI/Mandiri, tombol `BUAT PESANAN & BAYAR` |
| 4 | Pilih **E-Wallet** | Chip GoPay/OVO/DANA/ShopeePay, tombol `LANJUTKAN PEMBAYARAN` |
| 5 | Pilih **Tunai** | Panel catatan tunai, tombol `BUAT PESANAN` |
| 6 | Pilih **COD** | Panel COD + `BARBER_ASSIGNED`, tombol `BUAT PESANAN COD` |
| 7 | Pilih Tunai lalu **BUAT PESANAN** | Langsung ke tracking, tanpa buka browser Midtrans |
| 8 | Cek DB setelah pesan COD | `payment_method='COD'`, `order_status='BARBER_ASSIGNED'` |

Query verifikasi:
```powershell
docker compose exec blackstone-mysql mysql -ublackstone -pblackstone123 blackstone_db -e "SELECT order_code, payment_method, order_status, payment_status FROM orders ORDER BY id DESC LIMIT 5;"
```

> Penting: `payment_method` harus `COD` / `EWALLET`. Kalau MySQL error `Data truncated for column 'payment_method'`, berarti enum di DB belum diupdate — jalankan `migration_dev.sql` (Tahap 4).

### 2. Scan wajah (dengan wajah asli + persetujuan)
| # | Langkah | Expectasi |
|---|---|---|
| 1 | Buka tab **AI Scan** | Placeholder "Belum ada foto dipilih" dengan ikon, status "Izin belum diberikan" |
| 2 | Tap **PILIH FOTO WAJAH** | Dialog izin muncul. **Belum ada galeri yang terbuka** — ini bukti consent bekerja |
| 3 | Tap **Nanti Saja** | Snackbar "Izin Belum Diberikan", galeri tidak dibuka, status tetap "Izin belum diberikan" |
| 4 | Ulangi, tap **Saya Setuju** | Galeri terbuka. Pilih foto wajah Anda sendiri |
| 5 | Foto dikirim | Spinner + "MENGANALISIS WAJAH...", badge jadi `BENTUK: OVAL (94%)` |
| 6 | Perhatikan status bawah tombol | "Foto diproses lalu langsung dihapus" + ikon gembok hijau |
| 7 | Ketuk kartu gaya | Yang dipilih border emas + centang, counter berubah |
| 8 | Tap **PILIH GAYA INI** | Masuk booking, gaya tersimpan |
| 9 | Buka tab **Profil** | Menu "Izin Analisis Wajah" aktif: "Aktif - ketuk untuk mencabut izin" |
| 10 | Ketuk menu itu | Dialog "Cabut Izin Wajah" → konfirmasi → data dihapus, menu kembali "Belum diaktifkan" |

Test negatif:
| # | Langkah | Expectasi |
|---|---|---|
| 11 | Matikan backend AI, lalu scan | Snackbar "Tidak dapat terhubung ke AI Vision Engine" |
| 12 | Upload file > 4 MB | "Ukuran foto melebihi 4 MB" tanpa request terkirim |
| 13 | Keluar akun lalu scan | "Sesi Anda sudah berakhir. Silakan masuk kembali" |

Kalau server AI `JWT_SECRET`-nya tidak sama dengan Spring Boot, Ge)(-snackbar: "Token tidak valid atau kedaluwarsa".

### 3. Google Maps
| # | Langkah | Expectasi |
|---|---|---|
| 1 | Customer Home di Android | Peta Google Maps asli, dark theme, marker barber (orange = available, red = busy) |
| 2 | Tap marker | Drawer lokasi terbuka dengan daftar barber |
| 3 | Matikan GPS / Play Services | Fallback peta demo + pesan error yang jelas |
| 4 | Tap **Buka Google Maps** | Browser/app Google Maps terbuka dengan koordinat Sudirman |

Web (Chrome): peta demo muncul sejak awal — itu perilaku yang diharapkan, bukan bug.

### 4. Login & database error
| # | Langkah | Expectasi |
|---|---|---|
| 1 | Buka app, tekan **Isi otomatis akun demo** | Nomor + sandi terisi sesuai peran yang dipilih |
| 2 | Tekan **MASUK** | Masuk ke home sesuai peran (Pelanggan/Mitra Barber) |
| 3 | Kosongkan nomor, tekan MASUK | `Data belum lengkap`, field error merah, tidak ada request ke server |
| 4 | Nomor pendek (`123`) | Pesan validasi lokal, request tidak terkirim |
| 5 | `+628999999999` | Snackbar: `Nomor handphone tidak terdaftar...` |
| 6 | `+628123456789` + sandi `salah` | Snackbar: `Nomor handphone atau kata sandi salah.` |
| 7 | `0811876543` | **Berhasil** — ini fix normalisasi |
| 8 | Matikan backend, tekan MASUK | Pesan: `Tidak dapat terhubung ke server...` bukan pesan generik |
| 9 | Tutup & buka app lagi | Tetap login (session tersimpan) |

### 5. Tanggal booking ringkas
| # | Langkah | Expectasi |
|---|---|---|
| 1 | Buka Home Service Booking | Chip tanggal 54px, angka 16px, label pendek (`Sen`, `Rab`, `Okt`) |
| 2 | Lihat baris di bawah kalender | `Sen, 06 Okt 2026 • 09:00` + tag `HARI INI` |
| 3 | Tap tanggal lain | Baris ringkasan ikut berubah, slot waktu di-refresh dari server |
| 4 | Tap slot berbeda | Baris ringkasan ikut berubah waktunya |
| 5 | Geser chip ke kanan | 7 hari tersedia, smooth scroll |

---

## Tahap 4 — Kalau Database Sudah Terisi (Migrasi)

Jangan pakai `schema.sql` karena itu `DROP TABLE`. Jalankan ini:

```powershell
Get-Content .\database\migration_dev.sql | docker compose exec -T blackstone-mysql mysql -ublackstone -pblackstone123 blackstone_db
```

Migrasi aman diulang. Di bagian akhir akan muncul tabel status password:

```
+----+--------------+----------------+-------------------------------+
| id | full_name    | phone_number   | status_password              |
+----+--------------+----------------+-------------------------------+
|  1 | Marco Veratti| +628119876543  | PERLU di-repair (aktifkan...) |
+----+--------------+----------------+-------------------------------+
```

Kalau masih `PERLU di-repair`: restart API dengan `APP_AUTH_DEMO_MODE=true` lalu cek ulang.

---

## Kalau Ada Masalah

**Port 8080 sudah dipakai** (web showcase & backend berebut)
```powershell
# Web showcase pindah ke 8081
python -m http.server 8081 --directory .\web_showcase
# Backend tetap 8080 — tidak perlu diubah
```

**`Data truncated for column 'payment_method'`**
Enum di database belum punya `EWALLET`/`COD`. Jalankan `migration_dev.sql`.

**`JWT_SECRET must contain at least 32 characters`**
Isi `JWT_SECRET` di `.env` dengan minimal 32 karakter.

**`Repaired 0 demo account password(s)`**
`APP_AUTH_DEMO_MODE` belum `true`, atau akun sudah punya hash asli (cukup, tidak masalah).

**Flutter: `SocketException` / `Failed host lookup`**
`--dart-define` salah. Android emulator wajib pakai `10.0.2.2`, bukan `localhost`.

**AI scanner stuck di `MENGANALISIS WAJAH...`**
Backend AI (port 5000) belum jalan: `docker compose up -d blackstone-ai`

**AI selalu balas "Token tidak valid atau kedaluwarsa"**
`AI_JWT_SECRET` dan `JWT_SECRET` tidak sama. Keduanya harus identik:
```powershell
docker compose exec blackstone-ai printenv AI_JWT_SECRET
```

**Scan wajah selalu 503 dari server AI**
`AI_JWT_SECRET` kurang dari 32 karakter, atau env-nya tidak terbaca. Cek:
```powershell
docker compose exec blackstone-ai printenv AI_JWT_SECRET | Measure-Object -Character
```

**Dialog izin tidak muncul / galeri langsung terbuka**
Izin masih berstatus granted dari tes sebelumnya. Cabut lewat Profil → "Izin Analisis Wajah".

**`image_picker` error setelah `flutter pub get`**
Jalankan ulang `flutter clean` lalu `flutter pub get`. Package ini butuh native build ulang.