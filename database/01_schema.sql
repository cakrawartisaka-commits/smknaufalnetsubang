-- ============================================================================
-- SMA Nusantara Cendekia — Complete Relational Database Schema
-- Dialect : MySQL 8.0+ / MariaDB 10.6+
-- Charset : utf8mb4 / utf8mb4_unicode_ci
-- Engine  : InnoDB (ACID + Foreign Key Constraints)
-- ============================================================================

SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `sma_nusantara_cendekia`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `sma_nusantara_cendekia`;

-- ============================================================================
-- 1. PENGATURAN & PROFIL SEKOLAH
-- ============================================================================

DROP TABLE IF EXISTS `school_settings`;
CREATE TABLE `school_settings` (
  `id` TINYINT UNSIGNED NOT NULL PRIMARY KEY DEFAULT 1,
  `school_name` VARCHAR(150) NOT NULL,
  `tagline` VARCHAR(200) NOT NULL,
  `npsn` CHAR(8) NOT NULL,
  `accreditation` VARCHAR(30) NOT NULL DEFAULT 'A (Unggul)',
  `established_year` YEAR NOT NULL DEFAULT 1988,
  `principal_name` VARCHAR(150) NOT NULL,
  `principal_photo` VARCHAR(255) DEFAULT NULL,
  `principal_quote` TEXT,
  `vision` TEXT,
  `mission_json` JSON DEFAULT NULL,
  `phone` VARCHAR(30) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `address` VARCHAR(255) NOT NULL,
  `office_hours` VARCHAR(150) NOT NULL,
  `graduation_rate_pct` TINYINT UNSIGNED NOT NULL DEFAULT 96,
  `teacher_student_ratio` VARCHAR(20) NOT NULL DEFAULT '1:15',
  `extracurricular_count` SMALLINT UNSIGNED NOT NULL DEFAULT 28,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_school_npsn` (`npsn`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Profil dan konfigurasi global sekolah (singleton id=1)';

-- ============================================================================
-- 2. PENGGUNA, PERAN (RBAC) & AUDIT LOG
-- ============================================================================

DROP TABLE IF EXISTS `roles`;
CREATE TABLE `roles` (
  `id` TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `code` VARCHAR(30) NOT NULL,
  `name` VARCHAR(80) NOT NULL,
  `description` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_roles_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Master peran pengguna (RBAC)';

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `role_id` TINYINT UNSIGNED NOT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `phone` VARCHAR(30) DEFAULT NULL,
  `password_hash` VARCHAR(255) NOT NULL COMMENT 'Gunakan password_hash() PHP / bcrypt / argon2id',
  `avatar_url` VARCHAR(255) DEFAULT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `last_login_at` DATETIME DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `idx_users_role_active` (`role_id`, `is_active`),
  CONSTRAINT `fk_users_role`
    FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Akun admin, operator PPDB, humas, guru, siswa, dan wali';

DROP TABLE IF EXISTS `activity_logs`;
CREATE TABLE `activity_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `user_id` BIGINT UNSIGNED DEFAULT NULL,
  `action` VARCHAR(60) NOT NULL COMMENT 'create, update, delete, login, verify_ppdb, dll.',
  `entity_type` VARCHAR(60) NOT NULL,
  `entity_id` VARCHAR(64) DEFAULT NULL,
  `details` JSON DEFAULT NULL,
  `ip_address` VARCHAR(45) DEFAULT NULL,
  `user_agent` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_logs_entity` (`entity_type`, `entity_id`),
  KEY `idx_logs_created` (`created_at`),
  KEY `idx_logs_user` (`user_id`),
  CONSTRAINT `fk_logs_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Audit trail aktivitas sistem';

-- ============================================================================
-- 3. AKADEMIK INTI
-- ============================================================================

DROP TABLE IF EXISTS `academic_years`;
CREATE TABLE `academic_years` (
  `id` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(20) NOT NULL COMMENT 'Contoh: 2026/2027',
  `semester` ENUM('Ganjil', 'Genap') NOT NULL DEFAULT 'Genap',
  `start_date` DATE NOT NULL,
  `end_date` DATE NOT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_academic_year_sem` (`name`, `semester`),
  KEY `idx_academic_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Tahun ajaran dan semester';

DROP TABLE IF EXISTS `programs`;
CREATE TABLE `programs` (
  `id` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `code` VARCHAR(30) NOT NULL,
  `slug` VARCHAR(80) NOT NULL,
  `tag` VARCHAR(50) NOT NULL,
  `name` VARCHAR(120) NOT NULL,
  `description` TEXT NOT NULL,
  `highlights_json` JSON DEFAULT NULL,
  `is_featured` TINYINT(1) NOT NULL DEFAULT 0,
  `quota_per_year` SMALLINT UNSIGNED NOT NULL DEFAULT 60,
  `sort_order` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_programs_code` (`code`),
  UNIQUE KEY `uq_programs_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Jalur peminatan / program akademik';

DROP TABLE IF EXISTS `teachers`;
CREATE TABLE `teachers` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `user_id` BIGINT UNSIGNED DEFAULT NULL,
  `nip` VARCHAR(30) DEFAULT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `field` ENUM('Sains & Tech', 'Sosial', 'Bahasa & Seni') NOT NULL,
  `role_title` VARCHAR(120) NOT NULL,
  `bio` TEXT,
  `photo_url` VARCHAR(255) DEFAULT NULL,
  `is_certified` TINYINT(1) NOT NULL DEFAULT 1,
  `joined_year` YEAR DEFAULT NULL,
  `sort_order` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_teachers_nip` (`nip`),
  UNIQUE KEY `uq_teachers_user` (`user_id`),
  KEY `idx_teachers_field` (`field`, `is_active`),
  CONSTRAINT `fk_teachers_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Data tenaga pendidik / guru';

DROP TABLE IF EXISTS `subjects`;
CREATE TABLE `subjects` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `code` VARCHAR(20) NOT NULL,
  `name` VARCHAR(120) NOT NULL,
  `category` ENUM('Wajib', 'Peminatan', 'Muatan Lokal', 'Bilingual') NOT NULL DEFAULT 'Wajib',
  `credit_hours` TINYINT UNSIGNED NOT NULL DEFAULT 2,
  `description` VARCHAR(255) DEFAULT NULL,
  UNIQUE KEY `uq_subjects_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Master mata pelajaran';

DROP TABLE IF EXISTS `teacher_subjects`;
CREATE TABLE `teacher_subjects` (
  `teacher_id` INT UNSIGNED NOT NULL,
  `subject_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`teacher_id`, `subject_id`),
  CONSTRAINT `fk_ts_teacher`
    FOREIGN KEY (`teacher_id`) REFERENCES `teachers` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_ts_subject`
    FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Relasi many-to-many guru dan mata pelajaran yang diampu';

DROP TABLE IF EXISTS `classrooms`;
CREATE TABLE `classrooms` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `academic_year_id` SMALLINT UNSIGNED NOT NULL,
  `program_id` SMALLINT UNSIGNED NOT NULL,
  `homeroom_teacher_id` INT UNSIGNED DEFAULT NULL,
  `code` VARCHAR(25) NOT NULL COMMENT 'Contoh: X-STEM-1',
  `name` VARCHAR(80) NOT NULL COMMENT 'Contoh: X STEM 1',
  `grade_level` ENUM('X', 'XI', 'XII') NOT NULL,
  `room_label` VARCHAR(50) DEFAULT NULL,
  `capacity` TINYINT UNSIGNED NOT NULL DEFAULT 32,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_classrooms_code_year` (`code`, `academic_year_id`),
  KEY `idx_classrooms_program` (`program_id`),
  KEY `idx_classrooms_homeroom` (`homeroom_teacher_id`),
  CONSTRAINT `fk_classrooms_year`
    FOREIGN KEY (`academic_year_id`) REFERENCES `academic_years` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_classrooms_program`
    FOREIGN KEY (`program_id`) REFERENCES `programs` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_classrooms_homeroom`
    FOREIGN KEY (`homeroom_teacher_id`) REFERENCES `teachers` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Daftar rombongan belajar / kelas';

DROP TABLE IF EXISTS `students`;
CREATE TABLE `students` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `user_id` BIGINT UNSIGNED DEFAULT NULL,
  `classroom_id` INT UNSIGNED DEFAULT NULL,
  `nis` VARCHAR(20) NOT NULL,
  `nisn` CHAR(10) NOT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `gender` ENUM('L', 'P') NOT NULL,
  `birth_place` VARCHAR(80) DEFAULT NULL,
  `birth_date` DATE DEFAULT NULL,
  `parent_name` VARCHAR(150) DEFAULT NULL,
  `parent_phone` VARCHAR(30) DEFAULT NULL,
  `address` VARCHAR(255) DEFAULT NULL,
  `entry_year` YEAR NOT NULL,
  `status` ENUM('aktif', 'lulus', 'pindah', 'cuti') NOT NULL DEFAULT 'aktif',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_students_nis` (`nis`),
  UNIQUE KEY `uq_students_nisn` (`nisn`),
  UNIQUE KEY `uq_students_user` (`user_id`),
  KEY `idx_students_classroom_status` (`classroom_id`, `status`),
  CONSTRAINT `fk_students_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_students_classroom`
    FOREIGN KEY (`classroom_id`) REFERENCES `classrooms` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Data siswa aktif dan alumni';

DROP TABLE IF EXISTS `schedules`;
CREATE TABLE `schedules` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `classroom_id` INT UNSIGNED NOT NULL,
  `subject_id` INT UNSIGNED NOT NULL,
  `teacher_id` INT UNSIGNED DEFAULT NULL,
  `day_of_week` ENUM('Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu') NOT NULL,
  `start_time` TIME NOT NULL,
  `end_time` TIME NOT NULL,
  `room_label` VARCHAR(60) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_schedules_class_day` (`classroom_id`, `day_of_week`, `start_time`),
  KEY `idx_schedules_teacher` (`teacher_id`),
  CONSTRAINT `fk_schedules_classroom`
    FOREIGN KEY (`classroom_id`) REFERENCES `classrooms` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_schedules_subject`
    FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_schedules_teacher`
    FOREIGN KEY (`teacher_id`) REFERENCES `teachers` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `chk_schedule_time` CHECK (`end_time` > `start_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Jadwal pelajaran per kelas';

DROP TABLE IF EXISTS `academic_calendar`;
CREATE TABLE `academic_calendar` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `academic_year_id` SMALLINT UNSIGNED NOT NULL,
  `title` VARCHAR(180) NOT NULL,
  `date_label` VARCHAR(60) NOT NULL COMMENT 'Label ringkas untuk UI, mis: 8 - 13 Maret 2027',
  `start_date` DATE NOT NULL,
  `end_date` DATE DEFAULT NULL,
  `category` ENUM('akademik', 'ujian', 'ppdb', 'libur', 'acara') NOT NULL DEFAULT 'akademik',
  `notes` TEXT,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_calendar_year_date` (`academic_year_id`, `start_date`),
  CONSTRAINT `fk_calendar_year`
    FOREIGN KEY (`academic_year_id`) REFERENCES `academic_years` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Kalender akademik tahunan';

-- ============================================================================
-- 4. KONTEN WEBSITE / CMS
-- ============================================================================

DROP TABLE IF EXISTS `facilities`;
CREATE TABLE `facilities` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `slug` VARCHAR(100) NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `category` ENUM('akademik', 'seni', 'olahraga') NOT NULL,
  `label` VARCHAR(50) NOT NULL,
  `description` TEXT NOT NULL,
  `image_url` VARCHAR(255) NOT NULL,
  `capacity` SMALLINT UNSIGNED DEFAULT NULL,
  `location` VARCHAR(120) DEFAULT NULL,
  `sort_order` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_facilities_slug` (`slug`),
  KEY `idx_facilities_cat_active` (`category`, `is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Fasilitas kampus';

DROP TABLE IF EXISTS `achievements`;
CREATE TABLE `achievements` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `category` ENUM('akademik', 'teknologi', 'seni', 'olahraga') NOT NULL,
  `medal` VARCHAR(50) NOT NULL,
  `year` YEAR NOT NULL,
  `level` ENUM('Kota', 'Provinsi', 'Nasional', 'Internasional') NOT NULL DEFAULT 'Nasional',
  `title` VARCHAR(180) NOT NULL,
  `description` TEXT NOT NULL,
  `winner_name` VARCHAR(180) NOT NULL,
  `student_id` BIGINT UNSIGNED DEFAULT NULL,
  `is_featured` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_achievements_cat_year` (`category`, `year`),
  CONSTRAINT `fk_achievements_student`
    FOREIGN KEY (`student_id`) REFERENCES `students` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Prestasi akademik, teknologi, seni, debat, dan olahraga';

DROP TABLE IF EXISTS `news_categories`;
CREATE TABLE `news_categories` (
  `id` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `slug` VARCHAR(60) NOT NULL,
  `name` VARCHAR(80) NOT NULL,
  UNIQUE KEY `uq_news_cat_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Kategori berita dan pengumuman';

DROP TABLE IF EXISTS `news`;
CREATE TABLE `news` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `category_id` SMALLINT UNSIGNED NOT NULL,
  `author_id` BIGINT UNSIGNED DEFAULT NULL,
  `slug` VARCHAR(180) NOT NULL,
  `title` VARCHAR(220) NOT NULL,
  `excerpt` VARCHAR(400) NOT NULL,
  `content` LONGTEXT NOT NULL COMMENT 'Paragraf HTML tersanitasi atau Markdown',
  `cover_image_url` VARCHAR(255) NOT NULL,
  `status` ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
  `published_at` DATETIME DEFAULT NULL,
  `view_count` INT UNSIGNED NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_news_slug` (`slug`),
  KEY `idx_news_status_pub` (`status`, `published_at`),
  KEY `idx_news_category` (`category_id`),
  FULLTEXT KEY `ft_news_search` (`title`, `excerpt`, `content`),
  CONSTRAINT `fk_news_category`
    FOREIGN KEY (`category_id`) REFERENCES `news_categories` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_news_author`
    FOREIGN KEY (`author_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Artikel berita dan pengumuman kampus';

DROP TABLE IF EXISTS `agendas`;
CREATE TABLE `agendas` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `title` VARCHAR(180) NOT NULL,
  `event_date` DATE NOT NULL,
  `start_time` TIME DEFAULT NULL,
  `location` VARCHAR(150) NOT NULL,
  `description` TEXT,
  `is_public` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_agendas_date` (`event_date`, `is_public`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Agenda kegiatan mendatang di halaman beranda';

DROP TABLE IF EXISTS `gallery`;
CREATE TABLE `gallery` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `title` VARCHAR(180) NOT NULL,
  `caption` VARCHAR(255) NOT NULL,
  `image_url` VARCHAR(255) NOT NULL,
  `album` VARCHAR(80) NOT NULL DEFAULT 'Kampus',
  `is_wide` TINYINT(1) NOT NULL DEFAULT 0,
  `sort_order` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `uploaded_by` BIGINT UNSIGNED DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_gallery_album_order` (`album`, `is_active`, `sort_order`),
  CONSTRAINT `fk_gallery_uploader`
    FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Galeri foto kehidupan sekolah';

DROP TABLE IF EXISTS `alumni_destinations`;
CREATE TABLE `alumni_destinations` (
  `id` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `institution_name` VARCHAR(150) NOT NULL,
  `country` VARCHAR(80) NOT NULL DEFAULT 'Indonesia',
  `alumni_count` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  `sort_order` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `is_featured` TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Daftar kampus tujuan lulusan (alumni strip)';

-- ============================================================================
-- 5. PPDB ONLINE (PENERIMAAN PESERTA DIDIK BARU)
-- ============================================================================

DROP TABLE IF EXISTS `ppdb_waves`;
CREATE TABLE `ppdb_waves` (
  `id` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `academic_year_id` SMALLINT UNSIGNED NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE NOT NULL,
  `quota` SMALLINT UNSIGNED NOT NULL DEFAULT 240,
  `assessment_date_note` VARCHAR(120) DEFAULT NULL,
  `announcement_date` DATE DEFAULT NULL,
  `is_open` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_ppdb_waves_open` (`is_open`, `start_date`, `end_date`),
  CONSTRAINT `fk_ppdb_waves_year`
    FOREIGN KEY (`academic_year_id`) REFERENCES `academic_years` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Gelombang pendaftaran PPDB';

DROP TABLE IF EXISTS `ppdb_applicants`;
CREATE TABLE `ppdb_applicants` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `wave_id` SMALLINT UNSIGNED NOT NULL,
  `program_id` SMALLINT UNSIGNED NOT NULL,
  `reg_no` VARCHAR(24) NOT NULL COMMENT 'Contoh: NC-2027-001',
  `full_name` VARCHAR(150) NOT NULL,
  `nisn` CHAR(10) NOT NULL,
  `origin_school` VARCHAR(150) NOT NULL,
  `admission_track` ENUM(
    'Reguler Akademik',
    'Prestasi Akademik / Non-Akademik',
    'Beasiswa Nusantara'
  ) NOT NULL,
  `parent_name` VARCHAR(150) NOT NULL,
  `phone_whatsapp` VARCHAR(30) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `achievement_notes` TEXT,
  `status` ENUM(
    'menunggu_verifikasi',
    'terverifikasi',
    'terjadwal_asesmen',
    'diterima',
    'cadangan',
    'ditolak'
  ) NOT NULL DEFAULT 'menunggu_verifikasi',
  `status_note` VARCHAR(255) DEFAULT NULL,
  `verified_by` BIGINT UNSIGNED DEFAULT NULL,
  `verified_at` DATETIME DEFAULT NULL,
  `submitted_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_ppdb_reg_no` (`reg_no`),
  UNIQUE KEY `uq_ppdb_nisn_wave` (`nisn`, `wave_id`),
  KEY `idx_ppdb_status_wave` (`wave_id`, `status`),
  KEY `idx_ppdb_program` (`program_id`),
  KEY `idx_ppdb_nisn` (`nisn`),
  CONSTRAINT `fk_ppdb_wave`
    FOREIGN KEY (`wave_id`) REFERENCES `ppdb_waves` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_ppdb_program`
    FOREIGN KEY (`program_id`) REFERENCES `programs` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_ppdb_verifier`
    FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Data pendaftar PPDB Online';

DROP TABLE IF EXISTS `ppdb_documents`;
CREATE TABLE `ppdb_documents` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `applicant_id` BIGINT UNSIGNED NOT NULL,
  `doc_type` ENUM('ijazah_skl', 'rapor', 'kartu_keluarga', 'akta_lahir', 'sertifikat_prestasi', 'pas_foto') NOT NULL,
  `file_name` VARCHAR(255) NOT NULL,
  `file_path` VARCHAR(255) NOT NULL,
  `mime_type` VARCHAR(80) NOT NULL,
  `file_size_bytes` INT UNSIGNED NOT NULL,
  `is_valid` TINYINT(1) DEFAULT NULL,
  `uploaded_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_ppdb_docs_applicant` (`applicant_id`, `doc_type`),
  CONSTRAINT `fk_ppdb_docs_applicant`
    FOREIGN KEY (`applicant_id`) REFERENCES `ppdb_applicants` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Lampiran berkas persyaratan PPDB';

DROP TABLE IF EXISTS `ppdb_status_logs`;
CREATE TABLE `ppdb_status_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `applicant_id` BIGINT UNSIGNED NOT NULL,
  `old_status` VARCHAR(40) DEFAULT NULL,
  `new_status` VARCHAR(40) NOT NULL,
  `note` VARCHAR(255) DEFAULT NULL,
  `changed_by` BIGINT UNSIGNED DEFAULT NULL,
  `changed_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_ppdb_status_logs_app` (`applicant_id`, `changed_at`),
  CONSTRAINT `fk_ppdb_logs_applicant`
    FOREIGN KEY (`applicant_id`) REFERENCES `ppdb_applicants` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_ppdb_logs_user`
    FOREIGN KEY (`changed_by`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Riwayat perubahan status seleksi PPDB';

-- ============================================================================
-- 6. KOMUNIKASI & BULETIN
-- ============================================================================

DROP TABLE IF EXISTS `contact_messages`;
CREATE TABLE `contact_messages` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `full_name` VARCHAR(150) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `topic` VARCHAR(120) NOT NULL,
  `message` TEXT NOT NULL,
  `status` ENUM('baru', 'dibaca', 'dibalas', 'arsip') NOT NULL DEFAULT 'baru',
  `handled_by` BIGINT UNSIGNED DEFAULT NULL,
  `replied_at` DATETIME DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_contact_status_date` (`status`, `created_at`),
  CONSTRAINT `fk_contact_handler`
    FOREIGN KEY (`handled_by`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Pesan masuk dari formulir kontak website';

DROP TABLE IF EXISTS `newsletter_subscribers`;
CREATE TABLE `newsletter_subscribers` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `email` VARCHAR(120) NOT NULL,
  `status` ENUM('aktif', 'berhenti') NOT NULL DEFAULT 'aktif',
  `subscribed_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `unsubscribed_at` DATETIME DEFAULT NULL,
  UNIQUE KEY `uq_newsletter_email` (`email`),
  KEY `idx_newsletter_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Pelanggan buletin bulanan sekolah';

-- ============================================================================
-- 7. DATABASE VIEWS (SIAP PAKAI UNTUK DASHBOARD & API)
-- ============================================================================

CREATE OR REPLACE VIEW `v_published_news` AS
SELECT
  n.`id`,
  n.`slug`,
  n.`title`,
  n.`excerpt`,
  n.`content`,
  n.`cover_image_url`,
  n.`published_at`,
  n.`view_count`,
  c.`slug` AS `category_slug`,
  c.`name` AS `category_name`,
  COALESCE(u.`full_name`, 'Tim Humas') AS `author_name`
FROM `news` n
INNER JOIN `news_categories` c ON c.`id` = n.`category_id`
LEFT JOIN `users` u ON u.`id` = n.`author_id`
WHERE n.`status` = 'published'
ORDER BY n.`published_at` DESC;

CREATE OR REPLACE VIEW `v_classroom_schedule` AS
SELECT
  s.`id`,
  c.`code` AS `classroom_code`,
  c.`name` AS `classroom_name`,
  c.`grade_level`,
  s.`day_of_week`,
  TIME_FORMAT(s.`start_time`, '%H.%i') AS `start_label`,
  TIME_FORMAT(s.`end_time`, '%H.%i') AS `end_label`,
  sub.`code` AS `subject_code`,
  sub.`name` AS `subject_name`,
  t.`full_name` AS `teacher_name`,
  s.`room_label`
FROM `schedules` s
INNER JOIN `classrooms` c ON c.`id` = s.`classroom_id`
INNER JOIN `subjects` sub ON sub.`id` = s.`subject_id`
LEFT JOIN `teachers` t ON t.`id` = s.`teacher_id`
ORDER BY
  c.`code`,
  FIELD(s.`day_of_week`, 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'),
  s.`start_time`;

CREATE OR REPLACE VIEW `v_ppdb_summary` AS
SELECT
  w.`id` AS `wave_id`,
  w.`name` AS `wave_name`,
  p.`name` AS `program_name`,
  a.`admission_track`,
  a.`status`,
  COUNT(*) AS `total_applicants`
FROM `ppdb_applicants` a
INNER JOIN `ppdb_waves` w ON w.`id` = a.`wave_id`
INNER JOIN `programs` p ON p.`id` = a.`program_id`
GROUP BY w.`id`, w.`name`, p.`name`, a.`admission_track`, a.`status`;

CREATE OR REPLACE VIEW `v_school_stats` AS
SELECT
  (SELECT COUNT(*) FROM `students` WHERE `status` = 'aktif') AS `active_students`,
  (SELECT COUNT(*) FROM `teachers` WHERE `is_active` = 1 AND `is_certified` = 1) AS `certified_teachers`,
  (SELECT COUNT(*) FROM `achievements`) AS `total_achievements`,
  (SELECT COUNT(*) FROM `ppdb_applicants`) AS `total_ppdb_applicants`,
  (SELECT COUNT(*) FROM `contact_messages` WHERE `status` = 'baru') AS `unread_messages`;

SET FOREIGN_KEY_CHECKS = 1;
