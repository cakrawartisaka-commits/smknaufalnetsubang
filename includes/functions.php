<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/config/app.php';
require_once dirname(__DIR__) . '/config/database.php';

/** Escape output HTML untuk mencegah XSS */
function e(mixed $value): string
{
    return htmlspecialchars((string) ($value ?? ''), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

/** Generate slug URL yang aman */
function slugify(string $text): string
{
    $text = strtolower(trim($text));
    $text = preg_replace('/[^a-z0-9]+/', '-', $text) ?? '';
    $text = trim($text, '-');
    return $text !== '' ? $text : 'item-' . time();
}

/** Format tanggal Indonesia ringkas */
function format_date_id(?string $datetime): string
{
    if (!$datetime) {
        return '-';
    }
    $ts = strtotime($datetime);
    if ($ts === false) {
        return $datetime;
    }
    $months = [
        1 => 'Januari', 2 => 'Februari', 3 => 'Maret', 4 => 'April',
        5 => 'Mei', 6 => 'Juni', 7 => 'Juli', 8 => 'Agustus',
        9 => 'September', 10 => 'Oktober', 11 => 'November', 12 => 'Desember',
    ];
    return sprintf('%d %s %d', (int) date('j', $ts), $months[(int) date('n', $ts)], (int) date('Y', $ts));
}

/** Label status PPDB yang ramah pengguna */
function ppdb_status_label(string $status): string
{
    return match ($status) {
        'menunggu_verifikasi' => 'Menunggu Verifikasi',
        'terverifikasi'       => 'Terverifikasi',
        'terjadwal_asesmen'   => 'Terjadwal Asesmen',
        'diterima'            => 'Diterima',
        'cadangan'            => 'Cadangan',
        'ditolak'             => 'Ditolak',
        default               => ucfirst(str_replace('_', ' ', $status)),
    };
}

/** CSRF Token */
function csrf_token(): string
{
    if (empty($_SESSION['_csrf_token'])) {
        $_SESSION['_csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['_csrf_token'];
}

function csrf_field(): string
{
    return '<input type="hidden" name="csrf_token" value="' . e(csrf_token()) . '">';
}

function verify_csrf(?string $token = null): bool
{
    $candidate = $token ?? ($_POST['csrf_token'] ?? $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '');
    if (empty($_SESSION['_csrf_token']) || $candidate === '') {
        return false;
    }
    return hash_equals($_SESSION['_csrf_token'], (string) $candidate);
}

/** Flash Notification */
function set_flash(string $type, string $message): void
{
    $_SESSION['_flash'] = ['type' => $type, 'message' => $message];
}

function get_flash(): ?array
{
    if (empty($_SESSION['_flash'])) {
        return null;
    }
    $flash = $_SESSION['_flash'];
    unset($_SESSION['_flash']);
    return $flash;
}

/** Redirect helper */
function redirect(string $path): never
{
    header('Location: ' . $path);
    exit;
}

/** JSON response helper untuk REST API */
function json_response(array $payload, int $status = 200): never
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('X-Content-Type-Options: nosniff');
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

/** Pagination helper */
function paginate(int $total, int $perPage = 10, int $currentPage = 1): array
{
    $perPage = max(1, $perPage);
    $totalPages = max(1, (int) ceil($total / $perPage));
    $page = max(1, min($currentPage, $totalPages));
    $offset = ($page - 1) * $perPage;
    return [
        'total'       => $total,
        'per_page'    => $perPage,
        'page'        => $page,
        'total_pages' => $totalPages,
        'offset'      => $offset,
    ];
}

/** Validasi dan simpan file upload gambar/dokumen secara aman */
function handle_file_upload(array $file, string $type = 'image'): array
{
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
        throw new RuntimeException('File gagal diunggah (kode error: ' . (int) ($file['error'] ?? -1) . ').');
    }

    $maxBytes = $type === 'image' ? MAX_IMAGE_BYTES : MAX_DOC_BYTES;
    if (($file['size'] ?? 0) <= 0 || $file['size'] > $maxBytes) {
        $mb = round($maxBytes / (1024 * 1024), 1);
        throw new RuntimeException("Ukuran file harus antara 1 byte hingga {$mb} MB.");
    }

    $finfo = new finfo(FILEINFO_MIME_TYPE);
    $mime = (string) $finfo->file($file['tmp_name']);

    $allowed = $type === 'image'
        ? ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp']
        : [
            'application/pdf' => 'pdf',
            'image/jpeg'      => 'jpg',
            'image/png'       => 'png',
          ];

    if (!isset($allowed[$mime])) {
        $label = $type === 'image' ? 'JPG, PNG, atau WebP' : 'PDF, JPG, atau PNG';
        throw new RuntimeException("Format file tidak diizinkan. Gunakan {$label}.");
    }

    $ext = $allowed[$mime];
    $safeName = date('Ymd_His') . '_' . bin2hex(random_bytes(8)) . '.' . $ext;
    $targetDir = $type === 'image' ? UPLOAD_FOTO_PATH : UPLOAD_DOC_PATH;
    $targetPath = $targetDir . '/' . $safeName;

    if (!move_uploaded_file($file['tmp_name'], $targetPath)) {
        throw new RuntimeException('Gagal menyimpan file ke direktori server.');
    }

    return [
        'file_name'       => basename((string) ($file['name'] ?? $safeName)),
        'stored_name'     => $safeName,
        'relative_path'   => ($type === 'image' ? 'uploads/foto/' : 'uploads/dokumen/') . $safeName,
        'mime_type'       => $mime,
        'file_size_bytes' => (int) $file['size'],
    ];
}

/** Catat aktivitas ke tabel activity_logs */
function log_activity(?int $userId, string $action, string $entityType, string $entityId = '', array $details = []): void
{
    try {
        $stmt = db()->prepare(
            'INSERT INTO activity_logs (user_id, action, entity_type, entity_id, details, ip_address, user_agent)
             VALUES (:uid, :action, :etype, :eid, :details, :ip, :ua)'
        );
        $stmt->execute([
            ':uid'     => $userId,
            ':action'  => substr($action, 0, 60),
            ':etype'   => substr($entityType, 0, 60),
            ':eid'     => substr($entityId, 0, 64),
            ':details' => $details ? json_encode($details, JSON_UNESCAPED_UNICODE) : null,
            ':ip'      => substr($_SERVER['REMOTE_ADDR'] ?? '', 0, 45),
            ':ua'      => substr($_SERVER['HTTP_USER_AGENT'] ?? '', 0, 255),
        ]);
    } catch (Throwable $e) {
        error_log('[LOG_ACTIVITY_ERROR] ' . $e->getMessage());
    }
}

/** Cek apakah database masih memakai hash placeholder */
function needs_initial_setup(): bool
{
    try {
        $stmt = db()->query("SELECT COUNT(*) FROM users WHERE password_hash LIKE '\$2y\$12\$REPLACE_%'");
        return (int) $stmt->fetchColumn() > 0;
    } catch (Throwable) {
        return false;
    }
}

/** Render daftar tautan pagination sederhana */
function render_pagination(array $meta, string $baseQuery = ''): string
{
    if ($meta['total_pages'] <= 1) {
        return '';
    }
    $sep = $baseQuery !== '' ? '&' : '';
    $html = '<nav class="pager" aria-label="Navigasi halaman">';
    for ($p = 1; $p <= $meta['total_pages']; $p++) {
        $active = $p === $meta['page'] ? ' is-active' : '';
        $html .= '<a class="pager__link' . $active . '" href="?' . e($baseQuery . $sep . 'page=' . $p) . '">' . $p . '</a>';
    }
    $html .= '</nav>';
    return $html;
}
