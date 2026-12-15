# AI Development Log

**Anggota:** Indra

## Catatan Aktivitas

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
