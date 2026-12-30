<?php
declare(strict_types=1);
/**
 * Shared top layout for Admin Panel
 * Expects: $pageTitle, $activeNav, $user (from require_login / require_role)
 */
$pageTitle = $pageTitle ?? 'Dashboard';
$activeNav = $activeNav ?? 'dashboard';
$flash = get_flash();
$schoolDisplayName = APP_NAME;
try {
    $sn = db()->query('SELECT school_name FROM school_settings WHERE id = 1')->fetchColumn();
    if (is_string($sn) && trim($sn) !== '') {
        $schoolDisplayName = trim($sn);
    }
} catch (Throwable) {
    // Fallback to APP_NAME
}
$navItems = [
    ['key' => 'dashboard',  'label' => 'Dashboard',         'href' => 'index.php',      'roles' => ['admin','operator_ppdb','humas','guru']],
    ['key' => 'ppdb',       'label' => 'PPDB Online',       'href' => 'ppdb.php',       'roles' => ['admin','operator_ppdb']],
    ['key' => 'news',       'label' => 'Berita & Artikel',  'href' => 'news.php',       'roles' => ['admin','humas']],
    ['key' => 'agendas',    'label' => 'Agenda & Kalender', 'href' => 'agendas.php',    'roles' => ['admin','humas']],
    ['key' => 'teachers',   'label' => 'Tenaga Pendidik',   'href' => 'teachers.php',   'roles' => ['admin','humas']],
    ['key' => 'facilities', 'label' => 'Fasilitas & Galeri','href' => 'facilities.php', 'roles' => ['admin','humas']],
    ['key' => 'messages',   'label' => 'Pesan & Buletin',   'href' => 'messages.php',   'roles' => ['admin','humas']],
    ['key' => 'settings',   'label' => 'Profil Sekolah',    'href' => 'settings.php',   'roles' => ['admin']],
    ['key' => 'users',      'label' => 'Pengguna & Role',   'href' => 'users.php',      'roles' => ['admin']],
];
?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <meta name="csrf-token" content="<?= e(csrf_token()) ?>" />
  <title><?= e($pageTitle) ?> — Admin <?= e($schoolDisplayName) ?></title>
  <link rel="icon" type="image/svg+xml" href="../assets/crest.svg" />
  <link rel="stylesheet" href="admin.css" />
</head>
<body class="admin-body">
  <aside class="sidebar" id="admin-sidebar">
    <div class="sidebar__brand">
      <img src="../assets/crest.svg" alt="" width="38" height="38" />
      <div>
        <strong><?= e($schoolDisplayName) ?></strong>
        <span>Admin Panel</span>
      </div>
    </div>
    <nav class="sidebar__nav" aria-label="Menu admin">
      <?php foreach ($navItems as $item): ?>
        <?php if (!in_array($user['role_code'], $item['roles'], true)) continue; ?>
        <a href="<?= e($item['href']) ?>" class="sidebar__link <?= $activeNav === $item['key'] ? 'is-active' : '' ?>">
          <?= e($item['label']) ?>
        </a>
      <?php endforeach; ?>
    </nav>
    <div class="sidebar__foot">
      <a href="../index.html" target="_blank" rel="noopener" class="sidebar__link">Lihat Website ↗</a>
      <a href="logout.php" class="sidebar__link sidebar__link--danger">Keluar</a>
    </div>
  </aside>

  <div class="sidebar-backdrop" id="sidebar-backdrop" hidden></div>

  <div class="admin-main">
    <header class="topbar">
      <div class="topbar__left">
        <button type="button" class="menu-btn" id="menu-btn" aria-label="Buka menu">☰</button>
        <h1><?= e($pageTitle) ?></h1>
      </div>
      <div class="topbar__user">
        <div>
          <strong><?= e($user['full_name']) ?></strong>
          <span><?= e($user['role_name']) ?></span>
        </div>
      </div>
    </header>

    <main class="content">
      <?php if ($flash): ?>
        <div class="alert alert--<?= e($flash['type']) ?>"><?= e($flash['message']) ?></div>
      <?php endif; ?>
