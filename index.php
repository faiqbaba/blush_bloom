<?php
require_once __DIR__ . '/includes/layout.php';
public_header('Home', 'index.php');
$featured = all('SELECT * FROM services WHERE is_featured = 1 AND is_active = 1 ORDER BY id LIMIT 6');
$offers = all('SELECT * FROM offers WHERE is_active = 1 ORDER BY id');
$gallery = all('SELECT * FROM gallery ORDER BY sort_order LIMIT 6');
$reviews = all('SELECT * FROM feedback WHERE is_published = 1 ORDER BY id DESC LIMIT 3');
?>
<section class="hero"><div class="container"><div class="row align-items-center g-5">
  <div class="col-lg-6">
    <span class="eyebrow">Beauty &amp; Salon</span>
    <h1 class="mt-3">Where beauty <span class="script" style="font-size:1.25em">blossoms</span></h1>
    <p class="lead text-muted my-4">Indulge in a luxurious salon experience. Expert stylists, premium products and a serene atmosphere - crafted to make you feel radiant from head to toe.</p>
    <a href="<?= e(url('book.php')) ?>" class="btn btn-lav btn-lg me-2"><i class="bi bi-calendar-heart me-2"></i>Book Appointment</a>
    <a href="<?= e(url('services.php')) ?>" class="btn btn-outline-lav btn-lg">Explore Services</a>
    <div class="d-flex gap-4 mt-5">
      <div><div class="h2 mb-0 text-lav"><?= (int)val('SELECT COUNT(*) FROM employees WHERE is_active = 1') ?></div><small class="text-muted">Expert stylists</small></div>
      <div><div class="h2 mb-0 text-lav"><?= (int)val('SELECT COUNT(*) FROM services WHERE is_active = 1') ?></div><small class="text-muted">Beauty services</small></div>
      <div><div class="h2 mb-0 text-lav"><?= (int)val('SELECT COUNT(*) FROM customers') ?></div><small class="text-muted">Happy clients</small></div>
    </div>
  </div>
  <div class="col-lg-6"><div class="hero-art">
    <svg class="ring" viewBox="0 0 400 400" fill="none"><circle cx="200" cy="200" r="185" stroke="#B9A0DC" stroke-width="10" stroke-linecap="round" stroke-dasharray="900 260" opacity=".75"/><circle cx="200" cy="200" r="165" stroke="#F7D6E4" stroke-width="14" stroke-linecap="round" stroke-dasharray="520 520"/><circle cx="200" cy="200" r="195" stroke="#7B5BAE" stroke-width="2" stroke-dasharray="3 12" opacity=".6"/></svg>
    <div class="center"><img class="float" src="<?= e(url('assets/img/logo.png')) ?>" alt="Blush & Bloom" style="width:68%;mix-blend-mode:multiply"></div>
    <span class="hero-chip" style="top:8%;left:-4%"><i class="bi bi-stars"></i>Premium products</span>
    <span class="hero-chip" style="bottom:16%;right:-6%"><i class="bi bi-heart-fill"></i>Loved by brides</span>
    <span class="hero-chip" style="bottom:2%;left:8%"><i class="bi bi-shield-check"></i>Hygienic &amp; safe</span>
  </div></div>
</div></div></section>

<section class="section"><div class="container"><div class="row align-items-center g-5">
  <div class="col-lg-5 reveal"><img class="rounded-4 w-100 shadow" style="height:420px;object-fit:cover" src="<?= e(art_url('assets/img/banners/home-about.svg')) ?>" alt="Blush &amp; Bloom salon"></div>
  <div class="col-lg-7 reveal"><span class="script fs-2">Welcome to</span><h2 class="mb-3">A sanctuary of style &amp; self-care</h2>
    <p class="text-muted"><?= e(setting('about')) ?></p>
    <div class="row g-3 mt-2">
      <?php foreach ([['bi-scissors', 'Expert Stylists', 'Trained professionals with years of experience'], ['bi-flower1', 'Premium Products', 'Gentle, high-quality brands'], ['bi-calendar-check', 'Easy Booking', 'Reserve your slot online 24/7']] as $f): ?>
      <div class="col-md-4"><span class="feature-icon mb-2"><i class="bi <?= $f[0] ?>"></i></span><h6 class="mb-1"><?= $f[1] ?></h6><small class="text-muted"><?= $f[2] ?></small></div>
      <?php endforeach; ?></div>
    <a href="<?= e(url('about.php')) ?>" class="btn btn-ink mt-4">Learn more about us</a></div>
</div></div></section>

<section class="section bg-soft bgimg-services"><div class="container">
  <?php section_title('Our signatures', 'Featured Services'); ?>
  <div class="row g-4"><?php foreach ($featured as $s) echo service_card($s); ?></div>
  <div class="text-center mt-5"><a href="<?= e(url('services.php')) ?>" class="btn btn-lav">View all services</a></div>
</div></section>

<?php if ($offers): ?><section class="section bgimg-offers"><div class="container">
  <?php section_title('Treat yourself', 'Special Offers'); ?>
  <div class="row g-4"><?php foreach ($offers as $oi => $o): ?><div class="col-md-4 reveal"><div class="offer-card" style="background:linear-gradient(135deg,rgba(75,50,116,.86),rgba(123,91,174,.74)),url('<?= e(art_url('assets/img/offers/o' . ($oi % 3 + 1) . '.svg')) ?>') center/cover"><span class="badge-pill"><?= e($o['badge']) ?></span><h4 class="mt-3"><?= e($o['title']) ?></h4><p class="opacity-75"><?= e($o['description']) ?></p><a href="<?= e(url('book.php')) ?>" class="btn btn-light btn-sm">Claim offer</a></div></div><?php endforeach; ?></div>
</div></section><?php endif; ?>

<section class="section bg-pink bgimg-gallery"><div class="container">
  <?php section_title('A glimpse', 'Our Gallery'); ?>
  <div class="row g-3"><?php foreach ($gallery as $g): ?><div class="col-6 col-md-4 reveal"><div class="gal-item"><?= img_or_art($g['image_url'], $g['title']) ?><div class="cap"><strong><?= e($g['title']) ?></strong><br><small><?= e($g['category']) ?></small></div></div></div><?php endforeach; ?></div>
  <div class="text-center mt-5"><a href="<?= e(url('gallery.php')) ?>" class="btn btn-outline-lav">See full gallery</a></div>
</div></section>

<?php if ($reviews): ?><section class="section bgimg-reviews"><div class="container">
  <?php section_title('Kind words', 'What Our Clients Say'); ?>
  <div class="row g-4"><?php foreach ($reviews as $r): ?><div class="col-md-4 reveal"><div class="quote"><?= stars((int)$r['rating']) ?><p class="mt-3 text-muted"><?= e($r['message']) ?></p><?= avatar($r['name']) ?><strong><?= e($r['name']) ?></strong></div></div><?php endforeach; ?></div>
  <div class="text-center mt-4"><a href="<?= e(url('reviews.php')) ?>" class="btn btn-outline-lav btn-sm">Read all reviews</a> <a href="<?= e(url('feedback.php')) ?>" class="btn btn-lav btn-sm">Share your experience</a></div>
</div></section><?php endif; ?>

<section class="section-sm"><div class="container"><div class="offer-card text-center py-5 reveal" style="background:linear-gradient(135deg,rgba(42,29,69,.88),rgba(123,91,174,.7)),url('<?= e(art_url('assets/img/banners/cta.svg')) ?>') center/cover">
  <span class="script text-white fs-2" style="color:#F7D6E4!important">Ready to bloom?</span><h2 class="my-2">Book your appointment today</h2><p class="opacity-75">Choose your service, favourite stylist and a time that suits you.</p>
  <a href="<?= e(url('book.php')) ?>" class="btn btn-light btn-lg mt-2">Book Now</a></div></div></section>
<?php public_footer();
