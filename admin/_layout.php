<?php
require_once __DIR__ . '/../includes/auth.php';
require_login();
if (!is_staff()) { redirect('account.php'); }

/** Menu: [file, label, icon, roles] */
function menu(): array {
    return [
        ['h', 'Overview'],
        ['index.php', 'Dashboard', 'bi-grid-1x2', ['admin', 'receptionist', 'stylist']],
        ['calendar.php', 'Calendar', 'bi-calendar3', ['admin', 'receptionist', 'stylist']],
        ['h', 'Salon'],
        ['appointments.php', 'Appointments', 'bi-calendar-check', ['admin', 'receptionist', 'stylist']],
        ['customers.php', 'Customers', 'bi-people', ['admin', 'receptionist', 'stylist']],
        ['payments.php', 'Invoices & Payments', 'bi-receipt', ['admin', 'receptionist']],
        ['h', 'Team'],
        ['employees.php', 'Employees', 'bi-person-badge', ['admin']],
        ['shifts.php', 'Shifts & Availability', 'bi-clock-history', ['admin', 'stylist']],
        ['commissions.php', 'Commissions', 'bi-cash-coin', ['admin', 'stylist']],
        ['h', 'Catalogue & Stock'],
        ['services.php', 'Services', 'bi-scissors', ['admin']],
        ['products.php', 'Products & Stock', 'bi-box-seam', ['admin']],
        ['suppliers.php', 'Suppliers', 'bi-truck', ['admin']],
        ['purchase_orders.php', 'Purchase Orders', 'bi-clipboard-check', ['admin']],
        ['h', 'Insights'],
        ['reports.php', 'Reports & Analytics', 'bi-bar-chart-line', ['admin']],
        ['h', 'Website'],
        ['feedback.php', 'Feedback', 'bi-chat-heart', ['admin']],
        ['content.php', 'Offers, Packages, Gallery', 'bi-images', ['admin']],
        ['users.php', 'Users', 'bi-shield-lock', ['admin']],
        ['notifications.php', 'Notifications', 'bi-bell', ['admin', 'receptionist']],
        ['settings.php', 'Settings', 'bi-gear', ['admin']],
    ];
}
function can(string $file): bool {
    foreach (menu() as $m) if ($m[0] === $file) return in_array(role(), $m[3], true);
    return true;
}
function admin_header(string $title, string $file = ''): void {
    $file = $file ?: basename($_SERVER['SCRIPT_NAME']);
    if ($file !== 'x' && !can($file) && in_array($file, array_column(menu(), 0), true)) require_role('__none__');
    $low = (int)val('SELECT COUNT(*) FROM products WHERE quantity <= reorder_level');
    ?><!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title><?= e($title) ?> | Blush &amp; Bloom Admin</title><link rel="icon" href="<?= e(url('assets/img/favicon.png')) ?>">
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Jost:wght@300;400;500;600&family=Playfair+Display:wght@500;600;700&family=Pinyon+Script&display=swap" rel="stylesheet">
<link href="<?= e(url('assets/css/style.css')) ?>" rel="stylesheet"></head>
<body class="admin">
<aside class="sidebar"><div class="brand"><a class="logo-badge" href="<?= e(url('/')) ?>"><img src="<?= e(url('assets/img/logo.png')) ?>" alt="Blush & Bloom"></a><br><span class="role-pill"><?= e(role()) ?></span></div>
<nav><?php foreach (menu() as $m) { if ($m[0] === 'h') { echo '<div class="nav-h">' . e($m[1]) . '</div>'; continue; }
    if (!in_array(role(), $m[3], true)) continue;
    echo '<a class="item' . ($file === $m[0] ? ' active' : '') . '" href="' . e(url('admin/' . $m[0])) . '"><i class="bi ' . $m[2] . '"></i>' . e($m[1]) .
        ($m[0] === 'products.php' && $low ? ' <span class="badge bg-danger ms-auto">' . $low . '</span>' : '') . '</a>'; } ?>
  <div class="nav-h">Account</div><a class="item" href="<?= e(url('/')) ?>" target="_blank"><i class="bi bi-box-arrow-up-right"></i>View website</a><a class="item" href="<?= e(url('logout.php')) ?>"><i class="bi bi-box-arrow-left"></i>Logout</a></nav></aside>
<div class="main"><div class="topnav"><div class="d-flex align-items-center gap-3"><button class="btn btn-sm btn-outline-lav d-lg-none" id="sidebarToggle"><i class="bi bi-list"></i></button><h4 class="mb-0"><?= e($title) ?></h4></div>
  <div class="text-end small"><strong><?= e(user()['name']) ?></strong><br><span class="text-muted"><?= e(date('D, d M Y')) ?></span></div></div>
<div class="content"><?= flashes() ?>
<?php }
function admin_footer(): void { ?></div></div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="<?= e(url('assets/js/app.js')) ?>"></script></body></html><?php }

function status_badge(string $s): string { return '<span class="st st-' . e($s) . '">' . e($s) . '</span>'; }
function pager(int $total, int $per, int $page, string $baseQuery): string {
    $pages = (int)ceil($total / $per); if ($pages <= 1) return '';
    $h = '<nav class="mt-3"><ul class="pagination pagination-sm justify-content-center">';
    for ($i = 1; $i <= $pages; $i++) $h .= '<li class="page-item' . ($i === $page ? ' active' : '') . '"><a class="page-link" href="?' . e($baseQuery) . 'page=' . $i . '">' . $i . '</a></li>';
    return $h . '</ul></nav>';
}
