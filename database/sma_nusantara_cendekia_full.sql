-- ============================================================================
-- SMA Nusantara Cendekia — ALL-IN-ONE IMPORT (XAMPP / Lokal)
-- Cukup impor 1 file ini di phpMyAdmin: membuat database + 26 tabel + data awal + 4 views
-- Kompatibel: MySQL 8.0+ & MariaDB 10.4+ (XAMPP)
-- ============================================================================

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

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- DATA AWAL (SEED DATA)
-- ============================================================================

-- ============================================================================
-- SMA Nusantara Cendekia — Initial Seed Data
-- Sinkron dengan data tampilan pada index.html & app.js
-- ============================================================================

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
