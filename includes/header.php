<?php
// includes/header.php  –  Called at the top of every page
// Usage: include_layout_header('Page Title', 'module-key');

function include_layout_header(string $title = '', string $active = ''): void {
    require_once __DIR__ . '/config.php';
    require_once __DIR__ . '/auth.php';

    $theme   = get_setting('theme', 'light');
    $accent  = get_setting('accent_color', '#2563eb');
    $layout  = get_setting('layout', 'auto');
    $profile = db()->query('SELECT * FROM company_profile WHERE id=1')->fetch();
    $appName = $profile['company_name'] ?? APP_NAME;

    // App logo (sidebar/UI) is stored separately in app_settings so it doesn't
    // conflict with the company print logos in company_profile.
    $logo = '';
    $appLogoKey = get_setting('app_logo');
    if ($appLogoKey) {
        $logo = UPLOAD_URL . htmlspecialchars($appLogoKey, ENT_QUOTES, 'UTF-8');
    }

    $base = APP_BASE; // e.g. '' or '/erp'

    // ── Module enabled states — driven from module_map.php so adding a new
    //    module here is automatically picked up without editing this file. (B2 fix)
    $_mod = [];
    $_moduleMap = require __DIR__ . '/module_map.php';
    foreach (array_keys($_moduleMap) as $_mk) {
        $_mod[$_mk] = (get_setting('module_' . $_mk, '1') !== '0');
    }

    // Compute relative depth from APP_ROOT for asset loading
    $scriptFs  = rtrim(str_replace('\\', '/', $_SERVER['SCRIPT_FILENAME']), '/');
    $appRootFs = rtrim(str_replace('\\', '/', APP_ROOT), '/');
    $scriptDir = dirname($scriptFs);
    $relDepth  = 0;
    $tmp = $scriptDir;
    while (strlen($tmp) > strlen($appRootFs) && $relDepth < 10) {
        $tmp = dirname($tmp);
        $relDepth++;
    }
    $assetBase = str_repeat('../', $relDepth);
?>
<!DOCTYPE html>
<html lang="en" data-theme="<?= $theme ?>" data-layout="<?= $layout ?>">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
<title><?= sanitize($title ?: $appName) ?> — <?= sanitize($appName) ?></title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@300;400;500;600;700&family=IBM+Plex+Mono:wght@400;500&display=swap" rel="stylesheet">
<link rel="stylesheet" href="<?= $assetBase ?>assets/css/app.css?v=<?= filemtime(__DIR__ . '/../assets/css/app.css') ?>">

<style>:root { --accent: <?= htmlspecialchars($accent, ENT_QUOTES) ?> }</style>
<script>window.APP_BASE = <?= json_encode($base) ?>; window.APP_ROLE = <?= json_encode($_SESSION['role'] ?? 'viewer') ?>; window.CSRF_TOKEN = <?= json_encode($_SESSION['csrf_token'] ?? '') ?>;</script>

<link rel="manifest" href="<?= $assetBase ?>manifest.json">
<meta name="theme-color" content="#111418">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<meta name="apple-mobile-web-app-title" content="<?= sanitize($appName) ?>">
<link rel="shortcut icon" href="<?= $assetBase ?>favicon.ico" type="image/x-icon">
<link rel="icon" type="image/x-icon"        href="<?= $assetBase ?>favicon.ico">
<link rel="icon" type="image/png" sizes="32x32" href="<?= $assetBase ?>assets/icons/favicon-32.png">
<link rel="icon" type="image/png" sizes="16x16" href="<?= $assetBase ?>assets/icons/favicon-16.png">
<link rel="apple-touch-icon"              href="<?= $assetBase ?>assets/icons/icon-192.png">
<link rel="apple-touch-icon" sizes="192x192" href="<?= $assetBase ?>assets/icons/icon-192.png">
<link rel="icon" type="image/png" sizes="192x192" href="<?= $assetBase ?>assets/icons/icon-192.png">
</head>
<body class="role-<?= htmlspecialchars($_SESSION['role'] ?? 'viewer', ENT_QUOTES) ?>">

<div class="erp-shell">

<nav class="sidebar" id="sidebar">
  <div class="sidebar-brand">
    <?php if ($logo): ?>
      <img src="<?= $logo ?>" alt="Logo" class="brand-logo">
    <?php else: ?>
      <div class="brand-icon"><span>E</span></div>
    <?php endif; ?>
    <span class="brand-name"><?= sanitize($appName) ?></span>
  </div>
<ul class="nav-list">

  <li class="nav-item <?= $active === 'dashboard' ? 'active' : '' ?>">
    <a href="<?= $base ?>/index.php">
      <svg class="icon icon-home icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-home"></use></svg>
      <span>Dashboard</span>
    </a>
  </li>

  <?php if ($_mod['inventory'] || $_mod['resin'] || $_mod['material']): ?>
  <li class="nav-group-label">Inventory</li>
  <?php endif; ?>

  <?php if ($_mod['inventory']): ?>
  <li class="nav-item <?= str_starts_with($active,'inventory') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/inventory/index.php">
      <svg class="icon icon-box icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-box"></use></svg>
      <span>Inventory</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['resin']): ?>
  <li class="nav-item <?= str_starts_with($active,'resin') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/resin/index.php">
      <svg class="icon icon-flask icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-flask"></use></svg>
      <span>Resin</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['material']): ?>
  <li class="nav-item <?= str_starts_with($active,'material') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/material/index.php">
      <svg class="icon icon-grid icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-grid"></use></svg>
      <span>Material</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['coa'] || $_mod['stock_in'] || $_mod['stock_out'] || $_mod['work_order']): ?>
  <li class="nav-group-label">Stock Transactions</li>
  <?php endif; ?>
  
  <?php if ($_mod['coa']): ?>
  <li class="nav-item <?= str_starts_with($active,'coa') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/coa/index.php">
      <svg class="icon icon-clipboard-check icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-clipboard-check"></use></svg>
      <span>COA</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['stock_in']): ?>
  <li class="nav-item <?= str_starts_with($active,'stock_in') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/stock_in/index.php">
      <svg class="icon icon-align-top icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-align-top"></use></svg>
      <span>Goods Received</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['stock_out']): ?>
  <li class="nav-item <?= str_starts_with($active,'stock_out') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/stock_out/index.php">
      <svg class="icon icon-align-bottom icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-align-bottom"></use></svg>
      <span>Delivery Invoices</span>
    </a>
  </li>
  <?php endif; ?>
  
  <?php if ($_mod['work_order']): ?>
  <li class="nav-item <?= str_starts_with($active,'work_order') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/work_order/index.php">
      <svg class="icon icon-note icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-note"></use></svg>
      <span>Work Orders</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if (isset($_mod['supplier_ledger']) && $_mod['supplier_ledger']): ?>
  <li class="nav-group-label">Purchases</li>
  <li class="nav-item <?= str_starts_with($active,'supplier_ledger') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/supplier_ledger/index.php">
      <svg class="icon icon-truck icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-truck"></use></svg>
      <span>Supplier Ledger</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['quotation'] || $_mod['billing'] || $_mod['billing_stmt'] || $_mod['expense']): ?>
  <li class="nav-group-label">Sales & Billing</li>
  <?php endif; ?>

  <?php if ($_mod['quotation']): ?>
  <li class="nav-item <?= str_starts_with($active,'quotation') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/quotation/index.php">
      <svg class="icon icon-file-lines icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-file-lines"></use></svg>
      <span>Quotations</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['billing']): ?>
  <li class="nav-item <?= (str_starts_with($active, 'billing') && $active !== 'billing_stmt') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/billing/index.php">
      <svg class="icon icon-credit-card icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-credit-card"></use></svg>
      <span>Billing Invoices</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['billing_stmt']): ?>
  <li class="nav-item <?= str_starts_with($active,'billing_stmt') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/billing/statement.php">
      <svg class="icon icon-list icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-list"></use></svg>
      <span>Party Ledger</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['expense']): ?>
  <li class="nav-item <?= str_starts_with($active,'expense') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/expense/index.php">
      <svg class="icon icon-receipt icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-receipt"></use></svg>
      <span>Expenses</span>
    </a>
  </li>
  <?php endif; ?>

  <?php if ($_mod['salary']): ?>
  <li class="nav-group-label">HR</li>

  <li class="nav-item <?= $active === 'salary_employees' ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/salary/employees.php">
      <svg class="icon icon-users icon-sw-18" viewBox="0 0 24 24">
        <use href="<?= $assetBase ?>assets/icons/icons.svg#icon-users"></use>
      </svg>
      <span>Employees</span>
    </a>
  </li>

  <li class="nav-item <?= $active === 'salary_monthly' ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/salary/monthly.php">
      <svg class="icon icon-calendar icon-sw-18" viewBox="0 0 24 24">
        <use href="<?= $assetBase ?>assets/icons/icons.svg#icon-calendar"></use>
      </svg>
      <span>Salary</span>
    </a>
  </li>

  <li class="nav-item <?= $active === 'salary_advance' ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/salary/advance.php">
      <svg class="icon icon-credit-card icon-sw-18" viewBox="0 0 24 24">
        <use href="<?= $assetBase ?>assets/icons/icons.svg#icon-credit-card"></use>
      </svg>
      <span>Advance</span>
    </a>
  </li>
  <?php endif; ?>

  <li class="nav-group-label">System</li>
  
  <?php if (is_admin()): ?>
  <li class="nav-item <?= (str_starts_with($active,'users') || $active === 'profile') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/users/index.php">
      <svg class="icon icon-users icon-sw-16" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-users"></use></svg>
      <span>Users</span>
    </a>
  </li>
  <?php endif; ?>

  <li class="nav-item <?= str_starts_with($active,'settings') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/settings/index.php">
      <svg class="icon icon-settings icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-settings"></use></svg>
      <span>Settings</span>
    </a>
  </li>

  <?php if (is_admin() && $_mod['activity_log']): ?>
  <li class="nav-item <?= str_starts_with($active,'activity_log') ? 'active' : '' ?>">
    <a href="<?= $base ?>/modules/activity_log/index.php">
      <svg class="icon icon-file-text icon-sw-16" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-file-text"></use></svg>
      <span>Audit Log</span>
    </a>
  </li>
  <?php endif; ?>

</ul>
  <button class="sidebar-toggle" id="sidebarToggle" aria-label="Toggle sidebar">
    <svg class="icon icon-menu icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-menu"></use></svg>
  </button>
</nav>

<div class="main-wrap">
  <header class="topbar">
    <button class="topbar-menu-btn" id="menuBtn" aria-label="Toggle menu">
      <span class="ham-bar"></span>
      <span class="ham-bar"></span>
      <span class="ham-bar"></span>
    </button>
    <h1 class="topbar-title"><?= sanitize($title) ?></h1>
    <div class="topbar-actions">
      <button class="btn-icon" id="themeToggle" title="Toggle theme">
        <svg class="icon icon-sun icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-sun"></use></svg>
        <svg class="icon icon-moon icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-moon"></use></svg>
      </button>
      <div class="topbar-user">
        <a href="<?= $base ?>/modules/users/profile.php" class="topbar-user-avatar"
           title="<?= sanitize($_SESSION['full_name'] ?? $_SESSION['username'] ?? '') ?>"
           style="text-decoration:none;display:flex;align-items:center;justify-content:center;">
          <?php if (!empty($_SESSION['avatar'])): ?>
            <img src="<?= AVATAR_URL . htmlspecialchars($_SESSION['avatar'], ENT_QUOTES) ?>"
                 style="width:32px;height:32px;border-radius:50%;object-fit:cover;">
          <?php else: ?>
            <?= htmlspecialchars(strtoupper(substr($_SESSION['full_name'] ?? $_SESSION['username'] ?? 'U', 0, 1)), ENT_QUOTES) ?>
          <?php endif; ?>
        </a>
        <?php
        $csrf_logout = $_SESSION['csrf_logout'] ?? (bin2hex(random_bytes(16)));
        $_SESSION['csrf_logout'] = $csrf_logout;
        ?>
        <form method="POST" action="<?= $base ?>/logout.php" style="display:contents">
          <input type="hidden" name="csrf_token" value="<?= htmlspecialchars($csrf_logout, ENT_QUOTES) ?>">
          <button type="submit" class="btn-icon" title="Logout">
            <svg class="icon icon-logout icon-sw-18" viewBox="0 0 24 24"><use href="<?= $assetBase ?>assets/icons/icons.svg#icon-logout"></use></svg>
          </button>
        </form>
      </div>
    </div>
  </header>
  <div class="page-content">
<?php
}