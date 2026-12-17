# AI Development Log

**Anggota:** Indra

## Catatan Aktivitas

## Task: T02 - Menyiapkan fondasi aplikasi dan navigasi role

- **Tanggal:** 2026-12-15
- **ID Task:** T02
- **Penanggung jawab utama:** Nanda
- **Pelaksana implementasi:** Komang Indrajaya Darmawiguna (Indra)

### Prompt asli

```text
# IMPLEMENTASI T02 – BHABIN RADAR
Kita akan mengerjakan T02 – Menyiapkan Fondasi Aplikasi dan Navigasi Role pada project Flutter BHABIN RADAR.

## 1. KONTEKS PROJECT
Project: BHABIN RADAR
Repository: indrajaya140506/Bhabin_Radar
Framework: Flutter
Backend: Supabase
Arsitektur: Screen → Provider → Repository

Penanggung jawab utama berdasarkan docs/TASKS.md: Nanda.

Pelaksana implementasi pada pekerjaan ini: Komang Indrajaya Darmawiguna (Indra).

Catatan: Jangan mengubah penanggung jawab utama T02. Dokumentasikan kontribusi implementasi yang benar-benar dilakukan oleh Indra di AI Log Indra.

## 2. PEMERIKSAAN SEBELUM IMPLEMENTASI
Sebelum mengubah kode:

1. Baca AGENTS.md.
2. Baca docs/PRD.md.
3. Baca docs/ARCHITECTURE.md.
4. Baca docs/TASKS.md, khususnya T02, DK-01, dan DK-12.
5. Periksa struktur folder dan seluruh kode Flutter yang sudah ada.
6. Periksa dependency yang sudah terpasang.
7. Identifikasi file yang perlu dibuat atau diperbaiki.
Jangan menghapus atau mengganti implementasi yang sudah benar.

## 3. RUANG LINGKUP T02
Implementasikan fondasi aplikasi yang terdiri dari:

### A. App Shell

- Siapkan entry point aplikasi melalui lib/main.dart.
- Siapkan lib/app/app.dart.
- Atur konfigurasi aplikasi agar mudah dikembangkan.
- Gunakan pola arsitektur yang telah disepakati.

### B. Routing

- Gunakan GoRouter.
- Siapkan route Login.
- Siapkan route Registrasi.
- Siapkan route User.
- Siapkan route Admin.
- Siapkan mekanisme route guard berdasarkan status sesi dan role.
- Pastikan navigasi dapat diintegrasikan dengan autentikasi nyata dari T03/T04 nanti.
Gunakan kontrak sesi sementara yang jelas untuk pengujian. Jangan mengklaim autentikasi sudah terhubung ke Supabase.

### C. Navigasi User
Navigasi User wajib menyediakan:

1. Home
2. Laporan
3. Riwayat
4. Notifikasi
5. Profil

### D. Navigasi Admin
Navigasi Admin wajib menyediakan:

1. Dashboard
2. Data Laporan
3. Peta Lokasi
4. Notifikasi
5. Profil
Pastikan menu User dan Admin tidak tercampur.

### E. Theme Dasar
Siapkan theme dasar yang konsisten dan mudah dikembangkan.

Gunakan struktur theme terpusat agar perubahan warna dan komponen visual dapat dilakukan kemudian tanpa mengubah seluruh halaman.

Jangan melakukan redesign besar atau menambahkan fitur di luar PRD.

## 4. BATASAN ARSITEKTUR

- Gunakan Provider sebagai state management.
- Gunakan GoRouter sebagai routing.
- Screen hanya berinteraksi dengan Provider.
- Screen tidak boleh mengakses Supabase atau layanan data secara langsung.
- Pisahkan tanggung jawab UI, Provider, dan Repository.
- Route guard hanya untuk navigasi, bukan pengganti keamanan RLS/database.
- Jangan membuat registrasi Admin publik.
- Jangan mengerjakan implementasi T03 atau T04.
- Jangan membuat skema database, RLS, atau autentikasi Supabase palsu.
- Jangan mengubah aturan bisnis pada PRD.
- Jangan mengubah file milik task lain tanpa koordinasi.

## 5. STRUKTUR TARGET
Gunakan struktur berikut jika sesuai dengan kondisi project:

lib/
main.dart
app/
app.dart
routing/
app_router.dart
app_routes.dart
theme/
app_theme.dart
core/
features/

test/
app/
routing/

Sesuaikan dengan ARCHITECTURE.md dan struktur yang sudah tersedia.

## 6. PENGUJIAN WAJIB
Setelah implementasi:

1. Jalankan dart format.
2. Jalankan flutter analyze.
3. Jalankan flutter test.
4. Buat widget test navigasi User.
5. Buat widget test navigasi Admin.
6. Uji route sebelum sesi aktif.
7. Uji route setelah sesi aktif.
8. Uji agar menu User tidak muncul pada Admin.
9. Uji agar menu Admin tidak muncul pada User.
10. Periksa navigasi pada ukuran layar Android yang didukung.
Perbaiki error yang ditemukan dan laporkan hasil sebenarnya. Jangan mengklaim test berhasil jika belum dijalankan.

## 7. AI LOG DAN DOKUMENTASI
Perbarui file AI Log Indra yang sudah digunakan dalam project.

Catat:

- Tanggal pengerjaan.
- Task ID: T02.
- Penanggung jawab utama: Nanda.
- Pelaksana implementasi: Indra.
- Prompt asli yang digunakan.
- Ringkasan pekerjaan maksimal 4 baris.
- Daftar file yang dibuat atau diubah.
- Hasil pengujian.
Jangan mengisi bagian verifikasi mahasiswa sebelum Indra benar-benar memeriksa dan menguji hasil implementasi.

Jangan menulis kontribusi Nanda seolah-olah Nanda yang mengerjakan implementasi jika pekerjaan dilakukan oleh Indra.

Jangan mengubah pembagian tugas pada TASKS.md tanpa persetujuan kelompok.

## 8. LAPORAN AKHIR
Setelah selesai, berikan laporan:

1. Ringkasan implementasi T02.
2. Daftar file baru.
3. Daftar file yang diubah.
4. Hasil flutter analyze.
5. Hasil flutter test.
6. Hasil pemeriksaan acceptance criteria.
7. Kendala dan pekerjaan yang masih tertunda.
8. Konfirmasi bahwa implementasi tidak mengambil ruang lingkup T03/T04.
Kerjakan secara bertahap, pertahankan kode yang sudah ada, dan prioritaskan kesesuaian dengan PRD.md, ARCHITECTURE.md, serta TASKS.md.
```

### Ringkasan pekerjaan

1. Mengganti scaffold counter dengan app shell, theme terpusat, route Login/Registrasi, dan placeholder navigasi role.
2. Menambahkan route guard berbasis kontrak sesi in-memory yang hanya untuk testing; tidak ada autentikasi Supabase atau registrasi Admin.
3. Menambahkan Provider dan GoRouter; tidak menambah `supabase_flutter` karena integrasi T03/T04 di luar cakupan T02.
4. `dart format` bersih; `flutter analyze` tanpa isu; seluruh 9 test `flutter test` lulus; `git diff --check` tanpa temuan.

### File dibuat

- `lib/app/app.dart`
- `lib/app/navigation/role_navigation_shell.dart`
- `lib/app/routing/app_router.dart`
- `lib/app/routing/app_routes.dart`
- `lib/app/routing/session_provider.dart`
- `lib/app/screens/login_screen.dart`
- `lib/app/screens/navigation_placeholder_screen.dart`
- `lib/app/screens/register_screen.dart`
- `lib/app/theme/app_theme.dart`
- `test/app/routing/app_router_test.dart`

### File diubah

- `lib/main.dart`
- `pubspec.yaml`
- `pubspec.lock`
- `test/widget_test.dart`
- `docs/ai-log/Indra.md`

### Verifikasi Mahasiswa

## Task: T01 - Mencatat persetujuan dan menyelesaikan register DK

- **Tanggal:** 2026-12-15
- **ID Task:** T01

### Prompt asli

```text
Lanjutkan penyelesaian Task T01 Bhabin Radar.

KONTEKS:
Kelompok telah memberikan persetujuan terhadap proposal keputusan implementasi DK-01 sampai DK-13 yang sebelumnya disusun oleh Indra.

TUGAS:

1. Periksa seluruh DK-01 sampai DK-13 pada docs/TASKS.md.
2. Catat persetujuan kelompok berdasarkan keputusan yang benar-benar telah disetujui.
3. Jangan menganggap detail teknis yang belum ditentukan sebagai keputusan final.
4. Perbarui status DK sesuai hasil persetujuan.
5. Perbarui docs/PRD.md jika ada perubahan aturan produk yang disetujui.
6. Perbarui docs/ARCHITECTURE.md untuk keputusan teknis yang telah disetujui.
7. Pertahankan semua batasan PRD, terutama dua role User dan Admin.
8. Jangan menambahkan fitur di luar ruang lingkup Bhabin Radar.
9. Catat keputusan yang masih memerlukan detail lanjutan sebagai Deferred atau Terbuka, beserta dampak dan task yang terblokir.
10. Tambahkan catatan persetujuan kelompok yang memuat tanggal, keputusan, dan referensi dokumentasi. Jangan mengarang nama anggota atau bukti persetujuan.
11. Periksa kembali kontrak pembagian modul dan dependency task.
12. Periksa AI Log Indra. Pastikan kontribusi dan prompt tercatat dengan benar.
SETELAH ITU:

- Audit seluruh acceptance criteria T01.
- Jika semua kriteria terpenuhi, ubah status T01 menjadi Selesai.
- Jika masih ada kriteria yang belum terpenuhi, jangan memaksakan status Selesai.
- Jalankan pemeriksaan dokumentasi dan git diff --check.
- Jangan commit atau push dahulu.
Berikan laporan lengkap mengenai keputusan yang disahkan, perubahan PRD, perubahan ARCHITECTURE, perubahan TASKS, blocker yang tersisa, serta status akhir T01.
```

### Ringkasan tindakan

1. Mencatat persetujuan dasar DK-01 sampai DK-13 berdasarkan pernyataan pemohon, tanpa mengarang peserta atau bukti rapat.
2. Memperbarui PRD untuk batas lima foto, zona waktu Asia/Makassar, retry manual, dan penundaan kebijakan retensi.
3. Memperbarui ARCHITECTURE/TASKS untuk keputusan teknis, detail Deferred, blocker, dependency, dan kontrak modul; menandai T01 Selesai.
4. Menambahkan catatan aktivitas ini; tidak mengubah kode, dependency, atau melakukan commit/push.

### File dibuat atau diubah

- `docs/PRD.md`
- `docs/ARCHITECTURE.md`
- `docs/TASKS.md`
- `docs/ai-log/Indra.md`

### Verifikasi Mahasiswa

## Task: T01 - Audit akhir register keputusan

- **Tanggal:** 2026-12-15
- **ID Task:** T01

### Prompt asli

```text
Lakukan audit akhir Task T01 pada project Bhabin Radar.

Gunakan dokumen:

- `docs/TASKS.md`
- `docs/PRD.md`
- `docs/ARCHITECTURE.md`
- `AGENTS.md`
Konteks:
Proposal DK-01 sampai DK-13 sudah disusun lengkap, termasuk kesesuaian PRD/ARCHITECTURE, dampak aturan produk, konflik, dan tindak lanjut.

Tugas:

1. Audit seluruh acceptance criteria T01.
2. Pastikan seluruh DK-01 sampai DK-13 tercatat dan konsisten.
3. Pastikan proposal tidak dianggap sebagai keputusan yang sudah disetujui.
4. Pastikan keputusan yang belum disepakati tetap berstatus terbuka.
5. Pastikan blocker untuk task yang bergantung pada DK tetap tercatat.
6. Periksa AI Log Indra dan pastikan kontribusi serta prompt tercatat dengan benar.
7. Periksa branch dan perubahan Git tanpa melakukan commit atau push.
8. Jangan mengubah PRD, ARCHITECTURE, kode, atau status keputusan secara sepihak.
Berikan laporan:

- Acceptance criteria yang terpenuhi.
- Acceptance criteria yang belum terpenuhi.
- File yang berubah.
- Hasil pemeriksaan dokumentasi.
- Status Git dan branch.
- Apakah T01 layak dinyatakan selesai atau masih terblokir.
Jangan mengarang persetujuan kelompok dan jangan menandai T01 selesai jika acceptance criteria belum terpenuhi.
```

### Ringkasan tindakan

1. Memeriksa acceptance criteria T01, Register DK-01 sampai DK-13, proposal, blocker, dan kontrak modul terhadap dokumen sumber.
2. Memastikan prompt/kontribusi T01 tercatat di AI Log dan status DK tetap belum ditetapkan.
3. Mengonfirmasi branch serta diff tanpa melakukan commit atau push; T01 masih menunggu persetujuan kelompok.
4. Tidak mengubah PRD, ARCHITECTURE, kode, TASKS, atau status keputusan.

### File dibuat atau diubah

- `docs/ai-log/Indra.md`

### Verifikasi Mahasiswa

## Task: T01 - Menelaah proposal keputusan DK-01 sampai DK-13

- **Tanggal:** 2026-12-15
- **ID Task:** T01

### Prompt asli

```text
Saya sedang menyelesaikan T01 pada proyek Bhabin Radar.

Periksa dokumen:

- docs/TASKS.md
- docs/PRD.md
- docs/ARCHITECTURE.md
- AGENTS.md
Saya ingin menyiapkan penyelesaian T01 berdasarkan Register Keputusan DK-01 sampai DK-13.

Gunakan usulan keputusan berikut sebagai PROPOSAL, bukan keputusan kelompok yang sudah disahkan:

DK-01:
Provider, GoRouter, supabase_flutter, arsitektur Screen–Provider–Repository.

DK-02:
Pemetaan wilayah Admin menggunakan region_id dan batas wilayah berbentuk poligon. Akses tetap dibatasi melalui database.

DK-03:
flutter_map dan OpenStreetMap. Provider tile harus memenuhi ketentuan penggunaan dan atribusi.

DK-04:
RLS aktif, private Storage bucket, signed URL, dan otorisasi berdasarkan kepemilikan serta wilayah.

DK-05:
Maksimal 5 foto, minimal 1 foto wajib, JPG/JPEG/PNG maksimal 5 MB per foto. Usulkan tabel report_photos dan alur penanganan upload parsial.

DK-06:
Format BR-YYYYMMDD-XXXX, counter harian yang aman terhadap request bersamaan, zona waktu Asia/Makassar.

DK-07:
Supabase Notifications sebagai penyimpanan notifikasi dan FCM sebagai push notification melalui server.

DK-08:
Timeout, retry manual, validasi GPS, penanganan error, dan pencegahan laporan ganda.

DK-09:
Verifikasi email menggunakan Supabase Auth.

DK-10:
Perubahan password melalui Supabase Auth dan terpisah dari Edit Profil.

DK-11:
Tidak ada fitur hapus laporan oleh User maupun Admin. Penghapusan permanen hanya melalui mekanisme pengelolaan khusus. Retensi lanjutan tidak masuk implementasi UAS.

DK-12:
Environment configuration, .env.example, .env masuk .gitignore, tidak ada Service Role Key di aplikasi Flutter.

DK-13:
Admin dibuat melalui mekanisme aman, tidak ada registrasi Admin publik, setiap Admin memiliki wilayah tugas.

Tugas kamu:

1. Cocokkan setiap proposal dengan isi PRD dan ARCHITECTURE.
2. Tandai bagian yang memerlukan perubahan aturan produk.
3. Jangan menganggap proposal sebagai persetujuan kelompok.
4. Jangan mengubah status DK menjadi Disepakati.
5. Jangan mengubah PRD atau ARCHITECTURE sebelum persetujuan kelompok tercatat.
6. Buat bagian Proposal Keputusan untuk dibahas kelompok jika diperlukan.
7. Pertahankan semua blocker dan dependency.
8. Jangan menambahkan dependency aplikasi.
9. Jangan mengubah kode aplikasi.
Setelah selesai, laporkan proposal yang cocok, konflik dengan dokumen saat ini, dan keputusan yang masih membutuhkan persetujuan.

PENTING: Jangan menandai T01 selesai sebelum seluruh acceptance criteria terpenuhi.
```

### Ringkasan tindakan

1. Membandingkan 13 proposal dengan PRD, ARCHITECTURE, AGENTS, dan aturan repository terkait.
2. Menambahkan bagian proposal di TASKS tanpa mengubah status DK atau menghapus blocker.
3. Menandai perubahan aturan produk, keputusan teknis terbuka, serta isu `.env.example` yang ikut ter-ignore.
4. Membiarkan T01 berlangsung; tidak mengubah PRD/ARCHITECTURE, kode, atau dependency aplikasi.

### File dibuat atau diubah

- `docs/TASKS.md`
- `docs/ai-log/Indra.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T01 - Menyepakati keputusan implementasi yang masih terbuka

- **Tanggal:** 2026-12-15
- **ID Task:** T01

### Prompt asli

```text
Saya sedang mengerjakan T01 - Menyepakati keputusan implementasi yang masih terbuka pada proyek Bhabin Radar.

Tolong periksa:

- `docs/PRD.md`
- `docs/ARCHITECTURE.md`
- `docs/TASKS.md`
Tugas kamu:

1. Identifikasi seluruh keputusan implementasi yang masih terbuka berdasarkan PRD dan ARCHITECTURE.
2. Periksa bagian isu yang perlu dibahas bersama di TASKS.md.
3. Buat Register Keputusan (DK) di TASKS.md dengan kolom:

- ID DK
- Topik keputusan
- Status
- Ringkasan isu
- Task terdampak
- Dokumen sumber tujuan
- Catatan pembahasan atau persetujuan kelompok.
4. Pertahankan seluruh isu yang belum disepakati.
5. Jangan menentukan keputusan teknis sendiri.
6. Jangan mengubah fitur, aturan bisnis, PRD, atau ARCHITECTURE.
7. Jangan menambahkan dependency aplikasi.
8. Buat daftar kontrak awal pembagian modul agar pekerjaan anggota tidak saling bertabrakan.
Pastikan perubahan hanya pada bagian dokumentasi yang diperlukan. Laporkan daftar DK yang dibuat dan isu yang masih menjadi blocker.

PENTING: Jangan menandai T01 selesai sebelum seluruh acceptance criteria terpenuhi.
```

### Ringkasan tindakan

1. Menelaah PRD, ARCHITECTURE, dan TASKS untuk menginventarisasi keputusan implementasi yang belum ditetapkan.
2. Menyusun Register Keputusan DK-01 sampai DK-13 dengan seluruh kolom yang diminta, task terdampak, dan dokumen sumber tujuan.
3. Menetapkan kontrak awal kepemilikan/pemakaian modul agar model dan repository bersama tidak dikerjakan bersamaan.
4. Membiarkan keputusan belum disepakati sebagai blocker; T01 tetap berlangsung dan PRD/ARCHITECTURE tidak diubah.

### File dibuat atau diubah

- `docs/TASKS.md`
- `docs/ai-log/Indra.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: Penyempurnaan register keputusan teknis pada docs/TASKS.md

- **Tanggal:** 2026-12-15
- **ID Task:** Penyusunan dokumen pembagian tugas

### Prompt asli

```text
Pertahankan bagian "Isu yang perlu dibahas bersama" pada docs/TASKS.md.

Saya ingin memastikan semua isu tersebut menjadi catatan keputusan teknis yang harus diselesaikan sebelum task implementasi terkait dimulai.

Ketentuan:

1. Jangan memilih solusi teknis secara sepihak.
2. Jangan menghapus isu yang belum disepakati.
3. Tandai task yang memiliki ketergantungan pada keputusan tersebut.
4. Pastikan anggota tidak mengimplementasikan keputusan yang belum disetujui kelompok.
5. Setelah keputusan disepakati, dokumentasikan pada PRD.md atau ARCHITECTURE.md sesuai konteksnya.
Jangan mengubah dokumen lain dan jangan mulai coding.
```

### Permintaan pencatatan log

```text
kamu yg catat masukan di ai log indra
```

### Ringkasan tindakan

1. Mempertahankan bagian isu dan mengubahnya menjadi register 12 keputusan teknis yang belum disepakati.
2. Menandai task implementasi yang bergantung pada tiap keputusan dan menetapkan gate agar tidak mulai sebelum persetujuan kelompok.
3. Mencatat bahwa keputusan yang disepakati harus didokumentasikan di PRD dan/atau ARCHITECTURE sesuai konteks.
4. Tidak memilih solusi teknis, mengubah dokumen selain TASKS dan AI Log, atau memulai coding.

### File dibuat atau diubah

- `docs/TASKS.md`
- `docs/ai-log/Indra.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: Penyusunan dokumen pembagian tugas

- **Tanggal:** 2026-12-15
- **ID Task:** Penyusunan dokumen pembagian tugas

### Prompt asli

```text
Sekarang kita masuk ke tahap penyusunan pembagian pekerjaan tim BHABIN RADAR.

Baca dan pahami:

- docs/PRD.md
- docs/ARCHITECTURE.md
- AGENTS.md
Buat dokumen docs/TASKS.md sebagai rencana pembagian pekerjaan untuk lima anggota kelompok:

1. Komang Indrajaya Darmawiguna (Indra)
2. Nanda
3. Sunia
4. Wahyu
5. Michale
Ketentuan:

1. Pecah pengembangan aplikasi menjadi task dengan ID berurutan T01, T02, T03, dan seterusnya.
2. Setiap task harus memiliki:

- ID dan nama task.
- Deskripsi pekerjaan.
- Penanggung jawab.
- Output yang diharapkan.
- File atau modul yang kemungkinan dikerjakan.
- Dependency atau task yang harus selesai terlebih dahulu.
- Acceptance criteria.
- Test criteria.
3. Bagikan pekerjaan secara adil dan realistis kepada lima anggota.
4. Hindari pembagian yang menyebabkan dua anggota mengubah file yang sama secara bersamaan.
5. Gunakan arsitektur Screen–Provider–Repository sesuai docs/ARCHITECTURE.md.
6. Pastikan seluruh fitur pada PRD terakomodasi.
7. Pastikan target minimal 15 halaman fungsional UAS terpetakan ke task, tanpa membuat fitur di luar PRD.
8. Tentukan urutan pengerjaan berdasarkan dependency.
9. Tentukan task integrasi dan testing bersama.
10. Setiap task hanya memiliki satu penanggung jawab utama, tetapi anggota lain boleh membantu.
PENTING:

- Jangan mengubah PRD atau ARCHITECTURE.md.
- Jangan mulai menulis source code.
- Jangan membuat pembagian tugas berdasarkan tebakan fitur.
- Jika terdapat ketidakjelasan, tandai untuk dibahas bersama kelompok.
- Pastikan pembagian tugas dapat diikuti oleh lima anggota.
- Jangan commit atau push.
Setelah selesai, tampilkan ringkasan pembagian task per anggota dan total jumlah task agar dapat kami tinjau bersama sebelum disepakati.
```

### Ringkasan tindakan

1. Menelaah PRD, arsitektur, dan pedoman AGENTS sebagai sumber rencana kerja.
2. Menyusun 15 task berurutan dengan dependency, penanggung jawab tunggal, dan pembatasan kepemilikan file.
3. Memetakan 20 halaman fungsional yang telah ditetapkan arsitektur, tanpa menambahkan fitur di luar PRD.
4. Menandai keputusan teknis yang belum disepakati untuk dibahas kelompok; tidak mengubah source code, PRD, atau arsitektur.

### File dibuat atau diubah

- `docs/TASKS.md`
- `docs/ai-log/Indra.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: BHABIN-RADAR-20261215-ARCH-DOCS-001

- **Tanggal:** 2026-12-15
- **ID Task:** BHABIN-RADAR-20261215-ARCH-DOCS-001 (ID lokal)

### Prompt asli

```text
Saya ingin melanjutkan pengembangan proyek BHABIN RADAR dengan membuat dua dokumen pedoman utama, yaitu AGENTS.md dan docs/ARCHITECTURE.md.

Gunakan docs/PRD.md sebagai sumber utama. Baca seluruh isinya terlebih dahulu dan periksa struktur proyek Flutter yang sudah ada.

**A. Buat AGENTS.md di root proyek**

Dokumen ini harus menjadi pedoman wajib bagi seluruh anggota tim yang menggunakan AI Agent maupun mengembangkan aplikasi secara manual.

Isi AGENTS.md harus mencakup:

1. Identitas dan tujuan proyek BHABIN RADAR.
2. Teknologi yang digunakan: Flutter, Dart, Supabase, PostgreSQL, dan layanan pendukung sesuai PRD.
3. Aturan wajib mengikuti docs/PRD.md dan docs/ARCHITECTURE.md.
4. Standar penulisan kode dan penamaan file.
5. Pola arsitektur Screen–Provider–Repository.
6. Larangan menaruh API key, token, password, dan informasi rahasia di source code atau GitHub.
7. Aturan penggunaan Supabase Auth, RLS, dan Storage.
8. Aturan validasi form, loading, empty state, error state, dan penanganan permission.
9. Aturan testing sebelum menyelesaikan tugas.
10. Aturan Git: branch, commit message, dan larangan force push tanpa persetujuan.
11. AI tidak boleh mengubah fitur atau keputusan yang sudah disepakati dalam PRD tanpa persetujuan kelompok.
12. Setiap anggota wajib memahami dan memeriksa kode yang dihasilkan AI sebelum digunakan.
**Aturan AI Log wajib:**

Setiap kali AI menyelesaikan task, membuat fitur, atau memperbaiki bug, AI wajib menambahkan catatan ke file anggota yang bersangkutan:

- docs/ai-log/Indra.md
- docs/ai-log/Nanda.md
- docs/ai-log/Sunia.md
- docs/ai-log/Wahyu.md
- docs/ai-log/Michale.md
Format setiap catatan:

- Tanggal dan ID Task.
- Prompt asli yang diberikan kepada AI.
- Ringkasan tindakan maksimal 4 baris.
- Daftar file yang dibuat atau diubah.
- Bagian verifikasi mahasiswa yang harus diisi sendiri setelah melakukan pemeriksaan.
Jangan mengarang hasil verifikasi mahasiswa. Jika AI digunakan melalui browser atau tidak dapat mengubah file log, ingatkan anggota untuk mencatatnya secara manual sebelum commit.

**B. Buat docs/ARCHITECTURE.md**

Dokumen arsitektur harus menjelaskan:

1. Gambaran umum arsitektur aplikasi.
2. Arsitektur Screen–Provider–Repository.
3. Struktur folder Flutter yang disarankan berdasarkan proyek yang sudah ada.
4. Tanggung jawab setiap layer.
5. Alur komunikasi Screen → Provider → Repository → Supabase.
6. Arsitektur autentikasi dan pembagian role User dan Admin.
7. Alur pengiriman laporan, upload foto, dan pengambilan koordinat GPS.
8. Alur verifikasi dan tindak lanjut laporan oleh Admin.
9. Struktur navigasi masing-masing role.
10. Integrasi Supabase Auth, Database, Storage, FCM, GPS, dan peta sesuai PRD.
11. Penjelasan tabel profiles, reports, report_updates, dan notifications.
12. Keamanan data, RLS, dan akses media privat.
13. Penanganan loading, error, empty state, dan koneksi internet.
14. Strategi testing.
**Ketentuan penting:**

- Jangan mengubah isi docs/PRD.md.
- Jangan menambahkan fitur baru di luar kesepakatan PRD.
- Jangan membuat role Admin tambahan atau role lain.
- Jangan mulai mengimplementasikan fitur aplikasi.
- Jangan menghapus atau menimpa file proyek yang sudah ada.
- Periksa struktur folder sebelum membuat file.
- Pastikan arsitektur mendukung kebutuhan minimal 15 halaman fungsional sesuai ketentuan UAS, tanpa mengarang fitur yang tidak ada dalam PRD.
- Jika ada keputusan teknis yang belum dijelaskan PRD, tandai sebagai hal yang perlu dikonfirmasi, jangan memutuskan sendiri.
Setelah selesai, tampilkan ringkasan kedua dokumen dan daftar file yang dibuat atau diubah. Jangan melakukan commit atau push GitHub terlebih dahulu
```

### Ringkasan tindakan

- Membaca seluruh `docs/PRD.md` dan memeriksa struktur project Flutter serta dependency yang tersedia.
- Membuat pedoman wajib `AGENTS.md` untuk kode, keamanan, testing, Git, review manual, dan AI log.
- Membuat `docs/ARCHITECTURE.md` dengan pola Screen–Provider–Repository, pemetaan 20 halaman dari PRD, alur integrasi, keamanan, dan keputusan teknis yang perlu dikonfirmasi.
- Tidak mengubah PRD atau kode aplikasi; tidak melakukan commit/push.

### File dibuat atau diubah

- `AGENTS.md`
- `docs/ARCHITECTURE.md`
- `docs/ai-log/Indra.md`

### Verifikasi Mahasiswa

- [ ] Saya sudah membaca dan memahami dokumen serta batasan yang dihasilkan AI.
- [ ] Saya sudah memeriksa kesesuaian isi dengan PRD dan keputusan kelompok.
- [ ] Catatan/temuan verifikasi saya: ______________________________________

## Task: BHABIN-RADAR-20261215-AILOG-TEMPLATES-001

- **Tanggal:** 2026-12-15
- **ID Task:** BHABIN-RADAR-20261215-AILOG-TEMPLATES-001 (ID lokal)

### Prompt asli

```text
Periksa folder docs/ai-log/ pada proyek BHABIN RADAR.

Saat ini baru terdapat Indra.md. Saya ingin kelima file AI Log tersedia sejak awal untuk seluruh anggota kelompok.

Buat file berikut:

1. Indra.md
2. Nanda.md
3. Sunia.md
4. Wahyu.md
5. Michale.md
Ketentuan:

- Jangan menghapus atau menimpa catatan yang sudah ada di Indra.md.
- Jika file anggota lain belum ada, buat file tersebut.
- Gunakan format dan struktur template yang konsisten pada kelima file.
- Setiap file memiliki judul AI Development Log dan identitas nama anggota.
- Sediakan bagian pencatatan tanggal, ID Task, prompt asli, ringkasan tindakan maksimal 4 baris, daftar file yang diubah, dan verifikasi mahasiswa.
- Jangan mengisi aktivitas pengerjaan yang belum dilakukan.
- Jangan mengarang prompt atau hasil verifikasi.
- Pastikan aturan AI Log di AGENTS.md mengarahkan setiap anggota mencatat aktivitas pada file masing-masing.
Setelah selesai, tampilkan daftar kelima file dan konfirmasi bahwa catatan Indra.md yang sudah ada tetap dipertahankan. Jangan commit atau push.
```

### Ringkasan tindakan

- Memeriksa folder AI Log dan mengonfirmasi catatan Indra sudah ada, sedangkan empat file anggota lain belum tersedia.
- Mempertahankan catatan Indra sebelumnya, menambahkan entri task ini, dan menyediakan template kosong untuk catatan berikutnya.
- Membuat template awal untuk Nanda, Sunia, Wahyu, dan Michale serta memperjelas pemetaan file anggota di `AGENTS.md`.
- Tidak melakukan commit atau push.

### File dibuat atau diubah

- `AGENTS.md`
- `docs/ai-log/Indra.md`
- `docs/ai-log/Nanda.md`
- `docs/ai-log/Sunia.md`
- `docs/ai-log/Wahyu.md`
- `docs/ai-log/Michale.md`

### Verifikasi Mahasiswa

- [ ] Saya sudah memeriksa bahwa catatan AI Log sebelumnya tetap utuh.
- [ ] Saya sudah memeriksa template dan pemetaan file anggota.
- [ ] Catatan/temuan verifikasi saya: ______________________________________

---

### Task: T06

- **Tanggal:** 2026-12-17
- **ID Task:** T06

### Prompt asli

```text
Lanjutkan implementasi T06 secara bertahap dengan ketentuan berikut.

**1. Tetap kerjakan bagian frontend dan business logic:**
- Report Form Screen.
- Report Review Screen.
- Model `report.dart` dan `report_update.dart` sesuai kontrak yang sudah tersedia.
- Validator judul, kategori, kronologi, foto, dan GPS.
- Report Provider dengan state Initial, Loading, Success, dan Error.
- Integrasi service kamera dan GPS dari T07.
- Unit test validator.
- Provider test.
- Widget test form dan review.

**2. Untuk backend submission:**
Jangan membuat asumsi atau workaround terhadap kontrak yang bertentangan.

- Jangan mengubah migration T03.
- Jangan mengubah RLS atau Storage policy.
- Jangan membuat bucket baru.
- Jangan mengarang format path foto.
- Jangan membuat nomor laporan sendiri.
- Jangan mengimplementasikan upload atau insert report sungguhan sebelum kontrak disepakati.

Buat interface atau abstraksi repository jika memang diperlukan agar Provider dapat diuji menggunakan mock/fake repository.

**3. Catat blocker secara resmi:**
Dokumentasikan konflik `image_url` wajib dengan policy upload yang mengharuskan report sudah tersedia, keputusan banyak foto, format bucket/path, urutan upload, rollback upload parsial, serta mekanisme counter nomor laporan.

Tandai integrasi backend T06 sebagai BLOCKED, bukan COMPLETED.

**4. Jaga kompatibilitas:**
Pastikan implementasi tidak merusak pekerjaan T02, T03, T04, T07, maupun T08–T13, terutama Report History dan Report Detail.

**5. Testing dan dokumentasi:**
Jalankan flutter analyze dan flutter test. Dokumentasikan seluruh hasil dan test yang belum dapat dijalankan.

Jangan mengklaim T06 selesai sepenuhnya sebelum backend submission berhasil diintegrasikan dan diverifikasi.

Mulai implementasi bagian yang tidak terblokir sekarang. Jangan menunggu konfirmasi kelompok untuk pekerjaan form, validasi, dan testing.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Menambahkan model laporan sesuai kolom migration T03 yang tersedia dan repository abstraction yang secara eksplisit menolak submit selama kontrak backend belum disepakati.
2. Membuat form/review User dengan validasi, pratinjau foto, penjelasan sebelum permission kamera/lokasi, serta integrasi service T07.
3. Menghubungkan halaman form pada navigasi User dan menambahkan unit, Provider, widget, serta route test.
4. Mendokumentasikan blocker; tidak mengubah migration, RLS, Storage policy, bucket, upload, atau insert backend.

### File dibuat atau diubah

- `docs/TASKS.md`
- `docs/ai-log/Indra.md`
- `lib/app/routing/app_router.dart`
- `lib/features/reports/data/report_submission_repository.dart`
- `lib/features/reports/models/report.dart`
- `lib/features/reports/models/report_update.dart`
- `lib/features/reports/presentation/providers/report_provider.dart`
- `lib/features/reports/presentation/screens/report_form_screen.dart`
- `lib/features/reports/presentation/screens/report_review_screen.dart`
- `lib/features/reports/presentation/validators/report_form_validator.dart`
- `test/app/routing/app_router_test.dart`
- `test/features/reports/report_submission_test.dart`

### Verifikasi AI

- `dart format` pada file Dart yang diubah: selesai.
- `flutter analyze`: lulus tanpa issue.
- Test fokus T06 dan routing: 23 test lulus.
- Full `flutter test --reporter json`: satu test di luar file T06 gagal, `UserDashboardScreen renders without overflow on compact Android viewports`, karena timeout/rendering exceptions dan assertion lebar trailing `ListTile`; test lainnya lulus. Integration test backend T06 tidak dijalankan karena backend submission masih BLOCKED.

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

## Task: T12 - Membangun Notifikasi Dalam Aplikasi dan Integrasi Push (FCM)

- **Tanggal:** 2026-12-17
- **ID Task:** T12
- **Penanggung jawab utama:** Indra

### Prompt asli

```text
Saya bertanggung jawab mengerjakan **T12 – Membangun Notifikasi Dalam Aplikasi dan Integrasi Push (FCM)** pada proyek Bhabin Radar.

Tolong implementasikan fitur T12 sesuai arsitektur dan struktur kode yang sudah ada di repository.

Fitur yang harus dibuat:

1. Halaman notifikasi untuk User dan Admin.
2. Model notifikasi `app_notification.dart`.
3. Notification Repository untuk mengambil dan mengelola notifikasi.
4. Notification Provider untuk mengatur loading, data, empty, dan error state.
5. Notification Service untuk integrasi Firebase Cloud Messaging (FCM).
6. Notifikasi User ketika laporan berhasil dikirim dan ketika status berubah menjadi Diverifikasi, Diproses, Selesai, atau Ditolak.
7. Notifikasi Admin ketika ada laporan baru di wilayah tugasnya.
8. Fitur menandai notifikasi sebagai sudah dibaca.
9. Unit test, Provider test, dan Widget test.
**Ketentuan penting:**

- Ikuti arsitektur Screen–Provider–Repository yang sudah digunakan.
- Gunakan Supabase dan Firebase sesuai konfigurasi proyek.
- User dan Admin hanya boleh mengakses notifikasi miliknya sendiri.
- Pisahkan notifikasi dalam aplikasi dengan push notification FCM.
- Kegagalan FCM tidak boleh memengaruhi keberhasilan transaksi laporan.
- Jangan mengubah pekerjaan anggota lain atau mengambil alih task T03, T04, T06, T10, dan T02.
- Jangan mengarang skema database, RLS, atau konfigurasi FCM yang belum disepakati.
- Jika ada dependency atau keputusan teknis yang belum tersedia, tandai sebagai BLOCKED dan kerjakan bagian yang bisa diselesaikan terlebih dahulu.
Sebelum coding, periksa dokumentasi dan struktur proyek terlebih dahulu. Setelah selesai, jalankan `flutter analyze` dan `flutter test`, perbaiki error, lalu laporkan file yang dibuat, fitur yang berhasil, hasil pengujian, dan pekerjaan yang masih BLOCKED.

Jangan melakukan commit atau push otomatis.
```

### Persetujuan teknis lanjutan (2026-12-17)

- Notifikasi in-app dibuat atomik oleh trigger database; FCM dikirim asynchronous oleh server/Edge Function. Kegagalan push tidak membatalkan laporan atau menghapus baris notifikasi.
- T03/Wahyu memiliki trigger, RLS, dan penyimpanan token; T06/Indra dan T10/Michale menyediakan event masing-masing; T02/Nanda mendaftarkan route. T12 hanya mengerjakan client dan modul yang menjadi tanggung jawabnya.
- Client menggunakan `firebase_core` 4.x dan `firebase_messaging` 16.x dengan registration token. Konfigurasi client lokal/tidak di-commit; kredensial pengirim hanya di server. Migrasi FID dibahas terpisah.

### Ringkasan tindakan (maksimal 4 baris)

1. Menyelesaikan model, repository, Provider, layar notifikasi User/Admin, serta test unit/Provider/widget yang tidak memerlukan backend.
2. Menambahkan `NotificationService` untuk izin, registration token/refresh, foreground/background message, dan membuka notifikasi; memakai Firebase Core 4.x dan Messaging 16.x.
3. Mencatat persetujuan DK-07, setup Firebase lokal, serta pembagian pemilik di ARCHITECTURE dan TASKS; konfigurasi aktif tetap tidak di-commit.
4. Membiarkan trigger/RLS/token server, event T06/T10, dan route T02 kepada pemiliknya; integrasi end-to-end masih BLOCKED.

### File dibuat atau diubah

- `lib/features/notifications/models/app_notification.dart`
- `lib/features/notifications/data/notification_repository.dart`
- `lib/features/notifications/presentation/providers/notification_provider.dart`
- `lib/features/notifications/presentation/screens/notification_list_screen.dart`
- `lib/features/notifications/presentation/screens/user_notifications_screen.dart`
- `lib/features/notifications/presentation/screens/admin_notifications_screen.dart`
- `lib/core/services/notification_service.dart`
- `test/features/notifications/notification_features_test.dart`
- `pubspec.yaml`
- `pubspec.lock`
- `.gitignore`
- `docs/ARCHITECTURE.md`
- `docs/TASKS.md`
- `docs/ai-log/Indra.md`

### Verifikasi AI

- `dart format` pada 8 file Dart: selesai; file service baru diformat, file T12 lainnya tidak berubah format.
- `flutter pub get --offline`: berhasil; dependency terkunci pada `firebase_core` 4.0.0 dan `firebase_messaging` 16.0.0 sesuai kontrak registration token.
- `dart analyze lib/core/services/notification_service.dart`: lulus tanpa issue.
- Test fokus notifikasi: 9 test lulus.
- `flutter analyze --no-pub`: tidak ada error/warning, tetapi berakhir dengan 35 info deprecation untuk `package:flutter/material.dart` di seluruh workspace.
- `flutter test --no-pub`: 114 lulus, 1 gagal pada test dashboard `UserDashboardScreen renders without overflow on compact Android viewports` (timeout `pumpAndSettle`/exception rendering); kegagalan di luar cakupan T12.
- Build APK Android tidak dijalankan setelah izin perintah ditolak; pengujian FCM di perangkat tetap BLOCKED karena konfigurasi Firebase lokal dan kontrak token server belum tersedia.

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.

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
