-- ============================================================================
-- SMA Nusantara Cendekia — Initial Seed Data
-- Sinkron dengan data tampilan pada index.html & app.js
-- ============================================================================

USE `sma_nusantara_cendekia`;

-- 1. Pengaturan & Profil Sekolah
INSERT INTO `school_settings` (
  `id`, `school_name`, `tagline`, `npsn`, `accreditation`, `established_year`,
  `principal_name`, `principal_photo`, `principal_quote`, `vision`, `mission_json`,
  `phone`, `email`, `address`, `office_hours`,
  `graduation_rate_pct`, `teacher_student_ratio`, `extracurricular_count`
) VALUES (
  1,
  'SMA Nusantara Cendekia',
  'Unggul, Berkarakter & Berwawasan Global',
  '20108842',
  'A (Unggul)',
  1988,
  'Dr. H. Hendra Wijaya, M.Pd.',
  'assets/principal.jpg',
  'Pendidikan sejati bukan hanya mengisi pikiran dengan pengetahuan, melainkan menyalakan rasa ingin tahu, menguatkan nurani, dan membekali setiap siswa agar siap memberi manfaat nyata bagi bangsa.',
  'Menjadi lembaga pendidikan menengah rujukan yang melahirkan insan cerdas, berintegritas, kreatif, dan berdaya saing internasional berlandaskan nilai luhur bangsa.',
  JSON_ARRAY(
    'Menyelenggarakan pembelajaran aktif, kolaboratif, dan berbasis riset.',
    'Menumbuhkan budaya literasi, disiplin, dan kepedulian sosial.',
    'Mengoptimalkan teknologi pendidikan dan jejaring kampus global.'
  ),
  '(021) 555-0192',
  'info@nusantaracendekia.sch.id',
  'Jl. Pendidikan Raya No. 88, Kebayoran Baru, Jakarta Selatan 12130',
  'Senin - Jumat: 07.00 - 15.30 WIB | Sabtu: 08.00 - 12.00 WIB',
  96,
  '1:15',
  28
);

-- 2. Roles & Users (GANTI password_hash sebelum produksi!)
INSERT INTO `roles` (`id`, `code`, `name`, `description`) VALUES
  (1, 'admin',         'Administrator', 'Akses penuh seluruh modul sekolah & CMS'),
  (2, 'operator_ppdb', 'Operator PPDB', 'Verifikasi dan pengelolaan pendaftar PPDB'),
  (3, 'humas',         'Humas & CMS',   'Kelola berita, agenda, galeri, dan pesan kontak'),
  (4, 'guru',          'Guru',          'Akses jadwal mengajar dan data akademik'),
  (5, 'siswa',         'Siswa',         'Akses portal siswa dan jadwal pelajaran');

INSERT INTO `users` (`id`, `role_id`, `full_name`, `email`, `phone`, `password_hash`, `is_active`) VALUES
  (1, 1, 'Administrator Utama',      'admin@nusantaracendekia.sch.id', '08110000001', '$2y$12$REPLACE_WITH_REAL_BCRYPT_HASH_ADMIN', 1),
  (2, 2, 'Panitia PPDB Nusantara',   'ppdb@nusantaracendekia.sch.id',  '08110000002', '$2y$12$REPLACE_WITH_REAL_BCRYPT_HASH_PPDB',  1),
  (3, 3, 'Tim Humas & Redaksi',      'humas@nusantaracendekia.sch.id', '08110000003', '$2y$12$REPLACE_WITH_REAL_BCRYPT_HASH_HUMAS', 1);

-- 3. Tahun Ajaran
INSERT INTO `academic_years` (`id`, `name`, `semester`, `start_date`, `end_date`, `is_active`) VALUES
  (1, '2026/2027', 'Ganjil', '2026-07-13', '2026-12-18', 0),
  (2, '2026/2027', 'Genap',  '2027-01-04', '2027-06-26', 1);

-- 4. Program Akademik
INSERT INTO `programs` (`id`, `code`, `slug`, `tag`, `name`, `description`, `highlights_json`, `is_featured`, `quota_per_year`, `sort_order`) VALUES
  (1, 'STEM', 'stem-sains-rekayasa', 'Riset & Sains', 'Sains, Teknologi & Rekayasa (STEM)',
   'Pendalaman matematika lanjut, fisika, kimia, biologi molekuler, robotika, dan pemrograman dasar berbasis proyek laboratorium.',
   JSON_ARRAY('Kelas Riset & Karya Ilmiah Remaja', 'Klinik Olimpiade OSN & Robotik', 'Persiapan Kedokteran, Teknik & Ilmu Komputer'),
   0, 96, 1),
  (2, 'EKO', 'ekonomi-hukum-humaniora', 'Sosial & Ekonomi', 'Ekonomi, Hukum & Humaniora',
   'Mengasah kemampuan berpikir kritis, analisis kebijakan publik, literasi finansial, kewirausahaan, dan kepemimpinan organisasi.',
   JSON_ARRAY('Simulasi Bisnis & Inkubator Startup Siswa', 'Model United Nations & Debat Publik', 'Persiapan Ekonomi, Hukum, HI & Psikologi'),
   0, 64, 2),
  (3, 'BHS', 'bahasa-diplomasi-seni', 'Global & Budaya', 'Bahasa, Diplomasi & Seni Kreatif',
   'Penguatan Bahasa Inggris akademik, bahasa asing pilihan (Jepang, Jerman, Mandarin), jurnalistik digital, musik, dan desain visual.',
   JSON_ARRAY('Persiapan Sertifikasi IELTS & JLPT', 'Studio Multimedia & Produksi Film Pendek', 'Pertukaran Pelajar & Festival Budaya'),
   0, 48, 3),
  (4, 'BGS', 'bilingual-global-scholars', 'Program Unggulan', 'Bilingual Global Scholars',
   'Kelas akselerasi berstandar internasional dengan pengantar dwibahasa Indonesia–Inggris, mentoring beasiswa, dan kolaborasi sekolah mitra.',
   JSON_ARRAY('Kunjungan Kampus & Guest Lecture Internasional', 'Bimbingan Portofolio & Esai Beasiswa', 'Sertifikasi Literasi Digital & Bahasa Asing'),
   1, 32, 4);

-- 5. Tenaga Pendidik
INSERT INTO `teachers` (`id`, `nip`, `full_name`, `field`, `role_title`, `bio`, `is_certified`, `joined_year`, `sort_order`) VALUES
  (1, '198405122010012001', 'Dr. Ratna Sari, M.Si.',            'Sains & Tech',  'Koordinator STEM & Fisika',       'Pembina OSN Fisika dengan 16 tahun pengalaman riset pendidikan sains.', 1, 2010, 1),
  (2, '198702192014011002', 'Ir. Dimas Nugroho, M.Kom.',        'Sains & Tech',  'Guru Informatika & Robotika',     'Membimbing tim AI & pemrograman kompetitif tingkat nasional.',          1, 2014, 2),
  (3, '197611032005011003', 'Drs. Budi Santoso, M.E.',          'Sosial',        'Ketua Program Ekonomi & Bisnis',  'Inisiator inkubator kewirausahaan dan literasi finansial pelajar.',     1, 2005, 3),
  (4, '198908252016012004', 'Siti Rahmawati, S.Pd., M.A.',      'Bahasa & Seni', 'Kepala Program Bilingual',        'Alumnus beasiswa luar negeri, fokus pada Bahasa Inggris akademik.',     1, 2016, 4),
  (5, '198506142012012005', 'Dr. Maya Puspita, M.Pd.',          'Sains & Tech',  'Guru Biologi Molekuler',          'Pembimbing Karya Ilmiah Remaja dan riset bioteknologi terapan.',        1, 2012, 5),
  (6, '198203212011011006', 'Hendra Gunawan, S.H., M.H.',       'Sosial',        'Guru PPKn & Tata Negara',         'Pembina Model United Nations serta komunitas kepemimpinan OSIS.',       1, 2011, 6),
  (7, '199104102018012007', 'Nadia Larasati, M.Sn.',            'Bahasa & Seni', 'Guru Seni Musik & Desain',        'Konduktor Nusantara Choir dan pengarah festival seni tahunan.',         1, 2018, 7),
  (8, '198812072015011008', 'Fajar Hidayat, S.Pd., M.Hum.',     'Bahasa & Seni', 'Guru Bahasa Jepang & Sastra',     'Penguji persiapan JLPT dan program pertukaran pelajar Jepang.',         1, 2015, 8);

-- 6. Mata Pelajaran
INSERT INTO `subjects` (`id`, `code`, `name`, `category`, `credit_hours`) VALUES
  (1,  'MAT-W', 'Matematika Wajib',          'Wajib',     4),
  (2,  'FIS-P', 'Fisika & Praktikum',        'Peminatan', 4),
  (3,  'INF-A', 'Informatika & Algoritma',   'Peminatan', 3),
  (4,  'KIM-D', 'Kimia Dasar',               'Peminatan', 3),
  (5,  'ENG-A', 'Bahasa Inggris Akademik',   'Bilingual', 3),
  (6,  'EKO-M', 'Ekonomi Makro',             'Peminatan', 4),
  (7,  'AKT-P', 'Akuntansi Perusahaan',      'Peminatan', 3),
  (8,  'SOS-K', 'Sosiologi & Kebijakan',     'Peminatan', 3),
  (9,  'MTK-K', 'Matematika Keuangan',       'Wajib',     3),
  (10, 'INK-B', 'Inkubator Bisnis & Debat',  'Muatan Lokal', 2),
  (11, 'WRI-I', 'Academic Writing & IELTS',  'Bilingual', 4),
  (12, 'HIS-G', 'Global History & Diplomacy','Bilingual', 3),
  (13, 'CAL-S', 'Calculus / Statistics',     'Bilingual', 4),
  (14, 'BHS-P', 'Bahasa Asing Pilihan',      'Peminatan', 3),
  (15, 'ESC-C', 'Scholarship Essay Clinic',  'Muatan Lokal', 2);

INSERT INTO `teacher_subjects` (`teacher_id`, `subject_id`) VALUES
  (1, 2), (1, 1),
  (2, 3),
  (3, 6), (3, 7), (3, 9), (3, 10),
  (4, 5), (4, 11), (4, 15),
  (6, 8), (6, 12),
  (8, 14);

-- 7. Kelas / Rombongan Belajar
INSERT INTO `classrooms` (`id`, `academic_year_id`, `program_id`, `homeroom_teacher_id`, `code`, `name`, `grade_level`, `room_label`, `capacity`) VALUES
  (1, 2, 1, 1, 'X-STEM-1',  'X STEM 1',                    'X',   'R. 201', 32),
  (2, 2, 2, 3, 'XI-EKO-2',  'XI Ekonomi 2',                'XI',  'R. 304', 32),
  (3, 2, 4, 4, 'XII-BGS-1', 'XII Bilingual Global Scholars','XII', 'R. 402', 28);

-- 8. Siswa Contoh
INSERT INTO `students` (`id`, `classroom_id`, `nis`, `nisn`, `full_name`, `gender`, `parent_name`, `parent_phone`, `entry_year`, `status`) VALUES
  (1, 1, '20260001', '0091000001', 'Rafi Pratama Putra', 'L', 'Agus Pratama',   '081234000001', 2024, 'aktif'),
  (2, 1, '20260002', '0091000002', 'Bagas Adhitama',     'L', 'Dedi Adhitama',  '081234000002', 2025, 'aktif'),
  (3, 3, '20240014', '0071000014', 'Alya Kirana',        'P', 'Rina Kirana',    '081234000014', 2024, 'aktif');

-- 9. Jadwal Pelajaran
INSERT INTO `schedules` (`classroom_id`, `subject_id`, `teacher_id`, `day_of_week`, `start_time`, `end_time`, `room_label`) VALUES
  (1, 1,  1, 'Senin',  '07:30:00', '09:00:00', 'R. 201'),
  (1, 2,  1, 'Selasa', '09:15:00', '10:45:00', 'Lab Fisika'),
  (1, 3,  2, 'Rabu',   '07:30:00', '09:00:00', 'Lab Komp. 1'),
  (1, 4,  5, 'Kamis',  '10:45:00', '12:15:00', 'Lab Kimia'),
  (1, 5,  4, 'Jumat',  '08:00:00', '09:30:00', 'R. 201'),
  (2, 6,  3, 'Senin',  '07:30:00', '09:00:00', 'R. 304'),
  (2, 7,  3, 'Selasa', '09:15:00', '10:45:00', 'R. 304'),
  (2, 8,  6, 'Rabu',   '10:45:00', '12:15:00', 'R. 306'),
  (2, 9,  3, 'Kamis',  '07:30:00', '09:00:00', 'R. 304'),
  (2, 10, 3, 'Jumat',  '08:00:00', '09:30:00', 'Auditorium'),
  (3, 11, 4, 'Senin',  '07:30:00', '09:00:00', 'R. 402'),
  (3, 12, 6, 'Selasa', '09:15:00', '10:45:00', 'R. 402'),
  (3, 13, 1, 'Rabu',   '07:30:00', '09:00:00', 'R. 401'),
  (3, 14, 8, 'Kamis',  '10:45:00', '12:15:00', 'Studio Bahasa'),
  (3, 15, 4, 'Jumat',  '08:00:00', '09:30:00', 'Perpustakaan');

-- 10. Kalender Akademik
INSERT INTO `academic_calendar` (`academic_year_id`, `title`, `date_label`, `start_date`, `end_date`, `category`) VALUES
  (2, 'Awal Semester Genap TP 2026/2027',     '4 Januari 2027',     '2027-01-04', '2027-01-04', 'akademik'),
  (2, 'Open House & Campus Tour Calon Siswa', '5 Januari 2027',     '2027-01-05', '2027-01-05', 'ppdb'),
  (2, 'Penilaian Tengah Semester (PTS)',      '8 - 13 Maret 2027',  '2027-03-08', '2027-03-13', 'ujian'),
  (2, 'Pekan Riset & Festival Karya Siswa',   '19 - 23 April 2027', '2027-04-19', '2027-04-23', 'acara'),
  (2, 'Penilaian Akhir Tahun (PAT)',          '7 - 15 Juni 2027',   '2027-06-07', '2027-06-15', 'ujian'),
  (2, 'Wisuda & Pelepasan Angkatan XXXVI',    '26 Juni 2027',       '2027-06-26', '2027-06-26', 'acara');

-- 11. Fasilitas Kampus
INSERT INTO `facilities` (`slug`, `title`, `category`, `label`, `description`, `image_url`, `sort_order`) VALUES
  ('lab-sains-robotika', 'Laboratorium Sains & Robotika', 'akademik', 'Akademik',
   'Laboratorium fisika, kimia, biologi molekuler, dan bengkel robotika modern berstandar riset pelajar.',
   'assets/facility-lab.jpg', 1),
  ('perpustakaan-digital', 'Perpustakaan Digital Dua Lantai', 'akademik', 'Akademik',
   'Koleksi 18.000+ buku cetak dan e-book, ruang diskusi kolaboratif, serta akses jurnal ilmiah internasional.',
   'assets/facility-library.jpg', 2),
  ('auditorium-gedung-seni', 'Auditorium & Gedung Seni', 'seni', 'Seni & Aula',
   'Ruang pertunjukan berkapasitas 650 kursi dengan tata akustik kayu untuk seminar, orkestra, dan teater.',
   'assets/facility-auditorium.jpg', 3),
  ('gelanggang-olahraga', 'Gelanggang Olahraga Terpadu', 'olahraga', 'Olahraga',
   'Lapangan basket indoor berlantai kayu, arena bulu tangkis, dan lintasan lari outdoor yang asri.',
   'assets/facility-sports.jpg', 4),
  ('smart-classroom', 'Smart Classroom & Studio Multimedia', 'akademik', 'Akademik',
   'Ruang kelas interaktif dengan papan pintar, pendingin ruangan, pencahayaan alami, dan studio podcast.',
   'assets/hero-campus.jpg', 5),
  ('taman-belajar-amphitheater', 'Taman Belajar & Amphitheater', 'seni', 'Seni & Aula',
   'Halaman hijau tropis di tengah kampus untuk diskusi santai, klub literasi, dan pertunjukan akustik.',
   'assets/hero-campus.jpg', 6);

-- 12. Prestasi
INSERT INTO `achievements` (`category`, `medal`, `year`, `level`, `title`, `description`, `winner_name`, `student_id`) VALUES
  ('akademik',  'Medali Emas',  2026, 'Nasional',      'Olimpiade Sains Nasional (OSN) Fisika',   'Meraih peringkat pertama kategori eksperimen dan teori tingkat nasional.',          'Rafi Pratama Putra — XII STEM 1', 1),
  ('teknologi', 'Juara 1',      2026, 'Internasional', 'ASEAN Youth Robotics Challenge',          'Inovasi robot pemilah sampah pintar berbasis visi komputer.',                      'Tim Robotika Nusantara (3 Siswa)', NULL),
  ('seni',      'Best Speaker', 2026, 'Nasional',      'National Schools Debating Championship',  'Menjuarai babak final debat parlementer bahasa Inggris tingkat nasional.',         'Alya Kirana & Tim Debat', 3),
  ('olahraga',  'Juara 1',      2025, 'Provinsi',      'Kejuaraan Basket Antar-SMA DKI Jakarta',  'Tampil tak terkalahkan sepanjang musim kompetisi pelajar regional.',               'Tim Basket Putra Nusantara', NULL),
  ('akademik',  'Medali Perak', 2025, 'Internasional', 'International Olympiad in Informatics',   'Berhasil menyelesaikan persoalan algoritmik tingkat dunia mewakili Indonesia.',    'Bagas Adhitama — XI STEM 2', 2),
  ('seni',      'Gold Award',   2025, 'Internasional', 'Festival Paduan Suara Pelajar Asia',      'Penampilan aransemen lagu daerah Nusantara yang memukau juri internasional.',      'Nusantara Choir Ensemble', NULL);

-- 13. Kategori Berita & Artikel
INSERT INTO `news_categories` (`id`, `slug`, `name`) VALUES
  (1, 'prestasi',    'Prestasi'),
  (2, 'kampus',      'Kampus'),
  (3, 'kegiatan',    'Kegiatan'),
  (4, 'pengumuman',  'Pengumuman');

INSERT INTO `news` (`category_id`, `author_id`, `slug`, `title`, `excerpt`, `content`, `cover_image_url`, `status`, `published_at`) VALUES
  (1, 3, 'tim-robotika-juara-1-singapura',
   'Tim Robotika Nusantara Cendekia Raih Juara 1 di Singapura',
   'Karya robot pemilah limbah otomatis berbasis kecerdasan buatan mengungguli 42 tim pelajar se-Asia Tenggara.',
   '<p>Tim Robotika SMA Nusantara Cendekia kembali mengharumkan nama Indonesia dengan meraih Juara 1 pada ajang ASEAN Youth Robotics Challenge 2026 di Singapura.</p><p>Robot yang dinamakan EcoSort-V2 mampu mengenali dan memilah lima jenis limbah rumah tangga secara otomatis menggunakan kamera berdaya rendah dan algoritma klasifikasi ringan.</p><p>Para siswa mengerjakan prototipe ini selama empat bulan di Laboratorium Sains & Robotika dengan bimbingan guru Informatika dan alumni teknik elektro.</p>',
   'assets/facility-lab.jpg', 'published', '2026-12-18 09:00:00'),
  (2, 3, 'peresmian-perpustakaan-digital-dua-lantai',
   'Peresmian Perpustakaan Digital & Ruang Literasi Dua Lantai',
   'Fasilitas baru ini menghadirkan 18.000 koleksi buku, bilik riset hening, dan akses jurnal ilmiah daring.',
   '<p>Sebagai komitmen membangun budaya baca dan riset mandiri, SMA Nusantara Cendekia resmi membuka gedung Perpustakaan Digital dua lantai dengan desain kaca menghadap taman tropis.</p><p>Dilengkapi sistem katalog pintar berbasis web, ruang diskusi kedap suara, serta layanan akses e-library yang terhubung dengan kartu pelajar.</p><p>Perpustakaan beroperasi setiap Senin hingga Sabtu pukul 07.00 - 17.00 WIB untuk seluruh siswa, guru, dan tamu kunjungan akademik.</p>',
   'assets/facility-library.jpg', 'published', '2026-12-09 10:30:00'),
  (3, 3, 'malam-apresiasi-seni-konser-amal-2026',
   'Malam Apresiasi Seni & Konser Amal Tahunan 2026',
   'Ratusan siswa menampilkan orkestra, tari daerah, dan teater musikal di Auditorium utama kampus.',
   '<p>Auditorium Nusantara dipenuhi lebih dari 600 orang tua, alumni, dan tamu undangan dalam gelaran Malam Apresiasi Seni tahunan bertajuk Harmoni Nusantara.</p><p>Seluruh donasi tiket disalurkan untuk program beasiswa literasi dan pengadaan buku di tiga sekolah mitra daerah tertinggal.</p>',
   'assets/facility-auditorium.jpg', 'published', '2026-11-28 19:00:00'),
  (4, 2, 'ppdb-gelombang-1-jalur-prestasi-dibuka',
   'Pendaftaran PPDB Gelombang I & Jalur Prestasi Resmi Dibuka',
   'Calon peserta didik dapat mendaftar daring melalui halaman PPDB dan memperoleh bukti registrasi seketika.',
   '<p>SMA Nusantara Cendekia membuka penerimaan peserta didik baru Tahun Ajaran 2026/2027 untuk jalur Reguler Akademik, Jalur Prestasi, dan Beasiswa Nusantara.</p><p>Pendaftaran dilaksanakan secara daring mulai 1 hingga 31 Januari 2027 tanpa biaya konsultasi awal.</p>',
   'assets/hero-campus.jpg', 'published', '2026-11-15 08:00:00');

-- 14. Agenda Mendatang
INSERT INTO `agendas` (`title`, `event_date`, `start_time`, `location`, `is_public`) VALUES
  ('Open House & Tur Kampus',          '2027-01-05', '09:00:00', 'Auditorium Utama',  1),
  ('Webinar Beasiswa & Kampus Global', '2027-01-18', '10:00:00', 'Daring (Zoom)',     1),
  ('Batas Akhir PPDB Gelombang I',     '2027-01-31', '23:59:00', 'Portal PPDB',       1),
  ('Asesmen Diagnostik & Wawancara',   '2027-02-06', '08:00:00', 'Gedung Akademik',   1),
  ('Pengumuman Seleksi Gelombang I',   '2027-02-15', '13:00:00', 'Portal Akademik',   1);

-- 15. Galeri & Kampus Tujuan Alumni
INSERT INTO `gallery` (`title`, `caption`, `image_url`, `album`, `is_wide`, `sort_order`, `uploaded_by`) VALUES
  ('Gedung Utama',        'Gedung Utama & Atrium Kaca SMA Nusantara Cendekia',     'assets/hero-campus.jpg',          'Kampus',   1, 1, 3),
  ('Lab Robotika',        'Kolaborasi Riset di Laboratorium Sains & Robotika',     'assets/facility-lab.jpg',         'Akademik', 0, 2, 3),
  ('Perpustakaan Digital','Suasana Belajar Tenang di Perpustakaan Digital',        'assets/facility-library.jpg',     'Akademik', 0, 3, 3),
  ('Auditorium Utama',    'Auditorium Utama & Gedung Pertunjukan Seni',            'assets/facility-auditorium.jpg',  'Seni',     0, 4, 3),
  ('Gelanggang Olahraga', 'Gelanggang Olahraga Indoor & Lintasan Atletik',         'assets/facility-sports.jpg',      'Olahraga', 0, 5, 3),
  ('Kepemimpinan',        'Kepemimpinan Akademik & Budaya Literasi Sekolah',       'assets/principal.jpg',            'Profil',   1, 6, 3);

INSERT INTO `alumni_destinations` (`institution_name`, `country`, `alumni_count`, `sort_order`) VALUES
  ('UI',                      'Indonesia',   84, 1),
  ('ITB',                     'Indonesia',   62, 2),
  ('UGM',                     'Indonesia',   58, 3),
  ('ITS',                     'Indonesia',   34, 4),
  ('UNPAD',                   'Indonesia',   29, 5),
  ('NUS Singapore',           'Singapura',   14, 6),
  ('University of Melbourne', 'Australia',   11, 7),
  ('TU Delft',                'Belanda',      7, 8);

-- 16. PPDB Online (Gelombang & Contoh Pendaftar)
INSERT INTO `ppdb_waves` (`id`, `academic_year_id`, `name`, `start_date`, `end_date`, `quota`, `assessment_date_note`, `announcement_date`, `is_open`) VALUES
  (1, 2, 'Gelombang I & Jalur Prestasi', '2027-01-01', '2027-01-31', 160, '6 - 8 Februari 2027', '2027-02-15', 1),
  (2, 2, 'Gelombang II (Reguler)',       '2027-02-16', '2027-03-31',  80, '5 - 6 April 2027',    '2027-04-12', 0);

INSERT INTO `ppdb_applicants` (
  `id`, `wave_id`, `program_id`, `reg_no`, `full_name`, `nisn`, `origin_school`,
  `admission_track`, `parent_name`, `phone_whatsapp`, `email`, `achievement_notes`,
  `status`, `status_note`, `verified_by`, `verified_at`
) VALUES
  (1, 1, 4, 'NC-2027-001', 'Nadia Putri Maharani', '0081234567', 'SMP Negeri 5 Jakarta',
   'Prestasi Akademik / Non-Akademik', 'Budi Maharani', '081234567890', 'nadia.putri@contoh.sch.id',
   'Juara 2 OSN Matematika Kabupaten 2026', 'terjadwal_asesmen',
   'Terverifikasi — Terjadwal Asesmen 6 Feb 2027', 2, '2026-12-22 10:15:00'),
  (2, 1, 1, 'NC-2027-002', 'Bima Aryasatya', '0082345678', 'SMP Al-Azhar 1 Jakarta',
   'Reguler Akademik', 'Hadi Aryasatya', '081298765432', 'bima.arya@contoh.sch.id',
   'Ketua Klub Sains & Robotik SMP', 'menunggu_verifikasi',
   'Menunggu pengecekan rapor semester 1-5', NULL, NULL);

INSERT INTO `ppdb_status_logs` (`applicant_id`, `old_status`, `new_status`, `note`, `changed_by`) VALUES
  (1, NULL,                  'menunggu_verifikasi', 'Pendaftaran daring diterima',                     NULL),
  (1, 'menunggu_verifikasi', 'terverifikasi',       'Berkas rapor & sertifikat OSN valid',             2),
  (1, 'terverifikasi',       'terjadwal_asesmen',   'Dijadwalkan asesmen sesi 1 tanggal 6 Feb 2027',   2),
  (2, NULL,                  'menunggu_verifikasi', 'Pendaftaran daring diterima',                     NULL);

-- 17. Contoh Pesan Kontak & Buletin
INSERT INTO `contact_messages` (`full_name`, `email`, `topic`, `message`, `status`) VALUES
  ('Rina Wijaya', 'rina.wijaya@contoh.id', 'Jadwal Kunjungan Kampus',
   'Selamat pagi, apakah kami bisa menjadwalkan tur kampus untuk 2 orang tua dan calon siswa pada hari Sabtu?', 'baru');

INSERT INTO `newsletter_subscribers` (`email`, `status`) VALUES
  ('orangtua.alumni@contoh.id', 'aktif');
