<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_role(['admin', 'humas']);
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        set_flash('error', 'Token keamanan tidak valid.');
        redirect('facilities.php');
    }
    $action = (string) ($_POST['action'] ?? '');
    $id = (int) ($_POST['id'] ?? 0);

    try {
        if ($action === 'save_facility') {
            $title = trim((string) ($_POST['title'] ?? ''));
            $cat   = in_array($_POST['category'] ?? '', ['akademik', 'seni', 'olahraga'], true) ? $_POST['category'] : 'akademik';
            $label = match ($cat) { 'seni' => 'Seni & Aula', 'olahraga' => 'Olahraga', default => 'Akademik' };
            $desc  = trim((string) ($_POST['description'] ?? ''));
            $img   = trim((string) ($_POST['current_image'] ?? 'assets/hero-campus.jpg'));

            if (!empty($_FILES['image']) && ($_FILES['image']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
                $img = handle_file_upload($_FILES['image'], 'image')['relative_path'];
            }
            $pdo->prepare('INSERT INTO facilities (slug, title, category, label, description, image_url) VALUES (?,?,?,?,?,?)')
                ->execute([slugify($title) . '-' . substr(bin2hex(random_bytes(2)), 0, 4), $title, $cat, $label, $desc, $img]);
            set_flash('success', 'Fasilitas berhasil ditambahkan.');
            redirect('facilities.php');
        }

        if ($action === 'delete_facility' && $id > 0) {
            $pdo->prepare('DELETE FROM facilities WHERE id=?')->execute([$id]);
            set_flash('success', 'Fasilitas dihapus.');
            redirect('facilities.php');
        }

        if ($action === 'save_gallery') {
            $title   = trim((string) ($_POST['title'] ?? ''));
            $caption = trim((string) ($_POST['caption'] ?? ''));
            $album   = trim((string) ($_POST['album'] ?? 'Kampus'));
            $isWide  = !empty($_POST['is_wide']) ? 1 : 0;
            $up      = handle_file_upload($_FILES['photo'] ?? [], 'image');
            $pdo->prepare('INSERT INTO gallery (title, caption, image_url, album, is_wide, uploaded_by) VALUES (?,?,?,?,?,?)')
                ->execute([$title, $caption, $up['relative_path'], $album, $isWide, $user['id']]);
            set_flash('success', 'Foto galeri berhasil diunggah.');
            redirect('facilities.php');
        }

        if ($action === 'delete_gallery' && $id > 0) {
            $pdo->prepare('DELETE FROM gallery WHERE id=?')->execute([$id]);
            set_flash('success', 'Foto galeri dihapus.');
            redirect('facilities.php');
        }
    } catch (Throwable $e) {
        error_log('[ADMIN_FACILITIES] ' . $e->getMessage());
        set_flash('error', $e->getMessage());
        redirect('facilities.php');
    }
}

$facilities = $pdo->query('SELECT * FROM facilities ORDER BY sort_order ASC, id DESC')->fetchAll();
$gallery = $pdo->query('SELECT * FROM gallery ORDER BY sort_order ASC, id DESC')->fetchAll();

$pageTitle = 'Fasilitas & Galeri Kampus';
$activeNav = 'facilities';
require __DIR__ . '/includes/layout_top.php';
?>

<div class="grid-2">
  <section class="panel">
    <div class="panel__head"><h2>Tambah Fasilitas</h2></div>
    <form method="post" enctype="multipart/form-data">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="save_facility" />
      <div class="field"><label>Nama Fasilitas *</label><input type="text" name="title" required /></div>
      <div class="field">
        <label>Kategori</label>
        <select name="category">
          <option value="akademik">Akademik</option>
          <option value="seni">Seni &amp; Aula</option>
          <option value="olahraga">Olahraga</option>
        </select>
      </div>
      <div class="field"><label>Deskripsi *</label><textarea name="description" rows="2" required></textarea></div>
      <div class="field"><label>Foto (opsional, maks 3 MB)</label><input type="file" name="image" accept="image/jpeg,image/png,image/webp" /></div>
      <button type="submit" class="btn btn--gold">Simpan Fasilitas</button>
    </form>
  </section>

  <section class="panel">
    <div class="panel__head"><h2>Unggah Foto Galeri</h2></div>
    <form method="post" enctype="multipart/form-data">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="save_gallery" />
      <div class="form-row">
        <div class="field"><label>Judul *</label><input type="text" name="title" required /></div>
        <div class="field"><label>Album</label><input type="text" name="album" value="Kampus" /></div>
      </div>
      <div class="field"><label>Keterangan Foto (Caption) *</label><input type="text" name="caption" required /></div>
      <div class="field"><label>File Foto (JPG/PNG/WebP, maks 3 MB) *</label><input type="file" name="photo" accept="image/jpeg,image/png,image/webp" required /></div>
      <label style="display:flex;align-items:center;gap:0.5rem;margin-bottom:1rem;font-size:0.86rem;">
        <input type="checkbox" name="is_wide" value="1" /> Tampilkan lebar (2 kolom di desktop)
      </label>
      <button type="submit" class="btn btn--navy">Unggah ke Galeri</button>
    </form>
  </section>
</div>

<section class="panel">
  <div class="panel__head"><h2>Daftar Fasilitas (<?= count($facilities) ?>)</h2></div>
  <div class="table-wrap">
    <table class="table">
      <thead><tr><th>Foto</th><th>Fasilitas</th><th>Kategori</th><th>Deskripsi</th><th>Aksi</th></tr></thead>
      <tbody>
        <?php foreach ($facilities as $f): ?>
          <tr>
            <td><img class="thumb" src="../<?= e(ltrim($f['image_url'], '/')) ?>" alt="" /></td>
            <td><strong><?= e($f['title']) ?></strong></td>
            <td><span class="badge"><?= e($f['label']) ?></span></td>
            <td class="muted"><?= e($f['description']) ?></td>
            <td>
              <form method="post" data-confirm="Hapus fasilitas ini?">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete_facility" />
                <input type="hidden" name="id" value="<?= (int) $f['id'] ?>" />
                <button class="btn btn--danger btn--sm">Hapus</button>
              </form>
            </td>
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </div>
</section>

<section class="panel">
  <div class="panel__head"><h2>Galeri Foto (<?= count($gallery) ?>)</h2></div>
  <div class="table-wrap">
    <table class="table">
      <thead><tr><th>Foto</th><th>Judul &amp; Caption</th><th>Album</th><th>Aksi</th></tr></thead>
      <tbody>
        <?php foreach ($gallery as $g): ?>
          <tr>
            <td><img class="thumb" src="../<?= e(ltrim($g['image_url'], '/')) ?>" alt="" /></td>
            <td><strong><?= e($g['title']) ?></strong><br /><span class="muted"><?= e($g['caption']) ?></span></td>
            <td><span class="badge"><?= e($g['album']) ?></span></td>
            <td>
              <form method="post" data-confirm="Hapus foto galeri ini?">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete_gallery" />
                <input type="hidden" name="id" value="<?= (int) $g['id'] ?>" />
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
