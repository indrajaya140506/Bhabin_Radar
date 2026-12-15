# AI Development Log

**Anggota:** Sunia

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

### Task: T04, T08, T13

- **Tanggal:** 2026-12-15
- **ID Task:** T04, T08, T13

### Prompt asli

```text
bantu saya mengerjakan task ini
T04, T08, T13	Autentikasi, riwayat/detail User, profil User
jangan melewati batas task, kerjakan hanya task itu saja karna hanya itu pembagian saja kemudian push ke github juga, jangan lupa commitnya juga
```

### Ringkasan tindakan (maksimal 4 baris)

1. Memverifikasi implementasi T04 yang sudah ada dan seluruh test terkait lulus tanpa mengubah modul task lain.
2. Mengimplementasikan T13 (repository profil bersama, provider, screen profil/edit/ubah password User, serta unit dan widget test).
3. Mengimplementasikan T08 (repository, provider, screen riwayat dan detail laporan User beserta signed URL media privat dan test isolasi pemilik).
4. Menjalankan `dart format`, `flutter analyze`, dan `flutter test` pada seluruh cakupan terkait.

### File dibuat atau diubah

- `lib/features/profile/data/profile_repository.dart`
- `lib/features/profile/presentation/providers/user_profile_provider.dart`
- `lib/features/profile/presentation/screens/user_profile_screen.dart`
- `lib/features/profile/presentation/screens/user_profile_edit_screen.dart`
- `lib/features/profile/presentation/screens/user_change_password_screen.dart`
- `lib/features/reports/data/user_report_repository.dart`
- `lib/features/reports/presentation/providers/user_report_provider.dart`
- `lib/features/reports/presentation/screens/report_history_screen.dart`
- `lib/features/reports/presentation/screens/user_report_detail_screen.dart`
- `test/features/profile/user_profile_test.dart`
- `test/features/reports/user_report_test.dart`
- `docs/ai-log/Sunia.md`

### Verifikasi Mahasiswa

Diisi sendiri oleh mahasiswa setelah memeriksa hasil. AI tidak mengisi atau mencentang bagian ini.
