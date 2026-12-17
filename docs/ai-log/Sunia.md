# AI Development Log

**Anggota:** Sunia

## Catatan Aktivitas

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
