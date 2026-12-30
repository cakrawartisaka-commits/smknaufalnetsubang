<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
require_role(['admin', 'operator_ppdb']);

$docId = (int) ($_GET['id'] ?? 0);
if ($docId <= 0) {
    http_response_code(400);
    exit('ID dokumen tidak valid.');
}

$stmt = db()->prepare('SELECT file_name, file_path, mime_type FROM ppdb_documents WHERE id = :id LIMIT 1');
$stmt->execute([':id' => $docId]);
$doc = $stmt->fetch();

if (!$doc) {
    http_response_code(404);
    exit('Dokumen tidak ditemukan.');
}

// Cegah path traversal
$baseReal = realpath(UPLOAD_DOC_PATH);
$fileReal = realpath(ROOT_PATH . '/' . ltrim($doc['file_path'], '/'));
if (!$baseReal || !$fileReal || !str_starts_with($fileReal, $baseReal) || !is_file($fileReal)) {
    http_response_code(404);
    exit('File fisik tidak ditemukan di server.');
}

$downloadName = preg_replace('/[^a-zA-Z0-9._-]/', '_', (string) $doc['file_name']) ?: 'dokumen';
header('Content-Type: ' . $doc['mime_type']);
header('Content-Disposition: attachment; filename="' . $downloadName . '"');
header('Content-Length: ' . filesize($fileReal));
header('X-Content-Type-Options: nosniff');
readfile($fileReal);
exit;
