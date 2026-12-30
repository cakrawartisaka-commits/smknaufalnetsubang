<?php
declare(strict_types=1);

require_once __DIR__ . '/functions.php';

/** Mengambil data user yang sedang login */
function current_user(): ?array
{
    return $_SESSION['user'] ?? null;
}

/** Login menggunakan email & password_verify() */
function attempt_login(string $email, string $password): bool
{
    $stmt = db()->prepare(
        'SELECT u.id, u.full_name, u.email, u.password_hash, u.is_active,
                r.code AS role_code, r.name AS role_name
         FROM users u
         INNER JOIN roles r ON r.id = u.role_id
         WHERE u.email = :email
         LIMIT 1'
    );
    $stmt->execute([':email' => trim($email)]);
    $user = $stmt->fetch();

    if (!$user || (int) $user['is_active'] !== 1) {
        return false;
    }
    if (!password_verify($password, $user['password_hash'])) {
        return false;
    }

    session_regenerate_id(true);
    $_SESSION['user'] = [
        'id'        => (int) $user['id'],
        'full_name' => $user['full_name'],
        'email'     => $user['email'],
        'role_code' => $user['role_code'],
        'role_name' => $user['role_name'],
    ];

    db()->prepare('UPDATE users SET last_login_at = NOW() WHERE id = :id')
        ->execute([':id' => $user['id']]);
    log_activity((int) $user['id'], 'login', 'user', (string) $user['id']);

    return true;
}

/** Logout aman */
function logout_user(): void
{
    $user = current_user();
    if ($user) {
        log_activity((int) $user['id'], 'logout', 'user', (string) $user['id']);
    }
    $_SESSION = [];
    if (ini_get('session.use_cookies')) {
        $params = session_get_cookie_params();
        setcookie(
            session_name(),
            '',
            time() - 42000,
            $params['path'],
            $params['domain'],
            $params['secure'],
            $params['httponly']
        );
    }
    session_destroy();
}

/** Wajib login untuk mengakses halaman admin */
function require_login(): array
{
    $user = current_user();
    if (!$user) {
        set_flash('error', 'Silakan masuk terlebih dahulu untuk mengakses panel admin.');
        redirect('login.php');
    }
    return $user;
}

/** Cek role user */
function has_role(array $allowedRoles): bool
{
    $user = current_user();
    if (!$user) {
        return false;
    }
    return in_array($user['role_code'], $allowedRoles, true);
}

/** Wajib memiliki salah satu role tertentu */
function require_role(array $allowedRoles): array
{
    $user = require_login();
    if (!in_array($user['role_code'], $allowedRoles, true)) {
        http_response_code(403);
        set_flash('error', 'Anda tidak memiliki hak akses ke modul tersebut.');
        redirect('index.php');
    }
    return $user;
}
