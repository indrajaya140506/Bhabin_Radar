# AI Development Log

**Anggota:** Sunia

## Catatan Aktivitas

## Task: T06 - Memperbaiki RPC pengaitan media yang tidak ditemukan

- **Tanggal:** 2026-12-17
- **ID Task:** T06

### Prompt asli

```text
ini eror nya sekarang
```

### Ringkasan tindakan (maksimal 4 baris)

1. Membaca error bahwa `public.attach_report_media` tidak ditemukan di schema cache PostgREST.
2. Memastikan nama dan tipe parameter RPC pada client sesuai dengan function pada migration T06.
3. Menambahkan notifikasi reload schema PostgREST pada migration setelah function dibuat.

### File dibuat atau diubah

- `supabase/migrations/202612170001_t06_report_media_upload.sql`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T06 - Memperbaiki izin akses tabel laporan

- **Tanggal:** 2026-12-17
- **ID Task:** T06

### Prompt asli

```text
#attachment:Pasted Image atasi eror ini
```

### Ringkasan tindakan (maksimal 4 baris)

1. Mendiagnosis pesan `permission denied for table reports` sebagai privilege tabel PostgreSQL yang belum diberikan, bukan kegagalan preview foto.
2. Menambahkan privilege SELECT/INSERT/UPDATE terbatas untuk role authenticated dan mencabut akses tabel reports dari anon.
3. Mempertahankan RLS sebagai pembatas kepemilikan dan wilayah, serta menambahkan regression SQL test untuk privilege dan status RLS.

### File dibuat atau diubah

- `supabase/migrations/202612170002_t06_reports_authenticated_grants.sql`
- `supabase/tests/202612170002_reports_authenticated_grants.sql`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T06 - Memperbaiki preview foto di Flutter Web

- **Tanggal:** 2026-12-17
- **ID Task:** T06

### Prompt asli

```text
Pasted text #1 eror seperti ini
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menemukan `Image.file` sebagai penyebab assertion karena Flutter Web tidak mendukung widget tersebut.
2. Mengubah preview foto form dan tinjau laporan agar menggunakan byte foto dengan `Image.memory`.
3. Menambahkan widget test untuk preview berbasis memory pada kedua layar.

### File dibuat atau diubah

- `lib/features/reports/presentation/screens/report_form_screen.dart`
- `lib/features/reports/presentation/screens/report_review_screen.dart`
- `test/features/reports/report_submission_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T06 - Memperbaiki validasi JPEG di browser

- **Tanggal:** 2026-12-17
- **ID Task:** T06

### Prompt asli

```text
padahal gambar sudah format jpeg kenapa tidak masuk dan di network tidak ada eror
```

### Ringkasan tindakan (maksimal 4 baris)

1. Memastikan pesan format berasal dari validasi lokal sebelum request upload dikirim.
2. Memperbaiki validasi agar MIME JPG/PNG yang valid dapat digunakan saat path browser berupa URL `blob:` tanpa ekstensi.
3. Menambahkan regression test untuk foto JPEG dengan path `blob:` dan MIME `image/jpeg`.

### File dibuat atau diubah

- `lib/core/services/image_picker_service.dart`
- `test/core/services/image_picker_service_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T06 - Mencari dan memperbaiki upload foto laporan

- **Tanggal:** 2026-12-17
- **ID Task:** T06

### Prompt asli

```text
bantu saya atasi tidak bisa upload foto pada saat membuat laporan
```

### Ringkasan tindakan (maksimal 4 baris)

1. Melacak alur form, Provider, repository laporan, Storage, dan migrasi T03 lalu menemukan repository pengiriman masih sengaja diblokir.
2. Mengimplementasikan repository Supabase untuk insert laporan, upload satu hingga lima foto ke bucket privat, dan mengaitkan path foto melalui RPC aman.
3. Menambahkan migrasi T06 untuk memperbolehkan transisi `image_url` placeholder secara terkontrol setelah file berhasil diunggah.
4. Memastikan route membuat laporan menggunakan repository Supabase, bukan repository blokir, dan menyiapkan byte foto lintas Android/web.

### File dibuat atau diubah

- `lib/core/services/image_picker_service.dart`
- `lib/app/routing/app_router.dart`
- `lib/features/reports/data/report_submission_repository.dart`
- `supabase/migrations/202612170001_t06_report_media_upload.sql`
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
