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

### Task: T11 - Integrasi Routing Peta

- **Tanggal:** 2026-12-17
- **ID Task:** T11

### Prompt asli

```text
Baca AGENTS.md dan status terakhir di docs/ai-log/Nanda.md terlebih dahulu.
Tab "Peta Lokasi" di RoleNavigationShell saat ini masih mengarah ke NavigationPlaceholderScreen, padahal fitur peta T11 sudah selesai di lib/features/map/ (ReportMapRepository, ReportMapProvider, dan ReportMapScreen).

Tolong:
1. Periksa lib/app/routing/app_router.dart dan lib/app/navigation/role_navigation_shell.dart.
2. Sambungkan rute/tab "Peta Lokasi" tersebut ke ReportMapScreen lengkap dengan provider/repository yang dibutuhkan (ReportMapProvider & ReportMapRepository).
3. Pastikan BlockedReportSubmissionRepository tetap tidak diubah.
4. Perbarui/tambahkan widget test navigasi jika diperlukan, lalu jalankan flutter test dan flutter analyze --no-fatal-infos hingga lulus.
5. Catat perubahan singkatnya di docs/ai-log/Nanda.md.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menyambungkan rute Admin `Peta Lokasi` ke `ReportMapScreen` melalui `ReportMapProvider` dan `ReportMapRepositoryImpl`.
2. Meneruskan `region_id` profil Admin ke `AppSession` agar repository peta memakai wilayah tugas yang benar.
3. Menambahkan opsi app bar screen untuk menghindari duplikasi dengan app bar `RoleNavigationShell`; memperbarui widget test navigasi.
4. Menjalankan format, seluruh `flutter test` (116 test lulus), dan `flutter analyze --no-fatal-infos` tanpa error/warning.

### File dibuat atau diubah

- lib/app/routing/app_router.dart
- lib/app/routing/session_provider.dart
- lib/features/auth/presentation/providers/auth_provider.dart
- lib/features/map/presentation/screens/report_map_screen.dart
- test/app/routing/app_router_test.dart
- test/features/auth/auth_provider_test.dart
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

---

### Task: T11 - Titik Dummy Peta

- **Tanggal:** 2026-12-17
- **ID Task:** T11

### Prompt asli

```text
Tolong tambahkan 2-3 contoh titik laporan dummy sementara pada InMemoryReportMapDataSource yang dipakai di app_router.dart agar saya bisa menguji tampilan marker, fit kamera, dan pemilihan ringkasan di ReportMapScreen pada perangkat fisik.

Ketentuan:
1. Gunakan koordinat nyata di wilayah Singaraja/Buleleng, Bali (misalnya sekitar -8.1120, 115.0882).
2. Pastikan regionId titik dummy cocok dengan adminRegionId akun admin yang sedang login (atau sesuaikan supaya tampil di layar peta tanpa mengubah kontrak backend).
3. Jangan mengubah BlockedReportSubmissionRepository.
4. Setelah selesai, jalankan flutter test dan flutter analyze --no-fatal-infos untuk memastikan tidak ada test yang rusak.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menambahkan tiga titik laporan dummy di sekitar Singaraja/Buleleng dengan koordinat valid.
2. Menetapkan `regionId` tiap titik dari `adminRegionId` sesi aktif agar selalu sesuai wilayah Admin.
3. Memperbarui widget test routing untuk memastikan tiga marker tampil dan ringkasan dapat dipilih.
4. Menjalankan seluruh `flutter test` (116 test lulus) dan `flutter analyze --no-fatal-infos` tanpa error/warning.

### File dibuat atau diubah

- lib/app/routing/app_router.dart
- test/app/routing/app_router_test.dart
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

---

### Task: T07 - Tahap 2

- **Tanggal:** 2026-12-17
- **ID Task:** T07

### Prompt asli

```text
Baca AGENTS.md dan status terakhir di docs/ai-log/Nanda.md terlebih dahulu.
Saat aplikasi dijalankan di perangkat fisik Realme RMX3393 (Android 14) dan menekan tombol "Ambil foto" / "Pilih dari galeri" di layar Buat Laporan, muncul pesan:
"Kamera atau galeri tidak tersedia di perangkat ini."

Sekarang lanjutkan Tahap 2 (T07):
1. Periksa implementasi saat ini di lib/core/permissions/, lib/core/services/, dan lib/features/reports/presentation/screens/report_form_screen.dart.
2. Implementasikan layanan nyata menggunakan image_picker (kamera & galeri) dan geolocator (lokasi GPS saat ini) yang sudah ada di pubspec.yaml, beserta penanganan izin runtime dan pesan error yang ramah pengguna.
3. Jangan ubah desain UI yang tidak perlu dan pastikan semua test di test/ tetap lulus.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Mengganti gateway custom MethodChannel foto dengan `image_picker` untuk kamera/galeri, termasuk ukuran dan MIME file.
2. Mengganti permission/GPS MethodChannel dengan `geolocator`, memakai izin lokasi runtime dan pembacaan lokasi sekali pakai.
3. Mempertahankan interface gateway untuk fake/test serta memperjelas pesan kamera, galeri, izin, dan GPS.
4. Menjalankan format, analisis, dan seluruh suite `test/`; 115 test lulus dengan hanya 35 info deprecation lama.

### File dibuat atau diubah

- lib/core/permissions/device_permission_service.dart
- lib/core/services/image_picker_service.dart
- lib/core/services/location_service.dart
- lib/features/reports/presentation/providers/report_provider.dart
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

---

### Task: T02

- **Tanggal:** 2026-12-17
- **ID Task:** T02

### Prompt asli

```text
Baca AGENTS.md terlebih dahulu.
Saat menjalankan flutter run ke perangkat Android dengan Flutter 3.50.3, muncul dua hal:
1. Gradle wrapper saat ini 8.14 (minimum Flutter 9.3.1).
2. Saat dicoba --android-skip-build-dependency-validation, gagal di android/build.gradle.kts baris 19 dengan error:
   'com.android.build.api.dsl.ApplicationDefaultConfig com.android.build.api.dsl.ApplicationExtension.getDefaultConfig()'

Periksa android/gradle/wrapper/gradle-wrapper.properties, android/settings.gradle.kts (AGP 8.11.1, Kotlin 2.2.20), android/build.gradle.kts, dan android/app/build.gradle.kts.
Sesuaikan konfigurasi Gradle/AGP agar kompatibel dengan Flutter 3.50.3 dan bisa assembleDebug tanpa flag skip, tanpa mengubah file di lib/ atau test/.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Memeriksa konfigurasi Android dan template Flutter 3.50.3; menentukan kombinasi Gradle 9.5.0, AGP 9.3.1, dan Kotlin 2.4.20.
2. Memperbarui wrapper, plugin AGP/Kotlin, serta blok compilerOptions Kotlin JVM 17 pada app Gradle.
3. Menjalankan `android/gradlew assembleDebug` tanpa flag skip; build selesai dengan `BUILD SUCCESSFUL`.
4. Memastikan `android/build.gradle.kts`, file `lib/`, dan file `test/` tidak diubah.

### File dibuat atau diubah

- android/gradle/wrapper/gradle-wrapper.properties
- android/settings.gradle.kts
- android/app/build.gradle.kts
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

---

### Task: T07/T11

- **Tanggal:** 2026-12-17
- **ID Task:** T07/T11

### Prompt asli

```text
Baca AGENTS.md terlebih dahulu.
Lakukan tahap integrasi dependency untuk T07 dan T11 dengan aturan ketat:
1. Tambahkan dependency image_picker, geolocator, flutter_map, dan latlong2 ke pubspec.yaml (gunakan versi terbaru yang kompatibel dengan Flutter SDK saat ini).
2. Tambahkan izin dasar yang diperlukan di android/app/src/main/AndroidManifest.xml untuk kamera, galeri/media, dan lokasi sekali pakai (ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION, CAMERA). Jangan tambahkan izin background location atau pelacakan real-time.
3. Jangan ubah file logika Dart mana pun di tahap ini.
4. Jalankan flutter pub get setelah mengubah pubspec.yaml dan pastikan tidak ada konflik versi.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menambahkan `image_picker ^1.2.4`, `geolocator ^14.2.0`, `flutter_map ^8.4.0`, dan `latlong2 ^0.10.1` pada pubspec untuk Flutter 3.50.3/Dart 3.14.3.
2. Menambahkan izin kamera, media gambar, storage lama hingga API 32, lokasi fine/coarse pada manifest Android tanpa izin background location.
3. Menjalankan `flutter pub get`; resolusi selesai tanpa konflik dan mengubah lock/generated plugin registrant yang diperlukan.
4. Menjalankan analisis serta test T07/T11; analisis hanya memuat 35 info deprecation lama, dan 26 test terkait lulus.

### File dibuat atau diubah

- pubspec.yaml
- pubspec.lock
- android/app/src/main/AndroidManifest.xml
- linux/flutter/generated_plugin_registrant.cc
- linux/flutter/generated_plugins.cmake
- macos/Flutter/GeneratedPluginRegistrant.swift
- windows/flutter/generated_plugin_registrant.cc
- windows/flutter/generated_plugins.cmake
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

---

### Task: T11

- **Tanggal:** 2026-12-17
- **ID Task:** T11

### Prompt asli

```text
Baca AGENTS.md dan docs/TASKS.md bagian T11 serta DK-03 terlebih dahulu.
Kerjakan hanya cakupan awal task T11 (Peta Lokasi Laporan Admin) dengan aturan ketat:
1. Jangan mengubah pubspec.yaml atau menambah dependency baru.
2. Jangan mengubah file milik task lain (seperti lib/app/, lib/core/config/, atau lib/features/auth/).
3. Fokus hanya pada pembuatan/perubahan di lib/features/map/, test/ terkait T11, dan pencatatan di docs/ai-log/Nanda.md (dengan bagian Verifikasi Mahasiswa dikosongkan).
4. Ikuti arsitektur Screen -> Provider -> Repository/service: widget Screen tidak memanggil sumber data langsung dan tidak memuat pelacakan lokasi real-time.
5. Gunakan kontrak abstrak / fake data source lokal untuk titik laporan dalam cakupan wilayah tugas Admin tanpa mengunci tile provider yang masih Deferred dan tanpa menaruh secret/API key di kode.
6. Sediakan state loading, empty, dan error yang jelas (termasuk error koneksi/data) serta interaksi pemilihan titik untuk menampilkan ringkasan/detail laporan.
7. Tulis unit/widget test menggunakan flutter_test (termasuk state loading, empty, error, dan interaksi titik memakai fake) serta jalankan dart format pada file Dart yang disentuh.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menambahkan model titik laporan, repository abstrak, fake data source lokal, dan Provider state peta.
2. Menambahkan screen peta yang menyajikan loading, empty, error, marker titik, dan ringkasan laporan terpilih.
3. Tidak memakai tile provider atau pelacakan real-time karena provider/atribusi DK-03 masih Deferred.
4. Menambahkan unit dan widget test terfokus serta mencatat pekerjaan pada AI log Nanda.

### File dibuat atau diubah

- lib/features/map/models/map_report_point.dart
- lib/features/map/data/report_map_repository.dart
- lib/features/map/presentation/providers/report_map_provider.dart
- lib/features/map/presentation/screens/report_map_screen.dart
- test/features/map/report_map_provider_test.dart
- test/features/map/report_map_screen_test.dart
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

- [x] Sudah membaca dan memeriksa kode `map_report_point.dart`, `report_map_repository.dart`, `report_map_provider.dart`, `report_map_screen.dart`, serta unit/widget test di `test/features/map/` sesuai aturan T11 (alur Screen -> Provider -> Repository, state loading/empty/error, isolasi wilayah tugas Admin, validasi koordinat tanpa `0,0`/di luar rentang, interaksi pemilihan titik memakai data fake, tanpa pelacakan lokasi real-time, tanpa secret/API key, dan tidak mengubah `pubspec.yaml` maupun file task lain).
- [x] Sudah menjalankan sendiri `dart format` pada file T11 dan `flutter analyze lib/features/map test/features/map` (0 error, 0 warning, dan tercatat 2 `info` deprecation `package:flutter/material.dart` pada versi Flutter saat ini).
- [x] Sudah menjalankan sendiri `flutter test test/features/map` (seluruh 9 test lulus).
- Catatan: Integrasi provider tile nyata serta pengujian manual pada perangkat Android fisik belum dilakukan karena detail tile provider masih Deferred pada DK-03 dan belum ada penambahan dependency baru.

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

---

### Task: T05

- **Tanggal:** 2026-12-17
- **ID Task:** T05

### Prompt asli

```text
Baca AGENTS.md terlebih dahulu.
Setelah merge origin/main, ada 1 test gagal dari 115 test:
test/features/dashboards/dashboard_screens_test.dart -> "UserDashboardScreen renders without overflow on compact Android viewports"
(Multiple exceptions 6022).

Jalankan test spesifik tersebut, temukan exception pertama/akar masalah overflow atau layout pada UserDashboardScreen di viewport compact, lalu perbaiki seminimal mungkin tanpa mengubah logika bisnis atau desain di luar kebutuhan responsif.
Setelah itu jalankan flutter test test/features/dashboards/dashboard_screens_test.dart dan laporkan penyebab serta perubahannya.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menjalankan test compact dan menemukan assertion pertama: trailing `Chip` pada `ListTile` mengonsumsi seluruh lebar tile pada viewport 320.
2. Membatasi trailing status menjadi `SizedBox` selebar 112 dan menambahkan ellipsis pada label agar tetap responsif tanpa mengubah logika bisnis.
3. Menambahkan key viewport pada test untuk membuat state screen baru per ukuran, sehingga `pumpAndSettle` tidak memakai state loading lama pada viewport kedua.
4. Menjalankan test spesifik dan seluruh file dashboard; 7 test lulus, lalu menjalankan `flutter analyze` dengan 35 info deprecation tanpa error/warning.

### File dibuat atau diubah

- lib/features/dashboards/presentation/widgets/dashboard_shared_widgets.dart
- test/features/dashboards/dashboard_screens_test.dart
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

---

### Task: T11 - Tahap 3

- **Tanggal:** 2026-12-17
- **ID Task:** T11

### Prompt asli

```text
Baca AGENTS.md dan status terakhir di docs/ai-log/Nanda.md terlebih dahulu.
Biarkan BlockedReportSubmissionRepository tetap ada dulu sambil menunggu keputusan kontrak backend, dan lanjutkan Tahap 3 (T11):

1. Periksa lib/features/map/presentation/screens/report_map_screen.dart, provider/repository/model terkait peta & laporan, serta test/features/map/report_map_screen_test.dart.
2. Implementasikan peta interaktif menggunakan flutter_map dan latlong2 (yang sudah terpasang di pubspec.yaml) untuk menampilkan marker laporan berdasarkan latitude/longitude, memilih laporan untuk melihat ringkasan/detailnya, serta menangani kondisi tanpa data/koordinat atau kegagalan tile secara aman.
3. Jaga agar perubahan tetap terfokus pada T11 tanpa merusak alur yang sudah berjalan.
4. Perbarui/tambahkan unit & widget test yang relevan, jalankan flutter test dan flutter analyze --no-fatal-infos hingga lulus, lalu catat ringkasan perubahan di docs/ai-log/Nanda.md.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Mengganti grid peta custom dengan `FlutterMap`, tile standar OpenStreetMap, marker berbasis `LatLng`, dan atribusi OSM.
2. Menambahkan pemilihan marker, ringkasan laporan, fit kamera ke koordinat, serta banner error/retry untuk kegagalan tile.
3. Menambahkan widget test kegagalan tile dengan fake provider dan mempertahankan test loading, empty, error, serta pemilihan marker.
4. Menjalankan format, `flutter analyze --no-fatal-infos`, dan seluruh `flutter test`; 116 test lulus, analisis tidak memiliki error/warning.

### File dibuat atau diubah

- lib/features/map/presentation/screens/report_map_screen.dart
- test/features/map/report_map_screen_test.dart
- docs/ai-log/Nanda.md

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.
