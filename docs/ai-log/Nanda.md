# AI Development Log

**Anggota:** Nanda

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

---

### Task: T07

- **Tanggal:** 2026-12-17
- **ID Task:** T07

### Prompt asli

```text
Baca AGENTS.md dan docs/TASKS.md bagian T07 terlebih dahulu.
Kerjakan hanya cakupan awal task T07 (service kamera, foto, permission, dan GPS) dengan aturan ketat:
1. Jangan mengubah pubspec.yaml atau menambah dependency baru.
2. Jangan mengubah file milik task lain (seperti lib/core/config/, lib/app/, atau lib/features/auth/).
3. Fokus hanya pada pembuatan/perubahan di lib/core/services/, lib/core/permissions/, dan test/ terkait T07.
4. Terapkan validasi foto (hanya JPG/JPEG/PNG, maksimal 5 MB per foto), pemilihan kamera/galeri, status izin dan ketersediaan GPS yang eksplisit, serta validasi koordinat (latitude -90..90, longitude -180..180, tolak kosong atau 0,0).
5. Jangan tambahkan fallback lokasi manual, pelacakan real-time, atau pencetakan data sensitif ke log.
6. Pastikan kode dapat di-inject/di-fake untuk pengujian dan siapkan unit/service test menggunakan flutter_test.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menambahkan service permission, pemilihan foto, validasi media, dan pembacaan lokasi sekali pakai.
2. Menyediakan adapter MethodChannel bawaan dan interface gateway yang dapat diganti dengan fake.
3. Menambahkan unit test untuk format/ukuran foto, pemilihan kamera/galeri, izin, GPS, dan koordinat.
4. Tidak mengubah dependency atau file milik task lain.

### File dibuat atau diubah

- lib/core/permissions/device_permission_service.dart
- lib/core/services/image_picker_service.dart
- lib/core/services/location_service.dart
- test/core/permissions/device_permission_service_test.dart
- test/core/services/image_picker_service_test.dart
- test/core/services/location_service_test.dart
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

- [x] Sudah membaca dan memeriksa kode `device_permission_service.dart`, `image_picker_service.dart`, `location_service.dart`, serta unit test di `test/core/` sesuai aturan T07 (validasi JPG/JPEG/PNG maks 5 MB, penolakan koordinat kosong/`0,0`, tanpa fallback lokasi manual atau pelacakan real-time, tanpa pencetakan data sensitif ke log, dan tidak mengubah `pubspec.yaml` maupun file task lain).
- [x] Sudah menjalankan sendiri `dart format --output=none --set-exit-if-changed lib/core/permissions lib/core/services test/core` (6 file diperiksa, 0 perubahan).
- [x] Sudah menjalankan sendiri `flutter analyze lib/core/permissions lib/core/services test/core` (tidak ada issue/error/warning).
- [x] Sudah menjalankan sendiri `flutter test test/core` (seluruh 17 test lulus).
- Catatan: Pengujian manual pada perangkat Android fisik belum dilakukan karena implementasi saat ini masih berupa service/adapter `MethodChannel` sebelum penambahan dependency plugin disepakati tim.
