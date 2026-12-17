# Arsitektur BHABIN RADAR

## 1. Tujuan dan Gambaran Umum

Dokumen ini menerjemahkan kebutuhan [docs/PRD.md](PRD.md) ke dalam batas tanggung jawab aplikasi. PRD tetap menjadi sumber utama untuk fitur, role, dan aturan bisnis. Dokumen ini tidak mengesahkan fitur baru.

BHABIN RADAR adalah aplikasi Flutter/Dart dengan target Android. Aplikasi menggunakan pola **Screen–Provider–Repository**. Screen menampilkan UI, Provider mengelola state dan alur, dan Repository menjadi batas akses ke Supabase serta sumber data lainnya.

```text
Screen
  │ aksi pengguna / state UI
  ▼
Provider
  ├── Repository ── Supabase Auth / PostgreSQL / Storage / REST API
  ├── layanan perangkat ── izin / Image Picker / GPS
  └── integrasi notifikasi ── notifikasi dalam aplikasi / FCM
```

Pilihan dasar Provider, GoRouter, `supabase_flutter: ^2.18.5`, `flutter_map`, OpenStreetMap, dan pengiriman push FCM melalui server telah disetujui kelompok. `firebase_core: ^4.0.0` dan `firebase_messaging: ^16.0.0` disetujui untuk T12 agar client memakai registration token sesuai kontrak backend saat ini. Provider tile tertentu dan detail operasional yang belum disetujui tetap ditunda; lihat bagian 14.

## 2. Arsitektur Screen–Provider–Repository

| Layer | Tanggung jawab | Batasan |
|---|---|---|
| **Screen** | Menampilkan halaman, menerima input, memicu aksi Provider, serta merender loading, data, empty, dan error. | Tidak memanggil Supabase, REST API, FCM, atau database langsung; tidak menjadi tempat aturan bisnis. |
| **Provider** | Menyimpan state UI, mengoordinasikan alur, menjalankan/memanggil validasi, permission, dan Repository; memetakan hasil ke state yang dapat ditampilkan. | Tidak membangun query database di widget; jangan menyembunyikan error atau membuat fallback sukses. |
| **Repository** | Mengisolasi akses Auth, PostgreSQL/REST API, dan Storage; mengubah payload menjadi model; mengembalikan hasil atau error yang eksplisit. | Tidak mengandung presentasi/UI. Semua batas akses tetap ditegakkan oleh server/RLS, bukan hanya filter aplikasi. |
| **Service perangkat/integrasi** | Membungkus operasi kamera/galeri, permission, GPS, konektivitas, dan penerimaan/pengiriman notifikasi sesuai integrasi yang disepakati. | Tidak melewati validasi dan otorisasi Repository/server. Detail implementasi yang belum diputuskan perlu dikonfirmasi. |

### Alur komunikasi

1. Screen mengirim aksi pengguna ke Provider dan menampilkan state yang diberikan Provider.
2. Provider memvalidasi input dan mengatur loading/error/hasil; untuk operasi perangkat, Provider menggunakan service yang sesuai.
3. Provider memanggil Repository untuk membaca atau menyimpan data.
4. Repository mengakses Supabase Auth, PostgreSQL/REST API, atau Storage, lalu memetakan respons/error.
5. Provider memperbarui state, dan Screen merender hasilnya.

Screen tidak memanggil layer yang lebih bawah secara langsung. Dependensi Repository/service perlu dapat diganti dengan fake pada test tanpa mengharuskan koneksi layanan eksternal.

## 3. Struktur Folder yang Disarankan

Proyek saat ini masih berupa scaffold Flutter: entry point berada di `lib/main.dart`, belum ada struktur feature/layer atau dependency state management/Supabase dalam `pubspec.yaml`, dan test yang ada adalah `test/widget_test.dart`. Struktur berikut adalah **usulan untuk pengembangan bertahap**, bukan gambaran file yang sudah ada:

```text
lib/
  main.dart
  app/
    app.dart
    routing/
      app_router.dart
    theme/
  core/
    config/
    errors/
    permissions/
    services/
      image_picker_service.dart
      location_service.dart
      notification_service.dart
    widgets/
  features/
    auth/
      data/
        auth_repository.dart
      models/
        profile.dart
      presentation/
        providers/
          auth_provider.dart
        screens/
          login_screen.dart
          register_screen.dart
    dashboards/
      presentation/
        providers/
        screens/
          user_dashboard_screen.dart
          admin_dashboard_screen.dart
    reports/
      data/
        report_repository.dart
      models/
        report.dart
        report_update.dart
      presentation/
        providers/
          report_provider.dart
        screens/
          report_form_screen.dart
          report_review_screen.dart
          report_history_screen.dart
          user_report_detail_screen.dart
          admin_report_list_screen.dart
          admin_report_detail_screen.dart
          report_follow_up_screen.dart
    map/
      presentation/
        providers/
        screens/
          report_map_screen.dart
    notifications/
      data/
        notification_repository.dart
      models/
        app_notification.dart
      presentation/
        providers/
        screens/
          user_notifications_screen.dart
          admin_notifications_screen.dart
    profile/
      data/
        profile_repository.dart
      presentation/
        providers/
        screens/
          user_profile_screen.dart
          user_profile_edit_screen.dart
          user_change_password_screen.dart
          admin_profile_screen.dart
          admin_profile_edit_screen.dart
          admin_change_password_screen.dart

test/
  features/
    auth/
    reports/
    notifications/
    profile/
```

Gunakan struktur lebih sederhana bila jumlah kode masih kecil; jangan membuat folder kosong atau abstraksi yang tidak dibutuhkan. Satu Repository laporan dapat dipakai oleh layar User dan Admin dengan aturan akses server yang berbeda. Pilihan paket dasar yang disetujui adalah Provider, GoRouter, dan `supabase_flutter: ^2.18.5`. Detail pemakaian REST API tetap mengikuti kebutuhan implementasi dan belum ditetapkan.

## 4. Pemetaan Halaman Fungsional

Untuk memenuhi kebutuhan UAS sekurang-kurangnya 15 halaman fungsional tanpa menambah fitur di luar PRD, halaman dapat dipetakan sebagai berikut. Beberapa halaman boleh menggunakan komponen yang sama, tetapi konteks role dan aksesnya tetap dijaga.

| No. | Halaman | Dasar kebutuhan PRD |
|---:|---|---|
| 1 | Login | Login User dan Admin |
| 2 | Registrasi User | Registrasi terbuka untuk masyarakat |
| 3 | Dashboard User | FR-USER-02 |
| 4 | Form Buat Laporan | FR-USER-03 |
| 5 | Tinjau Laporan sebelum Dikirim | FR-USER-03: User memeriksa data sebelum mengirim |
| 6 | Riwayat Laporan User | FR-USER-04 |
| 7 | Detail Laporan User | FR-USER-05 |
| 8 | Notifikasi User | FR-USER-06 dan navigasi User |
| 9 | Profil User | FR-USER-07 |
| 10 | Edit Profil User | FR-USER-07 dan keputusan kelompok |
| 11 | Ubah Password User | Keputusan kelompok: alur terpisah dari Edit Profil |
| 12 | Dashboard Admin | FR-ADMIN-02 |
| 13 | Daftar Data Laporan Admin | FR-ADMIN-03 |
| 14 | Detail Laporan Admin | FR-ADMIN-03/04 |
| 15 | Tindak Lanjut Laporan | FR-ADMIN-04 |
| 16 | Peta Lokasi Laporan | FR-ADMIN-05 |
| 17 | Notifikasi Admin | FR-ADMIN-02 dan navigasi Admin |
| 18 | Profil Admin | FR-ADMIN-06 |
| 19 | Edit Profil Admin | FR-ADMIN-06 dan keputusan kelompok |
| 20 | Ubah Password Admin | Keputusan kelompok: alur terpisah dari Edit Profil |

Review laporan, edit profil, dan ubah password merupakan pemetaan kebutuhan yang telah disetujui; daftar ini tidak menambahkan alur bisnis lain. Detail dan tindak lanjut Admin dapat ditautkan dari menu Data Laporan sesuai PRD.

## 5. Autentikasi dan Role

- Supabase Auth menangani autentikasi. Screen login dipakai untuk User maupun Admin; Provider memuat profil/role untuk menentukan navigasi.
- Registrasi terbuka hanya untuk User dengan nama lengkap, email, password, dan konfirmasi password. Supabase Auth mengirim email verifikasi; pengguna belum boleh memakai fitur utama sebelum email terverifikasi. Tampilkan status verifikasi dan sediakan kirim ulang email. Tidak ada pilihan role pada form registrasi. Aktifkan **Confirm email** pada pengaturan Supabase Auth untuk project yang dipakai aplikasi.
- Login harus memvalidasi email/password dan memuat profil/role dari sumber server sebelum sesi aplikasi diarahkan ke jalur User atau Admin. Kegagalan autentikasi/profil harus tampil sebagai error eksplisit, bukan sesi kosong yang dianggap sukses.
- Model Auth memakai `region_id` sebagai field wilayah kanonis. Profil Admin tanpa `region_id` non-kosong tidak membentuk sesi Admin; `wilayah_tugas` legacy tidak menjadi fallback. Validitas ID terhadap katalog/region aktif tetap tanggung jawab database setelah katalog dan provisioning disepakati.
- Akun Admin dan wilayah tugasnya ditetapkan melalui pengelolaan sistem; role tidak dapat dipilih atau diubah sendiri.
- Aplikasi hanya memiliki dua role: `user` dan `admin`. Pengelola sistem untuk penetapan akun/wilayah dan penghapusan permanen adalah mekanisme operasional di luar role pengguna aplikasi.
- Akses route berdasarkan role meningkatkan UX, tetapi tidak menjadi pengamanan data. RLS dan otorisasi backend wajib membatasi akses meskipun seseorang memanggil API di luar UI.
- User hanya dapat membaca laporan miliknya. Admin hanya membaca/mengelola laporan yang berada dalam wilayah tugasnya. Kelompok menetapkan `region_id` sebagai standar tunggal; klarifikasi DK-02 tanggal 2026-12-15 menyetujui katalog hierarkis `provinces` → `regencies` → `districts` untuk Bali. `profiles.region_id` dan `reports.region_id` tetap bernama `region_id` dan mengacu ke kode kecamatan resmi pada katalog `districts`; `profiles.wilayah_tugas` dipertahankan sementara sebagai legacy. Nama/kode awal bersumber dari publikasi BPS *Wilayah Kerja Statistik Provinsi Bali 2024*; tabel BPS 2025 mengonfirmasi total 57 kecamatan. Batas/geometri dan pencocokan koordinat GPS ke kecamatan tidak termasuk persetujuan ini.
- Perubahan email menggunakan Supabase Auth. Email baru menunggu konfirmasi, email lama tetap aktif sampai perubahan terverifikasi, dan UI menampilkan status menunggu verifikasi. Tangani email duplikat, tautan kedaluwarsa, kegagalan jaringan, dan kegagalan pengiriman; jangan menganggap permintaan update saja sebagai perubahan sukses. Callback/deep link aplikasi belum ditentukan dan harus tetap menjadi gate sebelum konfigurasi callback spesifik.
- Ubah password disediakan pada halaman terpisah dari Edit Profil dengan password lama, password baru, dan konfirmasi. Semua wajib diisi; password baru minimal 8 karakter, cocok dengan konfirmasi, serta berbeda dari password lama. Verifikasi password lama melalui Supabase Auth sebelum update. Saat berhasil sesi pada perangkat tetap aktif; kegagalan mempertahankan sesi. Jangan log password.

## 6. Alur Pengiriman Laporan, Foto, dan GPS

1. User membuka **Buat Laporan** dan mengisi judul (5–100 karakter), kategori wajib, serta kronologi (20–1.000 karakter).
2. User memilih atau mengambil minimal satu dan maksimal lima foto laporan. Terima JPG/JPEG/PNG, maksimal 5 MB per foto. Foto profil dan dokumentasi tindak lanjut opsional.
3. Aplikasi meminta permission kamera/lokasi ketika diperlukan dan menjelaskan kegunaannya.
4. GPS harus menyediakan latitude -90 sampai 90 dan longitude -180 sampai 180. Koordinat kosong atau `0,0` tidak valid. Jika permission ditolak atau GPS belum tersedia, beri informasi dan jangan izinkan laporan dikirim; jangan mengarang lokasi atau mengganti dengan input manual.
5. Sebelum pengiriman, Provider memvalidasi semua field dan memungkinkan User memeriksa data.
6. Repository mengoordinasikan penyimpanan media secara privat dan penyimpanan laporan di PostgreSQL. Database membuat `report_number` unik dengan format `BR-YYYYMMDD-XXXX`, urutan dimulai `0001` setiap tanggal berdasarkan zona waktu Asia/Makassar. Status awal adalah **Menunggu Verifikasi**.
7. User menerima notifikasi laporan berhasil dikirim. Admin yang wilayah tugasnya sesuai dengan lokasi laporan menerima pemberitahuan laporan baru.

Kelompok menyetujui batas satu sampai lima foto per laporan dan ukuran maksimal 5 MB per foto. Struktur penyimpanan (termasuk apakah diperlukan tabel terpisah), urutan upload terhadap insert laporan, penanganan upload gagal/berkas yatim, kompresi/resolusi, dan batas total penyimpanan masih ditunda. Jangan menganggap `report_photos` atau alur upload parsial tertentu sudah dipilih.

## 7. Verifikasi dan Tindak Lanjut Admin

1. Admin membuka dashboard dan daftar laporan yang sudah dibatasi ke wilayah tugasnya.
2. Admin memeriksa identitas pelapor, kronologi, foto privat, koordinat, dan detail laporan.
3. Admin yang berwenang dapat mengubah status ke status mana pun: **Menunggu Verifikasi**, **Diverifikasi**, **Diproses**, **Selesai**, atau **Ditolak**. Perubahan kembali dari **Selesai** atau **Ditolak** juga diizinkan sesuai keputusan kelompok.
4. Setiap perubahan status/tindak lanjut disimpan dalam `report_updates`. Catatan tindak lanjut maksimal 1.000 karakter; alasan wajib saat menolak dan maksimal 500 karakter.
5. Foto tindak lanjut opsional dan disimpan privat. Riwayat yang telah tersimpan tidak dapat diedit atau dihapus langsung oleh User/Admin.
6. User menerima notifikasi di dalam aplikasi dan push notification atas laporan terkirim dan perubahan status. Push notification laporan baru diberikan kepada Admin yang wilayah tugasnya sesuai.

Notifikasi aplikasi dibuat oleh trigger database secara atomik bersama event laporan yang berhasil. FCM dikirim secara asynchronous melalui server/Edge Function; kegagalan push tidak boleh membatalkan transaksi laporan atau menghapus notifikasi in-app. RLS membatasi User/Admin pada notifikasi masing-masing. Client T12 hanya meminta izin, memperoleh registration token, mengamati refresh token, dan menerima event pesan; client tidak menulis token/notifikasi langsung ke tabel tanpa kontrak server. Pengelolaan token di server, detail deployment trigger/Edge Function, retry, dan deduplikasi delivery masih Deferred.

## 8. Navigasi per Role

### User

Bottom Navigation mengikuti PRD: **Home**, **Laporan**, **Riwayat**, **Notifikasi**, **Profil**. Buat Laporan dan tinjau sebelum dikirim dibuka dari alur yang tersedia pada dashboard/menu. Detail dibuka dari Riwayat; edit profil dan ubah password dibuka dari Profil.

### Admin

Bottom Navigation mengikuti PRD: **Dashboard**, **Data Laporan**, **Peta Lokasi**, **Notifikasi**, **Profil**. Detail laporan dan tindak lanjut dibuka dari Data Laporan. Edit profil dan ubah password dibuka dari Profil.

Route login/registrasi tersedia sebelum sesi aktif. Jangan menampilkan menu atau data Admin kepada User sebagai pengganti otorisasi backend.

## 9. Integrasi Layanan

| Layanan | Tanggung jawab arsitektural |
|---|---|
| Supabase Auth | Registrasi User, login, sesi, status verifikasi email, kirim ulang verifikasi, perubahan email terverifikasi, dan perubahan password. |
| Supabase PostgreSQL | Menyimpan `profiles`, `reports`, `report_updates`, dan `notifications`; menghasilkan nomor laporan harian unik dan menerapkan RLS. |
| Supabase Storage | Menyimpan foto profil, foto laporan, dan foto tindak lanjut pada bucket privat. |
| REST API | Batas komunikasi/pengambilan data sebagaimana dicantumkan PRD; pilihan client/API spesifik belum ditetapkan. |
| Image Picker | Mengambil foto kamera atau galeri; validasi JPG/JPEG/PNG dan ukuran maksimal 5 MB diterapkan sebelum upload. |
| Geolocator/GPS | Meminta izin ketika diperlukan dan memperoleh koordinat laporan. Tidak digunakan untuk pelacakan real-time. |
| Flutter Map + OpenStreetMap | Menampilkan titik laporan untuk Admin. Pilihan `flutter_map` dan OpenStreetMap disetujui. Tile provider spesifik dan cara konfigurasi key (jika perlu) masih ditunda; ketentuan penggunaan dan atribusi wajib dipatuhi. |
| FCM | Client menggunakan `firebase_core: ^4.0.0` dan `firebase_messaging: ^16.0.0` untuk permission, registration token, refresh token, dan pesan foreground/background. In-app notifications dibuat di Supabase oleh trigger database; server/Edge Function mengirim FCM secara asynchronous. Kredensial pengirim hanya di server. Integrasi token ke server, detail deployment, retry, dan deduplikasi masih Deferred. |

### Setup Firebase client untuk T12

1. Daftarkan aplikasi Android di Firebase dengan `applicationId` `com.indrajaya.bhabin_radar`.
2. Setelah berkoordinasi dengan pemilik T02, pengelola konfigurasi menjalankan `firebase login`, `dart pub global activate flutterfire_cli`, lalu `flutterfire configure` untuk platform yang disetujui. Tinjau perubahan Gradle yang dihasilkan; T12 tidak mengubah file platform milik T02.
3. Simpan `lib/firebase_options.dart`, `android/app/google-services.json`, dan konfigurasi platform lain secara lokal; semuanya tidak boleh di-commit. File yang diabaikan dicatat di `.gitignore`.
4. Pemilik app shell T02 menginisialisasi Firebase sebelum memakai `NotificationService`, menggunakan `DefaultFirebaseOptions.currentPlatform` dari konfigurasi lokal.
5. Minta izin notifikasi setelah UI menjelaskan alasannya. Kirim registration token/refresh ke mekanisme server hanya setelah kontrak registrasi token T03 tersedia; jangan menaruh kredensial pengirim pada client.

Konfigurasi Firebase lokal belum tersedia di repository. Inisialisasi perangkat dan pengujian FCM end-to-end masih BLOCKED sampai konfigurasi lokal serta kontrak server disediakan.

Rujukan: [Firebase setup untuk Flutter](https://firebase.google.com/docs/flutter/setup) dan [FCM client untuk Flutter](https://firebase.google.com/docs/cloud-messaging/flutter/client).

## 10. Model Data

Nama tabel dan kolom mengikuti PRD; tipe/constraint tambahan tidak diasumsikan selain yang sudah disepakati.

### `profiles`

Profil terhubung ke `auth.users`: `id` (UUID, primary key), `full_name`, `email`, `phone`, `role` (`user`/`admin`), `photo_url` (opsional), `wilayah_tugas` untuk Admin, dan `created_at`. User/Admin dapat melihat serta mengubah profil sendiri hanya pada field yang diizinkan. Admin tidak mengubah role/wilayah tugasnya sendiri; wilayah tugas ditetapkan pengelola sistem.

### `reports`

`id` (UUID, primary key), `report_number` (format dan urutan harian seperti di atas), `reporter_id` (foreign key ke `profiles`), `title`, `category`, `description`, `image_url`, `latitude`, `longitude`, `location_name`, `status`, `created_at`, `updated_at`. User tidak dapat mengubah atau menghapus laporan setelah dikirim.

PRD menamai referensi foto sebagai `image_url`; keputusan produk sekarang mengizinkan satu sampai lima foto laporan. Model penyimpanan untuk banyak foto (termasuk apakah memakai tabel `report_photos`) masih ditunda; jangan mengasumsikan tabel atau bentuk kolom baru sebelum detail tersebut disepakati.

### `report_updates`

`id` (UUID, primary key), `report_id` (foreign key ke `reports`), `admin_id` (foreign key ke `profiles`), `status`, `notes`, `evidence_url` (opsional), `created_at`. Riwayat dapat dibaca User pemilik laporan dan Admin yang berwenang di wilayah tersebut. Admin menambahkan tindak lanjut; record yang tersimpan tidak diubah/dihapus langsung.

### `notifications`

`id` (UUID, primary key), `user_id` (foreign key ke `profiles`), `report_id` (foreign key ke `reports`, opsional), `title`, `message`, `is_read`, `created_at`. User/Admin hanya mengakses notifikasinya sendiri. Notifikasi dalam aplikasi disimpan di tabel ini; FCM adalah kanal push terpisah.

## 11. Keamanan Data, RLS, dan Media

- Terapkan RLS pada seluruh tabel dan uji akses sebagai User/Admin. Jangan mengandalkan route guard atau kondisi widget sebagai satu-satunya proteksi.
- **Profiles:** setiap akun hanya mengakses profilnya sendiri dan hanya mengubah field yang diizinkan. Role dan wilayah Admin tidak dapat diubah sendiri; pengelolaan wilayah dilakukan oleh pengelola sistem.
- **Reports:** User hanya membaca laporan miliknya dan tidak mengubah status/mengubah/menghapus setelah dikirim. Admin hanya membaca dan mengelola laporan pada wilayah tugasnya; Admin tidak menghapus.
- **Report updates:** User hanya membaca riwayat laporan miliknya. Admin pada wilayah yang sesuai dapat membaca dan menambahkan; User tidak menulis, dan record yang tersimpan tidak diubah/dihapus langsung.
- **Notifications:** User/Admin hanya membaca dan mengelola notifikasi miliknya sendiri.
- **Storage:** bucket privat; akses file memerlukan autentikasi serta pemeriksaan kepemilikan atau wilayah. Signed URL disetujui sebagai mekanisme akses, tetapi pembuatan, masa berlaku, path, dan kebijakan spesifiknya masih ditunda. Tidak boleh ada akses publik atau URL yang membuka media tanpa otorisasi.
- Penghapusan permanen laporan/media hanya melalui mekanisme pengelolaan sistem yang berwenang. Data tidak dihapus otomatis selama sistem masih digunakan; rincian retensi/pengarsipan/prosedur permanen ditunda di luar implementasi UAS.
- Jangan menaruh API key, token FCM, password, atau Supabase service-role key di aplikasi client, source code, log, atau GitHub. RLS aktif, Storage privat, serta otorisasi berdasarkan kepemilikan/wilayah disetujui; struktur bucket/path, policy konkret, masa berlaku signed URL, dan akses foto profil masih ditunda.

## 12. State UI, Error, dan Koneksi

- **Loading:** tampilkan indikator selama operasi Auth, baca/tulis data, upload media, GPS, atau pemuatan peta/notifikasi.
- **Empty:** tampilkan empty state pada dashboard/riwayat/daftar/notifikasi saat belum ada data, bukan error palsu.
- **Error:** Provider menyajikan error yang jelas dan aman tanpa rahasia. Kegagalan koneksi, autentikasi, validasi, permission, upload, atau penyimpanan harus terlihat oleh pengguna dan tidak boleh dilaporkan sebagai sukses.
- **Submit:** tampilkan status berhasil hanya setelah penyimpanan laporan terkonfirmasi. Jangan mengirim ketika foto atau koordinat wajib belum valid.
- **Permission:** minta kamera/lokasi saat konteksnya diperlukan. Permission ditolak atau GPS tidak tersedia harus dijelaskan; pengiriman menunggu sampai koordinat tersedia.
- **Koneksi internet:** Supabase, peta, dan FCM bergantung pada internet/layanan terkait. PRD mewajibkan pesan error koneksi dan retry manual, bukan otomatis. Mode offline, nilai timeout/akurasi, kondisi retry, definisi pencegahan laporan ganda, dan pemulihan partial upload masih ditunda dan tidak boleh diasumsikan.

## 13. Strategi Testing

- **Unit test:** Provider untuk state/loading/error dan validasi; model/mapper; Repository dengan client/fake yang dapat diinjeksi, termasuk hasil gagal.
- **Widget test:** form laporan, batas input, error/empty/loading, permission state yang diinjeksi, navigasi role, dan menu yang sesuai.
- **Integration test:** alur login/role, submit foto+GPS dan status awal, isolasi laporan User, cakupan admin berdasarkan wilayah, perubahan status/rejection reason, private media, dan notifikasi. Gunakan project/test credentials terpisah; jangan menaruh secret di repository.
- **Manual/device test:** kamera/galeri, permission lokasi, GPS unavailable/denied, orientasi/ukuran layar, koneksi terputus, serta alur peta/notifikasi pada Android.
- Jalankan `dart format`, `flutter analyze`, dan `flutter test` sebelum menyelesaikan perubahan kode. Tambahkan test sesuai perubahan dan jangan mengklaim hasil yang belum dijalankan.
- Jangan menghubungkan test ke data produksi atau memakai media/credential nyata.

## 14. Keputusan Teknis Disetujui dan Detail Deferred

Kelompok menyetujui keputusan dasar DK-01 sampai DK-13 sebagaimana dicatat pada [Register Keputusan dan Persetujuan Kelompok](TASKS.md#persetujuan-kelompok-dan-status-keputusan) tanggal 2026-12-15. Rincian di bawah tetap deferred; jangan memilih implementasi rinci secara sepihak. Task boleh mengerjakan bagian yang tidak bergantung pada rincian tersebut, tetapi tidak boleh mengunci keputusan yang masih terbuka.

| DK | Keputusan teknis yang disetujui | Detail yang masih deferred |
|---|---|---|
| DK-01 | Gunakan Provider untuk state management, GoRouter untuk routing, `supabase_flutter: ^2.18.5` untuk client Supabase, dalam pola Screen–Provider–Repository. | Detail client REST yang belum ditetapkan. Implementasi memakai Flutter/Dart sesuai constraint SDK project. |
| DK-02 | `region_id` adalah standar tunggal identitas wilayah. Untuk cakupan Bali, katalog memakai hierarki `provinces` → `regencies` → `districts`; `profiles.region_id` dan `reports.region_id` tetap memakai nama kolom tersebut dan merujuk ke kode kecamatan resmi pada `districts`. Satu Admin memiliki satu wilayah tugas; `profiles.wilayah_tugas` tetap legacy selama kompatibilitas. Nama/kode bersumber dari BPS Bali 2024. | Validasi/backfill nilai lama sebelum FK divalidasi; provisioning Admin; fungsi/policy akses laporan, tindak lanjut, profil, dan Storage; cakupan profil yang dapat dibaca Admin; batas geometri, sistem koordinat, serta validasi/pencocokan GPS. FK katalog tidak membuktikan bahwa koordinat laporan berada di kecamatan terkait. |
| DK-03 | Gunakan `flutter_map` dan OpenStreetMap untuk peta. | Tile provider, ketentuan layanan spesifik, atribusi UI, dan kebutuhan/configuration key. |
| DK-04 | Terapkan RLS, Storage bucket privat, signed URL, dan otorisasi berdasarkan kepemilikan/wilayah. | Struktur bucket/path, policy RLS, validasi otorisasi, hak akses tiap jenis foto, serta masa berlaku signed URL. |
| DK-05 | Laporan memiliki minimal satu dan maksimal lima foto; JPG/JPEG/PNG, maksimal 5 MB per foto. | Skema multi-foto (termasuk pilihan tabel), urutan operasi, pemulihan upload parsial/berkas yatim, kompresi/resolusi, dan batas total penyimpanan. |
| DK-06 | Nomor laporan menggunakan `BR-YYYYMMDD-XXXX`, counter harian aman terhadap konkurensi, zona waktu Asia/Makassar. | Mekanisme database konkret untuk counter dan penanganan kegagalan/transaksi. |
| DK-07 | Notifikasi in-app dibuat oleh trigger database secara atomik; FCM dikirim asynchronous melalui server/Edge Function. Kegagalan FCM tidak membatalkan laporan atau menghapus notifikasi. User/Admin dibatasi oleh RLS. Client T12 memakai `firebase_core: ^4.0.0` dan `firebase_messaging: ^16.0.0` dengan registration token; konfigurasi client lokal dan kredensial pengirim hanya di server. | Kontrak penyimpanan/registrasi token server, deployment trigger/Edge Function, retry dan deduplikasi delivery. Persetujuan rinci disampaikan pada 2026-12-17; integrasi yang memerlukan T03/T06/T10 tetap mengikuti kontrak kepemilikan. |
| DK-08 | Terapkan validasi GPS dan penanganan error sesuai PRD; retry dilakukan manual, bukan otomatis. | Nilai timeout/akurasi, kapan retry ditawarkan, penanganan partial success, dan definisi “laporan ganda” (idempotensi atau deteksi laporan serupa). |
| DK-09 | Registrasi User wajib diverifikasi sebelum fitur utama; sediakan status dan kirim ulang. Perubahan email memakai Supabase Auth, mempertahankan email lama hingga email baru dikonfirmasi, serta menampilkan status menunggu dan kegagalan relevan. | Callback/deep link aplikasi dan konfigurasi URL callback spesifik. |
| DK-10 | Halaman ubah password terpisah; password lama diverifikasi dengan Supabase Auth; password baru wajib minimal 8 karakter, berbeda dari password lama, dan cocok dengan konfirmasi. Sesi tetap aktif setelah berhasil dan dipertahankan saat gagal. | Pemetaan error Auth harus tetap tidak membocorkan password. |
| DK-11 | User/Admin tidak menghapus laporan; penghapusan permanen hanya melalui mekanisme pengelolaan khusus. Detail kebijakan retensi tidak masuk implementasi UAS. | Durasi retensi, pengarsipan, dan prosedur penghapusan permanen ditunda di luar UAS. Tidak ada penghapusan otomatis saat sistem digunakan; keputusan ini tidak membuka fitur hapus dalam aplikasi. |
| DK-12 | Jalankan Flutter dengan `--dart-define-from-file=env/dev.json`; template placeholder ada di `env/example.json`; baca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dengan `String.fromEnvironment`; ignore `env/dev.json`; tanpa dotenv atau dependency konfigurasi baru. Hanya anon/publishable key; Service Role/secret key dilarang pada client. | Nilai konfigurasi lokal disediakan sendiri oleh pengembang dan tidak dimasukkan ke repository. |
| DK-13 | Operator tepercaya membuat akun melalui Supabase Dashboard → Authentication → Users → Add User, lalu menetapkan role `admin` dan satu `region_id` terdaftar melalui mekanisme database khusus operator. Admin memakai Login yang sama; aplikasi membaca role server. Registrasi publik tetap User-only; trigger/RLS tetap aktif dan Service Role key tidak digunakan di Flutter. | Detail implementasi tetap Deferred: otorisasi operator, mekanisme database yang tetap menghormati trigger, audit perubahan, dan penanganan wilayah nonaktif. Migration saat ini belum memiliki katalog/FK; trigger Auth memberi role `user`, trigger proteksi menolak perubahan langsung, dan helper laporan masih memakai `profiles.wilayah_tugas`. Policy profil Admin juga perlu dievaluasi karena `is_admin()` hanya memeriksa role. |

### Rencana migration wilayah Bali

Klarifikasi kelompok atas DK-02 dicatat pada 2026-12-15 sebelum migration. Cakupan yang disetujui untuk T03 adalah struktur katalog hierarkis dan relasi kode wilayah; `region_id` tidak diganti nama. Migration [20261215150000_t03_bali_region_catalog.sql](../supabase/migrations/20261215150000_t03_bali_region_catalog.sql) menyiapkan `provinces`, `regencies`, dan `districts`, memasukkan 1 provinsi, 9 kabupaten/kota, dan 57 kecamatan dari kode/nama BPS, serta menghubungkan setiap kecamatan ke kabupaten/kota dan setiap kabupaten/kota ke provinsi. Nilai ID disimpan sebagai teks agar nol awal kode wilayah tetap terjaga. Migration belum dijalankan ke database.

Relasi `profiles.region_id` dan `reports.region_id` ke `districts.id` menjaga data lama: migration tidak mengubah atau menghapus nilai yang telah ada; constraint FK ditambahkan `NOT VALID` untuk menunda pemeriksaan baris lama, lalu harus diverifikasi dan divalidasi setelah audit/mapping. `profiles.wilayah_tugas` tetap tidak dihapus atau diubah. Semua 57 kode/nama kecamatan pada seed dicocokkan dengan tabel master kecamatan dalam [Wilayah Kerja Statistik Provinsi Bali 2024](https://bali.bps.go.id/id/publication/2025/11/26/664a5beec57af472473e58ee/wilayah-kerja-statistik-provinsi-bali-2024.html); tabel [Jumlah Kecamatan Menurut Kabupaten/Kota di Provinsi Bali, 2025](https://bali.bps.go.id/id/statistics-table/3/S3pkSVdHdG1iVU50TXlzdlNYY3pZVzFVV1haVlFUMDkjMw%3D%3D/jumlah-kecamatan-menurut-kabupaten-kota-di-provinsi-bali--2025.html) menjadi referensi pemeriksaan jumlah.

SQL test [20261215150000_bali_region_catalog.sql](../supabase/tests/20261215150000_bali_region_catalog.sql) menyiapkan pemeriksaan jumlah, relasi kode, foreign key yang belum divalidasi, dan akses baca RLS katalog. Test serta migration belum dijalankan ke database.

Detail yang tetap Deferred dan tidak dikerjakan pada migration katalog ini: pemetaan koordinat/GPS ke kecamatan, poligon/batas spasial, rekonsiliasi nilai `region_id` lama, provisioning Admin, perubahan fungsi dan policy RLS untuk laporan/profil/tindak lanjut/Storage, serta validasi constraint terhadap seluruh data lama. Migration katalog tidak boleh dianggap sebagai bukti lokasi GPS atau sebagai penyelesaian risiko akses yang sudah dicatat pada T03.

Rincian deferred menjadi blocker hanya bagi bagian task yang memerlukannya. Misalnya, tile provider memblokir integrasi tile pada T11, skema/upload multi-foto memblokir penyimpanan media pada T03/T06, dan policy/Storage konkret memblokir akses media produksi pada task terkait. Lihat kolom blocker per DK di [TASKS.md](TASKS.md); jangan menambah role, fitur penghapusan di aplikasi, atau aturan produk lain.
