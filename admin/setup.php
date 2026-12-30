<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';

// Hanya boleh diakses ketika database masih berisi hash placeholder awal!
if (!needs_initial_setup()) {
    set_flash('info', 'Inisialisasi kata sandi sudah selesai. Silakan masuk.');
    redirect('login.php');
}

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        $error = 'Token CSRF tidak valid.';
    } else {
        $adminPass = (string) ($_POST['admin_password'] ?? '');
        $confirm   = (string) ($_POST['admin_password_confirm'] ?? '');
        if (strlen($adminPass) < 8) {
            $error = 'Kata sandi minimal 8 karakter.';
        } elseif ($adminPass !== $confirm) {
            $error = 'Konfirmasi kata sandi tidak cocok.';
        } else {
            $hash = password_hash($adminPass, PASSWORD_BCRYPT, ['cost' => 12]);
            $stmt = db()->prepare(
                "UPDATE users SET password_hash = :hash WHERE password_hash LIKE '\$2y\$12\$REPLACE_%'"
            );
            $stmt->execute([':hash' => $hash]);
            log_activity(null, 'initial_setup', 'users', 'all');
            set_flash('success', 'Kata sandi awal berhasil diaktifkan! Silakan masuk dengan admin@nusantaracendekia.sch.id.');
            redirect('login.php');
        }
    }
}
?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Setup Awal Admin — <?= e(APP_NAME) ?></title>
  <link rel="stylesheet" href="admin.css" />
</head>
<body class="auth-body">
  <main class="auth-card">
    <div class="auth-brand">
      <img src="../assets/crest.svg" alt="Lambang sekolah" width="48" height="48" />
      <div>
        <h1>Setup Awal Panel Admin</h1>
        <p><?= e(APP_NAME) ?></p>
      </div>
    </div>
    <p class="auth-note">
      Halaman satu-kali ini aktif karena data seed SQL masih menggunakan placeholder hash. Tetapkan kata sandi awal untuk akun admin, operator PPDB, dan humas.
    </p>
    <?php if ($error): ?>
      <div class="alert alert--error"><?= e($error) ?></div>
    <?php endif; ?>
    <form method="post" autocomplete="off">
      <?= csrf_field() ?>
      <div class="field">
        <label for="admin_password">Kata Sandi Awal (min. 8 karakter)</label>
        <input type="password" id="admin_password" name="admin_password" required minlength="8" />
      </div>
      <div class="field">
        <label for="admin_password_confirm">Konfirmasi Kata Sandi</label>
        <input type="password" id="admin_password_confirm" name="admin_password_confirm" required minlength="8" />
      </div>
      <button type="submit" class="btn btn--gold btn--block">Aktifkan Akun &amp; Lanjut Login</button>
    </form>
  </main>
</body>
</html>
