# Product Requirements Document (PRD)

## BHABIN RADAR

**Bhabinkamtibmas Area Reporting & Detection Application**

| Atribut | Nilai |
|---|---|
| Versi dokumen | 1.0 |
| Platform utama | Aplikasi mobile Android |
| Framework | Flutter |
| Bahasa pemrograman | Dart |
| Backend | Supabase |
| Database | PostgreSQL melalui Supabase |
| Jenis proyek | UAS Workshop Aplikasi Mobile |
| Sumber utama | `docs/input/PRD_Bhabin Radar.pdf` (15 halaman) |

Dokumen ini merapikan kebutuhan dalam PDF sumber yang disepakati kelompok dan mengintegrasikan keputusan kelompok atas tujuh poin konfirmasi. Rincian implementasi yang secara eksplisit ditunda tetap dicatat pada bagian terkait.

## 1. Ringkasan Produk

BHABIN RADAR adalah aplikasi mobile yang membantu masyarakat menyampaikan laporan kejadian di lingkungan sekitar kepada petugas Bhabinkamtibmas secara digital. Laporan berisi kronologi, dokumentasi foto, dan koordinat lokasi. Petugas dapat menerima, memeriksa, memverifikasi, dan menindaklanjuti laporan; masyarakat dapat memantau status serta menerima notifikasi perkembangannya.

## 2. Latar Belakang dan Tujuan

Pelaporan secara langsung atau melalui komunikasi sederhana dapat menyebabkan informasi kejadian tidak tercatat dengan baik. Kronologi, bukti foto, dan lokasi juga mungkin tidak tersampaikan lengkap. BHABIN RADAR ditujukan untuk membuat proses pelaporan dan tindak lanjut lebih terstruktur.

Tujuan produk:

1. Memudahkan masyarakat menyampaikan laporan kejadian di lingkungan sekitar.
2. Mendokumentasikan laporan melalui foto dan informasi kronologi.
3. Memanfaatkan GPS untuk memperoleh koordinat lokasi kejadian.
4. Membantu Bhabinkamtibmas mengelola dan menindaklanjuti laporan masyarakat.
5. Memberi informasi perkembangan laporan kepada masyarakat melalui notifikasi.
6. Menyimpan riwayat laporan secara terstruktur.

## 3. Ruang Lingkup dan Batasan Produk

### 3.1 Termasuk dalam cakupan

- Registrasi dan login masyarakat serta login admin.
- Dashboard yang disesuaikan dengan role.
- Pembuatan, penyimpanan, riwayat, dan detail laporan kejadian.
- Dokumentasi foto wajib melalui kamera atau galeri dan pengambilan koordinat lokasi kejadian dengan GPS.
- Pengelolaan, verifikasi, perubahan status, dan tindak lanjut laporan oleh admin.
- Peta lokasi laporan untuk petugas.
- Notifikasi di dalam aplikasi dan push notification untuk laporan serta perkembangan status.
- Pengelolaan informasi profil sesuai role.
- Perubahan password melalui alur terpisah dari pengelolaan profil.

### 3.2 Batasan dan asumsi

1. Aplikasi difokuskan untuk Android.
2. Hanya ada dua role: **User (Masyarakat)** dan **Admin (Bhabinkamtibmas)**.
3. Registrasi terbuka hanya bagi masyarakat.
4. Akun admin dibuat atau ditetapkan melalui mekanisme pengelolaan yang aman, bukan pilihan role bebas pada registrasi.
5. Produk berfokus pada pelaporan kejadian dan tindak lanjut, bukan sistem penanganan darurat.
6. GPS digunakan untuk mendapatkan lokasi kejadian saat membuat laporan.
7. Peta menampilkan lokasi laporan, bukan pergerakan pengguna secara real-time.
8. Ketersediaan notifikasi dan peta bergantung pada koneksi internet dan layanan terkait.
9. Laporan tidak dapat dikirim tanpa minimal satu foto yang memenuhi validasi dan koordinat GPS yang tersedia.

## 4. Role dan Hak Akses

### 4.1 User (Masyarakat)

User adalah masyarakat yang memiliki akun BHABIN RADAR. User dapat:

- Registrasi, login, dan logout.
- Melihat dashboard pengguna.
- Membuat laporan kejadian.
- Mengambil foto dengan kamera atau memilih foto dari galeri.
- Mengambil koordinat lokasi menggunakan GPS.
- Melihat riwayat laporan miliknya sendiri.
- Membuka detail dan melihat status laporannya.
- Menerima notifikasi perkembangan laporan.
- Melihat dan mengelola informasi profil.
- Mengubah password melalui alur terpisah dari Edit Profil.

### 4.2 Admin (Bhabinkamtibmas)

Admin adalah petugas yang bertanggung jawab mengelola laporan masyarakat. Admin dapat:

- Login dengan akun yang telah ditetapkan sebagai admin.
- Melihat dashboard dan daftar laporan yang masuk sesuai kewenangannya.
- Melihat identitas pelapor, kronologi, dan dokumentasi foto.
- Melihat lokasi kejadian melalui peta.
- Memverifikasi laporan dan mengubah statusnya.
- Menambahkan catatan tindak lanjut dan dokumentasi penanganan.
- Melihat profil petugas.
- Mengubah password melalui alur terpisah dari Edit Profil.

Akun masyarakat tidak boleh mengakses halaman admin. Akun admin dan wilayah tugasnya ditetapkan oleh pengelola sistem. Admin hanya dapat melihat dan mengelola laporan pada wilayah tugasnya. Pengelola sistem merupakan mekanisme pengelolaan di luar dua role pengguna aplikasi.

## 5. Kebutuhan Fungsional

### 5.1 Fitur User

#### FR-USER-01 — Registrasi dan Login

- Masyarakat dapat membuat akun menggunakan nama lengkap, email, nomor telepon, dan password.
- User login menggunakan email dan password.
- Sistem memvalidasi data autentikasi dan mengarahkan pengguna ke dashboard sesuai role.
- Email dan nomor telepon divalidasi sesuai format. Perubahan email harus melalui proses verifikasi.
- User dapat logout.
- Registrasi tidak menyediakan pilihan role admin.
- User dapat mengubah password melalui alur **Ubah Password** yang terpisah dari Edit Profil.

#### FR-USER-02 — Dashboard User

Dashboard menampilkan sapaan berdasarkan nama pengguna, tombol membuat laporan, jumlah laporan milik pengguna, informasi status, dan ringkasan laporan terakhir.

#### FR-USER-03 — Membuat Laporan

Formulir laporan memuat:

- Judul kejadian.
- Kategori kejadian.
- Deskripsi atau kronologi.
- Foto dokumentasi.
- Lokasi kejadian.

Kategori awal: **Pencurian**, **Kecelakaan**, **Keributan**, **Gangguan ketertiban**, **Bencana**, dan **Lainnya**.

Ketentuan:

- Judul wajib diisi dengan panjang 5–100 karakter.
- Kategori wajib dipilih.
- Deskripsi atau kronologi wajib diisi dengan panjang 20–1.000 karakter.
- Laporan wajib menyertakan minimal satu dan dapat menyertakan maksimal lima foto melalui kamera atau galeri. Format yang diterima JPG, JPEG, dan PNG, dengan ukuran maksimal 5 MB per foto.
- Koordinat GPS wajib tersedia sebelum laporan dikirim. Latitude harus berada pada rentang -90 sampai 90 dan longitude -180 sampai 180; nilai kosong atau `0,0` tidak valid.
- Jika izin lokasi ditolak atau GPS tidak tersedia, aplikasi memberi informasi dan menahan pengiriman sampai izin diberikan serta GPS tersedia. Pengiriman tanpa lokasi tidak diperbolehkan.
- User dapat memeriksa kembali data sebelum mengirim laporan.
- Nomor laporan dibuat otomatis oleh database dengan format `BR-YYYYMMDD-XXXX`; tanggal dan pengulangan urutan harian mengikuti zona waktu Asia/Makassar. Urutan `XXXX` dimulai dari `0001` setiap tanggal dan bertambah berurutan pada tanggal tersebut. Pembuatan di database harus menjaga keunikan, termasuk saat laporan dikirim bersamaan. Nomor tidak dapat diubah User maupun Admin.
- Setelah berhasil dikirim, laporan disimpan ke database dengan status awal **Menunggu Verifikasi**.
- Kompresi/resolusi foto, batas penyimpanan keseluruhan, model penyimpanan multi-foto, dan pemulihan upload parsial ditetapkan pada tahap implementasi tanpa melampaui batas maksimal lima foto per laporan.

#### FR-USER-04 — Riwayat Laporan

Riwayat menampilkan nomor laporan, judul, kategori, tanggal pengiriman, dan status. User hanya dapat melihat laporan yang dibuat menggunakan akunnya sendiri.

#### FR-USER-05 — Detail Laporan

Detail laporan menyediakan nomor laporan, judul, kategori, kronologi, foto, lokasi, tanggal pengiriman, status, dan catatan tindak lanjut yang dapat dibagikan kepada pelapor.

#### FR-USER-06 — Notifikasi

User menerima notifikasi untuk kejadian berikut:

- Laporan berhasil dikirim.
- Laporan telah diverifikasi.
- Laporan sedang diproses.
- Laporan telah selesai.
- Laporan ditolak.

Notifikasi disimpan dan ditampilkan pada menu Notifikasi serta dikirim sebagai push notification melalui Firebase Cloud Messaging (FCM).

#### FR-USER-07 — Profil User

Profil user menampilkan foto profil (opsional), nama lengkap, email, dan nomor telepon. User dapat melihat dan mengubah nama lengkap, email, nomor telepon, serta foto profil; perubahan email harus melalui proses verifikasi. Foto profil disimpan sebagai `photo_url` opsional. User tidak dapat mengubah role atau hak aksesnya sendiri. Password diubah melalui alur **Ubah Password** yang terpisah.

### 5.2 Fitur Admin

#### FR-ADMIN-01 — Login Admin

- Admin login menggunakan email dan password akun yang telah ditetapkan sebagai admin.
- Sistem memvalidasi autentikasi dan role, lalu mengarahkan admin ke dashboard admin.
- Email dan nomor telepon divalidasi sesuai format. Perubahan email melalui profil harus diverifikasi.
- Akun masyarakat tidak dapat mengakses halaman admin.
- Role dan wilayah tugas admin tidak dapat diubah sendiri oleh admin; perubahan wilayah tugas hanya dilakukan pengelola sistem.
- Admin dapat mengubah password melalui alur **Ubah Password** yang terpisah dari Edit Profil.

#### FR-ADMIN-02 — Dashboard Admin

Dashboard menampilkan total laporan, laporan baru, laporan sedang diproses, laporan selesai, dan daftar laporan terbaru dalam wilayah tugas admin. Admin yang wilayah tugasnya mencakup lokasi laporan menerima pemberitahuan laporan baru melalui menu Notifikasi dan push notification FCM.

#### FR-ADMIN-03 — Data Laporan

Daftar laporan menampilkan nomor laporan, nama pelapor, judul, kategori, tanggal pengiriman, dan status. Admin hanya dapat membuka laporan sesuai wilayah tugasnya, melihat kronologi, foto privat, koordinat lokasi, dan halaman tindak lanjut.

#### FR-ADMIN-04 — Detail dan Tindak Lanjut

Admin yang berwenang berdasarkan wilayah dapat melihat informasi lengkap, memverifikasi laporan, mengubah status, menambahkan catatan penanganan, serta menambahkan foto dokumentasi tindak lanjut jika diperlukan. Catatan tindak lanjut maksimal 1.000 karakter; foto tindak lanjut opsional. Alasan wajib dicatat saat menolak laporan dan maksimal 500 karakter. Setiap perubahan status dan tindak lanjut disimpan agar perkembangan laporan dapat ditelusuri. Admin tidak dapat menghapus laporan atau medianya.

#### FR-ADMIN-05 — Peta Lokasi

Peta digital berbasis OpenStreetMap dengan package Flutter Map dapat menampilkan titik koordinat kejadian, beberapa titik laporan, detail lokasi, dan informasi singkat laporan berdasarkan titik peta. Peta membantu petugas memahami persebaran lokasi kejadian. Penyedia tile spesifik ditentukan pada tahap implementasi dengan memperhatikan ketersediaan layanan, ketentuan penggunaan, atribusi, dan kebutuhan API key. Jika diperlukan, API key dikelola melalui konfigurasi environment, tidak ditulis langsung di source code, dan tidak diunggah ke GitHub.

#### FR-ADMIN-06 — Profil Admin

Profil menampilkan foto profil opsional, nama petugas, email, nomor telepon, dan wilayah tugas. Admin dapat mengubah nama petugas, email, nomor telepon, dan foto profil; perubahan email harus melalui proses verifikasi. Admin tidak dapat mengubah role atau wilayah tugasnya sendiri. Wilayah tugas hanya dapat diubah pengelola sistem. Password diubah melalui alur **Ubah Password** yang terpisah.

## 6. Status Laporan

| Status | Arti |
|---|---|
| Menunggu Verifikasi | Laporan baru dikirim dan belum diperiksa. |
| Diverifikasi | Laporan telah diperiksa oleh admin. |
| Diproses | Laporan sedang ditindaklanjuti. |
| Selesai | Proses penanganan telah diselesaikan. |
| Ditolak | Laporan tidak dapat diproses; penolakan disertai alasan. |

Admin yang berwenang atas laporan berdasarkan wilayah tugas dapat mengubah status ke status mana pun dari lima status tersebut, termasuk mengubah kembali status **Selesai** atau **Ditolak**. Alasan penolakan wajib dicatat (maksimal 500 karakter). User tidak dapat mengubah status. Perubahan status disimpan sebagai riwayat tindak lanjut dan memicu notifikasi perkembangan kepada user.

## 7. Alur Proses Bisnis

### 7.1 Alur Pelaporan User

1. User membuka aplikasi dan login.
2. User masuk ke dashboard dan memilih **Buat Laporan**.
3. User mengisi judul, kategori, dan kronologi sesuai batas validasi.
4. User mengambil atau memilih minimal satu foto yang memenuhi ketentuan format dan ukuran.
5. User memberi izin lokasi dan mengambil koordinat GPS yang valid.
6. User memeriksa kembali data dan mengirim laporan. Sistem menahan pengiriman bila foto atau lokasi belum memenuhi ketentuan.
7. Database membuat nomor laporan unik sesuai format harian dan menyimpan laporan dengan status **Menunggu Verifikasi**.
8. User menerima notifikasi laporan berhasil dikirim di dalam aplikasi dan melalui push notification.
9. Admin yang wilayah tugasnya mencakup lokasi laporan menerima notifikasi laporan baru di dalam aplikasi dan melalui push notification.

### 7.2 Alur Pengelolaan Admin

1. Admin login dan masuk ke dashboard.
2. Admin melihat laporan yang masuk dan membuka detail laporan.
3. Admin memeriksa kronologi, foto, dan lokasi.
4. Admin melakukan verifikasi dan memperbarui status. Admin yang berwenang dapat memilih status mana pun sesuai aturan transisi.
5. Admin menambahkan catatan tindak lanjut dan, jika diperlukan, foto dokumentasi penanganan.
6. Admin menyelesaikan penanganan laporan dengan status **Selesai**.
7. Sistem menyimpan setiap perubahan status/tindak lanjut dan mengirim notifikasi kepada user di dalam aplikasi serta melalui push notification.

## 8. Kebutuhan Nonfungsional

### 8.1 Kemudahan Penggunaan

- Antarmuka sederhana dan mudah dipahami.
- Navigasi disesuaikan dengan role pengguna.
- Formulir laporan mudah digunakan.
- Informasi status ditampilkan dengan jelas.

### 8.2 Keamanan

- Autentikasi menggunakan Supabase Auth.
- Hak akses diberikan sesuai role.
- User hanya dapat membaca laporan miliknya dan tidak dapat mengubah status, mengubah, atau menghapus laporan setelah dikirim.
- Admin hanya dapat membaca dan mengelola laporan pada wilayah tugasnya; wilayah tugas dan role tidak dapat diubah sendiri.
- Password tidak disimpan secara langsung dalam database aplikasi.
- Row Level Security (RLS) membatasi akses data.
- User dan Admin hanya dapat membaca serta mengelola notifikasinya masing-masing sesuai role.
- User hanya dapat membaca riwayat tindak lanjut laporan miliknya. Admin sesuai wilayah dapat membaca dan menambahkan tindak lanjut; riwayat yang tersimpan tidak dapat diubah atau dihapus secara langsung.
- Foto profil, foto laporan, dan dokumentasi tindak lanjut disimpan dalam Supabase Storage privat. Media tidak boleh diakses publik dan akses file memerlukan autentikasi serta pemeriksaan kewenangan sesuai kepemilikan atau wilayah.
- User dan Admin tidak dapat menghapus laporan atau medianya. Penghapusan permanen hanya dapat dilakukan melalui mekanisme pengelolaan sistem dengan kewenangan khusus.
- Rincian kebijakan retensi, pengarsipan, dan prosedur penghapusan permanen ditunda di luar implementasi UAS. Data tidak dihapus otomatis selama sistem masih digunakan; penundaan ini tidak memberi User atau Admin hak menghapus laporan/media.
- Detail teknis kebijakan RLS, struktur bucket, signed URL, dan akses Storage ditetapkan pada tahap implementasi tanpa melonggarkan aturan di atas.

### 8.3 Kinerja dan Penanganan Kondisi

- Sistem menampilkan indikator loading saat mengambil data.
- Sistem menampilkan pesan error jika koneksi gagal.
- Sistem menyediakan empty state saat data belum tersedia.
- Pengiriman laporan memberi informasi berhasil atau gagal.
- Jika izin lokasi ditolak atau GPS tidak tersedia, sistem memberi informasi dan menahan pengiriman sampai koordinat yang valid tersedia.
- Percobaan ulang dilakukan secara manual oleh pengguna, bukan otomatis. Kondisi penawaran retry, nilai timeout/akurasi GPS, penanganan operasi parsial, dan pencegahan laporan ganda memerlukan rincian teknis lanjutan; mekanisme ini tidak boleh menyebabkan laporan ganda atau menyatakan operasi yang belum terkonfirmasi sebagai berhasil.

### 8.4 Kompatibilitas

- Aplikasi dikembangkan menggunakan Flutter.
- Target utama adalah perangkat Android.
- Antarmuka menyesuaikan ukuran layar perangkat.

### 8.5 Privasi dan Lokasi

- GPS hanya diambil saat diperlukan untuk pelaporan.
- Aplikasi meminta izin akses lokasi dan kamera.
- User diberi informasi tentang penggunaan foto dan lokasi.
- Informasi lokasi hanya tersedia bagi pihak yang memiliki hak akses.
- Laporan, foto, dan riwayat tindak lanjut tidak dihapus otomatis selama sistem masih digunakan. Rincian retensi, pengarsipan, dan prosedur penghapusan permanen ditunda di luar implementasi UAS.

## 9. Teknologi

| Teknologi | Fungsi dalam sumber kebutuhan |
|---|---|
| Flutter | Pengembangan aplikasi mobile |
| Dart | Bahasa pemrograman |
| Supabase Auth | Autentikasi pengguna |
| Supabase PostgreSQL | Penyimpanan data |
| Supabase Storage | Penyimpanan foto |
| Geolocator | Mengambil koordinat GPS |
| Flutter Map | Menampilkan peta lokasi |
| OpenStreetMap | Sumber data peta |
| Image Picker | Mengakses kamera dan galeri |
| Firebase Cloud Messaging | Push notification |
| REST API | Komunikasi dan pengambilan data |

Flutter Map digunakan untuk menampilkan peta berbasis OpenStreetMap. Penyedia tile spesifik dipilih pada tahap implementasi dengan memperhatikan ketersediaan layanan, ketentuan penggunaan, dan atribusi. Kelompok mengutamakan provider yang tidak memerlukan API key. Jika provider terpilih memerlukan key, key dikelola melalui konfigurasi environment, tidak ditulis langsung di source code, dan tidak diunggah ke repository GitHub.

## 10. Rancangan Data

Database menggunakan PostgreSQL melalui Supabase. Tabel dan kolom berikut mengikuti rancangan dalam sumber dan diperbarui dengan ketentuan yang telah dikonfirmasi kelompok. Detail teknis RLS, struktur bucket, signed URL, dan akses Storage ditetapkan pada tahap implementasi tanpa mengubah batasan akses yang tercantum.

### 10.1 `profiles`

Menyimpan informasi pengguna:

- `id` — UUID, primary key, referensi ke `auth.users`.
- `full_name`
- `email`
- `phone`
- `role` — `user` atau `admin`.
- `photo_url` — opsional, untuk foto profil User atau Admin; media disimpan privat.
- `wilayah_tugas` — wilayah tugas admin; hanya dapat diubah pengelola sistem.
- `created_at`

User dan Admin hanya dapat melihat serta mengubah field profil miliknya yang diizinkan. User tidak dapat mengubah role/hak aksesnya. Admin tidak dapat mengubah role atau wilayah tugasnya sendiri.

### 10.2 `reports`

Menyimpan laporan kejadian:

- `id` — UUID, primary key.
- `report_number` — dibuat otomatis di database dengan format `BR-YYYYMMDD-XXXX`; urutan `XXXX` dimulai dari `0001` setiap tanggal dan bertambah berurutan pada tanggal tersebut. Pembuatan di database harus menjaga keunikan, termasuk saat laporan dikirim bersamaan. Nomor tidak dapat diubah User maupun Admin.
- `reporter_id` — foreign key ke `profiles`.
- `title`
- `category`
- `description`
- `image_url` — referensi dokumentasi foto laporan; minimal satu foto wajib. Penyimpanan banyak foto per laporan dan batas jumlahnya ditetapkan pada tahap implementasi.
- `latitude`
- `longitude`
- `location_name`
- `status`
- `created_at`
- `updated_at`

### 10.3 `report_updates`

Menyimpan riwayat perubahan status dan tindak lanjut:

- `id` — UUID, primary key.
- `report_id` — foreign key ke `reports`.
- `admin_id` — foreign key ke `profiles`.
- `status`
- `notes`
- `evidence_url` — opsional, untuk foto dokumentasi tindak lanjut.
- `created_at`

Catatan tindak lanjut maksimal 1.000 karakter. Saat laporan ditolak, alasan wajib dicatat dan maksimal 500 karakter. Riwayat yang telah tersimpan tidak dapat diubah atau dihapus secara langsung.

### 10.4 `notifications`

Menyimpan notifikasi pengguna:

- `id` — UUID, primary key.
- `user_id` — foreign key ke `profiles`.
- `report_id` — foreign key ke `reports`, opsional.
- `title`
- `message`
- `is_read`
- `created_at`

Notifikasi di dalam aplikasi ditampilkan untuk User dan Admin sesuai kewenangan masing-masing. Push notification dikirim melalui FCM untuk laporan berhasil dikirim, perubahan status bagi User, dan laporan baru bagi Admin pada wilayah yang sesuai.

### 10.5 Validasi, Akses, dan Retensi Data

- **Laporan:** judul wajib 5–100 karakter; kategori wajib dipilih; deskripsi/kronologi wajib 20–1.000 karakter. Minimal satu dan maksimal lima foto laporan, berformat JPG, JPEG, atau PNG, maksimal 5 MB per foto. Koordinat wajib tersedia; latitude berada pada rentang -90 sampai 90, longitude -180 sampai 180, dan nilai kosong atau `0,0` tidak valid.
- **Profil dan kontak:** email dan nomor telepon divalidasi sesuai format. Perubahan email harus melalui proses verifikasi. Foto profil dan foto tindak lanjut opsional.
- **Tindak lanjut:** catatan maksimal 1.000 karakter; alasan penolakan wajib dengan panjang maksimal 500 karakter.
- **Hak akses:** User hanya membaca laporan miliknya dan tidak mengubah status, mengubah, atau menghapus laporan setelah dikirim. Admin membaca dan mengelola laporan sesuai wilayah tugas, tetapi tidak menghapus laporan atau media. User hanya membaca tindak lanjut laporan miliknya; Admin pada wilayah terkait dapat membaca dan menambahkan tindak lanjut. Notifikasi hanya dapat dikelola pemiliknya.
- **Media:** foto profil, foto laporan, dan foto tindak lanjut berada pada bucket privat Supabase Storage. Akses harus diautentikasi dan diotorisasi sesuai pemilik laporan atau wilayah tugas Admin; akses publik tidak diperbolehkan.
- **Retensi:** laporan, foto, dan riwayat tindak lanjut tidak dihapus otomatis selama sistem masih digunakan. User/Admin tidak dapat menghapus data tersebut; penghapusan permanen hanya melalui mekanisme pengelolaan sistem dengan kewenangan khusus. Rincian retensi, pengarsipan, dan prosedur penghapusan ditunda di luar implementasi UAS.
- **Rincian implementasi yang ditunda:** model penyimpanan multi-foto, kompresi/resolusi, batas total penyimpanan, kondisi retry manual, akurasi/timeout GPS, detail kebijakan RLS, struktur bucket, signed URL, dan mekanisme pemetaan lokasi ke wilayah tugas ditetapkan pada tahap implementasi tanpa melampaui keputusan produk di atas.

## 11. Kebutuhan Antarmuka

### 11.1 Navigasi User

Bottom Navigation dengan lima menu: **Home**, **Laporan**, **Riwayat**, **Notifikasi**, dan **Profil**.

### 11.2 Navigasi Admin

Bottom Navigation dengan lima menu: **Dashboard**, **Data Laporan**, **Peta Lokasi**, **Notifikasi**, dan **Profil**. Detail laporan dan tindak lanjut dibuka dari menu Data Laporan.

### 11.3 Prinsip Desain

- Modern, minimalis, dan profesional.
- Latar belakang putih dengan navy blue sebagai warna utama.
- Tipografi mudah dibaca dan ikon konsisten.
- Tampilan responsif pada berbagai ukuran layar.

## 12. Kriteria Keberhasilan

Pengembangan dinyatakan berhasil apabila:

1. Masyarakat dapat registrasi dan login.
2. Admin dapat login menggunakan akun admin.
3. Sistem membedakan akses berdasarkan role.
4. User dapat membuat laporan dengan judul, kategori, kronologi, minimal satu foto yang valid, dan koordinat GPS yang valid.
5. User dapat mengambil atau memilih foto JPG/JPEG/PNG berukuran maksimal 5 MB dari kamera atau galeri.
6. Sistem dapat memperoleh koordinat GPS valid dan menahan pengiriman bila koordinat atau foto wajib belum tersedia.
7. Sistem dapat menyimpan laporan ke database.
8. User dapat melihat riwayat dan detail laporan.
9. Admin dapat melihat laporan sesuai wilayah tugas dan memverifikasinya.
10. Admin dapat memperbarui status sesuai aturan transisi, mencatat tindak lanjut, dan memberikan alasan wajib saat menolak.
11. Admin dapat melihat lokasi laporan melalui peta OpenStreetMap.
12. User menerima notifikasi dalam aplikasi dan push notification atas pengiriman dan perubahan status; admin wilayah terkait menerima notifikasi laporan baru.
13. Sistem menampilkan loading, error, dan empty state saat diperlukan.
14. Sistem membuat nomor laporan unik berformat `BR-YYYYMMDD-XXXX` dengan urutan harian di sisi database.

## 13. Tahapan Pengembangan

1. Analisis kebutuhan dan finalisasi PRD.
2. Perancangan UI/UX menggunakan Figma.
3. Setup project Flutter dan struktur folder.
4. Setup Supabase dan database.
5. Implementasi autentikasi dan role.
6. Implementasi dashboard User dan Admin.
7. Implementasi fitur pelaporan, kamera, dan GPS.
8. Implementasi riwayat dan detail laporan.
9. Implementasi pengelolaan laporan Admin.
10. Implementasi peta lokasi.
11. Implementasi notifikasi.
12. Pengujian dan perbaikan aplikasi.
13. Persiapan demo dan dokumentasi UAS.

## 14. Sumber dan Prioritas

Sumber utama dokumen ini adalah seluruh 15 halaman `docs/input/PRD_Bhabin Radar.pdf` versi 1.0. Jika terdapat perbedaan antara ringkasan ini dan keputusan dalam PDF tersebut, PDF yang disepakati kelompok menjadi acuan utama.
