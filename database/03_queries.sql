-- ============================================================================
-- SMA Nusantara Cendekia — Contoh Query Siap Pakai (Prepared-Statement Ready)
-- Gunakan parameter binding (:param / ?) di PDO PHP atau Sequelize/MySQL2
-- ============================================================================

USE `sma_nusantara_cendekia`;

-- 1. Statistik Hero Beranda
SELECT * FROM `v_school_stats`;

-- 2. Profil sekolah + misi
SELECT
  `school_name`, `tagline`, `npsn`, `accreditation`, `principal_name`,
  `principal_quote`, `vision`, `mission_json`, `phone`, `email`, `address`
FROM `school_settings`
WHERE `id` = 1;

-- 3. Daftar fasilitas berdasarkan kategori (filter dinamis)
SELECT `id`, `slug`, `title`, `category`, `label`, `description`, `image_url`
FROM `facilities`
WHERE `is_active` = 1
  AND (`category` = 'akademik') -- ganti dengan parameter :category
ORDER BY `sort_order` ASC;

-- 4. Berita terbit + pencarian FULLTEXT
SELECT `id`, `slug`, `title`, `excerpt`, `cover_image_url`, `category_name`, `published_at`, `view_count`
FROM `v_published_news`
LIMIT 4 OFFSET 0;

SELECT `id`, `title`, `excerpt`, `published_at`
FROM `news`
WHERE `status` = 'published'
  AND MATCH(`title`, `excerpt`, `content`) AGAINST ('robotika' IN NATURAL LANGUAGE MODE);

-- 5. Cek Status PPDB berdasarkan Nomor Registrasi atau NISN
SELECT
  a.`reg_no`,
  a.`full_name`,
  a.`nisn`,
  a.`origin_school`,
  a.`admission_track`,
  p.`name` AS `program_name`,
  w.`name` AS `wave_name`,
  a.`status`,
  a.`status_note`,
  a.`submitted_at`
FROM `ppdb_applicants` a
INNER JOIN `programs` p ON p.`id` = a.`program_id`
INNER JOIN `ppdb_waves` w ON w.`id` = a.`wave_id`
WHERE UPPER(a.`reg_no`) = UPPER('NC-2027-001')
   OR a.`nisn` = 'NC-2027-001'
LIMIT 1;

-- 6. Insert pendaftar PPDB baru + audit log (gunakan dalam TRANSAKSI!)
-- START TRANSACTION;
--   INSERT INTO `ppdb_applicants` (
--     `wave_id`, `program_id`, `reg_no`, `full_name`, `nisn`, `origin_school`,
--     `admission_track`, `parent_name`, `phone_whatsapp`, `email`, `achievement_notes`
--   ) VALUES (
--     1, 1, 'NC-2027-003', 'Andi Saputra', '0083456789', 'SMP Negeri 11 Jakarta',
--     'Reguler Akademik', 'Hendra Saputra', '081311223344', 'andi@contoh.id', NULL
--   );
--   INSERT INTO `ppdb_status_logs` (`applicant_id`, `old_status`, `new_status`, `note`)
--   VALUES (LAST_INSERT_ID(), NULL, 'menunggu_verifikasi', 'Pendaftaran daring diterima');
-- COMMIT;

-- 7. Jadwal pelajaran per kelas (untuk Portal Akademik)
SELECT `day_of_week`, `start_label`, `end_label`, `subject_name`, `teacher_name`, `room_label`
FROM `v_classroom_schedule`
WHERE `classroom_code` = 'X-STEM-1';

-- 8. Ringkasan jumlah pendaftar PPDB untuk dashboard admin
SELECT * FROM `v_ppdb_summary`
ORDER BY `wave_id`, `program_name`;

-- 9. Update status PPDB + catat log riwayat (transaksi)
-- START TRANSACTION;
--   SELECT `status` INTO @old_st FROM `ppdb_applicants` WHERE `id` = 2 FOR UPDATE;
--   UPDATE `ppdb_applicants`
--     SET `status` = 'diterima',
--         `status_note` = 'Selamat, dinyatakan lulus seleksi Gelombang I',
--         `verified_by` = 2,
--         `verified_at` = NOW()
--   WHERE `id` = 2;
--   INSERT INTO `ppdb_status_logs` (`applicant_id`, `old_status`, `new_status`, `note`, `changed_by`)
--   VALUES (2, @old_st, 'diterima', 'Dinyatakan lulus seleksi', 2);
-- COMMIT;

-- 10. Agenda mendatang yang belum lewat
SELECT `id`, `title`, `event_date`, `start_time`, `location`
FROM `agendas`
WHERE `is_public` = 1 AND `event_date` >= CURDATE()
ORDER BY `event_date` ASC
LIMIT 5;
