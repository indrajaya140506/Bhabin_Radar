# AI Development Log

**Anggota:** Wahyu

### Task: T03

- **Tanggal:** 2026-12-15
- **ID Task:** T03

### Prompt asli

```text
baca dulu TO 3 di TASKS.md
```

Kemudian prompt lanjutan:

```text
kerjakan TO 3, tanpa menggunakan terminal, jika ada perintah terminal, biarkan saya eksekusi manual.
```

### Ringkasan tindakan (maksimal 4 baris)

1. Membaca gate keputusan T03, PRD, dan ARCHITECTURE untuk memastikan batas deferred tidak dilanggar.
2. Membuat migrasi PostgreSQL/Supabase untuk profil, laporan, tindak lanjut, notifikasi, counter nomor harian, RLS, dan Storage privat.
3. Menambahkan penanda status implementasi awal pada TASKS dan menjaga detail wilayah/signed URL tetap sebagai deferred.
4. Mencatat laporan hasil pengujian manual yang disampaikan mahasiswa.

### File dibuat atau diubah

- `supabase/migrations/202612150001_t03_core_schema.sql`
- `docs/TASKS.md`
- `docs/ai-log/Wahyu.md`

### Laporan hasil pengujian manual dari mahasiswa

- **Tanggal:** 2026-12-15
- Mahasiswa melaporkan pengujian berhasil.
- Akun User belum dapat diubah menjadi Admin karena `region_id`/wilayah pengujian belum tersedia; provisioning Admin masih memerlukan mekanisme yang sesuai.

### Verifikasi Mahasiswa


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
