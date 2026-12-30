<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_role(['admin', 'humas']);
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        set_flash('error', 'Token keamanan tidak valid.');
        redirect('news.php');
    }
    $action = (string) ($_POST['action'] ?? '');
    $id = (int) ($_POST['id'] ?? 0);

    if ($action === 'delete' && $id > 0) {
        $pdo->prepare('DELETE FROM news WHERE id = :id')->execute([':id' => $id]);
        log_activity($user['id'], 'delete_news', 'news', (string) $id);
        set_flash('success', 'Berita berhasil dihapus.');
        redirect('news.php');
    }

    if ($action === 'save') {
        $title   = trim((string) ($_POST['title'] ?? ''));
        $catId   = (int) ($_POST['category_id'] ?? 1);
        $excerpt = trim((string) ($_POST['excerpt'] ?? ''));
        $content = trim((string) ($_POST['content'] ?? ''));
        $status  = in_array($_POST['status'] ?? '', ['draft', 'published', 'archived'], true) ? $_POST['status'] : 'draft';
        $cover   = trim((string) ($_POST['current_cover'] ?? 'assets/hero-campus.jpg'));

        if ($title === '' || $excerpt === '' || $content === '') {
            set_flash('error', 'Judul, ringkasan, dan isi artikel wajib diisi.');
            redirect('news.php' . ($id > 0 ? '?edit=' . $id : ''));
        }

        try {
            if (!empty($_FILES['cover_image']) && ($_FILES['cover_image']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
                $up = handle_file_upload($_FILES['cover_image'], 'image');
                $cover = $up['relative_path'];
            }

            if ($id > 0) {
                $stmt = $pdo->prepare(
                    'UPDATE news SET category_id = :cat, title = :title, excerpt = :exc, content = :cnt,
                     cover_image_url = :cov, status = :st,
                     published_at = IF(:st2 = "published" AND published_at IS NULL, NOW(), published_at)
                     WHERE id = :id'
                );
                $stmt->execute([
                    ':cat' => $catId, ':title' => $title, ':exc' => $excerpt, ':cnt' => $content,
                    ':cov' => $cover, ':st' => $status, ':st2' => $status, ':id' => $id,
                ]);
                log_activity($user['id'], 'update_news', 'news', (string) $id, ['title' => $title]);
                set_flash('success', 'Berita berhasil diperbarui.');
            } else {
                $slug = slugify($title) . '-' . substr(bin2hex(random_bytes(2)), 0, 4);
                $stmt = $pdo->prepare(
                    'INSERT INTO news (category_id, author_id, slug, title, excerpt, content, cover_image_url, status, published_at)
                     VALUES (:cat, :uid, :slug, :title, :exc, :cnt, :cov, :st, :pub)'
                );
                $stmt->execute([
                    ':cat' => $catId, ':uid' => $user['id'], ':slug' => $slug, ':title' => $title,
                    ':exc' => $excerpt, ':cnt' => $content, ':cov' => $cover, ':st' => $status,
                    ':pub' => $status === 'published' ? date('Y-m-d H:i:s') : null,
                ]);
                log_activity($user['id'], 'create_news', 'news', (string) $pdo->lastInsertId(), ['title' => $title]);
                set_flash('success', 'Berita baru berhasil disimpan.');
            }
        } catch (Throwable $e) {
            error_log('[ADMIN_NEWS] ' . $e->getMessage());
            set_flash('error', $e->getMessage());
        }
        redirect('news.php');
    }
}

$categories = $pdo->query('SELECT id, name FROM news_categories ORDER BY name ASC')->fetchAll();
$editId = (int) ($_GET['edit'] ?? 0);
$editing = null;
if ($editId > 0) {
    $st = $pdo->prepare('SELECT * FROM news WHERE id = :id LIMIT 1');
    $st->execute([':id' => $editId]);
    $editing = $st->fetch() ?: null;
}

$q = trim((string) ($_GET['q'] ?? ''));
$filterSt = trim((string) ($_GET['status'] ?? ''));
$where = ['1=1'];
$params = [];
if ($q !== '') {
    $where[] = '(n.title LIKE :q1 OR n.excerpt LIKE :q2)';
    $params[':q1'] = '%' . $q . '%';
    $params[':q2'] = '%' . $q . '%';
}
if (in_array($filterSt, ['draft', 'published', 'archived'], true)) {
    $where[] = 'n.status = :st';
    $params[':st'] = $filterSt;
}
$whereSql = implode(' AND ', $where);
$cStmt = $pdo->prepare("SELECT COUNT(*) FROM news n WHERE {$whereSql}");
$cStmt->execute($params);
$meta = paginate((int) $cStmt->fetchColumn(), 8, (int) ($_GET['page'] ?? 1));

$rowsStmt = $pdo->prepare(
    "SELECT n.*, c.name AS category_name
     FROM news n INNER JOIN news_categories c ON c.id = n.category_id
     WHERE {$whereSql}
     ORDER BY n.created_at DESC
     LIMIT {$meta['per_page']} OFFSET {$meta['offset']}"
);
$rowsStmt->execute($params);
$newsList = $rowsStmt->fetchAll();

$pageTitle = 'Manajemen Berita & Artikel';
$activeNav = 'news';
require __DIR__ . '/includes/layout_top.php';
?>

<section class="panel">
  <div class="panel__head">
    <h2><?= $editing ? 'Edit Berita' : 'Tambah Berita Baru' ?></h2>
    <?php if ($editing): ?><a href="news.php" class="btn btn--outline btn--sm">Batal Edit</a><?php endif; ?>
  </div>
  <form method="post" enctype="multipart/form-data">
    <?= csrf_field() ?>
    <input type="hidden" name="action" value="save" />
    <input type="hidden" name="id" value="<?= (int) ($editing['id'] ?? 0) ?>" />
    <input type="hidden" name="current_cover" value="<?= e($editing['cover_image_url'] ?? 'assets/hero-campus.jpg') ?>" />
    <div class="form-row">
      <div class="field">
        <label for="title">Judul Artikel *</label>
        <input type="text" id="title" name="title" value="<?= e($editing['title'] ?? '') ?>" required />
      </div>
      <div class="field">
        <label for="category_id">Kategori *</label>
        <select id="category_id" name="category_id">
          <?php foreach ($categories as $c): ?>
            <option value="<?= (int) $c['id'] ?>" <?= (int) ($editing['category_id'] ?? 0) === (int) $c['id'] ? 'selected' : '' ?>><?= e($c['name']) ?></option>
          <?php endforeach; ?>
        </select>
      </div>
    </div>
    <div class="form-row">
      <div class="field">
        <label for="status">Status Publikasi</label>
        <select id="status" name="status">
          <?php foreach (['published' => 'Terbit', 'draft' => 'Draft', 'archived' => 'Arsip'] as $k => $lbl): ?>
            <option value="<?= $k ?>" <?= ($editing['status'] ?? 'published') === $k ? 'selected' : '' ?>><?= $lbl ?></option>
          <?php endforeach; ?>
        </select>
      </div>
      <div class="field">
        <label for="cover_image">Gambar Sampul (JPG/PNG/WebP, maks 3 MB)</label>
        <input type="file" id="cover_image" name="cover_image" accept="image/jpeg,image/png,image/webp" />
      </div>
    </div>
    <div class="field">
      <label for="excerpt">Ringkasan Singkat *</label>
      <textarea id="excerpt" name="excerpt" rows="2" required><?= e($editing['excerpt'] ?? '') ?></textarea>
    </div>
    <div class="field">
      <label for="content">Isi Artikel * (pisahkan paragraf dengan Enter atau tag &lt;p&gt;)</label>
      <textarea id="content" name="content" rows="5" required><?= e($editing['content'] ?? '') ?></textarea>
    </div>
    <button type="submit" class="btn btn--gold"><?= $editing ? 'Perbarui Berita' : 'Simpan Berita' ?></button>
  </form>
</section>

<section class="panel">
  <div class="panel__head">
    <h2>Daftar Artikel (<?= (int) $meta['total'] ?>)</h2>
  </div>
  <form method="get" class="toolbar">
    <input type="search" name="q" value="<?= e($q) ?>" placeholder="Cari judul berita..." />
    <select name="status">
      <option value="">Semua Status</option>
      <option value="published" <?= $filterSt === 'published' ? 'selected' : '' ?>>Terbit</option>
      <option value="draft" <?= $filterSt === 'draft' ? 'selected' : '' ?>>Draft</option>
      <option value="archived" <?= $filterSt === 'archived' ? 'selected' : '' ?>>Arsip</option>
    </select>
    <button type="submit" class="btn btn--navy">Filter</button>
    <a href="news.php" class="btn btn--outline">Reset</a>
  </form>
  <div class="table-wrap">
    <table class="table">
      <thead><tr><th>Sampul</th><th>Judul</th><th>Kategori</th><th>Status</th><th>Tanggal</th><th>Aksi</th></tr></thead>
      <tbody>
        <?php foreach ($newsList as $n): ?>
          <tr>
            <td><img class="thumb" src="../<?= e(ltrim($n['cover_image_url'], '/')) ?>" alt="" /></td>
            <td><strong><?= e($n['title']) ?></strong></td>
            <td><span class="badge"><?= e($n['category_name']) ?></span></td>
            <td><span class="badge <?= $n['status'] === 'published' ? 'badge--ok' : 'badge--warn' ?>"><?= e($n['status']) ?></span></td>
            <td class="muted"><?= e(format_date_id($n['published_at'] ?: $n['created_at'])) ?></td>
            <td class="actions">
              <a href="news.php?edit=<?= (int) $n['id'] ?>" class="btn btn--outline btn--sm">Edit</a>
              <form method="post" data-confirm="Hapus berita ini?">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete" />
                <input type="hidden" name="id" value="<?= (int) $n['id'] ?>" />
                <button type="submit" class="btn btn--danger btn--sm">Hapus</button>
              </form>
            </td>
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </div>
  <?= render_pagination($meta, http_build_query(['q' => $q, 'status' => $filterSt])) ?>
</section>

<?php require __DIR__ . '/includes/layout_bottom.php'; ?>
