# Website Sekolah Lengkap — SMA Nusantara Cendekia (PHP Native + MySQL)

Aplikasi website sekolah modern dan elegan berbasis **HTML5, CSS3, JavaScript (ES6 Fetch API), PHP Native (tanpa framework), dan MySQL/MariaDB (PDO)** yang siap dijalankan di **XAMPP** maupun **hosting online**.

## Struktur Direktori

```text
website-sekolah/
├── index.html               # Frontend publik elegan (auto-connect API + fallback offline)
├── styles.css               # Design system Navy / Gold / Ivory
├── app.js                   # Interaksi, filter, modal, PPDB Fetch API
├── .htaccess                # Security headers & proteksi folder sensitif
├── README.md                # Panduan instalasi ini
│
├── config/
│   ├── app.php              # Timezone, base URL otomatis, error logging, session aman
│   └── database.php         # Koneksi PDO MySQL/MariaDB
│
├── includes/
│   ├── functions.php        # CSRF, escape XSS, upload validator, pagination, audit log
│   └── auth.php             # Autentikasi password_verify(), RBAC role guard
│
├── api/
│   ├── public.php           # GET bootstrap & cek status PPDB
│   ├── ppdb.php             # POST pendaftaran PPDB + upload berkas + transaksi SQL
│   └── contact.php          # POST pesan kontak & langganan buletin
│
├── admin/
│   ├── setup.php            # Aktivasi kata sandi awal satu-kali (otomatis terkunci sesudah aktif)
│   ├── login.php            # Halaman login admin
│   ├── logout.php           # Logout aman
│   ├── index.php            # Dashboard analitik live SQL
│   ├── ppdb.php             # CRUD PPDB + filter + pagination + audit log + export CSV
│   ├── download.php         # Pengunduh berkas PPDB terproteksi (anti path traversal)
│   ├── news.php             # CRUD Berita & Artikel + upload sampul
│   ├── agendas.php          # CRUD Agenda & Kalender Akademik
│   ├── teachers.php         # CRUD Tenaga Pendidik
│   ├── facilities.php       # CRUD Fasilitas & Galeri + upload foto
│   ├── messages.php         # Manajemen Pesan Kontak & Pelanggan Buletin + export CSV
│   ├── settings.php         # Pengaturan Profil Sekolah
│   ├── users.php            # Manajemen Pengguna & Role RBAC (Khusus Admin)
│   ├── admin.css
│   └── includes/
│       ├── layout_top.php
│       └── layout_bottom.php
│
├── assets/                  # Lambang vektor & foto editorial lokal
├── uploads/
│   ├── foto/                # Upload sampul berita, fasilitas, galeri
│   └── dokumen/             # Upload berkas persyaratan PPDB
├── logs/                    # Error log server (diblokir dari akses web)
└── database/
    ├── 01_schema.sql        # 26 tabel + 4 views
    ├── 02_seed.sql          # Data awal sinkron dengan tampilan
    ├── 03_queries.sql       # Contoh query prepared statements
    └── README.md            # Diagram ERD & detail skema
```

## Cara Menjalankan di XAMPP (Lokal)

1. Jalankan **XAMPP** lalu aktifkan **Apache** dan **MySQL**.
2. Salin folder `website-sekolah` ke `C:\xampp\htdocs\website-sekolah\`.
3. Buka **phpMyAdmin** (`http://localhost/phpmyadmin`).
4. Impor `database/01_schema.sql`, lalu pilih database `sma_nusantara_cendekia` dan impor `database/02_seed.sql`.
5. Sesuaikan kredensial database bila perlu di `config/database.php` (default XAMPP: user `root`, password kosong).
6. Buka browser:
   - **Website Publik:** `http://localhost/website-sekolah/`
   - **Setup Password Awal Admin (1 kali):** `http://localhost/website-sekolah/admin/setup.php`
   - **Panel Admin:** `http://localhost/website-sekolah/admin/login.php`
     - Akun Administrator: `admin@nusantaracendekia.sch.id`
     - Akun Operator PPDB: `ppdb@nusantaracendekia.sch.id`
     - Akun Humas/CMS: `humas@nusantaracendekia.sch.id`

## Cara Upload ke Hosting (cPanel / Apache)

1. Buat database MySQL dan user khusus (jangan pakai `root`) di panel hosting.
2. Impor `database/01_schema.sql` dan `database/02_seed.sql` melalui phpMyAdmin hosting.
3. Unggah seluruh isi folder `website-sekolah/` ke `public_html/` (atau subdomain).
4. Perbarui `config/database.php` dengan host, nama database, username, dan password hosting.
5. Pastikan izin tulis (*permission* `0755`) pada folder `uploads/foto/`, `uploads/dokumen/`, dan `logs/`.
6. Aktifkan **SSL/HTTPS**.
7. Kunjungi `/admin/setup.php` sekali untuk mengaktifkan password admin yang kuat, lalu login di `/admin/login.php`.

## Fitur Keamanan yang Diterapkan

- PDO *prepared statements* asli (`EMULATE_PREPARES => false`) untuk mencegah SQL Injection.
- Sanitasi output `htmlspecialchars()` (`e()`) untuk mencegah XSS.
- Proteksi **CSRF token** pada semua formulir POST & endpoint AJAX.
- Hash password **`password_hash()` (bcrypt cost 12)** + `password_verify()` + `session_regenerate_id(true)`.
- Validasi upload file berbasis `finfo` MIME type asli + batas ukuran + nama acak + blokir eksekusi PHP di `uploads/.htaccess`.
- Pengunduh berkas PPDB terautentikasi & anti *path traversal* (`admin/download.php`).
- Proteksi akses langsung folder `config/`, `includes/`, `database/`, `logs/` melalui `.htaccess`.
- Logging error server ke `logs/error.log` dengan `display_errors` nonaktif di mode produksi.
