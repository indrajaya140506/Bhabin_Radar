# Rencana Pembagian Tugas BHABIN RADAR

Dokumen ini membagi pekerjaan pengembangan berdasarkan kebutuhan dalam [PRD.md](PRD.md) dan batas arsitektur dalam [ARCHITECTURE.md](ARCHITECTURE.md). PRD tetap menjadi sumber kebenaran. Ini adalah rencana untuk ditinjau dan disepakati kelompok, bukan persetujuan untuk memilih teknologi atau aturan yang masih terbuka.

## Aturan pelaksanaan

- Setiap task memiliki satu penanggung jawab utama. Anggota lain dapat membantu dan melakukan review, tetapi perubahan file mengikuti kepemilikan yang ditetapkan pada task tersebut.
- Lokasi file di bawah adalah perkiraan struktur kerja yang disarankan arsitektur; sebagian besar belum ada di scaffold saat dokumen ini dibuat. Sesuaikan hanya setelah struktur disepakati.
- Terapkan alur **Screen -> Provider -> Repository/service -> sumber data**. Screen tidak mengakses Supabase, REST, FCM, atau database secara langsung.
- Sebelum implementasi, kelompok perlu menyepakati keputusan yang masih terbuka di T01. Jangan menambah dependency, menentukan skema yang belum disetujui, atau membuat aturan bisnis baru secara sepihak.
- Register Keputusan Teknis (DK) di bagian akhir dokumen ini adalah gate wajib. Sebelum memulai bagian task yang ditandai, pastikan semua DK terkait telah disepakati kelompok dan dicatat pada PRD atau ARCHITECTURE sesuai konteksnya. Jika masih tertunda, bagian yang bergantung padanya berstatus blocked; jangan memilih solusi sendiri atau mengakali keputusan yang belum ada.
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
| 5 | T10, T11, T14 | T03 dan T09 untuk T10/T11; T13 untuk kontrak profil T14 | Michale, Nanda, Wahyu |
| 6 | T05, T08, T12 | T03, T04, T06, T10 | Michale, Sunia, Indra |
| 7 | T15 | T02-T14 selesai atau memiliki hasil integrasi yang dapat diuji | Michale, seluruh anggota |

Dependency di atas menunjukkan kebutuhan hasil sebelumnya, bukan kewajiban satu task selesai sepenuhnya sebelum task paralel lain dapat dimulai. T02 dan T03 dapat dikerjakan paralel setelah T01; kontrak antar-modul harus disepakati sebelum integrasi.

## Rincian task

### T01 - Menyepakati keputusan implementasi yang masih terbuka

- **Deskripsi pekerjaan:** Fasilitasi pembahasan kelompok untuk keputusan yang memang ditunda oleh PRD/arsitektur. Catat keputusan dan isu yang belum disepakati; jangan menetapkan sendiri.
- **Penanggung jawab utama:** Indra
- **Anggota yang dapat membantu:** Seluruh anggota.
- **Output yang diharapkan:** Register DK di dokumen ini dengan status, task terdampak, dan dokumen sumber tujuan; keputusan kelompok yang bisa ditindaklanjuti; daftar hal yang masih menunggu; serta kontrak awal untuk pembagian modul. Tidak ada perubahan fitur/aturan bisnis.
- **File atau modul yang kemungkinan dikerjakan:** `docs/TASKS.md` (bagian keputusan dan dependency bila perlu diselaraskan); catatan rapat kelompok yang disepakati. Tidak mengubah PRD atau arsitektur.
- **Dependency:** Tidak ada.
- **Acceptance criteria:**
  - Dibahas paket state management/Provider, routing, dan client Supabase/REST sebelum dependency ditambahkan.
  - Dibahas pemetaan wilayah admin, tile provider/atribusi, bucket privat/signed URL/RLS, foto jamak dan kegagalan upload parsial, nomor laporan dan zona waktu, delivery FCM, serta perilaku timeout/retry yang ditunda.
  - Dibahas detail verifikasi email, perubahan password, retensi/penghapusan melalui mekanisme pengelolaan, dan mekanisme konfigurasi rahasia.
  - Setiap DK mencatat status dan task terdampak; tidak ada keputusan yang diasumsikan atau dihapus hanya karena belum disepakati.
  - Setelah kelompok menyepakati keputusan, dokumentasikan pada PRD dan/atau ARCHITECTURE sesuai register sebelum task terdampak dimulai. Perubahan hanya dilakukan dengan persetujuan kelompok.
  - Keputusan yang belum disetujui dan didokumentasikan tetap menjadi blocker untuk bagian implementasi terkait; bagian task yang tidak bergantung padanya hanya boleh berjalan jika benar-benar terpisah dan tidak mengunci pilihan tersebut.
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

### T03 - Menyiapkan model data, akses, dan media privat

- **Deskripsi pekerjaan:** Rancang dan siapkan skema, migrasi, pembatasan akses server-side, dan Storage privat untuk profil, laporan, tindak lanjut, serta notifikasi sesuai PRD. Terapkan setelah keputusan T01 disepakati; repository client untuk tiap fitur dimiliki task fiturnya.
- **Penanggung jawab utama:** Wahyu
- **Anggota yang dapat membantu:** Indra membantu review ketentuan keamanan; pemilik fitur menyepakati kontrak repository.
- **Output yang diharapkan:** Skema/migrasi dan model data yang disetujui, kebijakan akses yang dapat diuji, serta cara aman mengakses media privat. Kontrak repository dibahas dengan pemilik fitur, tetapi implementasi repository client tetap pada task fitur terkait.
- **File atau modul yang kemungkinan dikerjakan:** `supabase/migrations/` (jika proyek menggunakan migrasi), `lib/core/config/`, dan model bersama di `lib/features/*/models/`. Pemilik T03 tidak mengedit repository client fitur.
- **Dependency:** T01. Kontrak data diperlukan oleh T04-T06 dan T08-T14.
- **Gate keputusan teknis:** DK-01, DK-02, DK-04, DK-05, DK-06, DK-12. Ketentuan yang sudah ditetapkan tentang role, kepemilikan, wilayah, media privat, dan larangan penghapusan tetap berlaku selama detail teknis menunggu.
- **Acceptance criteria:**
  - Model mencakup `profiles`, `reports`, `report_updates`, dan `notifications` sesuai PRD; tidak menambah role.
  - User hanya dapat membaca laporannya dan tindak lanjut terkait; Admin dibatasi wilayah tugas; notifikasi hanya dapat diakses pemiliknya.
  - Laporan dan riwayat tidak dapat diubah/dihapus oleh User; Admin tidak dapat menghapus laporan/media; riwayat tindak lanjut yang tersimpan tidak dapat diedit/dihapus langsung.
  - Media tetap privat, tidak ada bucket/URL publik atau service-role key pada client.
  - Nomor laporan unik dibuat di database sesuai format dan aturan harian PRD; mekanisme wilayah dan counter mengikuti keputusan kelompok.
- **Test criteria:** Test kebijakan akses menggunakan role User/Admin dan data fixture lintas pemilik/wilayah; uji akses media tanpa otorisasi harus ditolak; uji keunikan nomor bersamaan di lingkungan test jika lingkungan mendukungnya. Jangan menggunakan data produksi.

### T04 - Membangun autentikasi dan sesi User/Admin

- **Deskripsi pekerjaan:** Implementasikan registrasi User, login bersama User/Admin, pemuatan profil dan role, logout, serta alur perubahan password terpisah dari profil. Buat state loading, error, dan hasil secara eksplisit.
- **Penanggung jawab utama:** Sunia
- **Anggota yang dapat membantu:** Wahyu membantu kontrak Auth/profile; Nanda membantu integrasi route.
- **Output yang diharapkan:** Halaman login dan registrasi, Provider autentikasi, Repository Auth, serta sesi yang mengarahkan pengguna sesuai role server.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/auth/data/auth_repository.dart`, `lib/features/auth/models/profile.dart`, `lib/features/auth/presentation/providers/auth_provider.dart`, `lib/features/auth/presentation/screens/login_screen.dart`, `register_screen.dart`, test auth.
- **Dependency:** T02 untuk shell/routing; T03 untuk Supabase Auth dan profil/role; T01 untuk pilihan package.
- **Gate keputusan teknis:** DK-01, DK-08, DK-09, DK-10, DK-12.
- **Acceptance criteria:**
  - Registrasi terbuka hanya membuat User; tidak ada pemilihan role Admin.
  - Admin hanya masuk menggunakan akun yang telah ditetapkan, dan role/wilayah tidak dapat diubah melalui aplikasi.
  - Email/password divalidasi; kegagalan auth tidak disajikan sebagai sukses atau data kosong; logout mengakhiri sesi.
  - Perubahan email mengikuti verifikasi; perubahan password dilakukan melalui alur terpisah sesuai keputusan kelompok.
- **Test criteria:** Unit test Provider untuk loading/sukses/error dan role; test repository dengan fake untuk auth gagal/sukses; widget test login, registrasi tanpa pilihan role, logout, dan akses route berdasarkan role.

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
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/reports/data/report_submission_repository.dart`, `presentation/providers/report_provider.dart`, `presentation/screens/report_form_screen.dart`, `report_review_screen.dart`, test pengiriman laporan. Model bersama dimiliki T03.
- **Dependency:** T03 untuk kontrak database/Storage; T04 untuk sesi User; T07 untuk foto, permission, dan GPS.
- **Gate keputusan teknis:** DK-01, DK-04, DK-05, DK-06, DK-07, DK-08, DK-12.
- **Acceptance criteria:**
  - Judul 5-100 karakter, kategori wajib sesuai pilihan PRD, kronologi 20-1.000 karakter.
  - Minimal satu foto JPG/JPEG/PNG maksimal 5 MB per file dan koordinat GPS valid wajib tersedia; koordinat kosong atau `0,0` tidak valid.
  - Pengguna diberi penjelasan sebelum permission kamera/lokasi diminta; izin ditolak/GPS tidak tersedia menghalangi submit dengan pesan jelas.
  - User dapat meninjau data sebelum submit; laporan tersimpan dengan status awal Menunggu Verifikasi dan nomor otomatis database.
  - Gagal upload/jaringan/penyimpanan ditampilkan sebagai gagal, bukan sukses; isu upload parsial mengikuti keputusan T01.
- **Test criteria:** Unit test validator untuk batas bawah/atas dan invalid input; Provider test untuk loading, error, submit sukses dan blokir tanpa foto/lokasi; widget test form/review; integration test menggunakan backend test memastikan status awal dan nomor laporan yang dihasilkan.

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
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/reports/data/user_report_repository.dart`, `presentation/providers/user_report_provider.dart`, `presentation/screens/report_history_screen.dart`, `user_report_detail_screen.dart`, test history/detail. T08 tidak mengubah repository pengiriman milik T06.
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
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/reports/data/admin_report_repository.dart`, `presentation/providers/admin_report_provider.dart`, `presentation/screens/admin_report_list_screen.dart`, `admin_report_detail_screen.dart`, test admin reports. T09 menyediakan kontrak baca laporan Admin yang dapat digunakan T11 tanpa mengubah file milik T09.
- **Dependency:** T03 untuk pembatasan data dan media; T04 untuk sesi/role Admin.
- **Gate keputusan teknis:** DK-01, DK-02, DK-04, DK-08, DK-12.
- **Acceptance criteria:**
  - Daftar menampilkan nomor laporan, nama pelapor, judul, kategori, tanggal, dan status.
  - Admin hanya dapat membaca laporan pada wilayah tugas; detail menyediakan data yang diperlukan untuk pemeriksaan dan navigasi tindak lanjut.
  - Tidak ada aksi menghapus laporan/media; error akses atau jaringan tidak disamarkan.
- **Test criteria:** Unit/widget test loading/empty/error dan detail; integration/security test fixture lintas wilayah memastikan Admin tidak dapat membaca laporan di luar wilayah termasuk lewat pemanggilan repository langsung.

### T10 - Membangun perubahan status dan tindak lanjut Admin

- **Deskripsi pekerjaan:** Implementasikan tindakan Admin untuk memverifikasi, memilih status sesuai aturan PRD, menambahkan catatan, dan foto bukti opsional. Simpan setiap perubahan sebagai riwayat, bukan mengedit record tindak lanjut lama.
- **Penanggung jawab utama:** Michale
- **Anggota yang dapat membantu:** Wahyu membantu validasi aturan di repository/RLS; Indra membantu review skenario status.
- **Output yang diharapkan:** Halaman Tindak Lanjut, Provider dan Repository untuk menambahkan status/catatan/foto bukti, serta state hasil operasi.
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/reports/data/report_follow_up_repository.dart`, Provider tindak lanjut, `presentation/screens/report_follow_up_screen.dart`, test follow-up. Model bersama dimiliki T03; T10 tidak mengubah repository T06/T08/T09.
- **Dependency:** T03 dan T09; session Admin dari T04.
- **Gate keputusan teknis:** DK-01, DK-02, DK-04, DK-05, DK-07, DK-08, DK-12.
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
- **Gate keputusan teknis:** DK-01, DK-02, DK-03, DK-08, DK-12.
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
- **File atau modul yang kemungkinan dikerjakan:** `lib/features/notifications/data/notification_repository.dart`, `models/app_notification.dart`, `presentation/providers/`, `user_notifications_screen.dart`, `admin_notifications_screen.dart`, `lib/core/services/notification_service.dart`, test notifications.
- **Dependency:** T03 dan T04; event laporan baru dari T06, perubahan status dari T10.
- **Gate keputusan teknis:** DK-01, DK-02, DK-07, DK-08, DK-12.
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

## Isu yang perlu dibahas bersama

Bagian ini dipertahankan sebagai register keputusan teknis. Semua status di bawah tetap **Belum disepakati** sampai kelompok menyetujui keputusan dan mencatatnya pada dokumen sumber yang ditentukan. Setelah keputusan disetujui, isi kolom status dengan ringkasan keputusan, tanggal/pengesahan kelompok, dan rujukan dokumen yang diperbarui. Task yang tercantum tidak boleh memulai implementasi bagian yang bergantung pada DK tersebut sebelum gate terpenuhi. Mencatat isu di sini bukan persetujuan atas suatu solusi.

| ID | Isu/keputusan yang harus diselesaikan (tanpa mengubah ketentuan PRD yang sudah tetap) | Status | Task yang bergantung / gate | Dokumen sumber setelah disepakati |
|---|---|---|---|---|
| DK-01 | Paket state management/Provider, routing, serta client Supabase dan REST yang akan digunakan. | Belum disepakati | T02-T06, T08-T15 | ARCHITECTURE.md |
| DK-02 | Cara memetakan koordinat laporan dan `wilayah_tugas`, termasuk representasi wilayah dan cakupan otorisasi. Batas akses Admin sesuai wilayah tidak boleh dilonggarkan. | Belum disepakati | T03, T05, T09-T12 | ARCHITECTURE.md; PRD.md jika aturan/kriteria kewenangan produk berubah |
| DK-03 | Provider tile OpenStreetMap, ketentuan penggunaan/atribusi, serta konfigurasi key jika diperlukan. | Belum disepakati | T11 | ARCHITECTURE.md |
| DK-04 | Rincian kebijakan RLS, bucket/path, signed URL, dan otorisasi akses foto laporan, tindak lanjut, serta profil. Media harus tetap privat dan pembatasan akses yang sudah ditetapkan tidak boleh berubah. | Belum disepakati | T03, T06, T08-T10, T13-T14 | ARCHITECTURE.md; PRD.md jika aturan akses produk berubah |
| DK-05 | Bentuk penyimpanan banyak foto, batas jumlah foto, urutan upload/insert, penanganan kegagalan parsial/berkas yatim, kompresi/resolusi, dan batas total penyimpanan. Minimal satu foto laporan valid tetap wajib. | Belum disepakati | T03, T06-T10 | PRD.md untuk batas/kebutuhan produk; ARCHITECTURE.md untuk skema dan alur teknis |
| DK-06 | Zona waktu/tanggal nomor `BR-YYYYMMDD-XXXX` dan mekanisme counter harian yang tetap unik saat pengiriman bersamaan. Format serta urutan harian yang sudah ditetapkan harus dipertahankan. | Belum disepakati | T03, T06 | ARCHITECTURE.md; PRD.md jika definisi tanggal/aturan nomor laporan berubah |
| DK-07 | Pembentukan notifikasi dalam aplikasi dan alur FCM, registrasi/refresh token, tanggung jawab client/server, serta transaksi, retry, dan pencegahan duplikasi. Push tidak boleh dianggap berhasil hanya karena penyimpanan data berhasil. | Belum disepakati | T05-T06, T10, T12, T15 | ARCHITECTURE.md; PRD.md jika kejadian/penerima notifikasi yang disepakati berubah |
| DK-08 | Akurasi/timeout GPS, pesan kondisi izin/GPS/koneksi, serta kebijakan timeout/retry untuk request jaringan dan upload. Persyaratan validasi dan error eksplisit yang sudah ada tetap wajib. | Belum disepakati | T04-T14, T15 | PRD.md untuk perilaku yang terlihat pengguna; ARCHITECTURE.md untuk strategi teknis |
| DK-09 | Detail proses verifikasi perubahan email. Kewajiban verifikasi email tidak dibuka kembali atau dihilangkan. | Belum disepakati | T04, T13-T14 | ARCHITECTURE.md; PRD.md jika alur/kebijakan produk berubah |
| DK-10 | Rincian alur perubahan password yang terpisah dari Edit Profil. Pemisahan alur yang sudah ditetapkan tetap wajib. | Belum disepakati | T04, T13-T14 | ARCHITECTURE.md; PRD.md jika alur/kebijakan produk berubah |
| DK-11 | Durasi retensi, pengarsipan, dan prosedur penghapusan permanen melalui mekanisme pengelolaan sistem. Ini bukan fitur penghapusan di aplikasi; User/Admin tetap tidak dapat menghapus laporan/media atau mengubah/menghapus riwayat. | Detail belum disepakati; ketentuan akses dan larangan hapus yang sudah ada tetap berlaku. | Tidak ada task retensi/penghapusan dalam T01-T15. T03/T15 tidak boleh menambahkan penghapusan otomatis/langsung; pekerjaan lain terkait retensi/pengarsipan/penghapusan harus menunggu DK-11 dan persetujuan ruang lingkup. | PRD.md untuk kebijakan retensi produk; ARCHITECTURE.md untuk prosedur operasional/teknis |
| DK-12 | Mekanisme konfigurasi rahasia dan key layanan untuk lingkungan pengembangan/test/produksi. Secret tidak boleh ditanam di source, log, atau repository; service-role key tidak boleh ada di client. | Belum disepakati | T02-T15 | ARCHITECTURE.md |

Setelah keputusan disepakati, anggota yang ditunjuk kelompok memperbarui dokumen sumber yang tercantum dan meminta review kelompok. Baru setelah pembaruan itu tersedia, status DK dapat ditandai disepakati dan task terkait boleh memulai bagian implementasinya. Jika keputusan mengubah kebutuhan atau aturan produk yang sudah disetujui, hentikan pekerjaan terkait dan minta persetujuan kelompok untuk perubahan PRD terlebih dahulu. Keputusan tertunda tidak boleh dihapus dari register.
