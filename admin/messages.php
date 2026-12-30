<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_role(['admin', 'humas']);
$pdo = db();

if (($_GET['export'] ?? '') === 'subscribers') {
    $rows = $pdo->query('SELECT email, status, subscribed_at FROM newsletter_subscribers ORDER BY subscribed_at DESC')->fetchAll();
    header('Content-Type: text/csv; charset=utf-8');
    header('Content-Disposition: attachment; filename="pelanggan_buletin_' . date('Ymd') . '.csv"');
    $out = fopen('php://output', 'w');
    fputcsv($out, ['Email', 'Status', 'Tanggal Daftar']);
    foreach ($rows as $r) fputcsv($out, array_values($r));
    fclose($out);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        set_flash('error', 'Token keamanan tidak valid.');
        redirect('messages.php');
    }
    $action = (string) ($_POST['action'] ?? '');
    $id = (int) ($_POST['id'] ?? 0);

    if ($action === 'mark' && $id > 0) {
        $st = in_array($_POST['status'] ?? '', ['dibaca', 'dibalas', 'arsip'], true) ? $_POST['status'] : 'dibaca';
        $pdo->prepare('UPDATE contact_messages SET status=?, handled_by=?, replied_at=IF(?="dibalas", NOW(), replied_at) WHERE id=?')
            ->execute([$st, $user['id'], $st, $id]);
        set_flash('success', 'Status pesan diperbarui.');
    } elseif ($action === 'delete_msg' && $id > 0) {
        $pdo->prepare('DELETE FROM contact_messages WHERE id=?')->execute([$id]);
        set_flash('success', 'Pesan dihapus.');
    } elseif ($action === 'delete_sub' && $id > 0) {
        $pdo->prepare('DELETE FROM newsletter_subscribers WHERE id=?')->execute([$id]);
        set_flash('success', 'Pelanggan buletin dihapus.');
    }
    redirect('messages.php');
}

$messages = $pdo->query('SELECT * FROM contact_messages ORDER BY created_at DESC LIMIT 100')->fetchAll();
$subscribers = $pdo->query('SELECT * FROM newsletter_subscribers ORDER BY subscribed_at DESC LIMIT 100')->fetchAll();

$pageTitle = 'Pesan Kontak & Pelanggan Buletin';
$activeNav = 'messages';
require __DIR__ . '/includes/layout_top.php';
?>

<section class="panel">
  <div class="panel__head"><h2>Pesan Masuk (<?= count($messages) ?>)</h2></div>
  <div class="table-wrap">
    <table class="table">
      <thead><tr><th>Pengirim</th><th>Topik &amp; Pesan</th><th>Status</th><th>Waktu</th><th>Aksi</th></tr></thead>
      <tbody>
        <?php if (!$messages): ?><tr><td colspan="5" class="muted">Belum ada pesan masuk.</td></tr><?php endif; ?>
        <?php foreach ($messages as $m): ?>
          <tr>
            <td><strong><?= e($m['full_name']) ?></strong><br /><span class="muted"><?= e($m['email']) ?></span></td>
            <td><strong><?= e($m['topic']) ?></strong><br /><span class="muted"><?= e($m['message']) ?></span></td>
            <td><span class="badge <?= $m['status'] === 'dibalas' ? 'badge--ok' : ($m['status'] === 'baru' ? 'badge--warn' : 'badge--info') ?>"><?= e($m['status']) ?></span></td>
            <td class="muted"><?= e(format_date_id($m['created_at'])) ?></td>
            <td class="actions">
              <form method="post">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="mark" />
                <input type="hidden" name="id" value="<?= (int) $m['id'] ?>" />
                <input type="hidden" name="status" value="dibalas" />
                <button class="btn btn--outline btn--sm">Tandai Dibalas</button>
              </form>
              <form method="post" data-confirm="Hapus pesan ini?">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete_msg" />
                <input type="hidden" name="id" value="<?= (int) $m['id'] ?>" />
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
  <div class="panel__head">
    <h2>Pelanggan Buletin (<?= count($subscribers) ?>)</h2>
    <a href="messages.php?export=subscribers" class="btn btn--navy btn--sm">Export CSV</a>
  </div>
  <div class="table-wrap">
    <table class="table">
      <thead><tr><th>Email</th><th>Status</th><th>Tanggal Daftar</th><th>Aksi</th></tr></thead>
      <tbody>
        <?php foreach ($subscribers as $s): ?>
          <tr>
            <td><?= e($s['email']) ?></td>
            <td><span class="badge <?= $s['status'] === 'aktif' ? 'badge--ok' : 'badge--warn' ?>"><?= e($s['status']) ?></span></td>
            <td class="muted"><?= e(format_date_id($s['subscribed_at'])) ?></td>
            <td>
              <form method="post" data-confirm="Hapus pelanggan ini?">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete_sub" />
                <input type="hidden" name="id" value="<?= (int) $s['id'] ?>" />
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
