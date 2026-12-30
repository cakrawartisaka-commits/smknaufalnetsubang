<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_login();
$pdo = db();

$stats = $pdo->query('SELECT * FROM v_school_stats')->fetch() ?: [
    'active_students' => 0, 'certified_teachers' => 0, 'total_achievements' => 0,
    'total_ppdb_applicants' => 0, 'unread_messages' => 0,
];
$publishedNews = (int) $pdo->query("SELECT COUNT(*) FROM news WHERE status = 'published'")->fetchColumn();

$ppdbByProgram = $pdo->query(
    'SELECT p.name, COUNT(a.id) AS total
     FROM programs p
     LEFT JOIN ppdb_applicants a ON a.program_id = p.id
     GROUP BY p.id, p.name
     ORDER BY total DESC, p.sort_order ASC'
)->fetchAll();
$maxProg = max(1, ...array_map(static fn (array $r): int => (int) $r['total'], $ppdbByProgram ?: [['total' => 1]]));

$recentApplicants = $pdo->query(
    'SELECT a.id, a.reg_no, a.full_name, a.status, a.submitted_at, p.code AS program_code
     FROM ppdb_applicants a
     INNER JOIN programs p ON p.id = a.program_id
     ORDER BY a.submitted_at DESC LIMIT 6'
)->fetchAll();

$recentLogs = $pdo->query(
    'SELECT l.action, l.entity_type, l.entity_id, l.created_at, COALESCE(u.full_name, "Sistem") AS actor
     FROM activity_logs l
     LEFT JOIN users u ON u.id = l.user_id
     ORDER BY l.created_at DESC LIMIT 8'
)->fetchAll();

$pageTitle = 'Dashboard Analitik';
$activeNav = 'dashboard';
require __DIR__ . '/includes/layout_top.php';
?>

<section class="stats-grid">
  <div class="stat-card">
    <span>Pendaftar PPDB</span>
    <strong><?= (int) $stats['total_ppdb_applicants'] ?></strong>
  </div>
  <div class="stat-card">
    <span>Guru Bersertifikat</span>
    <strong><?= (int) $stats['certified_teachers'] ?></strong>
  </div>
  <div class="stat-card">
    <span>Berita Terbit</span>
    <strong><?= $publishedNews ?></strong>
  </div>
  <div class="stat-card">
    <span>Pesan Baru</span>
    <strong><?= (int) $stats['unread_messages'] ?></strong>
  </div>
</section>

<div class="grid-2">
  <section class="panel">
    <div class="panel__head">
      <h2>Pendaftar PPDB Terbaru</h2>
      <?php if (has_role(['admin', 'operator_ppdb'])): ?>
        <a href="ppdb.php" class="btn btn--outline btn--sm">Kelola PPDB →</a>
      <?php endif; ?>
    </div>
    <div class="table-wrap">
      <table class="table">
        <thead>
          <tr><th>No. Reg</th><th>Nama</th><th>Program</th><th>Status</th><th>Tanggal</th></tr>
        </thead>
        <tbody>
          <?php if (!$recentApplicants): ?>
            <tr><td colspan="5" class="muted">Belum ada pendaftar.</td></tr>
          <?php endif; ?>
          <?php foreach ($recentApplicants as $row): ?>
            <tr>
              <td><strong><?= e($row['reg_no']) ?></strong></td>
              <td><?= e($row['full_name']) ?></td>
              <td><span class="badge"><?= e($row['program_code']) ?></span></td>
              <td><?= e(ppdb_status_label($row['status'])) ?></td>
              <td class="muted"><?= e(format_date_id($row['submitted_at'])) ?></td>
            </tr>
          <?php endforeach; ?>
        </tbody>
      </table>
    </div>
  </section>

  <section class="panel">
    <div class="panel__head">
      <h2>Distribusi Peminatan PPDB</h2>
    </div>
    <div class="bar-list">
      <?php foreach ($ppdbByProgram as $bp): ?>
        <?php $pct = (int) round(((int) $bp['total'] / $maxProg) * 100); ?>
        <div>
          <div class="bar-item__head">
            <span><?= e($bp['name']) ?></span>
            <strong><?= (int) $bp['total'] ?></strong>
          </div>
          <div class="bar-track"><div class="bar-fill" style="width: <?= $pct ?>%"></div></div>
        </div>
      <?php endforeach; ?>
    </div>
  </section>
</div>

<section class="panel">
  <div class="panel__head">
    <h2>Aktivitas Sistem Terakhir</h2>
  </div>
  <div class="table-wrap">
    <table class="table">
      <thead>
        <tr><th>Waktu</th><th>Pengguna</th><th>Aksi</th><th>Entitas</th></tr>
      </thead>
      <tbody>
        <?php if (!$recentLogs): ?>
          <tr><td colspan="4" class="muted">Belum ada catatan aktivitas.</td></tr>
        <?php endif; ?>
        <?php foreach ($recentLogs as $log): ?>
          <tr>
            <td class="muted"><?= e($log['created_at']) ?></td>
            <td><?= e($log['actor']) ?></td>
            <td><span class="badge badge--info"><?= e($log['action']) ?></span></td>
            <td><?= e($log['entity_type']) ?> <?= $log['entity_id'] ? '#' . e($log['entity_id']) : '' ?></td>
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </div>
</section>

<?php require __DIR__ . '/includes/layout_bottom.php'; ?>
