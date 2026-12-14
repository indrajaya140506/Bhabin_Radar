# AGENTS.md — Pedoman Wajib BHABIN RADAR

Pedoman ini berlaku bagi seluruh anggota tim, AI Agent, dan pengembangan manual. Baca sebelum mengubah kode, konfigurasi, atau dokumentasi proyek.

## 1. Identitas dan Tujuan

BHABIN RADAR (Bhabinkamtibmas Area Reporting & Detection Application) adalah aplikasi mobile Android untuk membantu masyarakat melaporkan kejadian kepada petugas Bhabinkamtibmas, serta membantu petugas memverifikasi dan menindaklanjuti laporan. Tujuan, ruang lingkup, role, aturan bisnis, dan kriteria keberhasilan ditetapkan dalam [docs/PRD.md](docs/PRD.md).

## 2. Teknologi Proyek

- Flutter dan Dart untuk aplikasi Android.
- Supabase Auth untuk autentikasi, PostgreSQL melalui Supabase untuk data, dan Supabase Storage untuk media privat.
- Image Picker untuk kamera/galeri, Geolocator untuk lokasi, Flutter Map dengan OpenStreetMap untuk peta, dan Firebase Cloud Messaging (FCM) untuk push notification.
- REST API digunakan untuk komunikasi dan pengambilan data sesuai PRD.
- Penyedia tile OpenStreetMap tertentu, paket state management/routing, dan detail integrasi yang belum ditetapkan PRD tidak boleh diputuskan sepihak. Catat dan minta konfirmasi tim sebelum memilih atau menambah dependency.

## 3. Sumber Kebenaran dan Persetujuan

1. Sebelum mengerjakan task, baca [docs/PRD.md](docs/PRD.md) dan [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) yang berlaku untuk task tersebut.
2. PRD adalah sumber utama untuk fitur, role, batasan, dan aturan bisnis. Dokumen arsitektur mengarahkan pemisahan layer tanpa memperluas ruang lingkup PRD.
3. Jika dokumen bertentangan, rincian belum diputuskan, atau perubahan berpotensi mengubah fitur/keputusan kelompok, hentikan bagian tersebut dan minta persetujuan kelompok. Jangan menebak atau mengubah PRD sendiri.
4. Jangan mengimplementasikan fitur di luar PRD tanpa persetujuan kelompok. Sistem hanya memiliki role **User** dan **Admin**. Pengelola sistem adalah mekanisme pengelolaan akun/akses di luar role pengguna aplikasi, bukan role ketiga.
5. Jangan menghapus atau menimpa file proyek yang sudah ada tanpa persetujuan yang jelas.

## 4. Standar Kode dan Penamaan

- Ikuti format Dart dan lint yang sudah dikonfigurasi proyek (`analysis_options.yaml` dan `flutter_lints`). Jalankan `dart format` pada file Dart yang diubah; jangan menonaktifkan lint untuk menyembunyikan masalah.
- Gunakan `snake_case.dart` untuk nama file, folder fitur dengan `snake_case`, `UpperCamelCase` untuk class/widget/enum, dan `lowerCamelCase` untuk variabel, parameter, fungsi, serta anggota.
- Beri nama file menurut tanggung jawab/screen, misalnya `report_form_screen.dart`, `report_provider.dart`, `report_repository.dart`, dan `report.dart`. Tes menggunakan akhiran `_test.dart`.
- Utamakan tipe yang jelas, fungsi kecil dengan tanggung jawab tunggal, dan penanganan error eksplisit. Hindari akses data jaringan langsung dari widget, duplikasi logika bisnis, nilai rahasia, dan komentar yang hanya mengulang kode.
- Pertahankan perubahan tetap terarah. Jangan mengubah dependency atau konfigurasi platform kecuali dibutuhkan dan disetujui untuk task.

## 5. Arsitektur Wajib: Screen–Provider–Repository

- **Screen** merender UI, menerima interaksi, dan mengamati state. Screen tidak mengakses Supabase/REST, FCM, atau database secara langsung.
- **Provider** mengelola state UI, menjalankan validasi/orchestrasi use case, memanggil repository/service, dan menyajikan state loading, data, empty, atau error ke Screen.
- **Repository** menjadi batas akses data: berkomunikasi dengan Supabase Auth, PostgreSQL/REST API, dan Storage; memetakan respons ke model; serta melaporkan kegagalan secara eksplisit.
- Layanan perangkat (izin, kamera/galeri, GPS) dan FCM ditempatkan di service/repository yang sesuai, bukan di widget Screen.
- Screen hanya memanggil Provider; Provider memanggil Repository/service; Repository mengakses sumber data. Jangan melewati layer.
- Nama paket/library untuk implementasi Provider dan routing belum ditetapkan. Konfirmasi sebelum menambah atau mengganti dependency.

## 6. Rahasia dan Konfigurasi

- Dilarang menaruh API key, token, password, Supabase service-role key, kredensial, atau informasi rahasia di source code, file dokumentasi, log AI, tangkapan layar, atau repository GitHub.
- Jangan mengirim rahasia ke log, pesan error, analytics, atau output debug.
- Gunakan konfigurasi lokal/secret environment yang disediakan dan disetujui tim. Contoh konfigurasi hanya boleh berisi placeholder, bukan nilai aktif.
- API key penyedia tile (bila diperlukan) harus berasal dari konfigurasi environment, bukan source code, dan tidak boleh diunggah ke GitHub. Ikuti ketentuan penggunaan serta atribusi OpenStreetMap/tile provider.
- Periksa `.gitignore` dan status Git sebelum staging. Jangan melewati ignore dengan `git add -f` untuk file rahasia.

## 7. Supabase Auth, RLS, dan Storage

- Gunakan Supabase Auth untuk login/registrasi. Registrasi terbuka hanya bagi User; role tidak boleh dipilih atau diubah sendiri. Akun Admin dan wilayah tugasnya ditetapkan melalui mekanisme pengelolaan sistem.
- Role client hanya untuk menentukan navigasi/UX, bukan pengganti otorisasi server. Terapkan dan uji RLS pada setiap tabel; jangan mengandalkan filter UI untuk keamanan.
- User hanya boleh membaca laporan miliknya. Setelah dikirim, User tidak boleh mengubah status, mengubah, atau menghapus laporan. Admin hanya boleh membaca/mengelola laporan sesuai wilayah tugasnya dan tidak boleh menghapus laporan.
- User hanya boleh membaca tindak lanjut dari laporannya; Admin yang berwenang dapat membaca serta menambahkan tindak lanjut. Riwayat yang tersimpan tidak boleh diubah/dihapus langsung.
- Batasi notifikasi pada pemiliknya. Jangan menambahkan role atau akses lintas wilayah.
- Simpan foto profil, laporan, dan tindak lanjut pada Supabase Storage privat. Akses media wajib diautentikasi dan diotorisasi sesuai kepemilikan/wilayah; jangan membuat bucket atau URL publik.
- Detail kebijakan RLS, bucket, signed URL, dan mekanisme pemetaan wilayah yang belum diputuskan harus dikonfirmasi sebelum implementasi. Jangan memakai kredensial service-role di aplikasi client.

## 8. Validasi Form, State UI, dan Permission

- Terapkan aturan PRD: judul 5–100 karakter; kategori wajib; kronologi 20–1.000 karakter; minimal satu foto laporan JPG/JPEG/PNG maksimal 5 MB; catatan tindak lanjut maksimal 1.000 karakter; alasan penolakan wajib maksimal 500 karakter.
- Validasi email dan nomor telepon sesuai format; perubahan email memerlukan verifikasi.
- Koordinat laporan wajib valid: latitude -90 sampai 90, longitude -180 sampai 180, bukan kosong atau `0,0`. Foto dan koordinat harus tersedia sebelum laporan dapat dikirim.
- Jelaskan kebutuhan izin kamera/lokasi sebelum meminta izin. Jika izin lokasi ditolak atau GPS tidak tersedia, tampilkan informasi yang jelas dan blokir pengiriman sampai koordinat tersedia. Jangan menambahkan fallback lokasi manual tanpa persetujuan.
- Setiap pengambilan data harus memiliki state loading, hasil empty yang sesuai, dan error yang dapat dipahami. Tampilkan hasil berhasil/gagal untuk pengiriman; jangan menyamarkan error sebagai data kosong atau sukses.
- Jika koneksi gagal, tampilkan error dan jangan mengklaim laporan tersimpan. Perilaku retry/timeout yang belum ditetapkan PRD perlu dikonfirmasi.

## 9. Testing Wajib

- Sebelum menyelesaikan task kode, jalankan `dart format` untuk file Dart yang diubah, `flutter analyze`, dan test terkait (`flutter test` untuk cakupan yang relevan). Jalankan test tambahan untuk validasi, role/izin, state error, dan akses data sesuai perubahan.
- Jangan menyatakan test berhasil bila belum dijalankan. Laporkan test yang dilewati beserta alasannya.
- Gunakan `flutter_test` dan pola test yang sudah tersedia. Jangan menambah dependency testing tanpa kebutuhan dan persetujuan.
- Perubahan dokumentasi saja tidak memerlukan test aplikasi; tetap periksa ejaan, tautan relatif, konsistensi isi dengan PRD, dan status file.

## 10. Git dan Review

- `main` adalah branch integrasi. Kerjakan perubahan di branch terpisah dari `main`, misalnya `feature/<nama-singkat>`, `fix/<nama-singkat>`, `docs/<nama-singkat>`, atau `test/<nama-singkat>`.
- Gunakan commit message singkat dengan kategori konsisten: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`, atau `chore:` diikuti ringkasan tindakan, misalnya `docs: add architecture guide`.
- Tinjau `git status` dan diff sebelum staging/commit. Jangan commit file rahasia, cache/build output, atau file lokal.
- Dilarang melakukan force push atau menulis ulang riwayat branch bersama tanpa persetujuan eksplisit kelompok. Jangan menghapus branch/commit milik anggota lain.

## 11. AI Log Wajib

Setiap AI menyelesaikan task, membuat fitur, atau memperbaiki bug, tambahkan catatan pada file milik anggota yang mengerjakan task. Gunakan pemetaan berikut; jangan mencatat aktivitas satu anggota pada file anggota lain:

- Indra: `docs/ai-log/Indra.md`
- Nanda: `docs/ai-log/Nanda.md`
- Sunia: `docs/ai-log/Sunia.md`
- Wahyu: `docs/ai-log/Wahyu.md`
- Michale: `docs/ai-log/Michale.md`

Setiap catatan wajib berisi:

1. Tanggal dan ID Task.
2. Prompt asli yang diberikan kepada AI, dicatat apa adanya.
3. Ringkasan tindakan maksimal empat baris.
4. Daftar file yang dibuat atau diubah.
5. Bagian **Verifikasi Mahasiswa** yang dikosongkan untuk diisi sendiri setelah mahasiswa memeriksa hasil.

Jangan menebak anggota bila tidak diketahui; tanyakan file anggota yang harus diperbarui. Jangan pernah mengarang atau mencentang hasil verifikasi mahasiswa. Jika AI digunakan melalui browser atau tidak dapat mengubah file log, ingatkan anggota untuk mencatatnya secara manual sebelum commit.

## 12. Tanggung Jawab Anggota

Setiap anggota wajib membaca, memahami, dan memeriksa kode atau dokumen yang dihasilkan AI sebelum digunakan atau di-commit. Pastikan hasil sesuai PRD, pahami perubahan dan dampaknya, jalankan verifikasi yang relevan, dan isi sendiri bagian verifikasi mahasiswa pada AI log. AI tidak menggantikan review maupun tanggung jawab anggota tim.
