<?php
declare(strict_types=1);

// ============================================================================
// Koneksi Database PDO (MySQL / MariaDB)
// Sesuaikan nilai di bawah untuk XAMPP lokal atau hosting cPanel Anda.
// ============================================================================

define('DB_HOST', getenv('DB_HOST') ?: 'ep0ude.h.filess.io');
define('DB_PORT', getenv('DB_PORT') ?: '3307');
define('DB_NAME', getenv('DB_NAME') ?: 'smknaufalnet_fellowpale');
define('DB_USER', getenv('DB_USER') ?: 'smknaufalnet_fellowpale');
define('DB_PASS', getenv('DB_PASS') ?: '30af5820220f60aaf4b66d48d37e2ff53fedf054');
define('DB_CHARSET', 'utf8mb4');

/**
 * Mengembalikan instance PDO tunggal (singleton) dengan prepared statements asli.
 */
function db(): PDO
{
    static $pdo = null;
    if ($pdo instanceof PDO) {
        return $pdo;
    }

    $dsn = sprintf(
        'mysql:host=%s;port=%s;dbname=%s;charset=%s',
        DB_HOST,
        DB_PORT,
        DB_NAME,
        DB_CHARSET
    );

    $options = [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES   => false,
    ];

    try {
        $pdo = new PDO($dsn, DB_USER, DB_PASS, $options);
        $pdo->exec("SET time_zone = '+07:00'");
        return $pdo;
    } catch (PDOException $e) {
        error_log('[DB_ERROR] ' . $e->getMessage());
        throw new RuntimeException('Koneksi database gagal. Periksa konfigurasi config/database.php.');
    }
}
