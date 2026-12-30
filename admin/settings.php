<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/includes/auth.php';
$user = require_role(['admin']);
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf()) {
        set_flash('error', 'Token keamanan tidak valid.');
        redirect('settings.php');
    }
    $missions = array_values(array_filter(array_map('trim', explode("\n", (string) ($_POST['missions'] ?? '')))));
    $pdo->prepare(
        'UPDATE school_settings SET
          school_name=?, tagline=?, npsn=?, accreditation=?, principal_name=?,
          principal_quote=?, vision=?, mission_json=?, phone=?, email=?,
          address=?, office_hours=?, graduation_rate_pct=?, teacher_student_ratio=?, extracurricular_count=?
         WHERE id = 1'
    )->execute([
        trim((string) $_POST['school_name']),
        trim((string) $_POST['tagline']),
        trim((string) $_POST['npsn']),
        trim((string) $_POST['accreditation']),
        trim((string) $_POST['principal_name']),
        trim((string) $_POST['principal_quote']),
        trim((string) $_POST['vision']),
        json_encode($missions, JSON_UNESCAPED_UNICODE),
        trim((string) $_POST['phone']),
        trim((string) $_POST['email']),
        trim((string) $_POST['address']),
        trim((string) $_POST['office_hours']),
        max(0, min(100, (int) $_POST['graduation_rate_pct'])),
        trim((string) $_POST['teacher_student_ratio']),
        max(0, (int) $_POST['extracurricular_count']),
    ]);
    log_activity($user['id'], 'update_settings', 'school_settings', '1');
    set_flash('success', 'Profil sekolah berhasil diperbarui.');
    redirect('settings.php');
}

$s = $pdo->query('SELECT * FROM school_settings WHERE id = 1')->fetch() ?: [];
$missionText = implode("\n", json_decode((string) ($s['mission_json'] ?? '[]'), true) ?: []);

$pageTitle = 'Profil & Pengaturan Sekolah';
$activeNav = 'settings';
require __DIR__ . '/includes/layout_top.php';
?>

<section class="panel">
  <div class="panel__head"><h2>Identitas &amp; Informasi Global</h2></div>
  <form method="post">
    <?= csrf_field() ?>
    <div class="form-row">
      <div class="field"><label>Nama Sekolah</label><input type="text" name="school_name" value="<?= e($s['school_name'] ?? '') ?>" required /></div>
      <div class="field"><label>Tagline</label><input type="text" name="tagline" value="<?= e($s['tagline'] ?? '') ?>" required /></div>
    </div>
    <div class="form-row">
      <div class="field"><label>NPSN</label><input type="text" name="npsn" maxlength="8" value="<?= e($s['npsn'] ?? '') ?>" required /></div>
      <div class="field"><label>Akreditasi</label><input type="text" name="accreditation" value="<?= e($s['accreditation'] ?? '') ?>" required /></div>
    </div>
    <div class="form-row">
      <div class="field"><label>Kepala Sekolah</label><input type="text" name="principal_name" value="<?= e($s['principal_name'] ?? '') ?>" required /></div>
      <div class="field"><label>Rasio Guru &amp; Siswa</label><input type="text" name="teacher_student_ratio" value="<?= e($s['teacher_student_ratio'] ?? '1:15') ?>" /></div>
    </div>
    <div class="form-row">
      <div class="field"><label>Tingkat Lolos PTN (%)</label><input type="number" name="graduation_rate_pct" min="0" max="100" value="<?= (int) ($s['graduation_rate_pct'] ?? 96) ?>" /></div>
      <div class="field"><label>Jumlah Ekstrakurikuler</label><input type="number" name="extracurricular_count" min="0" value="<?= (int) ($s['extracurricular_count'] ?? 28) ?>" /></div>
    </div>
    <div class="field"><label>Kutipan Kepala Sekolah</label><textarea name="principal_quote" rows="2"><?= e($s['principal_quote'] ?? '') ?></textarea></div>
    <div class="field"><label>Visi</label><textarea name="vision" rows="2"><?= e($s['vision'] ?? '') ?></textarea></div>
    <div class="field"><label>Misi (satu poin per baris)</label><textarea name="missions" rows="4"><?= e($missionText) ?></textarea></div>
    <div class="form-row">
      <div class="field"><label>Telepon</label><input type="text" name="phone" value="<?= e($s['phone'] ?? '') ?>" required /></div>
      <div class="field"><label>Email Resmi</label><input type="email" name="email" value="<?= e($s['email'] ?? '') ?>" required /></div>
    </div>
    <div class="field"><label>Alamat Kampus</label><input type="text" name="address" value="<?= e($s['address'] ?? '') ?>" required /></div>
    <div class="field"><label>Jam Layanan</label><input type="text" name="office_hours" value="<?= e($s['office_hours'] ?? '') ?>" required /></div>
    <button type="submit" class="btn btn--gold">Simpan Pengaturan</button>
  </form>
</section>

<?php require __DIR__ . '/includes/layout_bottom.php'; ?>
