# Database Website Sekolah — SMA Nusantara Cendekia

Skema database relasional lengkap **MySQL 8.0+ / MariaDB 10.6+** (`InnoDB`, `utf8mb4`) yang dirancang sinkron 100% dengan frontend website sekolah **SMA Nusantara Cendekia**.

## Daftar File

| File | Fungsi |
| --- | --- |
| `01_schema.sql` | Membuat database `sma_nusantara_cendekia`, **26 tabel**, foreign keys, indeks, `FULLTEXT` search, constraint, dan **4 views**. |
| `02_seed.sql` | Data awal realistis yang selaras dengan konten di `index.html` & `app.js`. |
| `03_queries.sql` | Kumpulan query siap pakai (termasuk contoh transaksi PPDB) untuk backend PHP/PDO atau Node.js. |

## Diagram Relasi Inti (ERD)

```mermaid
erDiagram
    ROLES ||--o{ USERS : assigns
    USERS ||--o{ ACTIVITY_LOGS : writes
    USERS ||--o| TEACHERS : links
    USERS ||--o| STUDENTS : links
    USERS ||--o{ NEWS : authors

    ACADEMIC_YEARS ||--o{ CLASSROOMS : contains
    ACADEMIC_YEARS ||--o{ ACADEMIC_CALENDAR : schedules
    ACADEMIC_YEARS ||--o{ PPDB_WAVES : opens

    PROGRAMS ||--o{ CLASSROOMS : categorizes
    PROGRAMS ||--o{ PPDB_APPLICANTS : chosen_in

    TEACHERS ||--o{ TEACHER_SUBJECTS : teaches
    SUBJECTS ||--o{ TEACHER_SUBJECTS : taught_by
    TEACHERS ||--o{ CLASSROOMS : homeroom_for

    CLASSROOMS ||--o{ STUDENTS : enrolls
    CLASSROOMS ||--o{ SCHEDULES : has
    SUBJECTS ||--o{ SCHEDULES : scheduled_in
    TEACHERS ||--o{ SCHEDULES : instructs

    NEWS_CATEGORIES ||--o{ NEWS : groups
    STUDENTS ||--o{ ACHIEVEMENTS : earns

    PPDB_WAVES ||--o{ PPDB_APPLICANTS : receives
    PPDB_APPLICANTS ||--o{ PPDB_DOCUMENTS : uploads
    PPDB_APPLICANTS ||--o{ PPDB_STATUS_LOGS : tracks
```

## Modul Tabel (26 Tabel + 4 Views)

1. **Profil Sekolah:** `school_settings`
2. **Auth & RBAC:** `roles`, `users`, `activity_logs`
3. **Akademik Inti:** `academic_years`, `programs`, `teachers`, `subjects`, `teacher_subjects`, `classrooms`, `students`, `schedules`, `academic_calendar`
4. **CMS Website:** `facilities`, `achievements`, `news_categories`, `news`, `agendas`, `gallery`, `alumni_destinations`
5. **PPDB Online:** `ppdb_waves`, `ppdb_applicants`, `ppdb_documents`, `ppdb_status_logs`
6. **Komunikasi:** `contact_messages`, `newsletter_subscribers`
7. **Views:** `v_published_news`, `v_classroom_schedule`, `v_ppdb_summary`, `v_school_stats`

## Cara Impor

### Opsi A — phpMyAdmin (XAMPP / Hosting)
1. Buka **phpMyAdmin** → tab **Import**.
2. Impor `01_schema.sql` terlebih dahulu.
3. Pilih database `sma_nusantara_cendekia` → tab **Import** → impor `02_seed.sql`.

### Opsi B — MySQL / MariaDB CLI
```bash
mysql -u root -p < database/01_schema.sql
mysql -u root -p < database/02_seed.sql
```

## Catatan Keamanan Produksi

- **Ganti hash password contoh** di tabel `users` (`$2y$12$REPLACE_WITH_REAL_BCRYPT_HASH_*`) menggunakan `password_hash($password, PASSWORD_BCRYPT)` di PHP atau `bcrypt`/`argon2` di Node.js.
- **Jangan pakai akun `root`** dari aplikasi web; buat user khusus dengan hak minimum (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) hanya pada `sma_nusantara_cendekia`.
- **Wajib *prepared statements*** (PDO atau parameterized queries) pada seluruh endpoint untuk mencegah SQL Injection, plus token **CSRF** pada semua form POST.
- Simpan berkas upload PPDB di luar webroot atau validasi MIME/ekstensi/ukuran sebelum menyimpan metadata ke `ppdb_documents`.
- Lakukan backup rutin dengan `mysqldump --single-transaction sma_nusantara_cendekia > backup.sql`.
