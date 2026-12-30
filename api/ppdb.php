<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/functions.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    json_response(['ok' => false, 'message' => 'Metode tidak diizinkan.'], 405);
}

// Ambil input JSON atau FormData (multipart untuk upload berkas)
$isJson = str_contains($_SERVER['CONTENT_TYPE'] ?? '', 'application/json');
$input = $isJson ? (json_decode((string) file_get_contents('php://input'), true) ?: []) : $_POST;

$csrfCandidate = $input['csrf_token'] ?? ($_SERVER['HTTP_X_CSRF_TOKEN'] ?? null);
if (!verify_csrf($csrfCandidate ? (string) $csrfCandidate : null)) {
    json_response(['ok' => false, 'message' => 'Sesi formulir tidak valid. Muat ulang halaman lalu coba kembali.'], 403);
}

$name    = trim((string) ($input['name'] ?? ''));
$nisn    = trim((string) ($input['nisn'] ?? ''));
$school  = trim((string) ($input['school'] ?? ''));
$track   = trim((string) ($input['track'] ?? ''));
$program = trim((string) ($input['program'] ?? ''));
$parent  = trim((string) ($input['parent'] ?? ''));
$phone   = trim((string) ($input['phone'] ?? ''));
$email   = trim((string) ($input['email'] ?? ''));
$notes   = trim((string) ($input['notes'] ?? ''));

$errors = [];
if (mb_strlen($name) < 3) $errors['name'] = 'Nama lengkap minimal 3 karakter.';
if (!preg_match('/^\d{10}$/', $nisn)) $errors['nisn'] = 'NISN harus terdiri dari 10 digit angka.';
if (mb_strlen($school) < 3) $errors['school'] = 'Asal sekolah wajib diisi.';

$allowedTracks = ['Reguler Akademik', 'Prestasi Akademik / Non-Akademik', 'Beasiswa Nusantara'];
if (!in_array($track, $allowedTracks, true)) $errors['track'] = 'Jalur pendaftaran tidak valid.';
if ($program === '') $errors['program'] = 'Peminatan utama wajib dipilih.';
if (mb_strlen($parent) < 3) $errors['parent'] = 'Nama orang tua/wali wajib diisi.';
if (!preg_match('/^(\+62|0)\d{8,13}$/', preg_replace('/[\s-]/', '', $phone) ?? '')) {
    $errors['phone'] = 'Nomor WhatsApp tidak valid.';
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) $errors['email'] = 'Format email tidak valid.';

if ($errors) {
    json_response(['ok' => false, 'message' => 'Mohon periksa kembali isian formulir.', 'errors' => $errors], 422);
}

// Pemetaan nama peminatan dari form frontend ke code program
$programCodeMap = [
    'STEM (Sains & Rekayasa)'     => 'STEM',
    'Ekonomi, Hukum & Humaniora'  => 'EKO',
    'Bahasa, Diplomasi & Seni'    => 'BHS',
    'Bilingual Global Scholars'   => 'BGS',
];

try {
    $pdo = db();

    // Cari gelombang aktif
    $wave = $pdo->query(
        'SELECT id, name FROM ppdb_waves WHERE is_open = 1 ORDER BY start_date DESC LIMIT 1'
    )->fetch();
    if (!$wave) {
        $wave = $pdo->query('SELECT id, name FROM ppdb_waves ORDER BY id DESC LIMIT 1')->fetch();
    }
    if (!$wave) {
        json_response(['ok' => false, 'message' => 'Belum ada gelombang PPDB yang aktif.'], 400);
    }

    // Cari program
    $mappedCode = $programCodeMap[$program] ?? $program;
    $pStmt = $pdo->prepare(
        'SELECT id, name FROM programs WHERE code = :code OR name = :name LIMIT 1'
    );
    $pStmt->execute([':code' => $mappedCode, ':name' => $program]);
    $progRow = $pStmt->fetch();
    if (!$progRow) {
        json_response(['ok' => false, 'message' => 'Program peminatan tidak ditemukan.'], 422);
    }

    // Cek duplikasi NISN di gelombang yang sama
    $dupStmt = $pdo->prepare('SELECT reg_no FROM ppdb_applicants WHERE nisn = :nisn AND wave_id = :wid LIMIT 1');
    $dupStmt->execute([':nisn' => $nisn, ':wid' => $wave['id']]);
    if ($existing = $dupStmt->fetch()) {
        json_response([
            'ok'      => false,
            'message' => "NISN ini sudah terdaftar pada gelombang aktif dengan nomor {$existing['reg_no']}.",
        ], 409);
    }

    $pdo->beginTransaction();

    // Generate nomor registrasi berurutan
    $countStmt = $pdo->query('SELECT COALESCE(MAX(id), 0) + 1 FROM ppdb_applicants FOR UPDATE');
    $seq = (int) $countStmt->fetchColumn();
    $regNo = sprintf('NC-%s-%03d', date('Y', strtotime('+1 year')), $seq);

    $insert = $pdo->prepare(
        'INSERT INTO ppdb_applicants (
            wave_id, program_id, reg_no, full_name, nisn, origin_school,
            admission_track, parent_name, phone_whatsapp, email, achievement_notes,
            status, status_note
         ) VALUES (
            :wid, :pid, :reg, :name, :nisn, :school,
            :track, :parent, :phone, :email, :notes,
            :status, :status_note
         )'
    );
    $insert->execute([
        ':wid'         => $wave['id'],
        ':pid'         => $progRow['id'],
        ':reg'         => $regNo,
        ':name'        => $name,
        ':nisn'        => $nisn,
        ':school'      => $school,
        ':track'       => $track,
        ':parent'      => $parent,
        ':phone'       => $phone,
        ':email'       => $email,
        ':notes'       => $notes !== '' ? $notes : null,
        ':status'      => 'menunggu_verifikasi',
        ':status_note' => 'Diterima — Menunggu Verifikasi Berkas',
    ]);
    $applicantId = (int) $pdo->lastInsertId();

    $pdo->prepare(
        'INSERT INTO ppdb_status_logs (applicant_id, old_status, new_status, note)
         VALUES (:aid, NULL, :new_st, :note)'
    )->execute([
        ':aid'    => $applicantId,
        ':new_st' => 'menunggu_verifikasi',
        ':note'   => 'Pendaftaran daring diterima melalui website',
    ]);

    // Upload dokumen opsional (mis. rapor / sertifikat)
    $uploadedDoc = null;
    if (!empty($_FILES['document']) && ($_FILES['document']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
        $docType = (string) ($input['doc_type'] ?? 'rapor');
        $allowedTypes = ['ijazah_skl', 'rapor', 'kartu_keluarga', 'akta_lahir', 'sertifikat_prestasi', 'pas_foto'];
        if (!in_array($docType, $allowedTypes, true)) {
            $docType = 'rapor';
        }
        $meta = handle_file_upload($_FILES['document'], 'document');
        $pdo->prepare(
            'INSERT INTO ppdb_documents (applicant_id, doc_type, file_name, file_path, mime_type, file_size_bytes)
             VALUES (:aid, :dtype, :fname, :fpath, :mime, :size)'
        )->execute([
            ':aid'   => $applicantId,
            ':dtype' => $docType,
            ':fname' => $meta['file_name'],
            ':fpath' => $meta['relative_path'],
            ':mime'  => $meta['mime_type'],
            ':size'  => $meta['file_size_bytes'],
        ]);
        $uploadedDoc = $meta['file_name'];
    }

    $pdo->commit();

    json_response([
        'ok'   => true,
        'data' => [
            'regNo'       => $regNo,
            'name'        => $name,
            'nisn'        => $nisn,
            'school'      => $school,
            'track'       => $track,
            'program'     => $progRow['name'],
            'parent'      => $parent,
            'phone'       => $phone,
            'email'       => $email,
            'status'      => 'Diterima — Menunggu Verifikasi Berkas',
            'uploadedDoc' => $uploadedDoc,
            'createdAt'   => date('c'),
        ],
    ], 201);
} catch (Throwable $e) {
    if (isset($pdo) && $pdo instanceof PDO && $pdo->inTransaction()) {
        $pdo->rollBack();
    }
    error_log('[API_PPDB] ' . $e->getMessage());
    json_response(['ok' => false, 'message' => $e->getMessage() ?: 'Terjadi kesalahan saat menyimpan pendaftaran.'], 500);
}
