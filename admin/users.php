<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_role(['admin']);
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        set_flash('error', 'Token keamanan tidak valid.');
        redirect('users.php');
    }
    $action = (string) ($_POST['action'] ?? '');
    $id = (int) ($_POST['id'] ?? 0);

    if ($action === 'create') {
        $name   = trim((string) ($_POST['full_name'] ?? ''));
        $email  = trim((string) ($_POST['email'] ?? ''));
        $roleId = (int) ($_POST['role_id'] ?? 3);
        $pass   = (string) ($_POST['password'] ?? '');
        if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($pass) < 8) {
            set_flash('error', 'Isi nama, email valid, dan password minimal 8 karakter.');
        } else {
            try {
                $hash = password_hash($pass, PASSWORD_BCRYPT, ['cost' => 12]);
                $pdo->prepare('INSERT INTO users (role_id, full_name, email, password_hash, is_active) VALUES (?,?,?,?,1)')
                    ->execute([$roleId, $name, $email, $hash]);
                log_activity($user['id'], 'create_user', 'user', $email);
                set_flash('success', "Akun {$email} berhasil ditambahkan.");
            } catch (Throwable) {
                set_flash('error', 'Email sudah digunakan atau gagal menyimpan akun.');
            }
        }
        redirect('users.php');
    }

    if ($action === 'toggle' && $id > 0 && $id !== $user['id']) {
        $pdo->prepare('UPDATE users SET is_active = IF(is_active = 1, 0, 1) WHERE id = ?')->execute([$id]);
        set_flash('success', 'Status akun diperbarui.');
        redirect('users.php');
    }

    if ($action === 'reset_password' && $id > 0) {
        $newPass = (string) ($_POST['new_password'] ?? '');
        if (strlen($newPass) < 8) {
            set_flash('error', 'Password baru minimal 8 karakter.');
        } else {
            $hash = password_hash($newPass, PASSWORD_BCRYPT, ['cost' => 12]);
            $pdo->prepare('UPDATE users SET password_hash=? WHERE id=?')->execute([$hash, $id]);
            log_activity($user['id'], 'reset_password', 'user', (string) $id);
            set_flash('success', 'Password berhasil diperbarui.');
        }
        redirect('users.php');
    }
}

$roles = $pdo->query('SELECT id, name FROM roles ORDER BY id ASC')->fetchAll();
$users = $pdo->query(
    'SELECT u.id, u.full_name, u.email, u.is_active, u.last_login_at, r.name AS role_name
     FROM users u INNER JOIN roles r ON r.id = u.role_id
     ORDER BY u.id ASC'
)->fetchAll();

$pageTitle = 'Pengguna & Hak Akses (RBAC)';
$activeNav = 'users';
require __DIR__ . '/includes/layout_top.php';
?>

<section class="panel">
  <div class="panel__head"><h2>Tambah Pengguna Baru</h2></div>
  <form method="post" autocomplete="off">
    <?= csrf_field() ?>
    <input type="hidden" name="action" value="create" />
    <div class="form-row">
      <div class="field"><label>Nama Lengkap *</label><input type="text" name="full_name" required /></div>
      <div class="field"><label>Email *</label><input type="email" name="email" required /></div>
    </div>
    <div class="form-row">
      <div class="field">
        <label>Peran (Role)</label>
        <select name="role_id">
          <?php foreach ($roles as $r): ?>
            <option value="<?= (int) $r['id'] ?>"><?= e($r['name']) ?></option>
          <?php endforeach; ?>
        </select>
      </div>
      <div class="field"><label>Password Awal (min. 8 karakter) *</label><input type="password" name="password" minlength="8" required /></div>
    </div>
    <button type="submit" class="btn btn--gold">Buat Akun</button>
  </form>
</section>

<section class="panel">
  <div class="panel__head"><h2>Daftar Pengguna (<?= count($users) ?>)</h2></div>
  <div class="table-wrap">
    <table class="table">
      <thead><tr><th>Nama</th><th>Email</th><th>Role</th><th>Status</th><th>Login Terakhir</th><th>Aksi</th></tr></thead>
      <tbody>
        <?php foreach ($users as $u): ?>
          <tr>
            <td><strong><?= e($u['full_name']) ?></strong></td>
            <td><?= e($u['email']) ?></td>
            <td><span class="badge"><?= e($u['role_name']) ?></span></td>
            <td><span class="badge <?= (int) $u['is_active'] === 1 ? 'badge--ok' : 'badge--err' ?>"><?= (int) $u['is_active'] === 1 ? 'Aktif' : 'Nonaktif' ?></span></td>
            <td class="muted"><?= e($u['last_login_at'] ?: '-') ?></td>
            <td class="actions">
              <?php if ((int) $u['id'] !== $user['id']): ?>
                <form method="post">
                  <?= csrf_field() ?>
                  <input type="hidden" name="action" value="toggle" />
                  <input type="hidden" name="id" value="<?= (int) $u['id'] ?>" />
                  <button class="btn btn--outline btn--sm"><?= (int) $u['is_active'] === 1 ? 'Nonaktifkan' : 'Aktifkan' ?></button>
                </form>
              <?php endif; ?>
              <form method="post" style="display:flex;gap:0.3rem;">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="reset_password" />
                <input type="hidden" name="id" value="<?= (int) $u['id'] ?>" />
                <input type="password" name="new_password" placeholder="Pass baru" minlength="8" required style="width:110px;padding:0.28rem 0.5rem;border:1px solid #e4ddd0;border-radius:6px;" />
                <button class="btn btn--navy btn--sm">Reset</button>
              </form>
            </td>
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </div>
</section>

<?php require __DIR__ . '/includes/layout_bottom.php'; ?>
