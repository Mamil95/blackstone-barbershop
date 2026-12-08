# Panduan Deploy Fullstack 100% Gratis (Render Free Tier + TiDB Cloud MySQL)

Arsitektur deployment ini dirancang agar **100% gratis tanpa kartu kredit**, berjalan 24/7 di cloud dengan URL publik HTTPS, dan terpecah menjadi 4 komponen agar aman dari batas RAM **512 MB** pada Render Free Tier:

| Komponen | Layanan Gratis | RAM / Kuota | URL Publik |
|---|---|---|---|
| **Database MySQL** | TiDB Cloud Serverless (atau Aiven Free MySQL) | 5 GB Storage (0 Kartu Kredit) | Internal / TLS port `4000` |
| **Core Backend (Java Spring Boot)** | Render Web Service (`docker`, `plan: free`) | 512 MB RAM (`JAVA_OPTS` tuned) | `https://blackstone-core-api.onrender.com` |
| **AI Vision Engine (Python FastAPI)** | Render Web Service (`docker`, `plan: free`) | 512 MB RAM (`AI_WORKERS=2`) | `https://blackstone-ai-vision.onrender.com` |
| **Web Showcase & API Console** | Render Static Site | Global CDN 24/7 (0 RAM backend) | `https://blackstone-web.onrender.com` |

> **Catatan Cold Start Free Tier:** Render Free Web Service akan *sleep* setelah 15 menit tanpa trafik, lalu bangun otomatis dalam **30–50 detik** saat menerima request pertama. Static Site (`blackstone-web`) tetap aktif 24/7 tanpa *sleep*.

---

## Langkah 1 — Buat Database MySQL Gratis di TiDB Cloud Serverless

1. Daftar / masuk ke [https://tidbcloud.com](https://tidbcloud.com) (bisa login dengan Google/GitHub, **tanpa kartu kredit**).
2. Klik **Create Cluster** → pilih **Serverless** → pilih region terdekat (misal **Singapore / `ap-southeast-1`**) → klik **Create**.
3. Setelah cluster aktif, buka tab **SQL Editor** (atau Chat2Query) lalu jalankan:
   ```sql
   CREATE DATABASE IF NOT EXISTS blackstone_db;
   ```
4. Klik tombol **Connect** di pojok kanan atas → catat:
   - **Host** (misal: `gateway01.ap-southeast-1.prod.aws.tidbcloud.com`)
   - **Port** (`4000`)
   - **User** (misal: `2xyz...root`)
   - **Password** (klik *Generate Password* dan simpan)
5. Susun nilai `DB_URL` untuk Spring Boot:
   ```text
   jdbc:mysql://<HOST>:4000/blackstone_db?sslMode=REQUIRED&serverTimezone=Asia/Jakarta
   ```
   *(Tidak perlu import `schema.sql` atau `seed_data.sql` secara manual! Saat backend Spring Boot pertama kali menyala dengan `JPA_DDL_AUTO=update` dan `APP_SEED_DEMO_DATA=true`, seluruh tabel, akun demo, profil Marco Veratti, 5 layanan, jadwal, dan order demo akan otomatis dibuat oleh `SeedDataBootstrap`.)*

---

## Langkah 2 — Push Kedua Branch ke GitHub

Pastikan branch `baseline` dan `optimized` sudah ada di repositori GitHub kelompok Anda:

```bash
git remote add origin https://github.com/<USERNAME>/<NAMA_REPO>.git
git push -u origin baseline
git push -u origin optimized
```

---

## Langkah 3 — Deploy Otomatis ke Render via Blueprint (`render.yaml`)

1. Daftar / masuk ke [https://dashboard.render.com](https://dashboard.render.com) menggunakan akun **GitHub** (tanpa kartu kredit).
2. Di dashboard Render, klik **New +** → pilih **Blueprint**.
3. Hubungkan repositori GitHub proyek ini, lalu pilih **Branch: `optimized`** (Render otomatis membaca file `render.yaml` di root repo).
4. Saat diminta mengisi Environment Group **`blackstone-shared-secrets`**, masukkan 3 nilai dari Langkah 1:
   - `DB_URL`: `jdbc:mysql://<HOST>:4000/blackstone_db?sslMode=REQUIRED&serverTimezone=Asia/Jakarta`
   - `DB_USERNAME`: `<USER_TIDB>`
   - `DB_PASSWORD`: `<PASSWORD_TIDB>`
   - *(Nilai `JWT_SECRET` sudah ter-generate otomatis dan otomatis dipakai bersama oleh Spring Boot dan FastAPI AI.)*
5. Klik **Apply** / **Deploy Blueprint**. Tunggu build Docker Spring Boot & FastAPI selesai (~3–6 menit pertama).

---

## Langkah 4 — Verifikasi Deployment Fullstack

1. **Cek Health Backend Core API**:
   Buka `https://<nama-core-api>.onrender.com/api/health` → harus mengembalikan:
   ```json
   {"status":"ONLINE","service":"blackstone-core-api","timestamp":...}
   ```
2. **Cek Health AI Vision Engine**:
   Buka `https://<nama-ai>.onrender.com/api/ai/health` → harus mengembalikan:
   ```json
   {"status":"ONLINE","model":"Blackstone-FaceVision-v2.1","auth_configured":true,...}
   ```
3. **Cek Web Showcase + Koneksi Live ke Database & AI**:
   - Buka `https://<nama-web>.onrender.com`.
   - Jika nama service Render Anda berbeda dari default (`blackstone-core-api` / `blackstone-ai-vision`), masukkan URL service Anda pada panel kanan **CORE API URL** dan **AI ENGINE URL**, lalu klik **Cek Koneksi Backend & AI Live**.
   - Buka layar **10. Login & Error Database** → klik **ISI OTOMATIS AKUN DEMO** → klik **MASUK** untuk menguji login langsung ke Spring Boot + TiDB Cloud MySQL.
   - Uji **GET `/api/barbers/1/schedule`**, **POST `/api/orders/create`**, **POST `/api/ai/scan-face`**, dan **10s GPS Ping** langsung dari panel kanan.
   - *(Opsional: Anda juga bisa membagikan URL dengan query parameter langsung agar dosen tidak perlu mengetik ulang URL, misalnya: `https://<web>.onrender.com/?api=https://<core>.onrender.com/api&ai=https://<ai>.onrender.com/api/ai`)*
