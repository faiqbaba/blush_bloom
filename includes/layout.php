<?php
require_once __DIR__ . '/auth.php';

function public_header(string $title, string $active = '', string $eyebrow = '', string $h1 = ''): void {
    $name = setting('salon_name', 'Blush & Bloom');
    $nav = fn($file, $label) => '<li class="nav-item"><a class="nav-link' . ($active === $file ? ' active' : '') . '" href="' . e(url($file)) . '">' . $label . '</a></li>';
    ?><!doctype html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title><?= e($title) ?> | <?= e($name) ?></title>
<meta name="description" content="Blush & Bloom - luxury beauty salon: hair, makeup, bridal, skin and nails.">
<link rel="icon" href="<?= e(url('assets/img/favicon.png')) ?>">
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Jost:wght@300;400;500;600&family=Playfair+Display:wght@500;600;700&family=Pinyon+Script&display=swap" rel="stylesheet">
<link href="<?= e(url('assets/css/style.css')) ?>" rel="stylesheet">
</head><body>
<div class="topbar d-none d-md-block"><div class="container d-flex justify-content-between flex-wrap">
  <span><i class="bi bi-geo-alt-fill me-1"></i><?= e(setting('address')) ?></span>
  <span><i class="bi bi-telephone-fill me-1"></i><a href="tel:<?= e(preg_replace('/\s+/', '', setting('phone'))) ?>"><?= e(setting('phone')) ?></a> &nbsp; <i class="bi bi-clock-fill me-1"></i><?= e(setting('hours')) ?></span>
</div></div>
<nav class="navbar navbar-expand-lg navbar-bb"><div class="container">
  <a class="navbar-brand" href="<?= e(url('/')) ?>"><img src="<?= e(url('assets/img/logo.png')) ?>" alt="Blush & Bloom - Beauty & Salon"></a>
  <button class="navbar-toggler border-0" data-bs-toggle="collapse" data-bs-target="#nv"><i class="bi bi-list fs-2"></i></button>
  <div class="collapse navbar-collapse" id="nv">
    <ul class="navbar-nav mx-auto align-items-lg-center">
      <?= $nav('index.php', 'Home') ?><?= $nav('about.php', 'About Us') ?>
      <li class="nav-item dropdown"><a class="nav-link dropdown-toggle <?= in_array($active, ['services.php', 'prices.php', 'packages.php']) ? 'active' : '' ?>" href="#" data-bs-toggle="dropdown">Services</a>
        <ul class="dropdown-menu border-0 shadow">
          <li><a class="dropdown-item" href="<?= e(url('services.php')) ?>">Our Services</a></li>
          <li><a class="dropdown-item" href="<?= e(url('prices.php')) ?>">Service Prices</a></li>
          <li><a class="dropdown-item" href="<?= e(url('packages.php')) ?>">Bridal Packages</a></li></ul></li>
      <?= $nav('gallery.php', 'Gallery') ?><?= $nav('team.php', 'Our Team') ?><?= $nav('reviews.php', 'Reviews') ?><?= $nav('contact.php', 'Contact') ?>
    </ul>
    <div class="d-flex gap-2 align-items-center">
      <?php if (logged_in()): ?>
        <a class="btn btn-outline-lav btn-sm" href="<?= e(url(home_for_role())) ?>"><i class="bi bi-person-circle me-1"></i><?= is_staff() ? 'Dashboard' : 'My Account' ?></a>
        <a class="btn btn-ink btn-sm" href="<?= e(url('logout.php')) ?>">Logout</a>
      <?php else: ?>
        <a class="btn btn-outline-lav btn-sm" href="<?= e(url('login.php')) ?>">Login</a>
      <?php endif; ?>
      <a class="btn btn-lav btn-sm" href="<?= e(url('book.php')) ?>"><i class="bi bi-calendar-heart me-1"></i>Book Now</a>
    </div>
  </div></div></nav>
<?php if ($h1): ?><header class="page-banner"><div class="container"><span class="script"><?= e($eyebrow) ?></span><h1><?= e($h1) ?></h1></div></header><?php endif; ?>
<?php $f = flashes(); if ($f): ?><div class="container mt-3"><?= $f ?></div><?php endif;
}

function public_footer(): void { ?>
<footer class="footer"><div class="container"><div class="row g-4">
  <div class="col-lg-4"><span class="logo-badge mb-3"><img src="<?= e(url('assets/img/logo.png')) ?>" alt="Blush & Bloom"></span>
    <p class="mt-3 small"><?= e(setting('tagline')) ?>. Premium hair, makeup, bridal, skin and nail care in a serene, luxurious setting.</p>
    <div class="social"><a href="#" aria-label="Instagram"><i class="bi bi-instagram"></i></a><a href="#" aria-label="Facebook"><i class="bi bi-facebook"></i></a><a href="#" aria-label="TikTok"><i class="bi bi-tiktok"></i></a><a href="https://wa.me/<?= e(preg_replace('/\D/', '', setting('phone'))) ?>" aria-label="WhatsApp"><i class="bi bi-whatsapp"></i></a></div></div>
  <div class="col-6 col-lg-2"><h5>Explore</h5><ul class="list-unstyled small lh-lg">
    <li><a href="<?= e(url('about.php')) ?>">About Us</a></li><li><a href="<?= e(url('services.php')) ?>">Services</a></li><li><a href="<?= e(url('prices.php')) ?>">Prices</a></li><li><a href="<?= e(url('packages.php')) ?>">Bridal Packages</a></li><li><a href="<?= e(url('gallery.php')) ?>">Gallery</a></li></ul></div>
  <div class="col-6 col-lg-2"><h5>Quick Links</h5><ul class="list-unstyled small lh-lg">
    <li><a href="<?= e(url('book.php')) ?>">Book Appointment</a></li><li><a href="<?= e(url('team.php')) ?>">Our Team</a></li><li><a href="<?= e(url('reviews.php')) ?>">Reviews</a></li><li><a href="<?= e(url('feedback.php')) ?>">Give Feedback</a></li><li><a href="<?= e(url('login.php')) ?>">Login / Register</a></li></ul></div>
  <div class="col-lg-4"><h5>Visit Us</h5><ul class="list-unstyled small lh-lg">
    <li><i class="bi bi-geo-alt me-2"></i><?= e(setting('address')) ?></li><li><i class="bi bi-telephone me-2"></i><?= e(setting('phone')) ?></li>
    <li><i class="bi bi-envelope me-2"></i><?= e(setting('email')) ?></li><li><i class="bi bi-clock me-2"></i><?= e(setting('hours')) ?></li></ul></div>
</div><hr class="border-secondary mt-4"><div class="d-flex justify-content-between flex-wrap small"><span>&copy; <?= date('Y') ?> <?= e(setting('salon_name')) ?>. All rights reserved.</span><span>Crafted with <i class="bi bi-heart-fill text-danger"></i> for beauty</span></div></div></footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="<?= e(url('assets/js/app.js')) ?>"></script>
</body></html>
<?php }

function avatar(string $name): string { $h = abs(crc32($name)) % 4; return '<span class="avatar art-' . $h . '">' . e(mb_strtoupper(mb_substr($name, 0, 1))) . '</span>'; }
function stars(int $n): string { return '<span class="stars">' . str_repeat('★', $n) . str_repeat('☆', 5 - $n) . '</span>'; }
function section_title(string $script, string $title): void { echo '<div class="section-title reveal"><span class="script">' . e($script) . '</span><h2>' . e($title) . '</h2><div class="bar"></div></div>'; }
function service_card(array $s): string {
    return '<div class="col-md-6 col-lg-4 reveal"><div class="card-bb svc-card d-flex flex-column">' . img_or_art($s['image'] ?? null, $s['name']) .
        '<div class="p-4 d-flex flex-column flex-grow-1"><span class="badge-soft align-self-start mb-2">' . e($s['category']) . '</span><h5>' . e($s['name']) . '</h5><p class="text-muted small flex-grow-1">' . e($s['description']) .
        '</p><div class="d-flex justify-content-between align-items-center"><span class="price-tag">' . money($s['price']) . '</span><span class="small text-muted"><i class="bi bi-clock"></i> ' . (int)$s['duration_minutes'] . ' min</span></div>' .
        '<a href="' . e(url('book.php?service=' . $s['id'])) . '" class="btn btn-outline-lav btn-sm mt-3">Book this service</a></div></div></div>';
}
