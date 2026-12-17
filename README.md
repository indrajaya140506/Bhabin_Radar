# BHABIN RADAR
### Aplikasi Pelaporan Masyarakat Berbasis Mobile

<p align="center">

**Sistem Informasi Pelaporan Kejadian dan Pemantauan Penanganan Laporan Masyarakat**

Dibangun menggunakan Flutter dan Supabase.

</p>

---

## Tentang Proyek

**BHABIN RADAR** merupakan aplikasi mobile yang dikembangkan untuk mempermudah masyarakat dalam menyampaikan laporan kejadian atau permasalahan keamanan dan ketertiban di lingkungan sekitar.

Aplikasi ini menghubungkan masyarakat dengan Admin yang bertanggung jawab menangani laporan berdasarkan wilayah tugasnya. Masyarakat dapat mengirimkan laporan dengan melampirkan foto dan koordinat lokasi kejadian, sedangkan Admin dapat memeriksa, memverifikasi, serta memperbarui status penanganan laporan.

Melalui BHABIN RADAR, proses pelaporan diharapkan menjadi lebih mudah, terstruktur, transparan, dan dapat dipantau oleh masyarakat.

## Tujuan Pengembangan

1. Mempermudah masyarakat dalam menyampaikan laporan kejadian secara digital.
2. Menyediakan sistem pengelolaan laporan berdasarkan wilayah tugas Admin.
3. Memudahkan proses verifikasi dan pemantauan status laporan.
4. Menyediakan informasi perkembangan laporan melalui notifikasi.
5. Meningkatkan efektivitas pengelolaan laporan masyarakat melalui teknologi mobile.

## Fitur Utama

### 1. Autentikasi dan Hak Akses
- Registrasi akun masyarakat.
- Login menggunakan email dan password.
- Pengelolaan sesi pengguna.
- Pembagian hak akses berdasarkan role User dan Admin.
- Pembatasan akses data menggunakan Row Level Security (RLS).

### 2. Pelaporan Masyarakat
- Membuat laporan kejadian.
- Mengisi judul, kategori, dan kronologi kejadian.
- Mengambil foto menggunakan kamera.
- Memilih foto dari galeri.
- Mengambil koordinat lokasi menggunakan GPS.
- Memeriksa kembali laporan sebelum dikirim.

### 3. Pengelolaan Laporan
- Melihat daftar laporan.
- Melihat detail laporan.
- Memverifikasi laporan masyarakat.
- Memperbarui status penanganan laporan.
- Mengelola laporan sesuai wilayah kewenangan Admin.

### 4. Riwayat dan Pemantauan
- Melihat riwayat laporan yang pernah dibuat.
- Memantau perkembangan status laporan.
- Melihat informasi detail laporan.

### 5. Notifikasi
- Pemberitahuan laporan berhasil dikirim.
- Pemberitahuan laporan baru untuk Admin wilayah terkait.
- Pemberitahuan perubahan status laporan untuk User.
- Penyimpanan notifikasi dalam Supabase.
- Integrasi Firebase Cloud Messaging (FCM) sebagai kanal push notification melalui server sesuai kontrak teknis proyek.

### 6. Pengelolaan Profil
- Melihat informasi profil pengguna.
- Mengubah informasi profil.
- Mengelola informasi akun.
- Mengubah password melalui mekanisme autentikasi.

## Pengguna Aplikasi

| Role | Deskripsi dan Hak Akses |
|---|---|
| **User (Masyarakat)** | Melakukan registrasi, login, membuat laporan, mengunggah foto, menentukan lokasi kejadian, melihat riwayat, memantau status, dan menerima notifikasi. |
| **Admin** | Melihat laporan sesuai wilayah tugas, memverifikasi laporan, memperbarui status penanganan, dan menerima notifikasi laporan baru. |

## Alur Kerja Aplikasi

```mermaid
flowchart TD
    A([Mulai]) --> B[Login / Registrasi]
    B --> C{Pilih Role}
    C -->|User| D[Dashboard User]
    C -->|Admin| E[Dashboard Admin]

    D --> F[Membuat Laporan]
    F --> G[Input Kronologi, Foto, dan GPS]
    G --> H[Review Laporan]
    H --> I[Kirim Laporan]

    I --> J[Laporan Tersimpan]
    J --> K[Admin Menerima Laporan]
    K --> L[Verifikasi Laporan]
    L --> M[Proses Penanganan]
    M --> N[Perbarui Status]
    N --> O[Notifikasi ke User]
    O --> P[User Memantau Status]
    P --> Q([Selesai])

    E --> K
```

## Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| **Flutter** | Framework pengembangan aplikasi mobile. |
| **Dart** | Bahasa pemrograman aplikasi. |
| **Supabase** | Backend, database, autentikasi, dan penyimpanan data. |
| **PostgreSQL** | Sistem manajemen database relasional Supabase. |
| **Supabase Storage** | Penyimpanan foto laporan. |
| **Firebase Core** | Inisialisasi layanan Firebase. |
| **Firebase Cloud Messaging** | Layanan push notification. |
| **GPS / Geolocation** | Mengambil koordinat lokasi kejadian. |
| **Camera & Image Picker** | Mengambil dan memilih foto laporan. |
| **Flutter Map / OpenStreetMap** | Menampilkan informasi lokasi pada peta sesuai implementasi proyek. |
| **Git & GitHub** | Version control dan kolaborasi pengembangan. |

## Arsitektur Aplikasi

BHABIN RADAR menggunakan pendekatan arsitektur **Screen – Provider – Repository** untuk memisahkan tampilan, pengelolaan state, dan akses data.

```text
lib/
│
├── core/
│   ├── services/
│   ├── routing/
│   └── ...
│
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── reports/
│   ├── notifications/
│   ├── profile/
│   └── ...
│
└── main.dart
```

**Penjelasan lapisan arsitektur:**

- **Screen:** Menampilkan antarmuka dan menerima interaksi pengguna.
- **Provider:** Mengelola state, validasi alur, dan komunikasi antara Screen dengan Repository.
- **Repository:** Mengelola akses data dan komunikasi dengan backend.
- **Core:** Menyimpan layanan bersama, konfigurasi, dan komponen inti aplikasi.

Struktur aktual mengikuti perkembangan dan konvensi repository.

## Keamanan dan Pengelolaan Data

Aspek keamanan menjadi salah satu perhatian dalam pengembangan BHABIN RADAR.

- Autentikasi menggunakan Supabase Auth.
- Pembatasan hak akses berdasarkan role.
- RLS untuk melindungi data berdasarkan kewenangan pengguna.
- Pengelolaan foto laporan melalui Supabase Storage.
- Kredensial rahasia server tidak disimpan dalam aplikasi Flutter.
- Pengiriman FCM dilakukan melalui mekanisme server yang disepakati.
- Data laporan dan notifikasi dikelola sesuai hak akses masing-masing pengguna.

## Anggota Kelompok

Proyek BHABIN RADAR dikembangkan secara kolaboratif oleh lima mahasiswa.

| No. | Nama Anggota | NIM |
|---:|---|---|
| 1 | **Komang Indrajaya Darmawiguna** | 2455011001 |
| 2 | **Michael Marcel Hartono** | 2455011003 |
| 3 | **I Gusti Made Wahyu Nugraha** | 2455011005 |
| 4 | **Suniaramana Mardana Putra** | 2455011006 |
| 5 | **Gede Ananda Karunia Putra** | 2455011010 |

**Program Studi:** Teknologi Rekayasa Perangkat Lunak (TRPL)  
**Universitas:** Universitas Pendidikan Ganesha (Undiksha)

## Pembagian Tanggung Jawab

Pengembangan dilakukan berdasarkan pembagian task agar setiap anggota memiliki tanggung jawab yang jelas.

| Anggota | Fokus Tanggung Jawab |
|---|---|
| Komang Indrajaya Darmawiguna | Pelaporan dan notifikasi (T06, T12). |
| Michael Marcel Hartono | Dashboard dan integrasi perubahan status laporan. |
| I Gusti Made Wahyu Nugraha | Backend, database, Storage, dan keamanan data. |
| Suniaramana Mardana Putra | Profil pengguna dan riwayat laporan. |
| Gede Ananda Karunia Putra | Navigasi, kamera, GPS, dan peta. |

Pembagian ini mengikuti koordinasi dan pembagian task kelompok.

## Persyaratan Sistem

Sebelum menjalankan proyek, pastikan perangkat telah memiliki:

- Flutter SDK.
- Dart SDK.
- Git.
- Visual Studio Code atau IDE Flutter lainnya.
- Android Studio atau perangkat target yang didukung.
- Akun dan proyek Supabase.
- Konfigurasi Firebase apabila menggunakan fitur FCM.

## Cara Instalasi dan Menjalankan Proyek

### 1. Clone Repository

```bash
git clone https://github.com/indrajaya140506/Bhabin_Radar.git
```

### 2. Masuk ke Folder Proyek

```bash
cd Bhabin_Radar
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Konfigurasi Environment

Siapkan konfigurasi Supabase sesuai dokumentasi proyek.

Jangan memasukkan API key rahasia, service role key, atau kredensial server ke dalam repository publik.

### 5. Konfigurasi Firebase

Jika menggunakan FCM, lakukan konfigurasi Firebase sesuai platform yang digunakan.

File konfigurasi lokal harus mengikuti aturan `.gitignore` dan kebijakan keamanan repository. Kredensial pengirim FCM hanya boleh disimpan di lingkungan server.

### 6. Jalankan Aplikasi

```bash
flutter run
```

### 7. Jalankan Analisis Kode

```bash
flutter analyze
```

### 8. Jalankan Pengujian

```bash
flutter test
```

## Pengujian Aplikasi

Pengujian dilakukan untuk memastikan setiap bagian aplikasi berjalan sesuai kebutuhan.

Jenis pengujian yang digunakan:

- **Unit Testing:** Menguji fungsi, model, dan validasi data.
- **Provider Testing:** Menguji pengelolaan state dan alur data.
- **Widget Testing:** Menguji komponen dan tampilan aplikasi.
- **Integration Testing:** Menguji integrasi aplikasi dengan layanan backend.
- **Manual Testing:** Menguji fungsi aplikasi secara langsung pada perangkat atau emulator.

## Penggunaan AI dalam Pengembangan

Dalam proses pengembangan BHABIN RADAR, kelompok memanfaatkan AI sebagai alat bantu produktivitas dan pembelajaran.

Beberapa alat yang digunakan antara lain:

- **GitHub Copilot:** Membantu penulisan, analisis, dan perbaikan kode.
- **ChatGPT:** Membantu analisis kebutuhan, penyusunan dokumentasi, pemecahan masalah, dan pembuatan prompt.
- **Antigravity:** Mendukung proses pengembangan aplikasi berbantuan AI.

AI digunakan sebagai alat bantu, bukan pengganti pemahaman dan tanggung jawab pengembang. Setiap anggota tetap bertanggung jawab memeriksa, memahami, menguji, dan mengevaluasi kode yang digunakan.

## Repository

<https://github.com/indrajaya140506/Bhabin_Radar>

## Status Pengembangan

BHABIN RADAR dikembangkan sebagai proyek akademik dalam kegiatan perkuliahan dan terus disempurnakan melalui kolaborasi tim.

Fitur, integrasi backend, keamanan, dan pengujian disesuaikan dengan hasil implementasi serta keputusan teknis kelompok.

---

<p align="center">

**BHABIN RADAR**

*Melaporkan Lebih Mudah, Menangani Lebih Terarah.*

Dikembangkan dengan semangat kolaborasi dan inovasi digital.

**Universitas Pendidikan Ganesha**

</p>