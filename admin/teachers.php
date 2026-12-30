<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_role(['admin', 'humas']);
$pdo = db();

$fields = ['Sains & Tech', 'Sosial', 'Bahasa & Seni'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        set_flash('error', 'Token keamanan tidak valid.');
        redirect('teachers.php');
    }
    $action = (string) ($_POST['action'] ?? '');
    $id = (int) ($_POST['id'] ?? 0);

    if ($action === 'save') {
        $name        = trim((string) ($_POST['full_name'] ?? ''));
        $nip         = trim((string) ($_POST['nip'] ?? '')) ?: null;
        $field       = in_array($_POST['field'] ?? '', $fields, true) ? $_POST['field'] : 'Sains & Tech';
        $role        = trim((string) ($_POST['role_title'] ?? ''));
        $bio         = trim((string) ($_POST['bio'] ?? ''));
        $cert        = !empty($_POST['is_certified']) ? 1 : 0;
        $removePhoto = !empty($_POST['remove_photo']);
        $photoUrl    = trim((string) ($_POST['current_photo'] ?? '')) ?: null;

        if ($name === '' || $role === '') {
            set_flash('error', 'Nama lengkap dan jabatan/mata pelajaran wajib diisi.');
            redirect('teachers.php' . ($id > 0 ? '?edit=' . $id : ''));
        }

        try {
            if ($removePhoto) {
                $photoUrl = null;
            }
            if (!empty($_FILES['photo']) && ($_FILES['photo']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
                $uploaded = handle_file_upload($_FILES['photo'], 'image');
                $photoUrl = $uploaded['relative_path'];
            }

            if ($id > 0) {
                $pdo->prepare(
                    'UPDATE teachers
                     SET full_name=?, nip=?, field=?, role_title=?, bio=?, photo_url=?, is_certified=?
                     WHERE id=?'
                )->execute([$name, $nip, $field, $role, $bio, $photoUrl, $cert, $id]);
                set_flash('success', 'Data guru dan foto berhasil diperbarui.');
            } else {
                $pdo->prepare(
                    'INSERT INTO teachers (full_name, nip, field, role_title, bio, photo_url, is_certified)
                     VALUES (?,?,?,?,?,?,?)'
                )->execute([$name, $nip, $field, $role, $bio, $photoUrl, $cert]);
                set_flash('success', 'Data guru baru berhasil ditambahkan.');
            }
            log_activity($user['id'], 'save_teacher', 'teacher', $name);
        } catch (Throwable $e) {
            error_log('[ADMIN_TEACHERS] ' . $e->getMessage());
            set_flash('error', $e->getMessage());
            redirect('teachers.php' . ($id > 0 ? '?edit=' . $id : ''));
        }
        redirect('teachers.php');
    }

    if ($action === 'delete' && $id > 0) {
        $pdo->prepare('DELETE FROM teachers WHERE id=?')->execute([$id]);
        log_activity($user['id'], 'delete_teacher', 'teacher', (string) $id);
        set_flash('success', 'Data guru dihapus.');
        redirect('teachers.php');
    }
}

$editing = null;
if (!empty($_GET['edit'])) {
    $st = $pdo->prepare('SELECT * FROM teachers WHERE id=? LIMIT 1');
    $st->execute([(int) $_GET['edit']]);
    $editing = $st->fetch() ?: null;
}

$teachers = $pdo->query('SELECT * FROM teachers ORDER BY sort_order ASC, id DESC')->fetchAll();

$pageTitle = 'Tenaga Pendidik';
$activeNav = 'teachers';
require __DIR__ . '/includes/layout_top.php';
?>

<section class="panel">
  <div class="panel__head">
    <h2><?= $editing ? 'Edit Data Guru' : 'Tambah Tenaga Pendidik' ?></h2>
    <?php if ($editing): ?><a href="teachers.php" class="btn btn--outline btn--sm">Batal</a><?php endif; ?>
  </div>
  <form method="post" enctype="multipart/form-data">
    <?= csrf_field() ?>
    <input type="hidden" name="action" value="save" />
    <input type="hidden" name="id" value="<?= (int) ($editing['id'] ?? 0) ?>" />
    <input type="hidden" name="current_photo" value="<?= e($editing['photo_url'] ?? '') ?>" />
    <div class="form-row">
      <div class="field"><label>Nama Lengkap &amp; Gelar *</label><input type="text" name="full_name" value="<?= e($editing['full_name'] ?? '') ?>" required /></div>
      <div class="field"><label>NIP (opsional)</label><input type="text" name="nip" value="<?= e($editing['nip'] ?? '') ?>" /></div>
    </div>
    <div class="form-row">
      <div class="field">
        <label>Bidang Studi</label>
        <select name="field">
          <?php foreach ($fields as $f): ?>
            <option value="<?= e($f) ?>" <?= ($editing['field'] ?? '') === $f ? 'selected' : '' ?>><?= e($f) ?></option>
          <?php endforeach; ?>
        </select>
      </div>
      <div class="field"><label>Jabatan / Mata Pelajaran *</label><input type="text" name="role_title" value="<?= e($editing['role_title'] ?? '') ?>" required /></div>
    </div>
    <div class="form-row">
      <div class="field">
        <label for="teacher-photo">Foto Guru (JPG/PNG/WebP, maks 3 MB)</label>
        <input type="file" id="teacher-photo" name="photo" accept="image/jpeg,image/png,image/webp" />
      </div>
      <div class="field">
        <label>Pratinjau Foto Saat Ini</label>
        <?php if (!empty($editing['photo_url'])): ?>
          <div style="display:flex;align-items:center;gap:0.85rem;">
            <img src="../<?= e(ltrim($editing['photo_url'], '/')) ?>" alt="Foto <?= e($editing['full_name']) ?>" style="width:56px;height:56px;border-radius:50%;object-fit:cover;object-position:center top;border:2px solid #e4ddd0;" />
            <label style="display:flex;align-items:center;gap:0.4rem;font-size:0.82rem;font-weight:500;">
              <input type="checkbox" name="remove_photo" value="1" /> Hapus foto saat ini
            </label>
          </div>
        <?php else: ?>
          <span class="muted">Belum ada foto (akan menampilkan inisial).</span>
        <?php endif; ?>
      </div>
    </div>
    <div class="field"><label>Biografi Singkat</label><textarea name="bio" rows="2"><?= e($editing['bio'] ?? '') ?></textarea></div>
    <label style="display:flex;align-items:center;gap:0.5rem;margin-bottom:1rem;font-size:0.88rem;">
      <input type="checkbox" name="is_certified" value="1" <?= !isset($editing) || (int) $editing['is_certified'] === 1 ? 'checked' : '' ?> />
      Pendidik Bersertifikat
    </label>
    <button type="submit" class="btn btn--gold"><?= $editing ? 'Perbarui Data' : 'Simpan Guru' ?></button>
  </form>
</section>

<section class="panel">
  <div class="panel__head"><h2>Daftar Tenaga Pendidik (<?= count($teachers) ?>)</h2></div>
  <div class="table-wrap">
    <table class="table">
      <thead><tr><th>Foto</th><th>Nama</th><th>Bidang</th><th>Jabatan</th><th>Sertifikasi</th><th>Aksi</th></tr></thead>
      <tbody>
        <?php foreach ($teachers as $t): ?>
          <tr>
            <td>
              <?php if (!empty($t['photo_url'])): ?>
                <img src="../<?= e(ltrim($t['photo_url'], '/')) ?>" alt="<?= e($t['full_name']) ?>" style="width:44px;height:44px;border-radius:50%;object-fit:cover;object-position:center top;border:2px solid #e4ddd0;" />
              <?php else: ?>
                <div style="width:44px;height:44px;border-radius:50%;background:#0f2342;color:#dfbc6d;display:grid;place-items:center;font-weight:700;font-size:0.82rem;">
                  <?= e(strtoupper(substr(trim($t['full_name']), 0, 2))) ?>
                </div>
              <?php endif; ?>
            </td>
            <td><strong><?= e($t['full_name']) ?></strong><br /><span class="muted"><?= e($t['nip'] ?: '-') ?></span></td>
            <td><span class="badge"><?= e($t['field']) ?></span></td>
            <td><?= e($t['role_title']) ?></td>
            <td><span class="badge <?= (int) $t['is_certified'] === 1 ? 'badge--ok' : 'badge--warn' ?>"><?= (int) $t['is_certified'] === 1 ? 'Bersertifikat' : 'Belum' ?></span></td>
            <td class="actions">
              <a href="teachers.php?edit=<?= (int) $t['id'] ?>" class="btn btn--outline btn--sm">Edit</a>
              <form method="post" data-confirm="Hapus data guru ini?">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete" />
                <input type="hidden" name="id" value="<?= (int) $t['id'] ?>" />
                <button class="btn btn--danger btn--sm">Hapus</button>
              </form>
            </td>
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </div>
</section>

<?php require __DIR__ . '/includes/layout_bottom.php'; ?>
