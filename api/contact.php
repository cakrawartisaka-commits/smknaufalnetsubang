<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/functions.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    json_response(['ok' => false, 'message' => 'Metode tidak diizinkan.'], 405);
}

$input = json_decode((string) file_get_contents('php://input'), true);
if (!is_array($input)) {
    $input = $_POST;
}

$csrfCandidate = $input['csrf_token'] ?? ($_SERVER['HTTP_X_CSRF_TOKEN'] ?? null);
if (!verify_csrf($csrfCandidate ? (string) $csrfCandidate : null)) {
    json_response(['ok' => false, 'message' => 'Token keamanan tidak valid. Muat ulang halaman.'], 403);
}

$type = (string) ($input['type'] ?? 'contact');

try {
    $pdo = db();

    if ($type === 'newsletter') {
        $email = trim((string) ($input['email'] ?? ''));
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            json_response(['ok' => false, 'message' => 'Format alamat email tidak valid.'], 422);
        }
        $stmt = $pdo->prepare(
            'INSERT INTO newsletter_subscribers (email, status)
             VALUES (:email, "aktif")
             ON DUPLICATE KEY UPDATE status = "aktif", unsubscribed_at = NULL'
        );
        $stmt->execute([':email' => $email]);
        json_response(['ok' => true, 'message' => 'Anda berhasil berlangganan buletin bulanan sekolah.']);
    }

    $name    = trim((string) ($input['name'] ?? ''));
    $email   = trim((string) ($input['email'] ?? ''));
    $topic   = trim((string) ($input['topic'] ?? 'Informasi Umum'));
    $message = trim((string) ($input['message'] ?? ''));

    if (mb_strlen($name) < 2 || !filter_var($email, FILTER_VALIDATE_EMAIL) || mb_strlen($message) < 5) {
        json_response(['ok' => false, 'message' => 'Mohon lengkapi nama, email valid, dan isi pesan.'], 422);
    }

    $pdo->prepare(
        'INSERT INTO contact_messages (full_name, email, topic, message, status)
         VALUES (:name, :email, :topic, :msg, "baru")'
    )->execute([
        ':name'  => $name,
        ':email' => $email,
        ':topic' => $topic !== '' ? $topic : 'Informasi Umum',
        ':msg'   => $message,
    ]);

    json_response(['ok' => true, 'message' => "Terima kasih, {$name}. Pesan Anda telah diterima oleh tim humas."], 201);
} catch (Throwable $e) {
    error_log('[API_CONTACT] ' . $e->getMessage());
    json_response(['ok' => false, 'message' => 'Gagal menyimpan pesan. Silakan coba lagi nanti.'], 500);
}
