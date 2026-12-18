# AI Development Log

**Anggota:** Sunia

## Catatan Aktivitas

## Task: T04 - Memperketat validasi Register dan memetakan error Supabase Auth

- **Tanggal:** 2026-12-18
- **ID Task:** T04
- **Penanggung jawab utama:** Sunia
- **Pelaksana implementasi:** AI assistant atas arahan Sunia

### Prompt asli

```text
Pada proyek Flutter Web ini, proses register ke Supabase Auth gagal dengan HTTP 400:
{ "code": "email_address_invalid", "message": "Email address \"indra@gmail.com\" is invalid" }

Tolong perbaiki validasi input dan penanganan error pada alur Register saja dengan langkah berikut:

1. Periksa dulu file terkait di workspace:
   - Cari halaman/form Register dan repository/service auth yang memanggil `auth.signUp(...)`, serta cek versi `supabase_flutter` di `pubspec.yaml`.
   - Jangan ubah payload `data` (user metadata), redirect URL, maupun alur sinkronisasi ke `public.profiles` yang sudah ada.

2. Bersihkan dan perketat validasi email di sisi client sebelum memanggil `signUp`:
   - Sanitasi email dengan `.trim().toLowerCase()` dan hapus karakter spasi/zero-width tersembunyi (mis. `\u200B-\u200D\uFEFF`) sebelum validasi maupun saat dikirim ke `auth.signUp(...)`.
   - Validasi format email dasar yang jelas (wajib ada `@`, bagian lokal dan domain valid).
   - Blokir domain uji/cadangan yang ditolak validator Supabase (`example.com`, `.test`, `.local`, `.invalid`, atau alamat generik seperti `test@gmail.com`).
   - Untuk domain `gmail.com`, validasi panjang username (sebelum `@`) minimal 6 karakter dengan pesan yang jelas (mis. "Username @gmail.com minimal 6 karakter."), agar email seperti `indra@gmail.com` langsung tertahan di form tanpa mengirim request 400 ke server.

3. Rapikan penanganan `AuthException` pada alur Register:
   - Petakan `e.code` (sesuaikan dengan API versi `supabase_flutter` yang terpasang) ke pesan Bahasa Indonesia yang jelas di UI:
     - `email_address_invalid` → "Alamat email tidak valid atau ditolak sistem. Pastikan format benar, bukan domain uji, dan username Gmail minimal 6 karakter."
     - `email_address_not_authorized` → "Pengiriman email verifikasi dibatasi oleh SMTP bawaan Supabase (hanya untuk anggota tim proyek)."
     - `over_email_send_rate_limit` → "Batas pengiriman email sementara tercapai. Silakan coba lagi nanti."
     - `user_already_exists` / `email_exists` → "Email sudah terdaftar. Silakan login atau gunakan email lain."
     - `weak_password` → "Password belum memenuhi ketentuan keamanan."
     - `email_provider_disabled` → "Pendaftaran menggunakan email sedang dinonaktifkan."
     - Fallback umum → tampilkan pesan yang ramah pengguna tanpa membocorkan detail sensitif.
   - Tambahkan `debugPrint` ringan hanya untuk `e.code` dan `e.statusCode` saat debug; jangan pernah mencetak password ke log.

4. Cek UX alur Register yang aman:
   - Pastikan tombol Daftar punya state loading untuk mencegah double-submit.
   - Jika `signUp` berhasil namun `response.session == null` (misalnya saat fitur Confirm email aktif), tampilkan pesan agar pengguna memeriksa email untuk verifikasi (jangan langsung redirect seolah sudah login).

5. Verifikasi akhir:
   - Jalankan `flutter analyze` dan pastikan tidak ada error baru.
   - Tambahkan unit test kecil untuk fungsi validator email (jika struktur `test/` sudah ada dan tanpa menambah package).

Batasan:
- Jangan menambah atau meng-upgrade package di `pubspec.yaml`.
- Jangan mengubah alur Login, Dashboard Admin, Peta Lokasi, Task T10, RPC, RLS, maupun file migrasi SQL Supabase.
- Jangan memakai `service_role` key atau bypass autentikasi.

Di akhir, rangkum file yang diubah, perubahan validasi & mapping error yang diterapkan, serta hasil `flutter analyze`.
```

### Ringkasan tindakan

1. Menambahkan normalisasi dan validasi khusus Register untuk email, domain cadangan, alamat uji, dan username Gmail; validasi Login/perubahan email tidak diubah.
2. Mengirim email ter-normalisasi ke Supabase, memetakan kode `AuthException` ke pesan Indonesia, dan hanya mencatat code/statusCode ketika debug.
3. Menegaskan pesan verifikasi email untuk respons tanpa session serta mencegah submit Register ganda; tidak mengubah metadata, payload redirect, Auth flow lain, atau dependency.
4. Menambahkan test validator, pemetaan error, provider, dan widget Register; 14 test fokus lulus. Analyzer tidak menemukan error/warning, tetapi mencatat info deprecation Flutter.

### File dibuat

- `lib/features/auth/models/registration_email.dart`
- `test/features/auth/auth_registration_error_test.dart`

### File diubah

- `lib/app/screens/auth_form_validators.dart`
- `lib/app/screens/register_screen.dart`
- `lib/features/auth/data/auth_repository.dart`
- `lib/features/auth/presentation/providers/auth_provider.dart`
- `test/app/screens/auth_form_validators_test.dart`
- `test/features/auth/auth_provider_test.dart`
- `test/support/fake_auth_repository.dart`
- `test/widget_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa


## Task: T07 - Memperbaiki pemilihan foto laporan Android

- **Tanggal:** 2026-12-18
- **ID Task:** T07 (perbaikan integrasi kamera dan galeri)

### Prompt asli

```text
atasi masalahnya
```

### Ringkasan tindakan (maksimal 4 baris)

1. Mengganti MethodChannel khusus yang tidak memiliki handler Android dengan adapter paket resmi `image_picker`.
2. Memetakan path, ukuran, dan MIME type foto; mempertahankan validasi dan gateway yang dapat di-fake.
3. Menambahkan dependency serta test adapter untuk pemilihan kamera/galeri; tes layanan dan form laporan lulus.
4. Build APK belum terverifikasi karena konfigurasi Gradle proyek tidak kompatibel dengan Flutter SDK; belum ada perangkat Android terhubung.

### File dibuat atau diubah

- `lib/core/services/image_picker_service.dart`
- `test/core/services/image_picker_service_test.dart`
- `pubspec.yaml`
- `pubspec.lock`
- `linux/flutter/generated_plugin_registrant.cc`
- `linux/flutter/generated_plugins.cmake`
- `macos/Flutter/GeneratedPluginRegistrant.swift`
- `windows/flutter/generated_plugin_registrant.cc`
- `windows/flutter/generated_plugins.cmake`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

## Task: T14 - Menambahkan Logout Admin

- **Tanggal:** 2026-12-18
- **ID Task:** T14 (aksi logout pada Profil Admin; disetujui kelompok)

### Prompt asli

```text
tambahkan menu logout di admin
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menambahkan tombol Logout pada Profil Admin dan menghubungkannya ke `AuthProvider.signOut`.
2. Menggunakan penanganan logout bersama untuk User/Admin; kegagalan tetap ditampilkan tanpa menghapus sesi.
3. Menambahkan test logout Admin untuk kondisi berhasil dan gagal.

### File dibuat atau diubah

- `lib/app/routing/app_router.dart`
- `lib/features/profile/presentation/screens/admin_profile_screen.dart`
- `test/app/routing/app_router_test.dart`
- `test/support/fake_auth_repository.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T12/T14 - Menghubungkan Notifikasi dan Profil Admin

- **Tanggal:** 2026-12-17
- **ID Task:** T12, T14 (integrasi route dan penyimpanan profil Admin)

### Prompt asli

```text
lanjutkan fitur notifikasi untuk admin dan juga profile agar berfungsi
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menghubungkan menu Notifikasi Admin ke screen, Provider, dan Repository yang sudah tersedia.
2. Menghubungkan Profil, Edit Profil, perubahan email terverifikasi, dan Ubah Password Admin ke alur yang tersedia.
3. Menambahkan Provider simpan profil dengan validasi telepon serta penjagaan role/wilayah, dan test routing/form/AuthProvider.
4. Foto profil privat tetap menunggu kontrak Storage; Supabase/RLS live belum diuji.

### File dibuat atau diubah

- `lib/app/navigation/role_navigation_shell.dart`
- `lib/app/routing/app_router.dart`
- `lib/app/routing/app_routes.dart`
- `lib/app/screens/auth_form_validators.dart`
- `lib/features/auth/presentation/providers/auth_provider.dart`
- `lib/features/profile/presentation/providers/admin_profile_provider.dart`
- `lib/features/profile/presentation/screens/admin_profile_edit_screen.dart`
- `test/app/routing/app_router_test.dart`
- `test/features/auth/auth_provider_test.dart`
- `test/features/profile/admin_profile_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T11 - Menghubungkan Peta Lokasi Admin

- **Tanggal:** 2026-12-17
- **ID Task:** T11 (integrasi route dan sumber data peta Admin)

### Prompt asli

```text
selanjutnya update peta lokasi di admin
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menghubungkan route Peta Admin ke Screen, Provider, dan Repository dengan wilayah dari profil Admin.
2. Menambahkan sumber data Supabase yang memfilter laporan berdasarkan `region_id` serta memetakan nama lokasi dan koordinat.
3. Menampilkan ringkasan titik laporan dan menegaskan bahwa peta dasar/tile belum aktif sampai provider dipilih.
4. Menambah test parsing/pembatasan wilayah serta memastikan route menunggu profil; RLS live belum diuji dan helper T03 masih memakai `wilayah_tugas`.

### File dibuat atau diubah

- `lib/app/app.dart`
- `lib/app/routing/app_router.dart`
- `lib/features/map/data/report_map_repository.dart`
- `lib/features/map/models/map_report_point.dart`
- `lib/features/map/presentation/screens/report_map_screen.dart`
- `test/app/routing/app_router_test.dart`
- `test/features/map/report_map_provider_test.dart`
- `test/features/map/report_map_screen_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T09 - Menghubungkan Detail Laporan Admin

- **Tanggal:** 2026-12-17
- **ID Task:** T09 (integrasi route daftar dan detail laporan Admin)

### Prompt asli

```text
sekarang detail laporannya agar berfungsi
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menghubungkan menu Data Laporan ke screen daftar Admin melalui Provider dan Repository.
2. Mengaktifkan navigasi dari laporan terpilih ke detail dengan Provider yang sama.
3. Mempertahankan foto privat dan tindak lanjut sebagai batas integrasi T03/T10.

### File dibuat atau diubah

- `lib/app/app.dart`
- `lib/app/routing/app_router.dart`
- `test/app/routing/app_router_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T05 - Menghubungkan Dashboard Admin

- **Tanggal:** 2026-12-17
- **ID Task:** T05 (integrasi route Dashboard Admin)

### Prompt asli

```text
selanjutnya dashboard di admin ui nya agar berfungsi
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menghubungkan route Dashboard Admin ke screen, Provider, dan Repository dashboard yang tersedia.
2. Menyajikan ringkasan sesuai wilayah tugas dari profil Admin dan mengarahkan aksi dashboard ke menu terkait.
3. Menambahkan test route yang memastikan laporan di luar `region_id` Admin tidak ditampilkan.

### File dibuat atau diubah

- `lib/app/routing/app_router.dart`
- `test/app/routing/app_router_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T13 - Menghubungkan UI Profil User

- **Tanggal:** 2026-12-17
- **ID Task:** T13 (integrasi UI profil User)

### Prompt asli

```text
lanjut update ui profil for user
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menghubungkan route Profil User ke screen, Provider, dan Repository profil.
2. Menyediakan aksi Edit Profil, Ubah Password, dan Logout melalui alur yang sudah tersedia.
3. Menambahkan dependency injection repository dan test routing profil.

### File dibuat atau diubah

- `lib/app/app.dart`
- `lib/app/routing/app_router.dart`
- `test/app/routing/app_router_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T05 - Menghubungkan Home User ke dashboard

- **Tanggal:** 2026-12-17
- **ID Task:** T05 (integrasi tampilan Home User)

### Prompt asli

```text
sekarang tampilan home user agar berfungsi buatkan tampilannya
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menghubungkan route Home User ke dashboard, Provider, dan Repository Supabase yang sudah tersedia; memuat ulang saat profil/provider berubah.
2. Mengaktifkan navigasi Buat Laporan, Lihat Semua, dan laporan terbaru menuju alur terkait.
3. Memperbaiki kartu laporan agar tetap muat di layar Android sempit dan menambah test routing/layout.
4. Menambahkan grant `SELECT` untuk role authenticated yang tetap dibatasi policy RLS.

### File dibuat atau diubah

- `lib/app/app.dart`
- `lib/app/routing/app_router.dart`
- `lib/features/dashboards/presentation/screens/user_dashboard_screen.dart`
- `lib/features/dashboards/presentation/widgets/dashboard_shared_widgets.dart`
- `supabase/migrations/20261217224700_t05_user_dashboard_read_access.sql`
- `supabase/tests/20261217224700_t05_user_dashboard_read_access.sql`
- `test/app/routing/app_router_test.dart`
- `test/features/dashboards/dashboard_screens_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T12 - Mengaktifkan notifikasi dalam aplikasi User

- **Tanggal:** 2026-12-17
- **ID Task:** T12 (bagian notifikasi dalam aplikasi User)

### Prompt asli

```text
lanjut di user notifikasi agar berfungsi
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menghubungkan menu Notifikasi User ke screen, Provider, dan Repository Supabase yang tersedia.
2. Menambahkan migration untuk membuat notifikasi atomik saat laporan dibuat atau statusnya berubah, dengan akses baca milik sendiri dan update terbatas pada `is_read`.
3. Menambahkan test SQL untuk privilege/RLS/trigger dan test routing User; integrasi push FCM tetap mengikuti blocker kontrak server.

### File dibuat atau diubah

- `lib/app/app.dart`
- `lib/app/routing/app_router.dart`
- `supabase/migrations/20261217224100_t12_user_notifications.sql`
- `supabase/tests/20261217224100_t12_user_notifications.sql`
- `test/app/routing/app_router_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T08/T15 - Menghubungkan menu riwayat User

- **Tanggal:** 2026-12-17
- **ID Task:** T08, T15 (integrasi route)

### Prompt asli

```text
selanjutnya bagaimana agar histroy terlihat di user
```

### Ringkasan tindakan (maksimal 4 baris)

1. Memastikan screen riwayat, Provider, dan Repository T08 sudah tersedia tetapi route User masih memakai placeholder.
2. Setelah persetujuan koordinasi routing, menghubungkan route Riwayat dengan screen dan repository Supabase.
3. Menambahkan dependency injection repository untuk test dan menguji navigasi serta tampilan laporan.

### File dibuat atau diubah

- `lib/app/app.dart`
- `lib/app/routing/app_router.dart`
- `test/app/routing/app_router_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

---

### Task: T04, T08, T13

- **Tanggal:** 2026-12-15
- **ID Task:** T04, T08, T13

### Prompt asli

```text
bantu saya mengerjakan task ini
T04, T08, T13	Autentikasi, riwayat/detail User, profil User
jangan melewati batas task, kerjakan hanya task itu saja karna hanya itu pembagian saja kemudian push ke github juga, jangan lupa commitnya juga
```

### Ringkasan tindakan (maksimal 4 baris)

1. Memverifikasi implementasi T04 yang sudah ada dan seluruh test terkait lulus tanpa mengubah modul task lain.
2. Mengimplementasikan T13 (repository profil bersama, provider, screen profil/edit/ubah password User, serta unit dan widget test).
3. Mengimplementasikan T08 (repository, provider, screen riwayat dan detail laporan User beserta signed URL media privat dan test isolasi pemilik).
4. Menjalankan `dart format`, `flutter analyze`, dan `flutter test` pada seluruh cakupan terkait.

### File dibuat atau diubah

- `lib/features/profile/data/profile_repository.dart`
- `lib/features/profile/presentation/providers/user_profile_provider.dart`
- `lib/features/profile/presentation/screens/user_profile_screen.dart`
- `lib/features/profile/presentation/screens/user_profile_edit_screen.dart`
- `lib/features/profile/presentation/screens/user_change_password_screen.dart`
- `lib/features/reports/data/user_report_repository.dart`
- `lib/features/reports/presentation/providers/user_report_provider.dart`
- `lib/features/reports/presentation/screens/report_history_screen.dart`
- `lib/features/reports/presentation/screens/user_report_detail_screen.dart`
- `test/features/profile/user_profile_test.dart`
- `test/features/reports/user_report_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.
