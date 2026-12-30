<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_role(['admin', 'humas']);
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        set_flash('error', 'Token keamanan tidak valid.');
        redirect('agendas.php');
    }
    $action = (string) ($_POST['action'] ?? '');
    $id = (int) ($_POST['id'] ?? 0);

    if ($action === 'save_agenda') {
        $title = trim((string) ($_POST['title'] ?? ''));
        $date  = trim((string) ($_POST['event_date'] ?? ''));
        $time  = trim((string) ($_POST['start_time'] ?? '')) ?: null;
        $loc   = trim((string) ($_POST['location'] ?? ''));
        if ($title && $date && $loc) {
            if ($id > 0) {
                $pdo->prepare('UPDATE agendas SET title=?, event_date=?, start_time=?, location=? WHERE id=?')
                    ->execute([$title, $date, $time, $loc, $id]);
                set_flash('success', 'Agenda diperbarui.');
            } else {
                $pdo->prepare('INSERT INTO agendas (title, event_date, start_time, location) VALUES (?,?,?,?)')
                    ->execute([$title, $date, $time, $loc]);
                set_flash('success', 'Agenda ditambahkan.');
            }
            log_activity($user['id'], 'save_agenda', 'agenda', $title);
        }
        redirect('agendas.php');
    }

    if ($action === 'delete_agenda' && $id > 0) {
        $pdo->prepare('DELETE FROM agendas WHERE id=?')->execute([$id]);
        set_flash('success', 'Agenda dihapus.');
        redirect('agendas.php');
    }

    if ($action === 'save_calendar') {
        $yearId = (int) ($_POST['academic_year_id'] ?? 2);
        $title  = trim((string) ($_POST['title'] ?? ''));
        $label  = trim((string) ($_POST['date_label'] ?? ''));
        $sDate  = trim((string) ($_POST['start_date'] ?? ''));
        $cat    = in_array($_POST['category'] ?? '', ['akademik','ujian','ppdb','libur','acara'], true) ? $_POST['category'] : 'akademik';
        if ($title && $label && $sDate) {
            $pdo->prepare('INSERT INTO academic_calendar (academic_year_id, title, date_label, start_date, category) VALUES (?,?,?,?,?)')
                ->execute([$yearId, $title, $label, $sDate, $cat]);
            set_flash('success', 'Entri kalender akademik ditambahkan.');
        }
        redirect('agendas.php');
    }

    if ($action === 'delete_calendar' && $id > 0) {
        $pdo->prepare('DELETE FROM academic_calendar WHERE id=?')->execute([$id]);
        set_flash('success', 'Entri kalender dihapus.');
        redirect('agendas.php');
    }
}

$agendas = $pdo->query('SELECT * FROM agendas ORDER BY event_date ASC')->fetchAll();
$calendar = $pdo->query('SELECT * FROM academic_calendar ORDER BY start_date ASC')->fetchAll();
$years = $pdo->query('SELECT id, name, semester FROM academic_years ORDER BY id DESC')->fetchAll();

$pageTitle = 'Agenda & Kalender Akademik';
$activeNav = 'agendas';
require __DIR__ . '/includes/layout_top.php';
?>

<div class="grid-2">
  <section class="panel">
    <div class="panel__head"><h2>Tambah Agenda Mendatang</h2></div>
    <form method="post">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="save_agenda" />
      <div class="field"><label>Judul Agenda *</label><input type="text" name="title" required /></div>
      <div class="form-row">
        <div class="field"><label>Tanggal *</label><input type="date" name="event_date" required /></div>
        <div class="field"><label>Jam Mulai</label><input type="time" name="start_time" /></div>
      </div>
      <div class="field"><label>Lokasi *</label><input type="text" name="location" placeholder="Auditorium Utama" required /></div>
      <button type="submit" class="btn btn--gold">Simpan Agenda</button>
    </form>
  </section>

  <section class="panel">
    <div class="panel__head"><h2>Tambah Kalender Akademik</h2></div>
    <form method="post">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="save_calendar" />
      <div class="field"><label>Kegiatan *</label><input type="text" name="title" required /></div>
      <div class="form-row">
        <div class="field"><label>Label Tanggal *</label><input type="text" name="date_label" placeholder="8 - 13 Maret 2027" required /></div>
        <div class="field"><label>Tanggal Mulai *</label><input type="date" name="start_date" required /></div>
      </div>
      <div class="form-row">
        <div class="field">
          <label>Tahun Ajaran</label>
          <select name="academic_year_id">
            <?php foreach ($years as $y): ?>
              <option value="<?= (int) $y['id'] ?>"><?= e($y['name'] . ' ' . $y['semester']) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
        <div class="field">
          <label>Kategori</label>
          <select name="category">
            <option value="akademik">Akademik</option>
            <option value="ujian">Ujian</option>
            <option value="ppdb">PPDB</option>
            <option value="acara">Acara</option>
            <option value="libur">Libur</option>
          </select>
        </div>
      </div>
      <button type="submit" class="btn btn--navy">Simpan Kalender</button>
    </form>
  </section>
</div>

<div class="grid-2">
  <section class="panel">
    <div class="panel__head"><h2>Daftar Agenda (<?= count($agendas) ?>)</h2></div>
    <div class="table-wrap">
      <table class="table">
        <thead><tr><th>Tanggal</th><th>Agenda</th><th>Lokasi</th><th>Aksi</th></tr></thead>
        <tbody>
          <?php foreach ($agendas as $a): ?>
            <tr>
              <td class="muted"><?= e($a['event_date']) ?></td>
              <td><strong><?= e($a['title']) ?></strong></td>
              <td><?= e($a['location']) ?></td>
              <td>
                <form method="post" data-confirm="Hapus agenda ini?">
                  <?= csrf_field() ?>
                  <input type="hidden" name="action" value="delete_agenda" />
                  <input type="hidden" name="id" value="<?= (int) $a['id'] ?>" />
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
    <div class="panel__head"><h2>Kalender Akademik (<?= count($calendar) ?>)</h2></div>
    <div class="table-wrap">
      <table class="table">
        <thead><tr><th>Kegiatan</th><th>Tanggal</th><th>Kategori</th><th>Aksi</th></tr></thead>
        <tbody>
          <?php foreach ($calendar as $c): ?>
            <tr>
              <td><strong><?= e($c['title']) ?></strong></td>
              <td class="muted"><?= e($c['date_label']) ?></td>
              <td><span class="badge"><?= e($c['category']) ?></span></td>
              <td>
                <form method="post" data-confirm="Hapus entri kalender ini?">
                  <?= csrf_field() ?>
                  <input type="hidden" name="action" value="delete_calendar" />
                  <input type="hidden" name="id" value="<?= (int) $c['id'] ?>" />
                  <button class="btn btn--danger btn--sm">Hapus</button>
                </form>
              </td>
            </tr>
          <?php endforeach; ?>
        </tbody>
      </table>
    </div>
  </section>
</div>

<?php require __DIR__ . '/includes/layout_bottom.php'; ?>
