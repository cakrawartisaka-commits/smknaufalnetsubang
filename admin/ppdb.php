<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_role(['admin', 'operator_ppdb']);
$pdo = db();

$allowedStatuses = ['menunggu_verifikasi', 'terverifikasi', 'terjadwal_asesmen', 'diterima', 'cadangan', 'ditolak'];

// Export CSV
if (($_GET['export'] ?? '') === 'csv') {
    $rows = $pdo->query(
        'SELECT a.reg_no, a.full_name, a.nisn, a.origin_school, a.admission_track,
                p.name AS program_name, a.parent_name, a.phone_whatsapp, a.email,
                a.status, a.status_note, a.submitted_at
         FROM ppdb_applicants a
         INNER JOIN programs p ON p.id = a.program_id
         ORDER BY a.submitted_at DESC'
    )->fetchAll();

    header('Content-Type: text/csv; charset=utf-8');
    header('Content-Disposition: attachment; filename="ppdb_nusantara_' . date('Ymd') . '.csv"');
    $out = fopen('php://output', 'w');
    fputcsv($out, ['No Reg', 'Nama', 'NISN', 'Asal Sekolah', 'Jalur', 'Peminatan', 'Wali', 'WhatsApp', 'Email', 'Status', 'Catatan', 'Waktu']);
    foreach ($rows as $r) {
        fputcsv($out, array_values($r));
    }
    fclose($out);
    exit;
}

// POST actions: update status / hapus
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        set_flash('error', 'Token keamanan tidak valid.');
        redirect('ppdb.php');
    }

    $action = (string) ($_POST['action'] ?? '');
    $id = (int) ($_POST['id'] ?? 0);

    if ($action === 'update_status' && $id > 0) {
        $newStatus = (string) ($_POST['status'] ?? '');
        $note = trim((string) ($_POST['status_note'] ?? ''));
        if (!in_array($newStatus, $allowedStatuses, true)) {
            set_flash('error', 'Status PPDB tidak valid.');
            redirect('ppdb.php?detail=' . $id);
        }

        try {
            $pdo->beginTransaction();
            $stStmt = $pdo->prepare('SELECT status, reg_no FROM ppdb_applicants WHERE id = :id FOR UPDATE');
            $stStmt->execute([':id' => $id]);
            $curr = $stStmt->fetch();
            if ($curr) {
                $pdo->prepare(
                    'UPDATE ppdb_applicants
                     SET status = :st, status_note = :note, verified_by = :uid, verified_at = NOW()
                     WHERE id = :id'
                )->execute([
                    ':st'   => $newStatus,
                    ':note' => $note !== '' ? $note : ppdb_status_label($newStatus),
                    ':uid'  => $user['id'],
                    ':id'   => $id,
                ]);
                $pdo->prepare(
                    'INSERT INTO ppdb_status_logs (applicant_id, old_status, new_status, note, changed_by)
                     VALUES (:aid, :old, :new, :note, :uid)'
                )->execute([
                    ':aid'  => $id,
                    ':old'  => $curr['status'],
                    ':new'  => $newStatus,
                    ':note' => $note !== '' ? $note : ppdb_status_label($newStatus),
                    ':uid'  => $user['id'],
                ]);
                log_activity($user['id'], 'update_ppdb_status', 'ppdb_applicant', $curr['reg_no'], ['status' => $newStatus]);
                $pdo->commit();
                set_flash('success', "Status {$curr['reg_no']} diperbarui menjadi " . ppdb_status_label($newStatus) . '.');
            } else {
                $pdo->rollBack();
                set_flash('error', 'Pendaftar tidak ditemukan.');
            }
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) $pdo->rollBack();
            error_log('[ADMIN_PPDB] ' . $e->getMessage());
            set_flash('error', 'Gagal memperbarui status pendaftar.');
        }
        redirect('ppdb.php?detail=' . $id);
    }

    if ($action === 'delete' && $id > 0) {
        $stmt = $pdo->prepare('SELECT reg_no FROM ppdb_applicants WHERE id = :id');
        $stmt->execute([':id' => $id]);
        $row = $stmt->fetch();
        if ($row) {
            $pdo->prepare('DELETE FROM ppdb_applicants WHERE id = :id')->execute([':id' => $id]);
            log_activity($user['id'], 'delete_ppdb', 'ppdb_applicant', $row['reg_no']);
            set_flash('success', "Data {$row['reg_no']} telah dihapus.");
        }
        redirect('ppdb.php');
    }
}

// Detail view
$detailId = (int) ($_GET['detail'] ?? 0);
$detail = null;
$detailDocs = [];
$detailLogs = [];
if ($detailId > 0) {
    $dStmt = $pdo->prepare(
        'SELECT a.*, p.name AS program_name, w.name AS wave_name
         FROM ppdb_applicants a
         INNER JOIN programs p ON p.id = a.program_id
         INNER JOIN ppdb_waves w ON w.id = a.wave_id
         WHERE a.id = :id LIMIT 1'
    );
    $dStmt->execute([':id' => $detailId]);
    $detail = $dStmt->fetch() ?: null;

    if ($detail) {
        $docStmt = $pdo->prepare('SELECT * FROM ppdb_documents WHERE applicant_id = :id ORDER BY uploaded_at DESC');
        $docStmt->execute([':id' => $detailId]);
        $detailDocs = $docStmt->fetchAll();

        $logStmt = $pdo->prepare(
            'SELECT l.*, COALESCE(u.full_name, "Sistem") AS actor
             FROM ppdb_status_logs l
             LEFT JOIN users u ON u.id = l.changed_by
             WHERE l.applicant_id = :id ORDER BY l.changed_at DESC'
        );
        $logStmt->execute([':id' => $detailId]);
        $detailLogs = $logStmt->fetchAll();
    }
}

// Filter & pagination
$q = trim((string) ($_GET['q'] ?? ''));
$filterStatus = trim((string) ($_GET['status'] ?? ''));
$filterProgram = (int) ($_GET['program_id'] ?? 0);

$where = ['1=1'];
$params = [];
if ($q !== '') {
    $where[] = '(a.reg_no LIKE :q1 OR a.full_name LIKE :q2 OR a.nisn LIKE :q3 OR a.origin_school LIKE :q4)';
    $like = '%' . $q . '%';
    $params[':q1'] = $like;
    $params[':q2'] = $like;
    $params[':q3'] = $like;
    $params[':q4'] = $like;
}
if ($filterStatus !== '' && in_array($filterStatus, $allowedStatuses, true)) {
    $where[] = 'a.status = :status';
    $params[':status'] = $filterStatus;
}
if ($filterProgram > 0) {
    $where[] = 'a.program_id = :pid';
    $params[':pid'] = $filterProgram;
}

$whereSql = implode(' AND ', $where);
$cStmt = $pdo->prepare("SELECT COUNT(*) FROM ppdb_applicants a WHERE {$whereSql}");
$cStmt->execute($params);
$meta = paginate((int) $cStmt->fetchColumn(), 10, (int) ($_GET['page'] ?? 1));

$listStmt = $pdo->prepare(
    "SELECT a.id, a.reg_no, a.full_name, a.nisn, a.origin_school, a.admission_track,
            a.status, a.submitted_at, p.name AS program_name
     FROM ppdb_applicants a
     INNER JOIN programs p ON p.id = a.program_id
     WHERE {$whereSql}
     ORDER BY a.submitted_at DESC
     LIMIT {$meta['per_page']} OFFSET {$meta['offset']}"
);
$listStmt->execute($params);
$applicants = $listStmt->fetchAll();
$programs = $pdo->query('SELECT id, name FROM programs ORDER BY sort_order ASC')->fetchAll();

$statusBadge = static fn (string $s): string => match ($s) {
    'diterima'            => 'badge--ok',
    'ditolak'             => 'badge--err',
    'terverifikasi',
    'terjadwal_asesmen'   => 'badge--info',
    default               => 'badge--warn',
};

$pageTitle = 'Manajemen PPDB Online';
$activeNav = 'ppdb';
require __DIR__ . '/includes/layout_top.php';
?>

<?php if ($detail): ?>
  <section class="panel">
    <div class="panel__head">
      <h2>Detail Pendaftar: <?= e($detail['reg_no']) ?> — <?= e($detail['full_name']) ?></h2>
      <a href="ppdb.php" class="btn btn--outline btn--sm">← Kembali ke Daftar</a>
    </div>
    <div class="grid-2">
      <div>
        <table class="kv-table">
          <tr><td>Nomor Registrasi</td><td><strong><?= e($detail['reg_no']) ?></strong></td></tr>
          <tr><td>Gelombang</td><td><?= e($detail['wave_name']) ?></td></tr>
          <tr><td>Nama Lengkap</td><td><?= e($detail['full_name']) ?></td></tr>
          <tr><td>NISN</td><td><?= e($detail['nisn']) ?></td></tr>
          <tr><td>Asal Sekolah</td><td><?= e($detail['origin_school']) ?></td></tr>
          <tr><td>Jalur</td><td><?= e($detail['admission_track']) ?></td></tr>
          <tr><td>Peminatan</td><td><?= e($detail['program_name']) ?></td></tr>
          <tr><td>Orang Tua / Wali</td><td><?= e($detail['parent_name']) ?></td></tr>
          <tr><td>WhatsApp / Email</td><td><?= e($detail['phone_whatsapp']) ?> / <?= e($detail['email']) ?></td></tr>
          <tr><td>Catatan Prestasi</td><td><?= e($detail['achievement_notes'] ?: '-') ?></td></tr>
          <tr><td>Status Saat Ini</td><td><span class="badge <?= $statusBadge($detail['status']) ?>"><?= e(ppdb_status_label($detail['status'])) ?></span></td></tr>
        </table>

        <h3 style="margin:1.25rem 0 0.5rem;font-size:0.95rem;">Berkas Terunggah</h3>
        <?php if (!$detailDocs): ?>
          <p class="muted">Belum ada berkas pendukung yang diunggah.</p>
        <?php else: ?>
          <ul style="margin:0;padding-left:1.2rem;">
            <?php foreach ($detailDocs as $doc): ?>
              <li>
                <a href="download.php?id=<?= (int) $doc['id'] ?>" style="color:#0f2342;font-weight:600;text-decoration:underline;">
                  <?= e($doc['file_name']) ?>
                </a>
                <span class="muted">(<?= e($doc['doc_type']) ?>, <?= round($doc['file_size_bytes'] / 1024, 1) ?> KB)</span>
              </li>
            <?php endforeach; ?>
          </ul>
        <?php endif; ?>
      </div>

      <div>
        <h3 style="margin-bottom:0.75rem;font-size:0.95rem;">Perbarui Status Seleksi</h3>
        <form method="post">
          <?= csrf_field() ?>
          <input type="hidden" name="action" value="update_status" />
          <input type="hidden" name="id" value="<?= (int) $detail['id'] ?>" />
          <div class="field">
            <label for="status">Status Baru</label>
            <select id="status" name="status" required>
              <?php foreach ($allowedStatuses as $st): ?>
                <option value="<?= e($st) ?>" <?= $detail['status'] === $st ? 'selected' : '' ?>><?= e(ppdb_status_label($st)) ?></option>
              <?php endforeach; ?>
            </select>
          </div>
          <div class="field">
            <label for="status_note">Catatan untuk Calon Siswa</label>
            <textarea id="status_note" name="status_note" rows="3"><?= e($detail['status_note'] ?? '') ?></textarea>
          </div>
          <button type="submit" class="btn btn--gold">Simpan Perubahan Status</button>
        </form>

        <h3 style="margin:1.35rem 0 0.5rem;font-size:0.95rem;">Riwayat Status</h3>
        <div class="table-wrap">
          <table class="table">
            <thead><tr><th>Waktu</th><th>Perubahan</th><th>Oleh</th></tr></thead>
            <tbody>
              <?php foreach ($detailLogs as $l): ?>
                <tr>
                  <td class="muted"><?= e($l['changed_at']) ?></td>
                  <td>
                    <strong><?= e(ppdb_status_label($l['new_status'])) ?></strong><br />
                    <span class="muted"><?= e($l['note']) ?></span>
                  </td>
                  <td><?= e($l['actor']) ?></td>
                </tr>
              <?php endforeach; ?>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </section>
<?php endif; ?>

<section class="panel">
  <div class="panel__head">
    <h2>Daftar Pendaftar (<?= (int) $meta['total'] ?>)</h2>
    <a href="ppdb.php?export=csv" class="btn btn--navy btn--sm">Export CSV</a>
  </div>

  <form method="get" class="toolbar">
    <input type="search" name="q" value="<?= e($q) ?>" placeholder="Cari nama / NISN / no. reg..." />
    <select name="status">
      <option value="">Semua Status</option>
      <?php foreach ($allowedStatuses as $st): ?>
        <option value="<?= e($st) ?>" <?= $filterStatus === $st ? 'selected' : '' ?>><?= e(ppdb_status_label($st)) ?></option>
      <?php endforeach; ?>
    </select>
    <select name="program_id">
      <option value="0">Semua Peminatan</option>
      <?php foreach ($programs as $p): ?>
        <option value="<?= (int) $p['id'] ?>" <?= $filterProgram === (int) $p['id'] ? 'selected' : '' ?>><?= e($p['name']) ?></option>
      <?php endforeach; ?>
    </select>
    <button type="submit" class="btn btn--navy">Filter</button>
    <a href="ppdb.php" class="btn btn--outline">Reset</a>
  </form>

  <div class="table-wrap">
    <table class="table">
      <thead>
        <tr>
          <th>No. Reg</th><th>Nama / NISN</th><th>Asal Sekolah</th><th>Peminatan</th><th>Status</th><th>Waktu</th><th>Aksi</th>
        </tr>
      </thead>
      <tbody>
        <?php if (!$applicants): ?>
          <tr><td colspan="7" class="muted">Tidak ada data pendaftar yang cocok.</td></tr>
        <?php endif; ?>
        <?php foreach ($applicants as $row): ?>
          <tr>
            <td><strong><?= e($row['reg_no']) ?></strong></td>
            <td><?= e($row['full_name']) ?><br /><span class="muted"><?= e($row['nisn']) ?></span></td>
            <td><?= e($row['origin_school']) ?></td>
            <td><?= e($row['program_name']) ?></td>
            <td><span class="badge <?= $statusBadge($row['status']) ?>"><?= e(ppdb_status_label($row['status'])) ?></span></td>
            <td class="muted"><?= e(format_date_id($row['submitted_at'])) ?></td>
            <td class="actions">
              <a href="ppdb.php?detail=<?= (int) $row['id'] ?>" class="btn btn--outline btn--sm">Detail</a>
              <form method="post" data-confirm="Hapus data pendaftar <?= e($row['reg_no']) ?>?">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete" />
                <input type="hidden" name="id" value="<?= (int) $row['id'] ?>" />
                <button type="submit" class="btn btn--danger btn--sm">Hapus</button>
              </form>
            </td>
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </div>

  <?= render_pagination($meta, http_build_query(['q' => $q, 'status' => $filterStatus, 'program_id' => $filterProgram])) ?>
</section>

<?php require __DIR__ . '/includes/layout_bottom.php'; ?>
