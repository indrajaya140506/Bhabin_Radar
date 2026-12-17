# Rencana Pembagian Tugas BHABIN RADAR

Dokumen ini membagi pekerjaan pengembangan berdasarkan kebutuhan dalam [PRD.md](PRD.md) dan batas arsitektur dalam [ARCHITECTURE.md](ARCHITECTURE.md). PRD tetap menjadi sumber kebenaran. Keputusan dasar DK-01 sampai DK-13 telah disetujui kelompok dan dicatat di bawah; detail yang berstatus Deferred tetap menjadi gate untuk bagian task yang bergantung padanya.

## Aturan pelaksanaan

- Setiap task memiliki satu penanggung jawab utama. Anggota lain dapat membantu dan melakukan review, tetapi perubahan file mengikuti kepemilikan yang ditetapkan pada task tersebut.
- Lokasi file di bawah adalah perkiraan struktur kerja yang disarankan arsitektur; sebagian besar belum ada di scaffold saat dokumen ini dibuat. Sesuaikan hanya setelah struktur disepakati.
- Terapkan alur **Screen -> Provider -> Repository/service -> sumber data**. Screen tidak mengakses Supabase, REST, FCM, atau database secara langsung.
- Keputusan dasar DK-01 sampai DK-13 tercatat pada Register dan dokumen sumber. Jangan menambah dependency, menentukan skema yang masih deferred, atau membuat aturan bisnis baru secara sepihak.
- Register Keputusan Teknis (DK) adalah gate wajib. Bagian task yang bergantung pada detail Deferred tetap blocked sampai detail itu disepakati dan dicatat pada PRD atau ARCHITECTURE sesuai konteksnya. Bagian yang tidak bergantung padanya boleh berjalan hanya jika benar-benar terpisah dan tidak mengunci pilihan tersebut.
- Persetujuan harus mendahului implementasi: status DK hanya boleh diubah setelah keputusan kelompok dicatat di dokumen sumber. Perubahan aturan/ketentuan produk dicatat di PRD; pilihan dan detail implementasi teknis dicatat di ARCHITECTURE. Jika keputusan menyentuh keduanya, perbarui kedua dokumen sebelum task terkait dimulai.
- Untuk menghindari konflik, penanggung jawab task memiliki file/module yang tercantum selama task aktif. Perubahan kontrak bersama dibahas terlebih dahulu; integrasi ke entry point, routing bersama, konfigurasi, dan test lintas fitur dikoordinasikan pada T15.
- Test criteria pada setiap task merupakan kriteria hasil. Jalankan test otomatis yang relevan; pengujian perangkat/layanan eksternal dilakukan dengan akun dan data test, bukan data produksi.

## Urutan dan dependency

| Urutan | Task | Dependency | Penanggung jawab |
|---:|---|---|---|
| 1 | T01 | - | Indra |
| 2 | T02, T03 | T01 | Nanda, Wahyu |
| 3 | T04, T07 | T02 dan T03 untuk T04; T01 dan T02 untuk T07 | Sunia, Nanda |
| 4 | T06, T09, T13 | T03, T04, T07 untuk T06; T03 dan T04 untuk T09/T13 | Indra, Wahyu, Sunia |
| 5 | T10, T11, T14 | T03, T04, dan T09 untuk T10; T03 dan T09 untuk T11; T13 untuk kontrak profil T14 | Michale, Nanda, Wahyu |
| 6 | T05, T08, T12 | T03, T04, T06, T10 | Michale, Sunia, Indra |
| 7 | T15 | T02-T14 selesai atau memiliki hasil integrasi yang dapat diuji | Michale, seluruh anggota |

Dependency di atas menunjukkan kebutuhan hasil sebelumnya, bukan kewajiban satu task selesai sepenuhnya sebelum task paralel lain dapat dimulai. T02 dan T03 dapat dikerjakan paralel setelah T01; kontrak antar-modul harus disepakati sebelum integrasi.

## Rincian task

### T01 - Menyepakati keputusan implementasi yang masih terbuka

- **Deskripsi pekerjaan:** Fasilitasi pembahasan kelompok untuk keputusan yang memang ditunda oleh PRD/arsitektur. Catat keputusan dan isu yang belum disepakati; jangan menetapkan sendiri.
- **Penanggung jawab utama:** Indra
- **Anggota yang dapat membantu:** Seluruh anggota.
- **Output yang diharapkan:** Register DK dengan status, keputusan yang disetujui, detail Deferred, task terdampak, dokumen sumber, dan catatan persetujuan; keputusan produk yang disetujui dicatat di PRD, keputusan teknis di ARCHITECTURE; serta kontrak awal pemilik/pemakai setiap modul.
- **File atau modul yang kemungkinan dikerjakan:** `docs/TASKS.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, dan `docs/ai-log/Indra.md`; catatan rapat hanya bila tersedia. Tidak membuat aturan di luar persetujuan yang tercatat.
- **Dependency:** Tidak ada.
- **Status saat ini:** Selesai (2026-12-15). Persetujuan dasar DK-01 sampai DK-13 dan detail yang ditunda telah dicatat; tidak ada nama peserta atau bukti rapat yang diklaim tanpa sumber.
- **Acceptance criteria:**
  - Dibahas paket state management/Provider, routing, dan client Supabase/REST sebelum dependency ditambahkan.
  - Dibahas pemetaan wilayah Admin dan provisioning akun Admin, tile provider/atribusi, bucket privat/signed URL/RLS, foto jamak dan kegagalan upload parsial, nomor laporan dan zona waktu, delivery FCM, serta perilaku timeout/retry yang ditunda.
  - Dibahas detail verifikasi email, perubahan password, retensi/penghapusan melalui mekanisme pengelolaan, dan mekanisme konfigurasi rahasia.
  - Setiap DK mencatat ID, topik, status, ringkasan isu, task terdampak, dokumen tujuan, dan catatan pembahasan/persetujuan; keputusan yang belum ditetapkan tetap dipertahankan sebagai blocker.
  - Catatan hanya menyatakan keputusan yang didukung oleh dokumen atau hasil pembahasan kelompok; jangan mengarang persetujuan.
  - Kontrak awal pembagian modul menetapkan pemilik file/modul dan pemakai kontrak bersama tanpa tumpang tindih kepemilikan.
  - Keputusan kelompok yang disetujui didokumentasikan pada PRD dan/atau ARCHITECTURE sesuai register sebelum task terdampak dimulai.
  - Detail Deferred tetap menjadi blocker hanya bagi bagian implementasi yang bergantung padanya; bagian terpisah boleh berjalan tanpa mengunci pilihan yang belum ditetapkan.
- **Test criteria:** Tidak ada test aplikasi. Periksa catatan hasil pembahasan agar setiap keputusan yang dicatat memiliki persetujuan/rujukan kelompok dan tidak bertentangan dengan PRD.

### T02 - Menyiapkan fondasi aplikasi dan navigasi role

- **Deskripsi pekerjaan:** Siapkan app shell, tema dasar, serta navigasi User dan Admin sesuai keputusan kelompok dan arsitektur. Jaga batas UI dan Provider; implementasikan hanya struktur yang dibutuhkan oleh fitur pada PRD.
- **Penanggung jawab utama:** Nanda
- **Anggota yang dapat membantu:** Indra membantu review kontrak navigasi; pemilik fitur memberi masukan route yang dibutuhkan.
- **Output yang diharapkan:** Aplikasi dapat membuka jalur autentikasi dan shell navigasi berdasarkan sesi/role tanpa mencampur menu atau akses kedua role.
- **File atau modul yang kemungkinan dikerjakan:** `lib/main.dart`, `lib/app/app.dart`, `lib/app/routing/`, `lib/app/theme/`, dan test routing/app. Kepemilikan file routing/app bersama berada pada T02 sampai serah terima T15.
- **Dependency:** T01 untuk keputusan routing/state management; hasil T03 dibutuhkan untuk menghubungkan identitas/role nyata. Kerangka UI dapat disiapkan dengan kontrak yang disepakati.
- **Gate keputusan teknis:** DK-01, DK-12.
- **Acceptance criteria:**
  - Navigasi User menyediakan Home, Laporan, Riwayat, Notifikasi, Profil; navigasi Admin menyediakan Dashboard, Data Laporan, Peta Lokasi, Notifikasi, Profil.
  - Login/registrasi tersedia sebelum sesi aktif; navigasi tidak menganggap route guard sebagai kontrol keamanan data.
  - Screen hanya berinteraksi dengan Provider dan menampilkan state yang diberikan, bukan mengakses layanan data.
- **Test criteria:** Widget test untuk menu tiap role, route sebelum/sesudah sesi, dan larangan menampilkan menu role lain; uji navigasi pada ukuran layar Android yang didukung.

### T03 - Menyiapkan skema data, akses, dan media privat

- **Deskripsi pekerjaan:** Rancang dan siapkan skema, migrasi, pembatasan akses server-side, dan Storage privat untuk profil, laporan, tindak lanjut, serta notifikasi sesuai PRD. Terapkan setelah keputusan T01 disepakati; repository client untuk tiap fitur dimiliki task fiturnya.
- **Penanggung jawab utama:** Wahyu
- **Anggota yang dapat membantu:** Indra membantu review ketentuan keamanan; pemilik fitur menyepakati kontrak repository.
- **Output yang diharapkan:** Skema/migrasi backend dan kontrak akses yang disetujui, kebijakan akses yang dapat diuji, serta cara aman mengakses media privat. Kontrak repository dibahas dengan pemilik fitur, tetapi model Dart dan repository client dimiliki task fitur terkait.
- **File atau modul yang kemungkinan dikerjakan:** `supabase/migrations/` (jika proyek menggunakan migrasi), kebijakan RLS/Storage, dan `lib/core/config/`. T03 tidak mengedit model Dart atau repository client fitur.
- **Dependency:** T01. Kontrak data diperlukan oleh T04-T06 dan T08-T14.
- **Gate keputusan teknis:** DK-01, DK-02, DK-04, DK-05, DK-06, DK-12, DK-13. Ketentuan yang sudah ditetapkan tentang role, kepemilikan, wilayah, media privat, dan larangan penghapusan tetap berlaku selama detail teknis menunggu.
- **Acceptance criteria:**
  - Skema database mencakup `profiles`, `reports`, `report_updates`, dan `notifications` sesuai PRD; tidak menambah role.
  - User hanya dapat membaca laporannya dan tindak lanjut terkait; Admin dibatasi wilayah tugas; notifikasi hanya dapat diakses pemiliknya.
  - Laporan dan riwayat tidak dapat diubah/dihapus oleh User; Admin tidak dapat menghapus laporan/media; riwayat tindak lanjut yang tersimpan tidak dapat diedit/dihapus langsung.
  - Media tetap privat, tidak ada bucket/URL publik atau service-role key pada client.
  - Nomor laporan unik dibuat di database sesuai format dan aturan harian PRD; mekanisme wilayah dan counter mengikuti keputusan kelompok.
- **Test criteria:** Test kebijakan akses menggunakan role User/Admin dan data fixture lintas pemilik/wilayah; uji akses media tanpa otorisasi harus ditolak; uji keunikan nomor bersamaan di lingkungan test jika lingkungan mendukungnya. Jangan menggunakan data produksi.
- **Status implementasi saat ini:** Migrasi awal tersedia pada `supabase/migrations/202612150001_t03_core_schema.sql`. Migrasi mencakup tabel inti, RLS kepemilikan/region, trigger nomor laporan harian berbasis Asia/Makassar, dan bucket privat. Detail poligon wilayah, policy Storage per signed URL, bentuk akhir bucket/path, dan mekanisme wilayah/pusat provisioning tetap mengikuti gate Deferred yang tercatat pada register.

### T04 - Membangun autentikasi dan sesi User/Admin

- **Deskripsi pekerjaan:** Implementasikan registrasi User, login bersama User/Admin, pemuatan profil dan role, logout, serta alur perubahan password terpisah dari profil. Buat state loading, error, dan hasil secara eksplisit.
- **Penanggung jawab utama:** Sunia
- **Anggota yang dapat membantu:** Wahyu membantu kontrak Auth/profile; Nanda membantu integrasi route.
- **Output yang diharapkan:** Halaman login dan registrasi, Provider autentikasi, Repository Auth, serta sesi yang mengarahkan pengguna sesuai role server.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/auth/data/auth_repository.dart`, model bersama `lib/features/auth/models/profile.dart`, `lib/features/auth/presentation/providers/auth_provider.dart`, `lib/features/auth/presentation/screens/login_screen.dart`, `register_screen.dart`, test auth. T04 memiliki model profil yang dipakai task profil.
- **Dependency:** T02 untuk shell/routing; T03 untuk Supabase Auth dan profil/role; T01 untuk pilihan package.
- **Gate keputusan teknis:** DK-01, DK-08, DK-09, DK-10, DK-12, DK-13.
- **Acceptance criteria:**
  - Registrasi terbuka hanya membuat User; tidak ada pemilihan role Admin.
  - Admin hanya masuk menggunakan akun yang telah ditetapkan, dan role/wilayah tidak dapat diubah melalui aplikasi.
  - Profil Admin harus memiliki `region_id` kanonis yang tidak kosong sebelum sesi Admin dibuat; `wilayah_tugas` legacy tidak menjadi fallback. Keberadaan/keaktifan wilayah tetap divalidasi database setelah katalog dan provisioning disetujui.
  - Email/password divalidasi; kegagalan auth tidak disajikan sebagai sukses atau data kosong; logout mengakhiri sesi.
  - Perubahan email mengikuti verifikasi; perubahan password dilakukan melalui alur terpisah sesuai keputusan kelompok.
- **Test criteria:** Unit test Provider untuk loading/sukses/error dan role; test repository dengan fake untuk auth gagal/sukses; widget test login, registrasi tanpa pilihan role, logout, dan akses route berdasarkan role.
- **Status implementasi:** T04 telah diimplementasikan berdasarkan keputusan kelompok: `supabase_flutter: ^2.18.5`, konfigurasi `--dart-define-from-file`, registrasi User-only dengan verifikasi email, pemuatan role dari profil server, logout, perubahan email tertunda sampai verifikasi, dan ubah password terpisah yang memverifikasi password lama. Model Auth memakai `region_id` sebagai field wilayah kanonis; untuk profil Admin nilainya wajib tidak kosong dan `wilayah_tugas` tidak digunakan sebagai fallback. Kolom legacy database tidak dihapus. Validasi ID terhadap katalog dan provisioning Admin tetap menunggu migration/keputusan server-side. Migrasi `202612150002_t04_auth_profile_sync.sql` menyimpan metadata telepon saat profil dibuat dan menyinkronkan email setelah konfirmasi; terapkan setelah migrasi T03. Verifikasi lokal menggunakan Flutter 3.50.3/Dart 3.14.3 terpisah tanpa mengubah constraint SDK project `^3.11.5`. `flutter test test` lulus 23 test, dan dua file test bersarang yang tidak ikut ditemukan oleh perintah itu lulus 8 test saat dijalankan eksplisit. `flutter analyze --no-fatal-infos` tidak menemukan error/warning, tetapi melaporkan 12 info deprecation `package:flutter/material.dart` pada Flutter 3.50.3. Integrasi nyata Supabase belum diverifikasi; isi `env/dev.json`, aktifkan Confirm email, dan terapkan migrasi 002 setelah 001 di project Supabase test sebelum pengujian manual.
- **Pembaruan T04 — standar wilayah (2026-12-15):** Repository Auth hanya memilih field profil yang digunakan, termasuk `region_id`; model tidak lagi memetakan `wilayah_tugas`. Profil Admin tanpa `region_id` non-kosong ditolak, sedangkan User boleh tidak memiliki wilayah. Kolom legacy database tidak dihapus. Keberadaan/keaktifan ID dan provisioning tetap menunggu katalog serta mekanisme database yang disetujui.
- **Verifikasi lanjutan:** `dart format` pada lima file Dart selesai; `flutter test test` lulus 26 test; `flutter test test/features/auth/auth_provider_test.dart test/features/auth/profile_test.dart` lulus 8 test. `flutter analyze --no-fatal-infos` selesai tanpa error/warning, dengan 12 info deprecation `package:flutter/material.dart`; `flutter analyze` tanpa opsi tersebut berakhir dengan status gagal karena info tersebut. Integrasi Supabase nyata belum diuji.

### T05 - Membuat Dashboard User dan Dashboard Admin

- **Deskripsi pekerjaan:** Bangun dua dashboard dengan data sesuai role. Screen menggunakan Provider; Provider mengambil ringkasan melalui Repository dan menyajikan loading, empty, dan error.
- **Penanggung jawab utama:** Michale
- **Anggota yang dapat membantu:** Wahyu membantu query/kontrak data; Indra membantu review kesesuaian isi dashboard terhadap PRD.
- **Output yang diharapkan:** Dashboard User dan Admin yang menampilkan informasi ringkasan dari sumber data yang benar dan hanya dalam cakupan akses.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/dashboards/presentation/screens/user_dashboard_screen.dart`, `admin_dashboard_screen.dart`, `presentation/providers/`, test dashboard.
- **Dependency:** T03 dan T04; data laporan dari T06/T10 untuk ringkasan final. Kerangka UI dapat dibuat lebih awal dengan data fake yang disepakati.
- **Gate keputusan teknis:** DK-01, DK-02, DK-08, DK-12.
- **Acceptance criteria:**
  - User melihat sapaan, tombol buat laporan, jumlah/status laporan miliknya, dan ringkasan laporan terakhir.
  - Admin melihat total, laporan baru, diproses, selesai, laporan terbaru dalam wilayah tugas, serta informasi notifikasi laporan baru.
  - Ringkasan tidak menampilkan laporan milik orang lain atau di luar kewenangan Admin.
- **Test criteria:** Unit/widget test untuk state loading, data, empty, dan error; test fixture memastikan dashboard User dan Admin tidak mencampur data role atau wilayah.

### T06 - Membangun alur pembuatan dan pengiriman laporan

- **Deskripsi pekerjaan:** Implementasikan form laporan, tinjau sebelum kirim, validasi, serta orkestrasi Provider ke Repository untuk menyimpan laporan dan media privat. Jangan menaruh akses data/jaringan dalam Screen.
- **Penanggung jawab utama:** Indra
- **Anggota yang dapat membantu:** Nanda membantu service kamera/GPS; Wahyu membantu kontrak penyimpanan dan pengujian; Sunia membantu review UX form.
- **Output yang diharapkan:** Halaman Buat Laporan dan Tinjau Laporan, model/repository laporan, serta alur submit yang hanya sukses setelah penyimpanan terkonfirmasi.
- **File atau modul yang kemungkinan dikerjakan:** Model bersama `lib/features/reports/models/report.dart` dan `report_update.dart`, `lib/features/reports/data/report_submission_repository.dart`, `presentation/providers/report_provider.dart`, `presentation/screens/report_form_screen.dart`, `report_review_screen.dart`, test pengiriman laporan. T06 memiliki kedua model laporan bersama.
- **Dependency:** T03 untuk kontrak database/Storage; T04 untuk sesi User; T07 untuk foto, permission, dan GPS.
- **Gate keputusan teknis:** DK-01, DK-04, DK-05, DK-06, DK-07, DK-08, DK-12.
- **Acceptance criteria:**
  - Judul 5-100 karakter, kategori wajib sesuai pilihan PRD, kronologi 20-1.000 karakter.
  - Minimal satu foto JPG/JPEG/PNG maksimal 5 MB per file dan koordinat GPS valid wajib tersedia; koordinat kosong atau `0,0` tidak valid.
  - Pengguna diberi penjelasan sebelum permission kamera/lokasi diminta; izin ditolak/GPS tidak tersedia menghalangi submit dengan pesan jelas.
  - User dapat meninjau data sebelum submit; laporan tersimpan dengan status awal Menunggu Verifikasi dan nomor otomatis database.
  - Gagal upload/jaringan/penyimpanan ditampilkan sebagai gagal, bukan sukses; isu upload parsial mengikuti keputusan T01.
- **Test criteria:** Unit test validator untuk batas bawah/atas dan invalid input; Provider test untuk loading, error, submit sukses dan blokir tanpa foto/lokasi; widget test form/review; integration test menggunakan backend test memastikan status awal dan nomor laporan yang dihasilkan.
- **Status implementasi saat ini:** Frontend form/review, model yang mengikuti kolom migration T03 saat ini, validator, Provider, dan test fake dapat dikerjakan tanpa mengunci kontrak upload. **Integrasi backend T06: BLOCKED (belum COMPLETED).** Migration T03 mewajibkan `reports.image_url` saat insert, sedangkan policy Storage insert foto laporan mensyaratkan baris `reports` sudah ada; urutan yang aman tidak dapat ditentukan tanpa perubahan/keputusan kontrak. Keputusan banyak foto, bucket/path dan otorisasi media, urutan upload/insert, pemulihan upload parsial/berkas yatim, serta counter nomor laporan juga harus dikonfirmasi. Register DK-04/DK-05/DK-06 menyebut detail tersebut Deferred, walaupun migration T03 saat ini sudah berisi bucket/policy dan function counter; keberadaan SQL tidak membuktikan kontrak itu disetujui atau migration sudah diterapkan. Tidak ada migration, RLS, Storage policy, bucket, upload, atau insert backend yang diubah/dijalankan pada implementasi frontend.
- **Verifikasi frontend (2026-12-17):** `dart format` dijalankan pada semua file Dart yang diubah; `flutter analyze` bersih; test fokus T06 dan routing lulus (23 test). Full `flutter test --reporter json` gagal pada satu test di luar file T06: `dashboard_screens_test.dart` — `UserDashboardScreen renders without overflow on compact Android viewports` (timeout `pumpAndSettle`/rendering exceptions; isolated run reports a `ListTile` trailing-width rendering assertion). Test lainnya lulus. Integration test backend T06 tidak dijalankan karena submission tetap BLOCKED oleh kontrak di atas.

### T07 - Menyediakan service kamera, foto, permission, dan GPS

- **Deskripsi pekerjaan:** Bungkus akses perangkat dalam service yang dapat diinjeksi dan dipakai Provider. Screen tidak memanggil plugin perangkat langsung.
- **Penanggung jawab utama:** Nanda
- **Anggota yang dapat membantu:** Indra membantu review validasi; Michale membantu uji perangkat.
- **Output yang diharapkan:** Service image picker dan lokasi dengan hasil/error eksplisit serta validasi format/ukuran/koordinat.
- **File atau modul yang kemungkinan dikerjakan:** `lib/core/services/image_picker_service.dart`, `location_service.dart`, `lib/core/permissions/`, test service dan validasi.
- **Dependency:** T01 untuk detail yang memerlukan keputusan; T02 untuk konvensi core/service. Dapat dikembangkan paralel dengan T03.
- **Gate keputusan teknis:** DK-05, DK-08, DK-12.
- **Acceptance criteria:**
  - Kamera dan galeri dapat dipilih; foto yang didukung JPG/JPEG/PNG dan maksimum 5 MB per foto diterima.
  - Permission diminta saat konteksnya diperlukan dan penolakan/ketidaktersediaan GPS dinyatakan jelas.
  - Koordinat mematuhi rentang latitude/longitude PRD dan menolak nilai kosong/`0,0`; tidak ada fallback lokasi manual atau pelacakan real-time.
  - Service tidak mencetak data sensitif dan dapat diganti fake pada test.
- **Test criteria:** Unit test validasi file/koordinat; test service menggunakan fake untuk izin diberikan/ditolak, GPS tidak tersedia, kamera/galeri batal, serta error perangkat; uji manual pada Android.

### T08 - Membuat Riwayat dan Detail Laporan User

- **Deskripsi pekerjaan:** Tampilkan riwayat milik User dan halaman detail dengan status serta riwayat tindak lanjut yang boleh dibagikan kepada pelapor.
- **Penanggung jawab utama:** Sunia
- **Anggota yang dapat membantu:** Indra membantu review kesesuaian data; Wahyu membantu kontrak repository.
- **Output yang diharapkan:** Halaman Riwayat dan Detail User dengan navigasi ke laporan yang dipilih, serta state data lengkap.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/reports/data/user_report_repository.dart`, `presentation/providers/user_report_provider.dart`, `presentation/screens/report_history_screen.dart`, `user_report_detail_screen.dart`, test history/detail. T08 memakai model laporan T06 tanpa mengubah model atau repository milik T06.
- **Dependency:** T04 dan T06; kebijakan baca di T03.
- **Gate keputusan teknis:** DK-01, DK-04, DK-08, DK-12.
- **Acceptance criteria:**
  - Riwayat menampilkan nomor, judul, kategori, tanggal, status; detail menampilkan seluruh field yang ditetapkan PRD, foto privat, lokasi, status, dan tindak lanjut yang dapat dilihat User.
  - User hanya melihat laporan miliknya; tidak ada aksi ubah status, ubah laporan, atau hapus.
  - Loading, empty, error, dan akses media gagal ditampilkan secara tepat.
- **Test criteria:** Unit/widget test state loading/empty/error dan navigasi; test repository/access dengan data dua User memastikan data silang ditolak; uji detail dengan foto privat yang diotorisasi.

### T09 - Membuat Data Laporan dan Detail Laporan Admin

- **Deskripsi pekerjaan:** Implementasikan daftar laporan Admin dan detail pemeriksaan untuk laporan dalam wilayah tugas. Penyajian dan filter UI tidak menggantikan RLS/backend.
- **Penanggung jawab utama:** Wahyu
- **Anggota yang dapat membantu:** Michale membantu review alur Admin; Indra membantu uji isolasi wilayah.
- **Output yang diharapkan:** Halaman Data Laporan Admin dan Detail Admin yang menampilkan identitas pelapor, kronologi, foto, koordinat, dan akses tindak lanjut.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/reports/data/admin_report_repository.dart`, `presentation/providers/admin_report_provider.dart`, `presentation/screens/admin_report_list_screen.dart`, `admin_report_detail_screen.dart`, test admin reports. T09 memakai model laporan T06 dan menyediakan kontrak baca untuk T11 tanpa mengubah file milik T06.
- **Dependency:** T03 untuk pembatasan data dan media; T04 untuk sesi/role Admin.
- **Gate keputusan teknis:** DK-01, DK-02, DK-04, DK-08, DK-12, DK-13.
- **Acceptance criteria:**
  - Daftar menampilkan nomor laporan, nama pelapor, judul, kategori, tanggal, dan status.
  - Admin hanya dapat membaca laporan pada wilayah tugas; detail menyediakan data yang diperlukan untuk pemeriksaan dan navigasi tindak lanjut.
  - Tidak ada aksi menghapus laporan/media; error akses atau jaringan tidak disamarkan.
- **Test criteria:** Unit/widget test loading/empty/error dan detail; integration/security test fixture lintas wilayah memastikan Admin tidak dapat membaca laporan di luar wilayah termasuk lewat pemanggilan repository langsung.
- **Status implementasi bertahap (2026-12-17):** Repository Supabase read-only, Provider, screen daftar/detail, dan test dengan fake repository tersedia. Perubahan ini belum menyelesaikan integrasi T09 sepenuhnya.
- **Dependency dan blocker integrasi:**
  - **T06:** Model laporan bersama belum tersedia pada branch saat T09 dikerjakan. T09 memakai projection baca khusus yang hanya memuat field presentasi; ganti pemetaan ke model T06 setelah tersedia tanpa mengubah file milik T06.
  - **T02:** Jangan ubah routing milik Nanda. Integrasi mendatang perlu mendaftarkan daftar pada `/admin/reports` dan detail pada `/admin/reports/:reportId`, melindungi keduanya untuk role Admin, dan menyediakan callback ke tindak lanjut T10.
  - **T03/DK-02, DK-04, DK-13:** Helper RLS laporan yang ada masih membandingkan `profiles.wilayah_tugas` dengan `reports.region_id`; policy/otorisasi wilayah final dan cakupan profil masih Deferred. Jangan menganggap filter client sebagai pengamanan atau menyatakan isolasi wilayah sudah tervalidasi. Uji integration/security lintas wilayah setelah policy disepakati.
  - **T03/DK-04:** Detail storage privat, path, policy dan signed URL belum disepakati. Screen tidak membuka atau menampilkan foto privat sampai ada kontrak media yang disetujui.
  - **T10:** Tombol tindak lanjut menerima callback integrasi dan tetap nonaktif jika route T10 belum tersedia.
- **Kebutuhan integrasi:** T06 menyediakan model laporan bersama; T02 menghubungkan route/screen serta guard Admin; T03 menyelesaikan policy RLS/profile dan akses media privat; T10 menyediakan tujuan tindak lanjut. Jangan menandai T09 selesai sebelum integrasi dan pengujian backend/isolasi wilayah lulus.

### T10 - Membangun perubahan status dan tindak lanjut Admin

- **Deskripsi pekerjaan:** Implementasikan tindakan Admin untuk memverifikasi, memilih status sesuai aturan PRD, menambahkan catatan, dan foto bukti opsional. Simpan setiap perubahan sebagai riwayat, bukan mengedit record tindak lanjut lama.
- **Penanggung jawab utama:** Michale
- **Anggota yang dapat membantu:** Wahyu membantu validasi aturan di repository/RLS; Indra membantu review skenario status.
- **Output yang diharapkan:** Halaman Tindak Lanjut, Provider dan Repository untuk menambahkan status/catatan/foto bukti, serta state hasil operasi.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/reports/data/report_follow_up_repository.dart`, Provider tindak lanjut, `presentation/screens/report_follow_up_screen.dart`, test follow-up. T10 memakai model `report_update.dart` milik T06 dan tidak mengubah model atau repository milik task lain.
- **Dependency:** T03 dan T09; session Admin dari T04.
- **Gate keputusan teknis:** DK-01, DK-02, DK-04, DK-05, DK-07, DK-08, DK-12, DK-13.
- **Acceptance criteria:**
  - Admin berwenang dapat memilih semua status yang disetujui PRD, termasuk perubahan kembali dari Selesai/Ditolak.
  - Catatan maksimal 1.000 karakter; alasan penolakan wajib dan maksimal 500 karakter.
  - Foto bukti opsional dan privat; setiap perubahan tersimpan sebagai riwayat yang tidak diedit/dihapus langsung.
  - Gagal simpan/upload tidak dilaporkan berhasil; notifikasi perubahan ditangani melalui T12.
- **Test criteria:** Unit test validasi catatan/alasan dan pilihan status; Provider test sukses/gagal; widget test wajib alasan penolakan dan batas karakter; integration test memastikan riwayat append-only dan User tidak dapat menulis.

### T11 - Membuat Peta Lokasi Laporan Admin

- **Deskripsi pekerjaan:** Tampilkan titik koordinat laporan pada peta dan informasi ringkas/detail titik untuk petugas, memakai provider tile yang disetujui kelompok.
- **Penanggung jawab utama:** Nanda
- **Anggota yang dapat membantu:** Wahyu membantu memastikan cakupan data; Indra membantu pemeriksaan atribusi/keputusan tile.
- **Output yang diharapkan:** Halaman Peta Lokasi Admin yang menampilkan laporan berwenang dan informasi ringkas ketika titik dipilih.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/map/presentation/screens/report_map_screen.dart`, `presentation/providers/`, service peta jika diperlukan, test map.
- **Dependency:** T01 untuk tile provider/atribusi dan keputusan integrasi; T03 untuk akses data; T09 untuk kontrak laporan Admin.
- **Gate keputusan teknis:** DK-01, DK-02, DK-03, DK-08, DK-12, DK-13.
- **Acceptance criteria:**
  - Memetakan satu atau beberapa titik laporan valid dan menampilkan informasi ringkas/detail laporan pada titik terpilih.
  - Data dibatasi pada wilayah tugas Admin; peta bukan pelacakan lokasi real-time.
  - Atribusi dan ketentuan provider tile dipenuhi; secret/key (jika provider memerlukannya) tidak dimasukkan ke source code atau Git.
  - Loading, empty, dan error koneksi peta/data terlihat jelas.
- **Test criteria:** Widget test untuk state loading/empty/error dan interaksi marker menggunakan fake; verifikasi manual Android atas atribusi dan tampilan peta dengan koneksi tersedia/tidak tersedia.

### T12 - Membangun notifikasi dalam aplikasi dan integrasi push

- **Deskripsi pekerjaan:** Implementasikan daftar notifikasi User/Admin dan alur pemberitahuan untuk laporan baru/status. Integrasi FCM mengikuti tanggung jawab client/server yang disetujui, tanpa menganggap push selalu berhasil saat transaksi data berhasil.
- **Penanggung jawab utama:** Indra
- **Anggota yang dapat membantu:** Wahyu membantu skema/otorisasi notifikasi; Michale membantu integrasi event status dan uji perangkat.
- **Output yang diharapkan:** Halaman notifikasi untuk kedua role, Provider/Repository notifikasi, serta integrasi FCM sesuai keputusan T01.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/notifications/data/notification_repository.dart`, model bersama `models/app_notification.dart`, Provider dan screen notifikasi User/Admin, `lib/core/services/notification_service.dart`, test notifications. T12 memiliki model notifikasi.
- **Dependency:** T03 dan T04; event laporan baru dari T06, perubahan status dari T10.
- **Status saat ini:** Sebagian selesai (2026-12-17). Model, repository baca/tandai dibaca, Provider, screen User/Admin, dan client `NotificationService` telah dibuat. Dependency `firebase_core` 4.x dan `firebase_messaging` 16.x disetujui; konfigurasi Firebase lokal belum tersedia dan inisialisasi di app shell menunggu T02. Trigger, RLS, registrasi token server menunggu T03; event laporan/status menunggu integrasi T06/T10; route didaftarkan oleh T02. Push end-to-end dan token registration server masih BLOCKED.
- **Gate keputusan teknis:** DK-01, DK-02, DK-07, DK-08, DK-12, DK-13.
- **Acceptance criteria:**
  - User menerima notifikasi laporan berhasil dikirim dan perubahan status Diverifikasi, Diproses, Selesai, atau Ditolak; Admin wilayah terkait menerima notifikasi laporan baru.
  - Notifikasi tersimpan/ditampilkan di aplikasi; FCM adalah kanal push terpisah.
  - User/Admin hanya membaca dan mengelola notifikasi miliknya sendiri.
  - Kegagalan push dicatat/disajikan sesuai keputusan tanpa mengubah status transaksi data menjadi sukses palsu.
- **Test criteria:** Unit test event-to-notification mapping dan Provider loading/empty/error; repository test isolasi kepemilikan; integration/manual test FCM di environment test, termasuk token/permission/kegagalan delivery sesuai mekanisme yang disetujui.

### T13 - Membuat Profil, Edit Profil, dan Ubah Password User

- **Deskripsi pekerjaan:** Implementasikan tampilan/edit profil User dan alur ubah password terpisah. Email harus melalui verifikasi dan foto profil menggunakan media privat.
- **Penanggung jawab utama:** Sunia
- **Anggota yang dapat membantu:** Wahyu membantu akses profil/storage; Indra membantu review validasi.
- **Output yang diharapkan:** Halaman Profil User, Edit Profil User, dan Ubah Password User beserta state perubahan tersimpan/gagal.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/profile/presentation/screens/user_profile_screen.dart`, `user_profile_edit_screen.dart`, `user_change_password_screen.dart`, `data/profile_repository.dart`, Provider dan test profil User. T13 memiliki repository profil bersama.
- **Dependency:** T03 untuk kontrak profil/media; T04 untuk sesi dan alur Auth.
- **Gate keputusan teknis:** DK-01, DK-04, DK-08, DK-09, DK-10, DK-12.
- **Acceptance criteria:**
  - Profil menampilkan foto opsional, nama, email, dan nomor telepon; User dapat mengubah field yang diizinkan.
  - Format email/telepon divalidasi; email memerlukan verifikasi; foto opsional tetap privat.
  - User tidak dapat mengubah role/hak akses; password diubah di halaman/alur terpisah.
- **Test criteria:** Unit/widget test validasi dan state sukses/gagal; test repository memastikan field role tidak dapat diubah dan akses hanya ke profil sendiri; uji email verification dengan akun test.

### T14 - Membuat Profil, Edit Profil, dan Ubah Password Admin

- **Deskripsi pekerjaan:** Implementasikan tampilan/edit profil Admin dan ubah password terpisah. Lindungi role serta wilayah tugas yang hanya dapat dikelola di luar aplikasi.
- **Penanggung jawab utama:** Wahyu
- **Anggota yang dapat membantu:** Sunia membantu reuse komponen presentasi melalui kontrak yang disepakati; Indra membantu review pembatasan field.
- **Output yang diharapkan:** Halaman Profil Admin, Edit Profil Admin, dan Ubah Password Admin dengan repository/provider sesuai pola arsitektur.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/profile/presentation/screens/admin_profile_screen.dart`, `admin_profile_edit_screen.dart`, `admin_change_password_screen.dart`, Provider khusus Admin dan test profil Admin. T14 menggunakan repository profil bersama milik T13, tanpa mengubah file tersebut.
- **Dependency:** T03 untuk kebijakan field/storage; T04 untuk sesi dan alur Auth; T13 untuk kontrak repository profil bersama.
- **Gate keputusan teknis:** DK-01, DK-04, DK-08, DK-09, DK-10, DK-12.
- **Acceptance criteria:**
  - Profil menampilkan foto opsional, nama, email, telepon, dan wilayah tugas; Admin dapat mengubah hanya field yang diizinkan.
  - Email memerlukan verifikasi; foto tetap privat; Admin tidak dapat mengubah role atau wilayah tugas sendiri.
  - Password diubah melalui alur terpisah; tidak ada fungsi penghapusan laporan/media atau penetapan akun Admin.
- **Test criteria:** Unit/widget test validasi dan state; repository/access test memastikan role/wilayah tidak dapat diubah sendiri dan hanya profil pemilik yang dapat dibaca/diubah; uji verifikasi email dengan akun test.
- **Status implementasi bertahap (2026-12-17):** Screen profil/edit/password Admin tersedia. Profil membaca model Auth T04; edit form hanya mengubah nama/telepon melalui callback injeksi; screen password memakai ulang alur T04. Belum ada repository/provider profil terintegrasi dan T14 belum selesai.
- **Dependency dan blocker integrasi:**
  - **T13:** `profile_repository.dart` dan kontrak repository bersama belum tersedia. T13 perlu menyediakan operasi baca/simpan profil dan memetakan kegagalan ke `AdminProfileSaveFailure`; T14 tidak membuat repository duplikat. Screen edit menonaktifkan simpan jika callback T13 belum diberikan.
  - **T02:** Jangan mengubah routing milik Nanda. T02 perlu menghubungkan route Admin Profil ke screen ini, menambah/menentukan route edit, dan menghubungkan aksi email/password dengan role guard Admin. Nama route edit/password perlu diselaraskan dengan Nanda.
  - **T03/DK-04:** Upload/tampil foto profil privat, lokasi/path Storage, policy dan signed URL belum ditetapkan. T14 tidak mengakses Storage; foto tetap placeholder sampai kontrak disepakati.
  - **T03/T13:** Format nomor telepon yang diterima belum memiliki validator bersama dan label wilayah hanya menampilkan `region_id` sampai katalog wilayah tersedia pada kontrak client. Samakan validasi dan resolusi nama wilayah dengan T13/T03.
  - **T04:** Perubahan email menggunakan alur Auth yang sudah ada dan harus tetap menunggu verifikasi; ubah password menggunakan alur bersama yang memverifikasi password lama. Integrasi navigasi tetap melalui T02.
- **Kebutuhan integrasi:** T13 menyediakan repository/provider profil bersama; T02 memasang screen dan role-guarded routes; T03 menyepakati akses foto privat sebelum upload/tampilan; T04 tetap menjadi sumber Auth/profile dan alur password/email. Jangan menandai T14 selesai sebelum simpan profil, verifikasi email, policy akses, dan pengujian backend/role berhasil.

### T15 - Mengintegrasikan fitur, menjalankan pengujian bersama, dan menyiapkan demo

- **Deskripsi pekerjaan:** Koordinasikan integrasi lintas task, tinjau batas layer dan konflik file, jalankan verifikasi end-to-end, dan siapkan langkah demo berdasarkan fitur PRD. Task ini tidak menambah fitur atau mengubah aturan PRD.
- **Penanggung jawab utama:** Michale
- **Anggota yang dapat membantu:** Seluruh anggota; masing-masing bertanggung jawab memperbaiki test/fitur di modul miliknya.
- **Output yang diharapkan:** Aplikasi terintegrasi, daftar hasil test/isu yang diketahui, serta alur demo yang menunjukkan fitur User dan Admin serta batas akses.
- **File atau modul yang kemungkinan dikerjakan:** `test/`, test integrasi lintas fitur, perbaikan hanya pada module yang diserahkan pemiliknya; catatan demo/dokumentasi UAS yang disepakati. Perubahan routing/config bersama diselaraskan dengan pemilik T02.
- **Dependency:** T02-T14; integrasi parsial dapat dilakukan bertahap dengan persetujuan pemilik masing-masing.
- **Gate keputusan teknis:** Semua DK yang relevan dengan fitur yang diintegrasikan harus sudah disepakati dan didokumentasikan; DK-11 hanya mengatur agar integrasi tidak menambah fitur retensi/penghapusan yang tidak ada dalam cakupan task.
- **Acceptance criteria:**
  - Alur registrasi/login sesuai role, pengiriman laporan dengan foto/GPS, riwayat/detail, pengelolaan Admin, peta, notifikasi, dan profil dapat didemonstrasikan.
  - Pemeriksaan akses User/Admin termasuk isolasi kepemilikan dan wilayah, media privat, serta data notifikasi lulus di lingkungan test.
  - Semua halaman memiliki state relevan loading/empty/error dan submit tidak menyatakan berhasil sebelum konfirmasi penyimpanan.
  - Tidak ada secret, kredensial, data produksi, atau fitur di luar PRD dalam source/demo.
  - Hasil `dart format`, `flutter analyze`, dan test relevan dicatat apa adanya; test yang belum dapat dijalankan dicatat beserta alasannya.
- **Test criteria:** Jalankan `flutter test` untuk cakupan terkait, `flutter analyze`, serta test integrasi/manual Android untuk role, laporan+foto+GPS, status/rejection reason, peta, notifikasi, dan profil. Tidak menyatakan pass untuk test yang belum dijalankan.

## Pemetaan target halaman fungsional

Rencana ini memetakan **20 halaman** yang sudah dirinci dalam [ARCHITECTURE.md](ARCHITECTURE.md), sehingga memenuhi target minimal 15 halaman UAS tanpa menambah fitur di luar PRD. Detail dan tindak lanjut Admin tetap terhubung dari Data Laporan sebagaimana navigasi yang ditetapkan.

| No. | Halaman fungsional | Task |
|---:|---|---|
| 1 | Login User/Admin | T04 |
| 2 | Registrasi User | T04 |
| 3 | Dashboard User | T05 |
| 4 | Form Buat Laporan | T06 |
| 5 | Tinjau Laporan sebelum Dikirim | T06 |
| 6 | Riwayat Laporan User | T08 |
| 7 | Detail Laporan User | T08 |
| 8 | Notifikasi User | T12 |
| 9 | Profil User | T13 |
| 10 | Edit Profil User | T13 |
| 11 | Ubah Password User | T13 |
| 12 | Dashboard Admin | T05 |
| 13 | Data Laporan Admin | T09 |
| 14 | Detail Laporan Admin | T09 |
| 15 | Tindak Lanjut Laporan | T10 |
| 16 | Peta Lokasi Laporan | T11 |
| 17 | Notifikasi Admin | T12 |
| 18 | Profil Admin | T14 |
| 19 | Edit Profil Admin | T14 |
| 20 | Ubah Password Admin | T14 |

## Ringkasan pembagian penanggung jawab

| Anggota | Task utama | Fokus |
|---|---|---|
| Indra | T01, T06, T12 | Keputusan terbuka, alur pengiriman laporan, notifikasi |
| Nanda | T02, T07, T11 | Fondasi/navigasi, service perangkat, peta |
| Sunia | T04, T08, T13 | Autentikasi, riwayat/detail User, profil User |
| Wahyu | T03, T09, T14 | Data/RLS/Storage, laporan Admin, profil Admin |
| Michale | T05, T10, T15 | Dashboard, tindak lanjut, integrasi dan pengujian bersama |

Jumlah: **15 task**. Setiap anggota memegang tiga task utama; jumlah task yang sama tidak menjamin beban jam yang sama, sehingga kelompok perlu meninjau ulang beban berdasarkan kompleksitas dan tenggat sebelum menyepakati pembagian.

## Kontrak awal pembagian modul

Kontrak ini menetapkan pemilik awal untuk mengurangi edit bersamaan; kontrak tidak memilih package, backend policy, skema foto, ataupun keputusan DK. Perubahan kontrak bersama perlu persetujuan pemilik modul dan dicatat sebelum dikerjakan.

| Anggota | Task | Modul/file yang menjadi tanggung jawab utama | Kontrak pemakaian dan batas edit |
|---|---|---|---|
| Indra | T01, T06, T12 | T01: bagian keputusan dan kontrak di `docs/TASKS.md`. T06: model `report.dart`/`report_update.dart`, repository submit, Provider dan screen form/review. T12: model/repository/provider/screen notifikasi dan `notification_service.dart`. | T08-T10 memakai model laporan milik T06 tanpa mengubahnya; T05/T10/T12 mengonsumsi kontrak event notifikasi yang disepakati. File bersama hanya diubah pemiliknya atau melalui koordinasi eksplisit. |
| Nanda | T02, T07, T11 | T02: `lib/main.dart`, `lib/app/` (app shell, routing, theme). T07: `image_picker_service.dart`, `location_service.dart`, permission service. T11: `lib/features/map/`. | T02 memiliki routing/app shell sampai serah terima T15. T11 memakai kontrak data Admin dari T09; jangan mengubah repository Admin atau `lib/core/config/` milik T03. |
| Sunia | T04, T08, T13 | T04: `lib/features/auth/`, termasuk model bersama `profile.dart`. T08: `user_report_repository.dart`, Provider dan screen riwayat/detail. T13: `profile_repository.dart`, Provider dan screen profil User. | T13/T14 memakai model profil milik T04. T08 memakai model laporan milik T06. T14 memakai repository profil T13 tanpa mengubah file tersebut. |
| Wahyu | T03, T09, T14 | T03: skema/migrasi dan policy backend, Storage, `lib/core/config/`. T09: `admin_report_repository.dart`, Provider dan screen daftar/detail Admin. T14: Provider dan screen profil Admin. | T03 tidak memiliki model Dart/repository fitur. T09 memakai model laporan milik T06 dan menyediakan kontrak baca untuk T11. T14 memakai model T04 dan repository T13. |
| Michale | T05, T10, T15 | T05: `lib/features/dashboards/`. T10: `report_follow_up_repository.dart`, Provider dan screen tindak lanjut. T15: test integrasi lintas fitur di `test/integration/` dan alur demo. | T10 memakai `report_update.dart` milik T06. T15 tidak mengubah file test/fitur milik anggota lain tanpa koordinasi; perbaikan dikembalikan kepada pemilik modul. |

Kontrak bersama yang perlu disepakati sebelum integrasi: model profil dimiliki T04; model laporan dan tindak lanjut dimiliki T06; model notifikasi dimiliki T12; akses data backend/policy dimiliki T03; repository fitur terpisah mengikuti pembagian di atas. Screen hanya memanggil Provider, Provider mengatur state/use case dan memanggil Repository/service, sedangkan Repository/service menjadi batas sumber data/perangkat sesuai [ARCHITECTURE.md](ARCHITECTURE.md). Bila struktur aktual berbeda setelah DK dibahas, perbarui kontrak dan task terkait sebelum ada dua pemilik mengedit file yang sama.

## Isu yang perlu dibahas bersama

Bagian ini adalah Register Keputusan (DK). Keputusan dasar DK-01 sampai DK-13 telah disetujui kelompok sesuai pernyataan pemohon pada 2026-12-15 dan dicatat pada dokumen sumber tujuan. Detail yang belum ditetapkan tetap berstatus Deferred dan menjadi blocker hanya bagi bagian task yang memerlukannya. Persyaratan produk dan batas akses yang telah tetap harus dipertahankan.

| ID DK | Topik keputusan | Status | Ringkasan isu | Task terdampak | Dokumen sumber tujuan | Catatan pembahasan atau persetujuan kelompok |
|---|---|---|---|---|---|---|
| DK-01 | Package Flutter dan client layanan | Disetujui; detail REST Deferred | Provider, GoRouter, `supabase_flutter: ^2.18.5`, dan arsitektur Screen–Provider–Repository disetujui. Detail client REST tetap Deferred. | T02-T06, T08-T15 | ARCHITECTURE.md | Versi `supabase_flutter` dilaporkan disetujui kelompok pada 2026-12-15; rujukan dan detail REST Deferred dicatat pada bagian [Persetujuan Kelompok dan Status Keputusan](#persetujuan-kelompok-dan-status-keputusan). |
| DK-02 | Standar identitas wilayah dan pemetaan koordinat | Hierarki referensi Bali dan relasi konseptual Disetujui; spasial/RLS/backfill Deferred | `region_id` tetap menjadi standar dan nama kolom tidak berubah. Katalog Bali memakai `provinces` → `regencies` → `districts`; `profiles.region_id` dan `reports.region_id` mengacu pada kode kecamatan resmi. Satu Admin memiliki satu wilayah. `profiles.wilayah_tugas` tetap legacy. Data nama/kode awal bersumber dari publikasi BPS 2024; pencocokan GPS, batas spasial, backfill/validasi data lama, provisioning, dan policy akses tetap Deferred. | T03-T05, T09-T12, T15 | ARCHITECTURE.md; PRD.md bila aturan produk berubah | Klarifikasi dan persetujuan kelompok disampaikan pemohon pada 2026-12-15: struktur hierarki Bali disetujui tanpa mengganti `region_id`; implementasi poligon/GPS ditunda. Catatan rinci dan sumber resmi dicantumkan pada bagian [Persetujuan Kelompok dan Status Keputusan](#persetujuan-kelompok-dan-status-keputusan). |
| DK-03 | Peta Flutter Map dan OpenStreetMap | Disetujui; tile provider Deferred | `flutter_map` dan OpenStreetMap disetujui. Tile provider, syarat layanan, atribusi UI, dan key belum dipilih. | T11 | ARCHITECTURE.md | Persetujuan dasar dilaporkan pemohon pada 2026-12-15; rujukan dan detail Deferred dicatat pada bagian [Persetujuan Kelompok dan Status Keputusan](#persetujuan-kelompok-dan-status-keputusan). |
| DK-04 | RLS dan akses Storage privat | Disetujui; policy/detail Deferred | RLS, private Storage, signed URL, dan otorisasi kepemilikan/wilayah disetujui. Policy konkret, bucket/path, masa berlaku URL, dan hak akses tiap foto masih Deferred; tidak ada akses publik. | T03, T06, T08-T10, T13-T14 | ARCHITECTURE.md; PRD.md jika aturan akses produk berubah | Persetujuan dasar dilaporkan pemohon pada 2026-12-15; rujukan dan detail Deferred dicatat pada bagian [Persetujuan Kelompok dan Status Keputusan](#persetujuan-kelompok-dan-status-keputusan). |
| DK-05 | Batas foto dan siklus upload | Batas produk Disetujui; skema/alur Deferred | Minimal satu, maksimal lima foto laporan; JPG/JPEG/PNG maksimal 5 MB per foto disetujui. `report_photos`, urutan upload, pemulihan parsial/berkas yatim, kompresi, dan total storage belum diputuskan. | T03, T06-T10 | PRD.md untuk batas produk; ARCHITECTURE.md untuk skema dan alur teknis | Batas produk dicatat di PRD; model penyimpanan dan alur teknis tetap Deferred pada ARCHITECTURE.md dan bagian [Persetujuan Kelompok dan Status Keputusan](#persetujuan-kelompok-dan-status-keputusan). |
| DK-06 | Tanggal dan counter nomor laporan | Zona waktu Disetujui; mekanisme Deferred | Format `BR-YYYYMMDD-XXXX`, counter harian aman-konkurensi, dan tanggal Asia/Makassar disetujui. Implementasi database counter tetap Deferred. | T03, T06 | ARCHITECTURE.md; PRD.md untuk zona tanggal aturan produk | Zona tanggal dicatat di PRD; mekanisme counter Deferred dicatat di ARCHITECTURE.md dan bagian [Persetujuan Kelompok dan Status Keputusan](#persetujuan-kelompok-dan-status-keputusan). |
| DK-07 | Notifikasi aplikasi dan FCM | Arsitektur dasar disetujui; integrasi server/token tetap Deferred | Trigger database membuat notifikasi in-app secara atomik; server/Edge Function mengirim FCM asynchronous. Kegagalan push tidak membatalkan laporan atau menghapus baris in-app. RLS membatasi akses pemilik. Client memakai `firebase_core: ^4.0.0` dan `firebase_messaging: ^16.0.0` dengan registration token; konfigurasi client lokal, kredensial pengirim hanya di server. | T03, T05-T06, T10, T12, T15 | ARCHITECTURE.md; PRD.md jika kejadian/penerima notifikasi berubah | Prinsip rinci dikonfirmasi pemohon pada 2026-12-17. Kontrak token server, deployment trigger/Edge Function, retry, dan deduplikasi masih Deferred; integrasi mengikuti pemilik T03/T06/T10. |
| DK-08 | Timeout, akurasi, retry, duplikasi, dan error | Retry manual Disetujui; detail perilaku Deferred | Validasi GPS dan error eksplisit tetap wajib; retry manual, bukan otomatis, disetujui. Nilai timeout/akurasi, kapan retry ditawarkan, operasi parsial, dan arti pencegahan duplikasi (idempotensi atau laporan serupa) masih Deferred. | T04-T14, T15 | PRD.md untuk perilaku pengguna; ARCHITECTURE.md untuk strategi teknis | Arah retry manual dicatat di PRD; rincian Deferred dan task terdampak dicatat pada bagian [Persetujuan Kelompok dan Status Keputusan](#persetujuan-kelompok-dan-status-keputusan). |
| DK-09 | Verifikasi email registrasi dan perubahan email | Disetujui; callback aplikasi Deferred | Registrasi User wajib verifikasi email sebelum fitur utama; sediakan status verifikasi dan kirim ulang. Perubahan email memakai Supabase Auth, menunggu konfirmasi, mempertahankan email lama sampai terverifikasi, dan menampilkan kegagalan yang relevan. | T04, T13-T14 | ARCHITECTURE.md; PRD.md jika kebijakan produk berubah | Detail alur disampaikan sebagai keputusan kelompok pada 2026-12-15; callback/deep link aplikasi yang belum disetujui tetap Deferred. |
| DK-10 | Alur perubahan password | Disetujui | Halaman terpisah; verifikasi password lama; password baru dan konfirmasi wajib, minimal 8 karakter, tidak boleh sama; sesi tetap aktif setelah berhasil dan error tidak mengakhiri sesi. | T04, T13-T14 | ARCHITECTURE.md; PRD.md jika kebijakan produk berubah | Rincian perilaku UI, validasi, dan sesi disampaikan sebagai keputusan kelompok pada 2026-12-15. |
| DK-11 | Retensi, arsip, dan penghapusan permanen | Batas penghapusan Disetujui; rincian Deferred di luar UAS | User/Admin tidak menghapus laporan/media; penghapusan permanen hanya lewat mekanisme pengelolaan khusus. Retensi rinci ditunda di luar UAS; tidak ada auto-delete selama sistem digunakan dan tidak ada fitur hapus aplikasi. | Tidak ada task implementasi retensi/penghapusan pada T01-T15; T03/T15 menjaga larangan hapus. | PRD.md untuk batas produk; ARCHITECTURE.md untuk batas implementasi | Batas produk dan penundaan dicatat di PRD/ARCHITECTURE; task implementasi hapus/retensi tetap di luar T01-T15. |
| DK-12 | Konfigurasi environment Supabase | Disetujui | Jalankan dengan `--dart-define-from-file=env/dev.json`; template placeholder di `env/example.json`; `env/dev.json` di-ignore; akses melalui `String.fromEnvironment`; tanpa dotenv dan tanpa Service Role/secret key di client. | T02-T15 untuk konfigurasi yang diperlukan | ARCHITECTURE.md | Pola dan path konfigurasi disampaikan sebagai keputusan kelompok pada 2026-12-15 dan dicatat pada ARCHITECTURE.md. |
| DK-13 | Provisioning akun Admin dan wilayah tugas | Mekanisme operator tepercaya Disetujui; detail implementasi Deferred | Operator tepercaya membuat akun melalui Supabase Dashboard → Authentication → Users → Add User, kemudian menetapkan role `admin` dan satu `region_id` terdaftar. Admin memakai halaman Login yang sama; aplikasi membaca role dari server. Registrasi publik tetap User-only. Trigger perlindungan dan RLS harus tetap aktif; Service Role key tidak boleh ada di Flutter. | T03-T04, T09-T12, T15 | ARCHITECTURE.md; PRD.md jika batasan role/akses produk berubah | Keputusan perencanaan disampaikan sebagai keputusan kelompok pada 2026-12-15. Identitas/otorisasi operator, mekanisme database yang dapat bekerja bersama trigger, audit, data resmi wilayah, dan policy final tetap Deferred. |

Status persetujuan hanya mengesahkan keputusan dasar yang dinyatakan di tabel; detail Deferred tetap blocker sesuai task terdampak. Perubahan lanjutan harus mendapat persetujuan kelompok dan dicatat pada sumber dokumentasi yang sesuai sebelum implementasi bagian tersebut.

## Persetujuan Kelompok dan Status Keputusan

**Catatan persetujuan:** Pada 2026-12-15, pemohon menyampaikan bahwa kelompok menyetujui proposal keputusan dasar DK-01 sampai DK-13 yang disusun sebelumnya. Pada 2026-12-17, pemohon menyampaikan persetujuan rinci DK-07 dan pembagian pemilik untuk integrasi T12. Sumber catatan ini adalah pernyataan pemohon dalam percakapan ini; notulen, daftar peserta, tanda tangan, dan bukti terpisah tidak disertakan. Catatan ini tidak mengarang nama anggota atau mengklaim bukti rapat yang tidak tersedia. Keputusan dasar, dampak, dokumentasi, dan detail Deferred dirinci berikut.

| ID DK | Keputusan yang disetujui | Referensi dokumentasi | Detail Deferred dan dampak/task yang terblokir |
|---|---|---|---|
| DK-01 | Provider, GoRouter, `supabase_flutter: ^2.18.5`, dan Screen–Provider–Repository. | [ARCHITECTURE.md](ARCHITECTURE.md) §§1, 3, 14 | Versi Supabase Flutter disetujui; detail client REST tetap Deferred. Project memerlukan Dart `^3.11.5` sebelum dependency dapat di-resolve dengan toolchain lokal saat ini. |
| DK-02 | `region_id` tetap menjadi standar tunggal dan nama kolom tidak diganti. Untuk seluruh Bali, katalog disetujui berbentuk `provinces` → `regencies` → `districts`; `profiles.region_id` menjadi wilayah tugas Admin dan `reports.region_id` menjadi wilayah laporan pada tingkat kecamatan. Satu Admin memiliki satu wilayah; `profiles.wilayah_tugas` tetap legacy. Pemohon mengonfirmasi pada 2026-12-15 bahwa struktur hierarki dan relasi data boleh disiapkan, sedangkan poligon/GPS ditunda. | [ARCHITECTURE.md](ARCHITECTURE.md) §§5, 14 | Sumber data nama/kode resmi: publikasi BPS Bali *Wilayah Kerja Statistik Provinsi Bali 2024*; tabel BPS 2025 mengonfirmasi total 57 kecamatan. Batas/geometri dan sistem koordinat, pemetaan GPS, penetapan wilayah laporan yang terverifikasi, rekonsiliasi/backfill dan validasi data `region_id` lama, provisioning Admin, serta RLS report/profile/update/Storage tetap Deferred. FK katalog tidak membuktikan kecocokan koordinat dengan kecamatan. |
| DK-03 | `flutter_map` dan OpenStreetMap. | [ARCHITECTURE.md](ARCHITECTURE.md) §§9, 14 | Tile provider, syarat layanan, atribusi final, dan key deferred; integrasi tile T11 terblokir, UI/peta dengan data fake dapat dibuat tanpa mengunci provider. |
| DK-04 | RLS, Storage privat, signed URL, otorisasi berdasarkan kepemilikan dan wilayah. | [ARCHITECTURE.md](ARCHITECTURE.md) §§11, 14 | Bucket/path, policy RLS, masa berlaku signed URL, dan akses tiap jenis foto deferred; akses media/backend pada T03, T06, T08-T10, T13-T14 terblokir sampai policy ditetapkan. |
| DK-05 | Minimal satu, maksimal lima foto per laporan; JPG/JPEG/PNG, maksimal 5 MB per foto. | [PRD.md](PRD.md) §5.1 FR-USER-03; [ARCHITECTURE.md](ARCHITECTURE.md) §§6, 10, 14 | Tabel `report_photos` belum disetujui sebagai model final. Skema, urutan upload/insert, pemulihan parsial, kompresi/resolusi, dan total storage deferred; penyimpanan multi-foto T03/T06 dan upload/konsumsi media T08-T10 terblokir. T07 dapat mengerjakan pemilihan dan validasi foto sesuai batas produk. |
| DK-06 | `BR-YYYYMMDD-XXXX`, counter harian aman terhadap request bersamaan, tanggal zona waktu Asia/Makassar. | [PRD.md](PRD.md) §5.1 FR-USER-03; [ARCHITECTURE.md](ARCHITECTURE.md) §§6, 14 | Mekanisme counter database konkret deferred; pembuatan nomor di T03/T06 terblokir sampai desain implementasi aman ditetapkan. |
| DK-07 | Trigger database membuat notifikasi in-app secara atomik; server/Edge Function mengirim FCM asynchronous. Kegagalan FCM tidak membatalkan laporan atau menghapus notifikasi. RLS membatasi akses pemilik; client memakai registration token dari `firebase_messaging` 16.x. | [ARCHITECTURE.md](ARCHITECTURE.md) §§7, 9, 14 | Kontrak penyimpanan/registrasi token server, deployment trigger/Edge Function, retry, dan deduplikasi masih Deferred; bagian T03/T06/T10/T12/T15 yang memerlukan integrasi tersebut tetap menunggu pemilik modul. |
| DK-08 | Validasi GPS dan error eksplisit dipertahankan; retry dilakukan manual, bukan otomatis. | [PRD.md](PRD.md) §8.3; [ARCHITECTURE.md](ARCHITECTURE.md) §12 | Nilai timeout/akurasi, syarat retry, partial success, dan arti pencegahan duplikasi (idempotensi vs laporan serupa) deferred; perilaku terkait pada T04-T14/T15 terblokir, validasi yang sudah ditetapkan PRD tetap dapat dikerjakan. |
| DK-09 | Verifikasi wajib untuk registrasi User dan perubahan email melalui Supabase Auth; sediakan status dan kirim ulang; pertahankan email lama sampai email baru terverifikasi. | [ARCHITECTURE.md](ARCHITECTURE.md) §§5, 14 | Detail callback/deep link aplikasi masih Deferred; jangan menyatakan email baru aktif sebelum Supabase mengonfirmasinya. |
| DK-10 | Halaman ubah password terpisah; verifikasi password lama; password baru minimal 8 karakter, konfirmasi cocok, tidak sama dengan password lama; sesi tetap aktif sesudah sukses. | [ARCHITECTURE.md](ARCHITECTURE.md) §§5, 14 | Pemetaan error Auth harus tetap tidak membocorkan password. |
| DK-11 | User/Admin tidak menghapus laporan; penghapusan permanen melalui mekanisme pengelolaan khusus; retensi rinci di luar implementasi UAS. | [PRD.md](PRD.md) §8.2; [ARCHITECTURE.md](ARCHITECTURE.md) §11 | Durasi retensi, pengarsipan, dan prosedur penghapusan permanen deferred di luar UAS. Tidak ada task penghapusan/retensi T01-T15; T03/T15 tetap wajib memastikan larangan hapus aplikasi dan tidak ada auto-delete selama sistem digunakan. |
| DK-12 | Jalankan dengan `--dart-define-from-file=env/dev.json`; template placeholder `env/example.json`; baca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dengan `String.fromEnvironment`; ignore `env/dev.json`; tanpa dotenv atau Service Role/secret key pada Flutter. | [ARCHITECTURE.md](ARCHITECTURE.md) §14 | Pola dan path konfigurasi disetujui; `env/dev.json` lokal tidak boleh dimasukkan ke repository. |
| DK-13 | Operator/pengelola tepercaya membuat akun melalui Supabase Dashboard → Authentication → Users → Add User, lalu menetapkan role `admin` dan satu `region_id` terdaftar melalui mekanisme database operator. Admin memakai halaman Login yang sama; aplikasi membaca role server. Registrasi publik User-only; trigger/RLS tetap aktif; Service Role key dilarang di Flutter. | [PRD.md](PRD.md) §§3.2, 4; [ARCHITECTURE.md](ARCHITECTURE.md) §§5, 14 | Prosedur disetujui untuk perencanaan, tetapi implementasi tetap Deferred. Migration saat ini belum memiliki katalog/FK; `handle_new_auth_user` memberi role `user`; trigger proteksi menolak perubahan role/wilayah; akses laporan memakai `profiles.wilayah_tugas`; belum ada operator-specific provisioning path atau audit. Identitas/otorisasi operator, cara resmi yang tetap menghormati guard/RLS, pengelolaan wilayah aktif, dan akun uji perlu dirinci sebelum implementasi. |

### Rencana Migration Standar Wilayah Bali

Klarifikasi DK-02 telah dicatat pada ARCHITECTURE.md sebelum perubahan schema. Implementasi katalog/relasi telah disiapkan (belum diterapkan ke database):

1. Migration [20261215150000_t03_bali_region_catalog.sql](../supabase/migrations/20261215150000_t03_bali_region_catalog.sql) membuat `provinces`, `regencies`, dan `districts` dengan kode BPS sebagai ID teks, FK berjenjang, indeks relasi, serta FK `region_id` ke kecamatan dalam status `NOT VALID`.
2. Migration menyiapkan 1 provinsi, 9 kabupaten/kota, dan 57 kecamatan. Kode/nama diverifikasi terhadap publikasi resmi BPS Bali 2024.
3. Migration tidak mengubah nilai lama, mengganti nama `region_id`, atau menghapus `wilayah_tugas`; FK terhadap tabel lama menunggu audit sebelum divalidasi.
4. RLS katalog mengizinkan baca bagi role `authenticated` tanpa write policy bagi client.
5. SQL test [20261215150000_bali_region_catalog.sql](../supabase/tests/20261215150000_bali_region_catalog.sql) memeriksa jumlah, struktur relasi, status FK, serta baca/tolak-tulis RLS katalog. Test belum dijalankan.

Perubahan pada `admin_can_access_report()`, `profiles_select_own_or_admin`, policy `reports`, `report_updates`, dan private Storage tidak termasuk migration katalog ini. Audit T03 menemukan helper laporan masih membandingkan `profiles.wilayah_tugas` dengan `reports.region_id`, sementara policy profil memberikan akses semua profil kepada Admin. Keduanya tetap risiko terbuka dan harus ditangani pada perubahan RLS terpisah setelah desain otorisasi dan penetapan `region_id` laporan diputuskan; FK hanya memastikan kode terdaftar, bukan membuktikan kecocokan GPS. Tidak ada perubahan model/repository/UI Flutter pada pekerjaan katalog ini; validasi model Admin T04 saat ini hanya memastikan `region_id` tidak kosong, belum memvalidasi format/kecocokan kode.

## Riwayat Proposal Keputusan

Tabel berikut mempertahankan perbandingan proposal awal dan sumbernya sebagai catatan historis sebelum persetujuan. Pernyataan “belum diputuskan” dan tindak lanjut di tabel ini merujuk pada keadaan ketika proposal disusun; status terkini, keputusan yang disetujui, serta blocker Deferred adalah yang tercantum pada Register Keputusan dan bagian [Persetujuan Kelompok dan Status Keputusan](#persetujuan-kelompok-dan-status-keputusan).

| ID DK | Usulan awal (historis) | Kesesuaian saat proposal disusun | Dampak pada aturan produk / konflik yang diidentifikasi saat itu | Tindak lanjut yang diperlukan saat proposal disusun |
|---|---|---|---|---|
| DK-01 | Provider, GoRouter, `supabase_flutter`, dengan Screen–Provider–Repository. | Pola Screen–Provider–Repository sesuai arsitektur. Paket state management, routing, dan client Supabase belum dipilih di ARCHITECTURE; proposal ini mengisi pilihan yang masih terbuka. | Tidak mengubah aturan produk; menetapkan library teknis dan menambah dependency jika disetujui. Paket tidak ada pada dependency aplikasi saat ini. | Kelompok menyetujui package beserta batas penggunaannya; setelah itu catat di ARCHITECTURE sebelum T02/T04 dan task terkait memulai implementasi. |
| DK-02 | `region_id` dan batas wilayah berbentuk poligon, dengan pembatasan akses di database. | Sejalan dengan syarat Admin dibatasi wilayah dan akses ditegakkan server/database. PRD/ARCHITECTURE belum menentukan `region_id`, representasi poligon, sumber batas, atau pemetaan spasial; semua itu usulan skema/teknis. | Tidak mengubah aturan produk jika cakupan tugas Admin tetap sama; perubahan siapa yang berhak atas laporan atau definisi wilayah akan mengubah aturan akses dan perlu persetujuan serta pembaruan PRD. | Kelompok menyetujui model wilayah, sumber data batas, cara mencocokkan titik, dan otorisasi sebelum T03/T09-T12 berjalan. |
| DK-03 | `flutter_map` dan OpenStreetMap; provider tile harus mematuhi ketentuan penggunaan dan atribusi. | Flutter Map/OpenStreetMap dan atribusi sesuai PRD/ARCHITECTURE. Provider tile tertentu memang belum dipilih; proposal belum menamai provider tertentu. | Tidak ada perubahan aturan produk selama peta tetap menampilkan laporan dan tidak melacak pengguna real-time. | Kelompok memilih provider tile setelah meninjau layanan, ketentuan, atribusi, dan kebutuhan key; DK-03 tetap terbuka sampai pilihan dicatat di ARCHITECTURE. |
| DK-04 | RLS aktif, private Storage, signed URL, dan otorisasi berdasarkan kepemilikan serta wilayah. | RLS, media privat, dan pembatasan pemilik/wilayah adalah persyaratan yang sudah ada. Signed URL merupakan detail teknis yang belum diputuskan. | Tidak mengubah aturan produk jika semua batas akses yang ada dipertahankan; jangan menganggap signed URL sendiri sebagai pengganti otorisasi. | Kelompok menyetujui policy RLS, bucket/path, pembuatan/masa berlaku signed URL, dan akses tiap jenis foto sebelum T03/T06/T08-T10/T13-T14. |
| DK-05 | Maksimal 5 foto, minimal 1 foto wajib, JPG/JPEG/PNG maksimal 5 MB per foto; usulkan tabel `report_photos` dan alur upload parsial. | Minimal satu foto dan format/ukuran per foto sesuai PRD. Jumlah 5 belum ditetapkan. PRD saat ini menyebut `image_url` dan ARCHITECTURE menyatakan skema banyak foto/tabel belum boleh diasumsikan; `report_photos` adalah usulan perubahan skema, bukan skema yang telah disetujui. Alur kegagalan parsial juga belum dirinci. | Batas maksimal 5 adalah aturan produk baru yang harus disetujui dan dicatat di PRD. Tabel baru perlu persetujuan skema/data; jika disetujui, perbarui bagian model data PRD dan rancangan teknis ARCHITECTURE. Minimal 1, format, dan 5 MB per foto tetap sesuai ketentuan saat ini. | Kelompok menyepakati batas jumlah, bentuk data, urutan upload/insert, rollback/pembersihan berkas yatim, dan kompresi/resolusi. DK-05 tetap blocker bagi implementasi foto terkait hingga detail diputuskan dan dokumen sumber diperbarui. |
| DK-06 | Format `BR-YYYYMMDD-XXXX`, counter harian aman untuk request bersamaan, zona waktu Asia/Makassar. | Format, urutan harian, dan keunikan saat request bersamaan sesuai PRD. Zona waktu Asia/Makassar belum ditentukan. | Zona waktu menentukan tanggal dan kapan counter direset; karena itu perlu persetujuan aturan tanggal laporan di PRD, bukan sekadar asumsi implementasi. Mekanisme counter dicatat di ARCHITECTURE. | Kelompok menyetujui zona waktu/tanggal bisnis dan mekanisme concurrency sebelum T03/T06. Jangan menggunakan zona waktu proposal sampai disahkan. |
| DK-07 | Trigger database membuat baris in-app secara atomik atas event laporan; server/Edge Function mengirim push FCM asynchronous. Kegagalan FCM tidak membatalkan transaksi laporan atau menghapus notifikasi. RLS membatasi User/Admin pada notifikasi miliknya. Client T12 memakai `firebase_core: ^4.0.0` dan `firebase_messaging: ^16.0.0` dengan registration token; konfigurasi client lokal dan kredensial pengirim di server. | [ARCHITECTURE.md](ARCHITECTURE.md) §§7, 9, 14 | Kontrak registrasi/penyimpanan token server, detail deployment trigger/Edge Function, retry dan deduplikasi masih Deferred. Pemohon mengonfirmasi prinsip ini pada 2026-12-17; Wahyu/T03 memiliki schema, RLS, trigger, dan penyimpanan token; Indra/T06 serta Michale/T10 menyediakan sumber event masing-masing; Nanda/T02 mendaftarkan route. |
| DK-08 | Timeout, retry manual, validasi GPS, penanganan error, dan pencegahan laporan ganda. | Validasi GPS dan error eksplisit sesuai PRD; rincian akurasi/timeout/retry belum diputuskan. Retry manual adalah perilaku yang belum ditetapkan. | Tentukan apakah “pencegahan laporan ganda” berarti idempotensi akibat submit/retry berulang atau deteksi laporan serupa yang dapat menolak laporan baru. Deteksi laporan serupa dapat mengubah perilaku pengguna dan perlu aturan PRD; strategi teknis idempotensi/timeout dicatat di ARCHITECTURE. GPS tetap wajib sesuai rentang dan menolak kosong/`0,0`, tanpa fallback manual. | Kelompok menyepakati definisi duplikasi, kapan retry manual ditawarkan, akurasi/timeout, serta pesan untuk izin ditolak/GPS tidak tersedia/koneksi gagal. DK-08 tetap blocker untuk alur terkait sampai disepakati. |
| DK-09 | Verifikasi email menggunakan Supabase Auth. | Kewajiban verifikasi perubahan email sudah ada di PRD; penggunaan Supabase Auth sesuai teknologi autentikasi yang dipilih. Detail alur masih terbuka. | Tidak mengubah aturan produk jika verifikasi tetap diwajibkan. | Kelompok menyetujui tahapan dan penanganan gagal/batal; catat di ARCHITECTURE. Jika ketentuan verifikasi berubah, perlu persetujuan dan pembaruan PRD. |
| DK-10 | Perubahan password melalui Supabase Auth dan terpisah dari Edit Profil. | Supabase Auth dan pemisahan alur sesuai teknologi serta keputusan navigasi yang sudah tertulis. Detail proses belum ditetapkan. | Tidak mengubah aturan produk selama alur tetap terpisah dan akses tetap aman. | Kelompok menyetujui detail alur/perilaku error dan mencatatnya di ARCHITECTURE sebelum T04/T13-T14. |
| DK-11 | User/Admin tidak menghapus laporan; penghapusan permanen melalui mekanisme pengelolaan khusus; retensi lanjutan tidak masuk implementasi UAS. | Larangan hapus oleh User/Admin dan penghapusan permanen melalui mekanisme khusus sesuai PRD/AGENTS. PRD menyebut durasi retensi, pengarsipan, dan prosedur penghapusan ditetapkan pada tahap implementasi; pengusulan untuk mengecualikan keputusan lanjutan dari UAS belum dinyatakan di sana. | Pernyataan “retensi lanjutan tidak masuk UAS” adalah usulan penundaan keputusan/kebijakan dan memerlukan persetujuan serta klarifikasi ruang lingkup; jangan mengartikannya sebagai izin menghapus otomatis. Ketentuan data tidak dihapus otomatis selama sistem digunakan tetap berlaku kecuali kelompok secara resmi mengubah PRD. | Kelompok mengesahkan apakah kebijakan retensi rinci memang ditunda di luar UAS. Detail itu dapat tetap menjadi isu di luar task implementasi saat ini; DK-11 tidak membuka fitur penghapusan dalam aplikasi. Catat perubahan lingkup di PRD bila disepakati. |
| DK-12 | Environment configuration, `.env.example`, `.env` di `.gitignore`, tanpa Service Role Key di Flutter. | Larangan Service Role Key dan pemakaian konfigurasi rahasia sesuai AGENTS; PRD/ARCHITECTURE juga mengharuskan key environment jika diperlukan. Root `.gitignore` saat ini memakai `.env*`, sehingga `.env.example` juga akan ter-ignore. | Tidak mengubah aturan produk. Ada konflik operasional repository: template `.env.example` berisi placeholder mungkin perlu dilacak, sementara pola ignore saat ini mengabaikan template tersebut. Jangan memaksa add atau mengubah ignore tanpa persetujuan. | Kelompok menyetujui pola konfigurasi dan cara aman melacak template placeholder, memastikan `.env` nyata tetap di-ignore, lalu mencatat di ARCHITECTURE. Tidak ada file env atau dependency yang dibuat dalam tahap proposal ini. |
| DK-13 | Admin dibuat melalui mekanisme aman, tanpa registrasi Admin publik, dan tiap Admin memiliki wilayah tugas. | Sesuai PRD/ARCHITECTURE: hanya role User/Admin, registrasi terbuka hanya User, akun dan wilayah Admin ditetapkan di luar aplikasi. Prosedur aman belum dirinci. | Tidak mengubah aturan produk selama tidak menambah role atau layar pengelola sistem di aplikasi. | Kelompok menyepakati prosedur operasional provisioning dan penyiapan akun test; catat di ARCHITECTURE sebelum T03/T04/T09-T12/T15. Perubahan batas role/registrasi memerlukan persetujuan dan pembaruan PRD. |

Proposal dasar DK-01 sampai DK-13 telah disetujui menurut catatan di atas; seluruh rincian Deferred tetap terbuka dan memblokir hanya bagian task yang memerlukannya. T01 berstatus Selesai setelah keputusan dasar, perubahan PRD/ARCHITECTURE, dependency/gate, kontrak modul, dan batas deferred dicatat. Tidak ada perubahan pada pembagian anggota atau role aplikasi.
