# AI Development Log

**Anggota:** Michael Marcel Hartono (Michale)

## Catatan Aktivitas

## Task: T10 - Integrasi tindak lanjut Admin dan foto laporan privat

- **Tanggal:** 2026-12-18
- **ID Task:** T10
- **Penanggung jawab utama:** Michale (Michael Marcel Hartono)
- **Pelaksana implementasi:** AI assistant atas arahan Michale

### Prompt asli

```text
Pada halaman detail "Data Laporan" sisi Admin/Petugas, masih ada dua blocker yang belum terintegrasi:
1. Card "Foto laporan" menampilkan pesan:
   "Foto privat belum ditampilkan karena kontrak otorisasi media dan signed URL belum ditetapkan."
2. Tombol "Tindak lanjut" nonaktif dengan teks:
   "Navigasi tersedia setelah integrasi task T10."

Tolong integrasikan Task T10 dan penayangan foto privat laporan dengan langkah berikut:

1. Periksa spesifikasi & file yang sudah ada di workspace terlebih dahulu:
   - Cari teks kedua pesan blocker di atas, dokumen spesifikasi/arsitektur Task T10 (jika ada), route/halaman T10 yang mungkin sudah dibuat sebagian, `admin_report_repository.dart`, serta file migrasi SQL Supabase.
   - Cek struktur kolom asli tabel `public.report_photos`, `public.report_updates`, dan `public.reports` (khususnya kolom path file foto, daftar nilai/enum `status` yang valid, serta aturan di fungsi `prevent_report_mutation()` pada trigger `protect_report_fields`).
   - Pastikan juga apakah `public.report_updates` sudah memiliki `GRANT INSERT` ke `authenticated` di migrasi/kontrak, karena sebelumnya hanya `SELECT` yang terlihat aktif sementara policy `updates_insert_admin_region` sudah ada.

2. Integrasikan tampilan Foto Laporan (Signed URL) dari bucket privat `bhabin-private-media`:
   - Ambil daftar metadata/path foto laporan berdasarkan `report_id` dari `public.report_photos` (gunakan `report_photos_select_owner_or_admin` yang sudah aktif; jangan gunakan `service_role` key).
   - Buat signed URL menggunakan `supabase.storage.from('bhabin-private-media').createSignedUrl(path, expiresIn)` dengan durasi aman (mis. 60-300 detik) dan tampilkan preview gambar yang kompatibel di Flutter Web maupun Mobile (`Image.network`), lengkap dengan state loading, kosong (jika laporan tanpa foto), dan pesan error yang jelas jika ditolak RLS Storage.
   - Hapus teks blocker "Foto privat belum ditampilkan...".
   - Cek file migrasi/policy `storage.objects` untuk bucket `bhabin-private-media`: pastikan admin wilayah yang sama punya izin `SELECT` agar `createSignedUrl` tidak ditolak `403`. Jika policy `SELECT` admin belum ada atau tidak cocok dengan format path `reports/<user_id>/<report_id>/<file>`, buatkan query SQL / file migrasi baru untuk saya jalankan di Supabase SQL Editor (jangan mengubah migrasi lama).

3. Integrasikan tombol & alur "Tindak lanjut" (Task T10):
   - Aktifkan tombol "Tindak lanjut", hapus teks "Navigasi tersedia setelah integrasi task T10.", dan hubungkan ke halaman/form tindak lanjut sesuai route dan spesifikasi T10 di repo (buat UI form minimal yang menyatu dengan tema aplikasi jika halamannya belum ada).
   - Alur simpan tindak lanjut harus:
     a. Mengizinkan admin memilih/memperbarui `status` laporan (sesuai nilai status yang valid di DB/constraint/aplikasi, mulai dari "Menunggu Verifikasi" hingga status proses/selesai) dan mengisi catatan tindak lanjut.
     b. Menyimpan perubahan `status` pada `public.reports` (memanfaatkan policy `reports_update_admin_region` dan membiarkan trigger `notify_user_after_report_status_update` membuat notifikasi ke pelapor jika memang berjalan otomatis) serta menyimpan riwayat catatan ke `public.report_updates`.
     c. Menampilkan state loading untuk mencegah double-submit dan pesan error jelas + `debugPrint` bila gagal (mis. `P0001` dari trigger `protect_report_fields` atau `42501` karena RLS/`GRANT`).
   - Pastikan riwayat tindak lanjut dari `public.report_updates` juga tampil di detail laporan (baik admin maupun sisi riwayat pelapor jika sudah didukung repo).
   - Jika `prevent_report_mutation()` ternyata ikut memblokir perubahan `status` oleh admin (atau kolom `status` belum dikecualikan), laporkan isi fungsinya dan siapkan migrasi SQL perbaikannya—jangan mengakalinya dari client.

4. Sinkronisasi state & kualitas kode:
   - Setelah tindak lanjut berhasil disimpan, refresh provider/data pada detail laporan, daftar "Data Laporan", "Dashboard Petugas" (angka status), dan "Peta Lokasi".
   - Tambahkan file migrasi SQL baru hanya jika memang diperlukan (untuk policy `SELECT` Storage admin, `GRANT INSERT` pada `report_updates`, atau penyesuaian `prevent_report_mutation()`). Jangan ubah migrasi lama.
   - Jalankan `flutter analyze` dan pastikan tidak ada error baru.

Batasan:
- Jangan gunakan `service_role` key atau membuat bucket `bhabin-private-media` menjadi publik.
- Jangan mengubah fitur auth
```

### Ringkasan tindakan

1. Mengintegrasikan repository/provider/form T10, menyimpan status dan riwayat melalui RPC transaksional, serta menghubungkan navigasi dan refresh detail/daftar.
2. Menambahkan pemuatan metadata foto dan signed URL 180 detik dari bucket privat; mempertahankan status privat serta pesan loading/empty/error.
3. Menyesuaikan status dashboard dengan constraint DB dan memperbarui riwayat pelapor; tidak mengubah Auth atau migrasi lama.
4. Menambahkan migrasi grant/helper/RPC, test provider dan routing, serta memperbarui assertion peta lama yang sudah usang.

### File dibuat

- `lib/features/reports/data/report_follow_up_repository.dart`
- `lib/features/reports/presentation/providers/report_follow_up_provider.dart`
- `lib/features/reports/presentation/screens/report_follow_up_screen.dart`
- `supabase/migrations/202612180002_t10_admin_follow_up.sql`
- `test/features/reports/report_follow_up_provider_test.dart`

### File diubah

- `lib/app/app.dart`
- `lib/app/routing/app_router.dart`
- `lib/features/dashboards/models/dashboard_summary.dart`
- `lib/features/dashboards/presentation/screens/user_dashboard_screen.dart`
- `lib/features/dashboards/presentation/widgets/dashboard_shared_widgets.dart`
- `lib/features/reports/data/admin_report_repository.dart`
- `lib/features/reports/presentation/providers/admin_report_provider.dart`
- `lib/features/reports/presentation/screens/admin_report_detail_screen.dart`
- `lib/features/reports/presentation/screens/report_history_screen.dart`
- `test/app/routing/app_router_test.dart`
- `test/features/dashboards/dashboard_providers_test.dart`
- `test/features/dashboards/dashboard_screens_test.dart`
- `test/features/dashboards/dashboard_summary_test.dart`
- `test/features/reports/admin_report_test.dart`
- `test/features/reports/report_submission_test.dart`
- `test/support/fake_admin_report_repository.dart`
- `docs/ai-log/Michale.md`

### Verifikasi Mahasiswa


## Task: T05, T10, T15 - Penyelarasan format AI Log Michale dengan format Indra

- **Tanggal:** 2026-12-16
- **ID Task:** T05, T10, T15
- **Penanggung jawab utama:** Michale (Michael Marcel Hartono)
- **Pelaksana implementasi:** Michael Marcel Hartono (Michale)

### Prompt asli

```text
buat yg sudah dilakukan di michale.md seperti yg indra.md buat
```

### Ringkasan tindakan

1. Menyelaraskan struktur `docs/ai-log/Michale.md` dengan pola pada `docs/ai-log/Indra.md` (bagian `## Catatan Aktivitas`, urutan entri terbaru di atas, heading `## Task:`, metadata penanggung jawab/pelaksana, serta pemisahan `### File dibuat` dan `### File diubah`).
2. Mempertahankan seluruh catatan prompt asli, ringkasan tindakan, daftar file, dan status verifikasi teknis sebelumnya secara utuh tanpa mengarang hasil uji.
3. Mengosongkan bagian `### Verifikasi Mahasiswa` pada setiap entri agar diisi sendiri oleh mahasiswa, dan menyimpan template kosong di bagian bawah.
4. Tidak mengubah kode program, konfigurasi, migrasi, atau dokumen PRD/ARCHITECTURE/TASKS.

### File dibuat

- Tidak ada.

### File diubah

- `docs/ai-log/Michale.md`

### Verifikasi Mahasiswa


## Task: T05 - Implementasi Dashboard User dan Dashboard Admin terisolasi

- **Tanggal:** 2026-12-16
- **ID Task:** T05
- **Penanggung jawab utama:** Michale (Michael Marcel Hartono)
- **Pelaksana implementasi:** Michael Marcel Hartono (Michale)

### Prompt asli

```text
pake yg recomended trus nanti lanjutkan untuk menghubungkan penggunaan data dari database
```

### Ringkasan tindakan

1. Membuat model `dashboard_summary.dart` serta kontrak `DashboardRepository` dan `SupabaseDashboardRepository` untuk query `reports` dan `notifications` sesuai role/wilayah tanpa mengubah kode yang sudah ada.
2. Membuat `UserDashboardProvider`, `AdminDashboardProvider`, `UserDashboardScreen`, `AdminDashboardScreen`, dan widget bersama dengan state loading, data, empty, serta error dan retry manual.
3. Membuat unit test dan widget test T05 menggunakan `FakeDashboardRepository` pada `test/features/dashboards/` untuk menguji seluruh state dan isolasi kepemilikan/wilayah.
4. `dart format` berhasil pada 11 file T05; `flutter analyze` dan `flutter test` gagal resolusi paket karena SDK lokal Dart `3.11.4` tidak memenuhi constraint proyek `^3.11.5` (tanpa mengubah `pubspec.yaml`).

### File dibuat

- `lib/features/dashboards/models/dashboard_summary.dart`
- `lib/features/dashboards/data/dashboard_repository.dart`
- `lib/features/dashboards/presentation/providers/user_dashboard_provider.dart`
- `lib/features/dashboards/presentation/providers/admin_dashboard_provider.dart`
- `lib/features/dashboards/presentation/widgets/dashboard_shared_widgets.dart`
- `lib/features/dashboards/presentation/screens/user_dashboard_screen.dart`
- `lib/features/dashboards/presentation/screens/admin_dashboard_screen.dart`
- `test/features/dashboards/fake_dashboard_repository.dart`
- `test/features/dashboards/dashboard_summary_test.dart`
- `test/features/dashboards/dashboard_providers_test.dart`
- `test/features/dashboards/dashboard_screens_test.dart`

### File diubah

- `docs/ai-log/Michale.md`

### Verifikasi Mahasiswa


## Task: T05, T10, T15 - Audit kesiapan, dependency, dan blocker

- **Tanggal:** 2026-12-16
- **ID Task:** T05, T10, T15
- **Penanggung jawab utama:** Michale (Michael Marcel Hartono)
- **Pelaksana implementasi:** Michael Marcel Hartono (Michale)

### Prompt asli

```text
Michale	T05, T10, T15	Dashboard, tindak lanjut, integrasi dan pengujian bersama

SEMUA PEKERJAAN CATAT DI AI LOG sesuai dengan nama saya Michael Marcel Hartono jangan ubah program/sistem yg sudah ada
```

### Ringkasan tindakan

1. Membaca `AGENTS.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/TASKS.md`, migrasi T03, serta struktur `lib/` dan `test/` yang sudah ada.
2. Mengidentifikasi kesiapan dan blocker untuk T05 (siap dibuat terisolasi di `lib/features/dashboards/`), T10 (terblokir T06/T09 dan ketidaksesuaian status PRD vs migrasi T03), dan T15 (terblokir T05-T14).
3. Tidak mengubah kode program, konfigurasi, migrasi, atau dokumen spesifikasi yang sudah ada.
4. Mencatat hasil audit pada `docs/ai-log/Michale.md` dan meminta konfirmasi langkah lanjut kepada mahasiswa.

### File dibuat

- Tidak ada.

### File diubah

- `docs/ai-log/Michale.md`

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
