<?php
declare(strict_types=1);

// ============================================================================
// Konfigurasi Global Aplikasi — SMA Nusantara Cendekia
// ============================================================================

date_default_timezone_set('Asia/Jakarta');

// Mode lingkungan: 'development' atau 'production'
define('APP_ENV', 'production');
define('APP_NAME', 'SMA Nusantara Cendekia');
define('APP_VERSION', '1.0.0');

// Direktori root project
define('ROOT_PATH', dirname(__DIR__));
define('UPLOAD_FOTO_PATH', ROOT_PATH . '/uploads/foto');
define('UPLOAD_DOC_PATH', ROOT_PATH . '/uploads/dokumen');
define('LOG_PATH', ROOT_PATH . '/logs');

// Pastikan folder writable tersedia
foreach ([UPLOAD_FOTO_PATH, UPLOAD_DOC_PATH, LOG_PATH] as $dir) {
    if (!is_dir($dir)) {
        @mkdir($dir, 0755, true);
    }
}

// Konfigurasi error logging (display_errors mati di produksi)
error_reporting(E_ALL);
ini_set('log_errors', '1');
ini_set('error_log', LOG_PATH . '/error.log');
ini_set('display_errors', APP_ENV === 'development' ? '1' : '0');

// Deteksi Base URL otomatis (bisa diganti manual, contoh: 'https://domainanda.com')
if (!defined('BASE_URL')) {
    $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
    $host = $_SERVER['HTTP_HOST'] ?? 'localhost';
    $scriptDir = str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? ''));
    $base = preg_replace('#/(admin|api)(/.*)?$#', '', $scriptDir);
    define('BASE_URL', rtrim($scheme . '://' . $host . $base, '/'));
}

// Batas upload
define('MAX_IMAGE_BYTES', 3 * 1024 * 1024); // 3 MB
define('MAX_DOC_BYTES', 4 * 1024 * 1024);   // 4 MB

// Session aman
if (session_status() === PHP_SESSION_NONE) {
    $isHttps = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');
    session_name('NS_SESSID');
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'domain'   => '',
        'secure'   => $isHttps,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
}
