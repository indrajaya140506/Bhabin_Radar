# AI Development Log

**Anggota:** Michael Marcel Hartono (Michale)

## Catatan Aktivitas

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
