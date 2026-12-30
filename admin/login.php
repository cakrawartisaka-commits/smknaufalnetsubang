<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';

if (current_user()) {
    redirect('index.php');
}

if (needs_initial_setup()) {
    redirect('setup.php');
}

$error = '';
$emailVal = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $emailVal = trim((string) ($_POST['email'] ?? ''));
    $password = (string) ($_POST['password'] ?? '');

    if (!verify_csrf()) {
        $error = 'Token keamanan tidak valid. Muat ulang halaman.';
    } elseif ($emailVal === '' || $password === '') {
        $error = 'Email dan kata sandi wajib diisi.';
    } elseif (attempt_login($emailVal, $password)) {
        redirect('index.php');
    } else {
        $error = 'Email atau kata sandi salah, atau akun tidak aktif.';
    }
}

$flash = get_flash();
?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Login Admin — <?= e(APP_NAME) ?></title>
  <link rel="icon" type="image/svg+xml" href="../assets/crest.svg" />
  <link rel="stylesheet" href="admin.css" />
</head>
<body class="auth-body">
  <main class="auth-card">
    <div class="auth-brand">
      <img src="../assets/crest.svg" alt="Lambang <?= e(APP_NAME) ?>" width="50" height="50" />
      <div>
        <h1>Panel Administrator</h1>
        <p><?= e(APP_NAME) ?></p>
      </div>
    </div>

    <?php if ($flash): ?>
      <div class="alert alert--<?= e($flash['type']) ?>"><?= e($flash['message']) ?></div>
    <?php endif; ?>
    <?php if ($error): ?>
      <div class="alert alert--error"><?= e($error) ?></div>
    <?php endif; ?>

    <form method="post" novalidate>
      <?= csrf_field() ?>
      <div class="field">
        <label for="email">Email Akun</label>
        <input type="email" id="email" name="email" value="<?= e($emailVal) ?>" placeholder="admin@nusantaracendekia.sch.id" required autofocus />
      </div>
      <div class="field">
        <label for="password">Kata Sandi</label>
        <input type="password" id="password" name="password" placeholder="Masukkan kata sandi" required />
      </div>
      <button type="submit" class="btn btn--gold btn--block">Masuk ke Dashboard</button>
    </form>

    <div class="auth-footer">
      <a href="../index.html">← Kembali ke Website Sekolah</a>
    </div>
  </main>
</body>
</html>
