# Ide Produk: BHABIN RADAR

## Ringkasan

BHABIN RADAR (Bhabinkamtibmas Area Reporting & Detection Application) adalah aplikasi mobile untuk membantu masyarakat melaporkan kejadian di lingkungan sekitar kepada petugas Bhabinkamtibmas. Aplikasi mengumpulkan kronologi, foto, dan koordinat lokasi agar laporan terdokumentasi, lalu memungkinkan petugas memeriksa serta memperbarui perkembangannya.

## Masalah yang Ingin Diatasi

Pelaporan secara langsung atau melalui komunikasi sederhana berisiko membuat informasi kejadian tidak terdokumentasi dengan baik. Kronologi, bukti foto, dan lokasi kejadian juga dapat tidak tersampaikan secara lengkap. Masyarakat membutuhkan cara untuk mengirim laporan dan memantau perkembangannya, sementara petugas membutuhkan sarana untuk mengelola laporan secara terstruktur.

## Pengguna

- **User (masyarakat):** mendaftar dan login, membuat laporan, melihat riwayat serta detail laporannya sendiri, menerima pemberitahuan perkembangan, dan mengelola profil.
- **Admin (Bhabinkamtibmas):** login dengan akun yang ditetapkan pengelola sistem, meninjau laporan sesuai kewenangan, memverifikasi dan memperbarui status, mencatat tindak lanjut, serta melihat lokasi laporan.

Registrasi terbuka hanya untuk masyarakat. Pengguna tidak memilih role admin saat mendaftar.

## Solusi dan Nilai Utama

1. Formulir digital untuk judul, kategori, kronologi, dokumentasi foto dari kamera atau galeri, dan lokasi GPS.
2. Penyimpanan laporan dan riwayat tindak lanjut secara terstruktur.
3. Pengelolaan laporan oleh petugas melalui status Menunggu Verifikasi, Diverifikasi, Diproses, Selesai, atau Ditolak.
4. Tampilan peta untuk membantu petugas memahami persebaran lokasi kejadian.
5. Notifikasi perkembangan agar pelapor mengetahui perubahan penting pada laporannya.

## Alur Inti

Masyarakat login, mengisi dan meninjau laporan, lalu mengirimkannya. Sistem menyimpan laporan dengan status awal **Menunggu Verifikasi**. Admin memeriksa kronologi, foto, dan lokasi, kemudian memverifikasi, memperbarui status, serta menambahkan catatan tindak lanjut. Sistem memberi tahu user tentang perkembangan laporan.

## Cakupan dan Batasan

- Platform utama adalah aplikasi Android yang dikembangkan dengan Flutter dan Dart.
- Sistem hanya memiliki dua role: User dan Admin.
- Produk berfokus pada pelaporan kejadian dan tindak lanjut, bukan sistem penanganan darurat.
- GPS digunakan untuk mengambil lokasi kejadian saat membuat laporan; peta bukan sarana pelacakan pergerakan pengguna secara real-time.
- Ketersediaan peta dan notifikasi bergantung pada koneksi internet serta layanan terkait.

## Teknologi yang Disebut dalam Sumber

Flutter, Dart, Supabase Auth, Supabase PostgreSQL, Supabase Storage, Geolocator, Flutter Map, Image Picker, Firebase Cloud Messaging, dan REST API.

## Sumber

Disusun berdasarkan seluruh 15 halaman `docs/input/PRD_Bhabin Radar.pdf`. Dokumen sumber menjadi acuan utama; ringkasan ini tidak menambahkan fitur di luar kesepakatan yang tercantum di dalamnya.
