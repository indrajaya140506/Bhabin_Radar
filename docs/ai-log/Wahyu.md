# AI Development Log

**Anggota:** Wahyu

### Task: T03

- **Tanggal:** 2026-12-15
- **ID Task:** T03

### Prompt asli

```text
baca dulu TO 3 di TASKS.md
```

Kemudian prompt lanjutan:

```text
kerjakan TO 3, tanpa menggunakan terminal, jika ada perintah terminal, biarkan saya eksekusi manual.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Membaca gate keputusan T03, PRD, dan ARCHITECTURE untuk memastikan batas deferred tidak dilanggar.
2. Membuat migrasi PostgreSQL/Supabase untuk profil, laporan, tindak lanjut, notifikasi, counter nomor harian, RLS, dan Storage privat.
3. Menambahkan penanda status implementasi awal pada TASKS dan menjaga detail wilayah/signed URL tetap sebagai deferred.
4. Mencatat laporan hasil pengujian manual yang disampaikan mahasiswa.

### File dibuat atau diubah

- `supabase/migrations/202612150001_t03_core_schema.sql`
- `docs/TASKS.md`
- `docs/ai-log/Wahyu.md`

### Laporan hasil pengujian manual dari mahasiswa

- **Tanggal:** 2026-12-15
- Mahasiswa melaporkan pengujian berhasil.
- Akun User belum dapat diubah menjadi Admin karena `region_id`/wilayah pengujian belum tersedia; provisioning Admin masih memerlukan mekanisme yang sesuai.

### Verifikasi Mahasiswa

### Task: Splash Screen (Flash Screen)

- **Tanggal:** 2026-12-18
- **ID Task:** Splash Screen (tidak tercantum di TASKS.md)

### Prompt asli

```text
Saya ingin membuat **Splash Screen (Flash Screen)** untuk aplikasi Flutter Bhabin Radar dengan menggunakan logo B yang telah saya berikan sebagai identitas utama aplikasi.

**Fokus utama:**
Buat splash screen yang modern, elegan, profesional, dan memiliki animasi serta transisi yang halus ketika pengguna pertama kali membuka aplikasi.

### 1. Desain Splash Screen

- Gunakan logo B yang sudah saya berikan sebagai elemen utama.
- Pertahankan bentuk dan identitas logo. Jangan mengganti desain logo dengan logo lain.
- Gunakan warna burgundy gelap sebagai warna utama background, dipadukan dengan warna yang sesuai dengan identitas logo.
- Buat tampilan minimalis, bersih, dan premium.
- Logo harus berada di tengah layar dengan proporsi yang tepat.
- Hindari elemen visual yang terlalu ramai.

### 2. Animasi dan Transisi
Buat animasi pembukaan yang elegan dengan urutan:

- Background muncul dengan transisi fade-in.
- Logo B muncul menggunakan kombinasi efek fade-in dan scale-up secara perlahan.
- Tambahkan efek visual subtle seperti soft glow atau highlight yang tidak berlebihan.
- Setelah animasi selesai, tampilkan transisi fade-out menuju halaman utama aplikasi.
- Pastikan animasi berjalan smooth dan tidak terasa lambat.

### 3. Ketentuan Teknis

- Implementasikan menggunakan Flutter dengan struktur kode yang sudah digunakan dalam project.
- Splash screen hanya ditampilkan ketika aplikasi pertama kali dibuka atau saat aplikasi dijalankan ulang.
- Gunakan mekanisme navigasi yang sudah tersedia dalam project.
- Pastikan tidak terjadi konflik dengan sistem routing, autentikasi, maupun session management.
- Perhatikan lifecycle aplikasi agar splash screen tidak menyebabkan navigasi berulang.
- Gunakan durasi animasi yang proporsional dan responsif terhadap berbagai ukuran layar.

### 4. Batasan Perubahan (SANGAT PENTING)

- HANYA fokus pada pembuatan dan implementasi Splash Screen.
- Jangan mengubah fitur, fungsi, logika bisnis, maupun tampilan halaman lain.
- Jangan mengubah sistem autentikasi, Supabase, API, database, state management, maupun konfigurasi routing yang tidak diperlukan.
- Jangan melakukan refactoring pada file lain yang tidak berkaitan dengan implementasi Splash Screen.
- Jangan menghapus atau mengurangi fitur yang sudah tersedia.
- Pertahankan seluruh struktur dan arsitektur project yang sekarang.

### 5. Pemeriksaan Akhir
Setelah implementasi:

- Pastikan aplikasi dapat dijalankan seperti sebelumnya.
- Pastikan splash screen muncul sebelum halaman utama.
- Pastikan navigasi setelah splash screen tetap mengikuti alur autentikasi yang sudah ada.
- Pastikan tidak ada error atau regresi pada fitur lainnya.
**Instruksi terakhir:** Sebelum melakukan perubahan, periksa terlebih dahulu struktur project dan sistem routing yang sudah ada. Pilih pendekatan implementasi paling minimal dengan perubahan file sesedikit mungkin. Jangan mengubah bagian lain di luar kebutuhan Splash Screen.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Membuat splash beranimasi fade/scale dengan glow halus dan warna burgundy menggunakan logo B yang disediakan.
2. Menampilkan splash satu kali per peluncuran di root `main.dart`, tanpa mengubah GoRouter; child aplikasi tetap terpasang agar inisialisasi sesi tidak terulang.
3. Mendaftarkan aset logo dan menambahkan widget test untuk memastikan splash tampil lebih dulu, lalu halaman aplikasi kembali interaktif.

### File dibuat atau diubah

- `assets/images/logo_bhabin_radar.png` (aset disediakan mahasiswa)
- `pubspec.yaml`
- `lib/main.dart`
- `lib/app/screens/splash_screen.dart`
- `test/app/screens/splash_screen_test.dart`
- `docs/ai-log/Wahyu.md`

### Verifikasi teknis

- `dart format` pada file Dart yang diubah: selesai.
- `flutter test test/app/screens/splash_screen_test.dart`: 1 test lulus.
- `flutter test test/app/routing/app_router_test.dart`: 20 test lulus.
- `flutter analyze --no-fatal-infos`: selesai tanpa error/warning; `flutter analyze` biasa mencatat 42 info deprecation `package:flutter/material.dart`.

### Verifikasi Mahasiswa


### Task: T04 (bantuan implementasi Wahyu)

- **Tanggal:** 2026-12-15
- **ID Task:** T04

### Prompt asli

```text
baca dulu T 04 di TASKS.md, sebenarnya adalah ini tugas Sunia, tapi saya (wahyu) amembantu nya karena dia sedang sibuk.
kerjakan T 04.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Membaca T04, PRD, ARCHITECTURE, serta aturan kepemilikan dan keputusan teknis.
2. Mengimplementasikan Supabase Auth, sesi/role server, form login/registrasi User-only, verifikasi/resend email, ubah email, ubah password, logout, dan konfigurasi environment aman.
3. Membuat migrasi sinkronisasi profil Auth T04 serta memperbarui dokumentasi dan test yang terkait.
4. Memverifikasi 31 test (23 melalui `flutter test test`, 8 melalui target eksplisit) dan menjalankan analyzer; integrasi Supabase nyata serta migrasi masih perlu diverifikasi manual.

### File dibuat atau diubah

- `.gitignore`
- `env/example.json`
- `pubspec.yaml`
- `pubspec.lock`
- `analysis_options.yaml`
- `lib/main.dart`
- `lib/app/app.dart`
- `lib/app/routing/`
- `lib/app/screens/auth_form_validators.dart`
- `lib/app/screens/login_screen.dart`
- `lib/app/screens/register_screen.dart`
- `lib/app/screens/change_email_screen.dart`
- `lib/app/screens/change_password_screen.dart`
- `lib/app/screens/navigation_placeholder_screen.dart`
- `lib/core/config/supabase_config.dart`
- `lib/features/auth/`
- `supabase/migrations/202612150002_t04_auth_profile_sync.sql`
- `test/app/screens/auth_form_validators_test.dart`
- `test/app/routing/app_router_test.dart`
- `test/features/auth/auth_provider_test.dart`
- `test/support/fake_auth_repository.dart`
- `test/widget_test.dart`
- `docs/TASKS.md`
- `docs/ARCHITECTURE.md`
- `docs/ai-log/Wahyu.md`

### Verifikasi teknis

- Flutter 3.50.3 / Dart 3.14.3 digunakan dari SDK terpisah; constraint project tidak diubah.
- `flutter test test`: 23 test lulus.
- `flutter test test/features/auth/auth_provider_test.dart test/app/screens/auth_form_validators_test.dart`: 8 test lulus.
- `flutter analyze --no-fatal-infos`: tidak ada error/warning; 12 info deprecation `package:flutter/material.dart` pada SDK tersebut.
- Belum diuji terhadap project Supabase nyata. Mahasiswa perlu mengisi `env/dev.json`, mengaktifkan Confirm email, lalu menerapkan migrasi T04 setelah migrasi T03 dan menguji alur Auth.

### Verifikasi Mahasiswa


### Task: DK-13 — Dokumentasi provisioning akun Admin

- **Tanggal:** 2026-12-15
- **ID Task:** DK-13

### Prompt asli

```text
KEPUTUSAN KELOMPOK – PROVISIONING AKUN ADMIN BHABIN RADAR

Kelompok menetapkan prosedur resmi pembuatan akun Admin sebagai berikut:

1. Akun Admin dibuat oleh operator atau pengelola sistem yang dipercaya melalui Supabase Dashboard → Authentication → Users → Add User.
2. Akun Admin tidak dibuat melalui registrasi publik aplikasi.
3. Setelah akun Auth dibuat, operator menetapkan role `admin` pada profil pengguna menggunakan mekanisme database yang memiliki hak istimewa.
4. Setiap Admin wajib memiliki `region_id` yang mengacu pada wilayah tugas yang sudah terdaftar.
5. Penetapan dan perubahan role serta wilayah tugas hanya boleh dilakukan oleh operator yang berwenang.
6. Admin menggunakan halaman Login yang sama dengan User.
7. Aplikasi mengarahkan Admin ke Dashboard Admin setelah identitas dan role berhasil diverifikasi.
8. Pengguna biasa tidak boleh mengubah role atau wilayah tugasnya sendiri.
9. Jangan menggunakan Supabase Service Role Key di aplikasi Flutter.
10. RLS/database tetap menjadi lapisan keamanan utama untuk membatasi akses Admin berdasarkan wilayah.

Sebelum membuat implementasi:
- Periksa hasil T03 dan struktur tabel profiles serta tabel wilayah yang benar-benar tersedia.
- Periksa trigger pembuatan profil setelah registrasi Auth.
- Jangan mengarang nama tabel, kolom, enum, atau fungsi.
- Jika skema belum mendukung provisioning ini, laporkan kebutuhan perubahan terlebih dahulu.
- Jangan menjalankan SQL yang belum diverifikasi terhadap skema aktual.

Dokumentasikan prosedur ini pada docs/TASKS.md dan docs/ARCHITECTURE.md, khususnya DK-13.

Git workflow:
- Kerjakan hanya pada branch main.
- Jangan membuat atau berpindah branch.
- Jangan melakukan commit, merge, stash, atau push.
- Semua operasi Git dilakukan manual oleh mahasiswa.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Memeriksa migrasi T03/T04, trigger Auth, perlindungan role/wilayah, dan policy cakupan laporan.
2. Mendokumentasikan prosedur Admin yang disetujui dan blocker skema/mekanisme database di TASKS dan ARCHITECTURE.
3. Tidak mengubah SQL, skema, aplikasi, atau data Supabase; tidak melakukan staging/commit.

### File dibuat atau diubah

- `docs/TASKS.md`
- `docs/ARCHITECTURE.md`
- `docs/ai-log/Wahyu.md`

### Verifikasi Mahasiswa


### Task: DK-13 — Analisis lanjutan struktur wilayah

- **Tanggal:** 2026-12-15
- **ID Task:** DK-13

### Prompt asli

```text
Lakukan analisis lanjutan terhadap ketidaksesuaian struktur wilayah pada project Bhabin Radar.

Temuan sebelumnya:
1. Belum terdapat katalog wilayah.
2. profiles belum memiliki relasi region_id yang konsisten.
3. Terdapat penggunaan profiles.wilayah_tugas.
4. reports menggunakan reports.region_id.
5. Trigger keamanan mencegah perubahan role dan wilayah secara langsung.

Tugas:
1. Periksa seluruh migration SQL dan kebijakan RLS yang berkaitan dengan profiles, reports, role, dan wilayah.
2. Identifikasi semua fungsi, trigger, dan policy yang menggunakan wilayah_tugas atau region_id.
3. Buat analisis dampak jika kelompok memilih region_id sebagai standar tunggal.
4. Usulkan struktur tabel regions dan relasi foreign key.
5. Usulkan mekanisme provisioning Admin yang tetap mempertahankan keamanan trigger dan RLS.
6. Buat urutan migration yang diperlukan beserta strategi menjaga data yang sudah ada.
7. Identifikasi perubahan pada repository Flutter yang mungkin diperlukan.

BATASAN:
- Jangan menjalankan SQL.
- Jangan mengubah database Supabase.
- Jangan menonaktifkan trigger atau RLS.
- Jangan mengubah migration yang sudah ada.
- Jangan membuat akun Admin.
- Jangan mengubah kode aplikasi.
- Jangan menganggap rekomendasi sebagai keputusan kelompok.

Output berupa laporan analisis, daftar file terkait, risiko, dan usulan migration untuk dibahas bersama kelompok.

Catat pekerjaan pada AI Log anggota yang benar-benar mengerjakan analisis ini. Jangan melakukan operasi Git.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menelusuri kedua migration SQL, seluruh policy RLS, fungsi/trigger, dan referensi wilayah pada Flutter, test, serta dokumentasi terkait.
2. Mencatat ketidaksesuaian `wilayah_tugas`/`region_id`, dampak normalisasi, risiko akses lintas wilayah, dan rencana migration bertahap sebagai rekomendasi.
3. Tidak menjalankan SQL, mengubah database, migration, aplikasi, atau keputusan kelompok; tidak menggunakan Git.

### File dibuat atau diubah

- `docs/ai-log/Wahyu.md`

### Verifikasi Mahasiswa


### Task: T01 — Penetapan standar wilayah

- **Tanggal:** 2026-12-15
- **ID Task:** T01 (lanjutan; DK-02 dan DK-13)

### Prompt asli

```text
LANJUTAN T01 – PENETAPAN STANDAR WILAYAH BHABIN RADAR

Berdasarkan hasil analisis Wahyu, berikut keputusan teknis yang disetujui untuk dijadikan acuan perencanaan:

1. `region_id` menjadi standar tunggal identitas wilayah.
2. Direncanakan tabel katalog `regions`.
3. `profiles.region_id` menjadi referensi wilayah tugas Admin.
4. `reports.region_id` menjadi referensi wilayah laporan.
5. Untuk kebutuhan UAS, satu Admin memiliki satu wilayah tugas.
6. `profiles.wilayah_tugas` dipertahankan sementara sebagai kolom legacy sampai proses migrasi dan verifikasi selesai.
7. Provisioning Admin dilakukan melalui mekanisme operator tepercaya.
8. Trigger perlindungan dan RLS tidak boleh dinonaktifkan untuk mempermudah migrasi.
9. Data wilayah tidak boleh ditebak atau diisi menggunakan data fiktif.

TUGAS:

1. Dokumentasikan keputusan ini pada DK terkait di docs/TASKS.md dan docs/ARCHITECTURE.md.
2. Tandai keputusan yang sudah disepakati dan pisahkan detail implementasi yang masih Deferred.
3. Susun daftar migration yang diperlukan tanpa menjalankan SQL.
4. Prioritaskan evaluasi policy profiles_select_own_or_admin karena saat ini is_admin() hanya memeriksa role.
5. Evaluasi seluruh policy laporan, report_updates, dan private Storage.
6. Pastikan mekanisme provisioning Admin tetap aman dan tidak melewati trigger secara tidak sah.
7. Identifikasi kebutuhan data wilayah resmi yang masih harus disediakan kelompok.
8. Periksa dampak perubahan terhadap Flutter dan test.

BATASAN:
- Jangan menjalankan SQL.
- Jangan mengubah database Supabase.
- Jangan mengubah migration yang sudah ada.
- Jangan menghapus kolom wilayah_tugas.
- Jangan membuat akun Admin.
- Jangan mengarang daftar wilayah.
- Jangan menonaktifkan trigger atau RLS.
- Jangan mengubah kode aplikasi.

AI Log:
Catat aktivitas pada AI Log anggota yang benar-benar mengerjakan pekerjaan ini.

Git:
- Tetap di branch main.
- Jangan membuat atau berpindah branch.
- Jangan melakukan commit, merge, stash, atau push.

Berikan laporan akhir berisi keputusan yang didokumentasikan, detail yang masih Deferred, daftar migration yang direncanakan, risiko keamanan, dan file yang berubah.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Mendokumentasikan keputusan standar `region_id`, satu wilayah per Admin, dan retensi sementara kolom legacy pada DK-02/DK-13.
2. Mencatat rencana migration bertahap, evaluasi RLS profil/laporan/Storage, provisioning operator, kebutuhan data resmi, serta dampak Flutter/test.
3. Tidak menjalankan SQL, mengubah database, migration, atau kode aplikasi; tidak menggunakan Git.

### File dibuat atau diubah

- `docs/TASKS.md`
- `docs/ARCHITECTURE.md`
- `docs/ai-log/Wahyu.md`

### Verifikasi Mahasiswa


### Task: T04 — Penyelarasan profil Auth dengan standar region_id

- **Tanggal:** 2026-12-15
- **ID Task:** T04 (lanjutan T01/DK-02)

### Prompt asli

```text
Lanjutkan pengerjaan T04 dengan mengacu pada keputusan terbaru T01 mengenai standar wilayah.

Ketentuan:
1. Gunakan `region_id` sebagai standar wilayah sesuai dokumentasi.
2. Pertahankan `wilayah_tugas` sebagai kolom legacy selama masa kompatibilitas.
3. Jangan mengasumsikan daftar wilayah resmi atau membuat pemetaan wilayah berdasarkan perkiraan.
4. Jangan menonaktifkan trigger dan RLS.
5. Jangan menggunakan Supabase Service Role Key di aplikasi Flutter.
6. Perhatikan bahwa `profiles_select_own_or_admin` dan `admin_can_access_report` masih memiliki risiko yang telah dicatat dalam dokumentasi.
7. Jangan mengubah migration lama atau melakukan perubahan database di luar cakupan T04.
8. Jika implementasi T04 membutuhkan keputusan yang masih Deferred, hentikan bagian tersebut dan laporkan kebutuhan keputusan terlebih dahulu.

Periksa PRD.md, ARCHITECTURE.md, TASKS.md, migration T03 dan T04, serta AI Log sebelum mengubah kode.

Seluruh operasi Git dilakukan manual oleh mahasiswa. Jangan membuat branch, checkout, commit, merge, stash, pull, atau push.

Setelah selesai, laporkan file yang berubah, implementasi yang dilakukan, hasil pengujian, dan hal yang masih tertunda. Catat AI Log berdasarkan mahasiswa yang benar-benar menjalankan implementasi.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menjadikan `region_id` satu-satunya field wilayah pada model Auth dan query profil, tanpa menghapus kolom legacy di database.
2. Menolak profil Admin tanpa `region_id` non-kosong; tidak melakukan fallback dari `wilayah_tugas`.
3. Menambahkan test parser untuk nilai canonical, fallback legacy, dan profil User tanpa wilayah.

### File dibuat atau diubah

- `lib/features/auth/models/profile.dart`
- `lib/features/auth/data/auth_repository.dart`
- `test/support/fake_auth_repository.dart`
- `test/features/auth/auth_provider_test.dart`
- `test/features/auth/profile_test.dart`
- `docs/TASKS.md`
- `docs/ARCHITECTURE.md`
- `docs/ai-log/Wahyu.md`

### Verifikasi teknis

- `dart format` pada lima file Dart: selesai.
- `flutter test test`: 26 test lulus.
- `flutter test test/features/auth/auth_provider_test.dart test/features/auth/profile_test.dart`: 8 test lulus.
- `flutter analyze --no-fatal-infos`: tanpa error/warning; 12 info deprecation `package:flutter/material.dart`. Perintah `flutter analyze` biasa berstatus gagal akibat info tersebut.

### Verifikasi Mahasiswa


### Task: T03 — Katalog wilayah Provinsi Bali

- **Tanggal:** 2026-12-15
- **ID Task:** T03 (lanjutan DK-02)

### Prompt asli

```text
Saya ingin melanjutkan pengembangan database Bhabin Radar dengan cakupan wilayah seluruh Provinsi Bali.

**Tujuan:**
Menyiapkan struktur database wilayah bertingkat:
1. Province: Provinsi Bali.
2. Regency: 8 kabupaten dan 1 kota di Bali.
3. District: seluruh 57 kecamatan di Bali.

**Referensi data:** BPS Provinsi Bali, tabel Nama Kecamatan Menurut Kabupaten/Kota di Provinsi Bali.

**Ketentuan implementasi:**
- Baca terlebih dahulu `AGENTS.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/TASKS.md`, dan seluruh migration yang sudah ada.
- Periksa `git branch --show-current` dan `git status --short`.
- Wajib tetap di branch `main`.
- Jangan mengubah, menghapus, menimpa, atau merapikan perubahan staged maupun unstaged yang sudah ada.
- Jangan melakukan commit, push, pull, stash, reset, checkout, merge, atau operasi Git lainnya.
- Pertahankan hanya dua role: `user` dan `admin`.
- Jangan membuat registrasi Admin publik.
- Siapkan rancangan tabel `provinces`, `regencies`, dan `districts` dengan relasi foreign key.
- Rancang relasi wilayah tugas Admin menggunakan `district_id`.
- Rancang relasi wilayah laporan menggunakan `district_id`.
- Periksa kompatibilitas dengan kolom `region_id` yang sudah ada sebelum menentukan strategi migrasi.
- Jangan langsung menghapus atau mengganti `wilayah_tugas` tanpa migrasi yang aman.
- Periksa fungsi `admin_can_access_report()` dan seluruh policy RLS agar akses Admin hanya sesuai wilayah tugasnya.
- Jangan memberikan akses baca seluruh profil kepada semua Admin tanpa alasan otorisasi yang jelas.
- Jangan membuat fungsi provisioning Admin yang melewati mekanisme keamanan yang sudah ada.
- Jangan mengarang koordinat atau batas poligon kecamatan.
- Jangan mengubah kode Flutter, model Dart, repository client, atau UI karena pekerjaan ini berfokus pada database T03.

**Penting:**
DK-02 masih memerlukan persetujuan kelompok mengenai model wilayah, sumber batas wilayah, dan pencocokan spasial. Jika belum disetujui, jangan menerapkan kebijakan poligon atau mengklaim validasi GPS sudah aman.

**Tahapan kerja:**
1. Audit kondisi migration dan skema yang sudah ada.
2. Tampilkan rencana perubahan dan potensi konflik.
3. Buat migration baru dengan nama timestamp yang belum digunakan, tanpa mengedit migration lama.
4. Masukkan data awal 1 provinsi, 9 kabupaten/kota, dan 57 kecamatan berdasarkan referensi BPS.
5. Pastikan migration aman dijalankan dan tidak menghapus data lama.
6. Siapkan SQL pengujian relasi wilayah dan akses RLS.
7. Jangan menjalankan migration ke Supabase produksi.

Setelah selesai, laporkan daftar file yang berubah, struktur tabel, hasil pemeriksaan, risiko yang masih tertunda, dan perintah pengujian. Biarkan seluruh perubahan tetap unstaged.
```

### Klarifikasi dan persetujuan kelompok

```text
Tetap gunakan `region_id` sebagai standar sesuai keputusan T01 sebelumnya. Namun, cakupan data wilayah diperluas untuk seluruh Provinsi Bali dengan hierarki Provinsi → Kabupaten/Kota → Kecamatan.

Tabel `provinces`, `regencies`, dan `districts` dapat disiapkan sebagai referensi wilayah. Nilai `region_id` pada tabel `profiles` dan `reports` tetap digunakan untuk mengidentifikasi kecamatan yang menjadi wilayah tugas Admin atau lokasi laporan.

Jangan mengganti nama kolom `region_id` menjadi `district_id` tanpa persetujuan kelompok.

Untuk sementara, implementasi dibatasi pada struktur hierarki dan relasi data wilayah. Validasi GPS berbasis poligon serta penentuan batas spasial ditunda sampai sumber data resmi tersedia dan DK-02 disetujui.

Jangan membuat migration sebelum konflik keputusan ini dicatat dan disetujui sesuai prosedur T01.

**Sumber resmi BPS Provinsi Bali:**
1. Publikasi: Wilayah Kerja Statistik Provinsi Bali 2024
   https://bali.bps.go.id/id/publication/2025/11/26/664a5beec57af472473e58ee/wilayah-kerja-statistik-provinsi-bali-2024.html
2. Tabel jumlah kecamatan menurut kabupaten/kota:
   https://bali.bps.go.id/id/statistics-table/3/S3pkSVdHdG1iVU50TXlzdlNYY3pZVzFVV1haVlFUMDkjMw%3D%3D/jumlah-kecamatan-menurut-kabupaten-kota-di-provinsi-bali--2025.html

**Catatan verifikasi:** Tabel statistik BPS tersebut mengonfirmasi jumlah 57 kecamatan, tetapi tidak menampilkan seluruh nama kecamatan. Publikasi *Wilayah Kerja Statistik Provinsi Bali 2024* merupakan dokumen resmi yang relevan untuk pemeriksaan nama dan kode wilayah. Jika daftar lengkap 57 nama belum dapat diperiksa langsung dari dokumen, tandai: **belum tersedia untuk diverifikasi**. Jangan mengarang atau mengasumsikan nama kecamatan.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Mencatat persetujuan DK-02 bahwa hierarki Bali menggunakan `region_id` yang tetap, dengan katalog provinsi, kabupaten/kota, dan kecamatan; validasi spasial tetap Deferred.
2. Memverifikasi 57 kode dan nama kecamatan terhadap publikasi PDF BPS Bali 2024.
3. Menambahkan migration katalog dan FK `NOT VALID` yang tidak mengubah data lama, serta SQL test untuk relasi dan RLS katalog; tidak menjalankan SQL/migration ke database.

### File dibuat atau diubah

- `docs/ARCHITECTURE.md`
- `docs/TASKS.md`
- `supabase/migrations/20261215150000_t03_bali_region_catalog.sql`
- `supabase/tests/20261215150000_bali_region_catalog.sql`
- `docs/ai-log/Wahyu.md`

### Verifikasi teknis

- Perbandingan otomatis terhadap publikasi BPS: 57/57 kode dan nama cocok.
- Parser PostgreSQL `pglast`: kedua file SQL dapat diparse; migration dan SQL test tidak dieksekusi.
- Migration belum diterapkan ke Supabase; RLS report/profile/update/Storage dan pencocokan GPS tetap Deferred.

### Verifikasi Mahasiswa


### Task: T09 — Implementasi bertahap Data Laporan dan Detail Admin

- **Tanggal:** 2026-12-17
- **ID Task:** T09

### Prompt asli

```text
sekarang adalah ganti nya saya membuat T09 . Lanjutkan buat T09 dan sesuaikan dengan Task yang sudah dibuat oleh teman saya sebelumnya. lanjutkan buat T 09 dan catat pekerjaan itu di AI LOG Wahyu.md.
```

### Klarifikasi implementasi bertahap

```text
Lanjutkan implementasi T09 secara bertahap dengan tetap menghormati pembagian tugas dan kepemilikan modul.

Ketentuan:

1. *Model laporan T06*
   - Jangan membuat atau mengubah model laporan bersama milik T06.
   - Jangan membuat model duplikat yang berpotensi bertentangan.
   - Gunakan interface atau DTO sementara hanya jika benar-benar diperlukan dan tidak menduplikasi kontrak domain.
   - Catat dependency terhadap T06.

2. *Routing T02*
   - Jangan mengubah atau mengambil alih konfigurasi routing yang menjadi tanggung jawab Nanda pada T02.
   - Siapkan screen dan komponen T09 secara mandiri.
   - Dokumentasikan route yang dibutuhkan untuk integrasi berikutnya.

3. *Keamanan RLS dan foto*
   - Jangan membuat policy RLS sendiri.
   - Jangan mengubah permission database.
   - Jangan mengakses private Storage secara langsung tanpa kontrak yang disepakati.
   - Jangan membuat signed URL atau mekanisme akses foto berdasarkan asumsi.
   - Gunakan mock repository untuk pengujian jika backend belum tersedia.

4. *Implementasi T09*
   - Kerjakan bagian UI, business logic, validasi, dan testing yang tidak bergantung pada dependency tertunda.
   - Pastikan tidak mengganggu pekerjaan T06, T02, dan T03.
   - Jangan menggunakan dummy data sebagai implementasi backend final.

5. *Dokumentasi*
   - Catat semua dependency yang masih BLOCKED.
   - Buat daftar kebutuhan integrasi dengan T06, T02, dan T03.
   - Jangan menandai T09 selesai sepenuhnya sebelum integrasi dan pengujian backend berhasil.

Lakukan audit terlebih dahulu, kemudian implementasikan bagian yang aman tanpa mengubah file milik task lain.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Mengaudit kontrak T09, model T06 yang belum tersedia, routing T02, serta batas RLS/Storage T03 yang masih Deferred.
2. Membuat repository Supabase read-only, projection presentasi T09, Provider, dan screen daftar/detail; foto privat dan route integrasi tetap diblokir.
3. Menambahkan test menggunakan fake repository serta mendokumentasikan blocker dan kebutuhan integrasi T06, T02, T03, dan T10.

### File dibuat atau diubah

- `lib/features/reports/data/admin_report_repository.dart`
- `lib/features/reports/presentation/providers/admin_report_provider.dart`
- `lib/features/reports/presentation/screens/admin_report_list_screen.dart`
- `lib/features/reports/presentation/screens/admin_report_detail_screen.dart`
- `test/support/fake_admin_report_repository.dart`
- `test/features/reports/admin_report_test.dart`
- `docs/TASKS.md`
- `docs/ai-log/Wahyu.md`

### Verifikasi teknis

- `dart format` pada enam file Dart T09: selesai.
- `flutter test test/features/reports/admin_report_test.dart`: 7 test lulus.
- `flutter test`: 33 test lulus.
- `flutter analyze`: berakhir dengan status gagal karena 15 info deprecation `package:flutter/material.dart`; `flutter analyze --no-fatal-infos` selesai tanpa error/warning, dengan 15 info tersebut.
- Integrasi Supabase nyata, isolasi RLS lintas wilayah, akses foto privat, signed URL, dan integrasi route belum diuji atau diselesaikan karena keputusan/kontrak terkait masih Deferred.
- T09 belum selesai sepenuhnya; jangan mengisi Verifikasi Mahasiswa sebelum pemeriksaan manual.

### Verifikasi Mahasiswa


### Task: T14 — Implementasi bertahap Profil Admin

- **Tanggal:** 2026-12-17
- **ID Task:** T14

### Prompt asli

```text
saya sudah di branch saya, dan task sebelum nya sudah dibuat, lanjut ke task 14 yaitu tugas saya wahyu.md. dan nanti catat juga di log wahyu.md untuk task 14 nya.

baca dulu task 14 di tasks.md dan kerjakan.
```

### Klarifikasi pelaksanaan

Pengguna memilih implementasi parsial. Repository bersama T13, routing T02, dan kontrak media privat T03 belum tersedia/disepakati; bagian yang bergantung padanya tetap diblokir dan T14 tidak ditandai selesai.

### Ringkasan tindakan (maksimal 4 baris)

1. Mengaudit acceptance criteria T14, model `Profile` dan AuthProvider T04, serta memastikan repository T13 dan layar profil belum tersedia.
2. Membuat screen profil/edit/password Admin; memakai AuthProvider T04, membatasi edit ke nama/telepon, dan tidak mengubah role/wilayah atau membuka foto privat.
3. Menyediakan callback injeksi untuk penyimpanan profil, email, dan integrasi route; menonaktifkan simpan sampai kontrak T13 tersedia.
4. Menambahkan test fake dan dokumentasi blocker integrasi T13, T02, T03, serta T04.

### File dibuat atau diubah

- `lib/features/profile/presentation/screens/admin_profile_screen.dart`
- `lib/features/profile/presentation/screens/admin_profile_edit_screen.dart`
- `lib/features/profile/presentation/screens/admin_change_password_screen.dart`
- `test/features/profile/admin_profile_test.dart`
- `docs/TASKS.md`
- `docs/ai-log/Wahyu.md`

### Verifikasi teknis

- `dart format` pada empat file Dart T14: selesai.
- `flutter test test/features/profile/admin_profile_test.dart`: 6 test lulus.
- `flutter test`: 39 test lulus.
- `flutter analyze` berakhir dengan status gagal karena 19 info deprecation `package:flutter/material.dart`; `flutter analyze --no-fatal-infos` selesai tanpa error/warning, dengan 19 info tersebut.
- Belum diuji terhadap Supabase nyata. Penyimpanan profil, format telepon bersama, route T02, perubahan email terverifikasi, dan akses media privat masih menunggu integrasi/kontrak terkait.

### Verifikasi Mahasiswa


### Task: Aktivasi tile peta laporan

- **Tanggal:** 2026-12-18
- **ID Task:** Tidak dicantumkan pada prompt

### Prompt asli

```text
Pada halaman "Peta Lokasi Laporan", titik laporan dan kartu detail sudah tampil dari Supabase, tetapi peta masih berupa grid placeholder dengan teks:
"Peta dasar belum aktif. Titik ditampilkan berdasarkan koordinat sampai provider tile disetujui."

Tolong periksa implementasi halaman Peta Lokasi dan `pubspec.yaml`:
1. Cek apakah paket peta (seperti `flutter_map` dan `latlong2`) sudah terpasang di `pubspec.yaml`.
   - Jika belum terpasang, laporkan dulu paket apa yang perlu ditambahkan beserta alasannya sebelum mengubah `pubspec.yaml` (atau langsung pasang jika memang sudah tercantum sebagai rencana di dokumen arsitektur proyek).
2. Aktifkan peta dasar menggunakan OpenStreetMap tile (`https://tile.openstreetmap.org/{z}/{x}/{y}.png`) sebagai provider tahap development:
   - Sertakan `userAgentPackageName` yang sesuai dengan ID aplikasi dan tampilkan teks atribusi `© OpenStreetMap contributors` yang tidak menghalangi interaksi pin.
   - Hapus/ganti tampilan grid placeholder dan teks "Peta dasar belum aktif...".
   - Pertahankan struktur provider/konfigurasi URL tile yang rapi agar nanti mudah diganti ke provider produksi (MapTiler/Carto/dll.).
3. Pastikan perilaku marker & kamera peta rapi:
   - Pertahankan interaksi klik pin (biru/merah) dan kartu detail laporan di bagian bawah beserta tombol tutup (X) yang sudah ada.
   - Arahkan kamera awal mencakup seluruh koordinat laporan yang tersedia dengan padding yang cukup (atau fokus ke koordinat laporan terbaru jika hanya ada satu titik) agar tidak ada pin yang terpotong di tepi bawah/samping.
   - Pastikan mendukung pan & zoom serta tetap aman dijalankan di Flutter Web maupun Mobile.
4. Jalankan `flutter analyze` setelah selesai dan pastikan tidak ada error baru.

Batasan:
- Jangan ubah query `report_map_repository.dart`, alur Supabase/RLS, warna tema utama, maupun layout kartu detail dan navigasi bawah yang sudah berjalan.
- Jangan menaruh API key rahasia langsung di kode tanpa konfirmasi.

Di akhir, rangkum file yang diubah, paket/provider yang dipakai, dan apakah ada pengaturan tambahan yang perlu dicek untuk Flutter Web/Android/iOS.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menambahkan `flutter_map` dan `latlong2` setelah memeriksa persetujuan arsitektur serta meminta persetujuan dependency pendamping.
2. Mengaktifkan tile OSM development, atribusi non-interaktif, marker biru/merah, serta kamera awal fit bounds dengan padding; menambah izin internet Android.
3. Menambahkan test widget untuk tile, atribusi, kartu detail, dan kamera; query Supabase dan navigasi tidak diubah.

### File dibuat atau diubah

- `pubspec.yaml`
- `pubspec.lock`
- `lib/features/map/config/map_tile_config.dart`
- `lib/features/map/presentation/screens/report_map_screen.dart`
- `test/features/map/report_map_screen_test.dart`
- `android/app/src/main/AndroidManifest.xml`
- `linux/flutter/generated_plugins.cmake`
- `windows/flutter/generated_plugins.cmake`
- `docs/ai-log/Wahyu.md`

### Verifikasi teknis

- `dart format` pada file Dart yang diubah: selesai.
- `flutter test test/features/map`: 13 test lulus.
- `flutter analyze`: tidak menemukan error/warning, tetapi berstatus gagal karena 39 info deprecation `package:flutter/material.dart` pada SDK saat ini.
- `flutter analyze --no-fatal-infos`: selesai tanpa error/warning; 39 info deprecation tersebut tetap ada.
- Belum dilakukan uji manual tile pada browser/perangkat; tile OSM publik hanya untuk tahap development dan harus mematuhi kebijakan penggunaan tile.

### Verifikasi Mahasiswa


## Template Catatan Aktivitas

### Task: [ID Task]

- **Tanggal:** [YYYY-MM-DD]
- **ID Task:** [ID Task]

### Prompt asli

```text
[Tempel prompt asli secara verbatim]
```

### Ringkasan tindakan (maksimal 4 baris)

1. [Ringkasan tindakan]
2. [Ringkasan tindakan]
3. [Ringkasan tindakan]
4. [Ringkasan tindakan]

### File dibuat atau diubah

- [Daftar file]

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

### Task: T04 — Penyesuaian register tanpa konfirmasi email

- **Tanggal:** 2026-12-18
- **ID Task:** T04 (penyesuaian alur register/login)

### Prompt asli

```text
Saat ini proses register sudah berhasil, tetapi alur register/login masih meminta verifikasi email.
Asumsi: pengaturan "Confirm email" pada Supabase Auth (mode development) dinonaktifkan agar akun baru bisa langsung login tanpa verifikasi email.

Tolong sesuaikan HANYA penanganan alur register tanpa verifikasi email dan loginnya, TANPA mengutak-atik struktur proyek atau fitur lain:

1. Periksa dulu file yang khusus menangani Register dan Login (form, controller/provider, dan service/repository auth):
   - Cari apakah ada pengecekan client-side seperti `emailConfirmedAt == null`, pesan wajib "cek email untuk verifikasi" setelah `signUp`, atau redirect paksa ke halaman/dialog verifikasi email.
   - Jangan ubah struktur folder, route lain, tema/layout umum, payload metadata (`data`), sinkronisasi `public.profiles`, maupun alur logout/session global yang sudah berjalan.

2. Sesuaikan penanganan hasil Register (`auth.signUp`):
   - Hapus/nonaktifkan logika client-side yang memaksa pengguna memverifikasi email sebelum bisa masuk/login jika memang ada.
   - Jika `signUp` berhasil dan mengembalikan `response.session != null`, langsung anggap registrasi selesai dan ikuti alur navigasi sukses yang sudah ada (jangan menampilkan pesan "cek email untuk verifikasi").
   - Jika `signUp` berhasil namun `response.session == null` (berarti pengaturan Confirm email di server Supabase masih aktif), jangan membuat bypass palsu atau redirect diam-diam; cukup tampilkan pesan informatif singkat bahwa akun berhasil dibuat, tetapi fitur konfirmasi email di server Supabase masih aktif (arahkan untuk menonaktifkan Confirm email di Supabase Auth).

3. Sesuaikan penanganan saat Login (`auth.signInWithPassword`):
   - Pastikan tidak ada blokir client-side berbasis `emailConfirmedAt` yang mencegah login setelah kredensial diterima Supabase.
   - Jika Supabase server tetap melempar `AuthException` dengan kode `email_not_confirmed`, tampilkan pesan Bahasa Indonesia yang jelas (mis. "Email akun ini belum terkonfirmasi di server Supabase. Untuk akun uji lama, konfirmasi akun lewat Supabase Dashboard/SQL Editor atau daftar akun baru setelah Confirm email dimatikan.").
   - Pertahankan penanganan error login lain yang sudah ada.

4. Verifikasi:
   - Jalankan `flutter analyze` dan pastikan tidak ada error baru.
   - Di akhir, tampilkan hanya daftar file yang diubah dan ringkasan diff singkat untuk memastikan tidak ada file/struktur di luar alur register-login yang tersentuh.

Batasan ketat:
- Jangan gunakan `service_role` key, admin API, atau trik bypass autentikasi di client.
- Jangan menambah/mengubah package di `pubspec.yaml`.
- Jangan menyentuh file Dashboard, Data Laporan, Peta Lokasi, Task T10, RPC, RLS, maupun file migrasi SQL Supabase.
- Jangan refactor atau merapikan kode di luar kebutuhan register/login tanpa verifikasi ini.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Mengubah hasil `signUp` agar session dari Supabase menandai registrasi berhasil; tanpa session tetap menampilkan informasi bahwa Confirm email server masih aktif.
2. Menghapus blokir login berbasis status konfirmasi client dan memetakan `email_not_confirmed` ke pesan Indonesia; alur session global dan logout tetap utuh.
3. Menyesuaikan test login/register agar memeriksa navigasi dashboard dengan fixture dashboard yang terisolasi.

### File dibuat atau diubah

- `lib/features/auth/data/auth_repository.dart`
- `lib/features/auth/presentation/providers/auth_provider.dart`
- `test/support/fake_auth_repository.dart`
- `test/features/auth/auth_provider_test.dart`
- `test/features/auth/auth_registration_error_test.dart`
- `test/widget_test.dart`
- `docs/ai-log/Wahyu.md`

### Verifikasi teknis

- Test Auth provider dan pemetaan error: lulus.
- Test widget Register (tanpa session/dengan session) dan Login: lulus.
- `flutter analyze`: 40 info deprecation `package:flutter/material.dart`, tanpa error atau warning; `flutter analyze --no-fatal-infos` lulus.
- Rangkaian penuh `test/widget_test.dart` masih gagal pada test logout; cakupan terfokus untuk Register/Login lulus.

### Verifikasi Mahasiswa
