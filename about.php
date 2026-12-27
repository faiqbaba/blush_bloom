<?php
require_once __DIR__ . '/includes/layout.php';
public_header('About Us', 'about.php', 'Our story', 'About Blush & Bloom');
$team = all('SELECT * FROM employees WHERE is_active = 1 ORDER BY id LIMIT 4');
?>
<section class="section"><div class="container"><div class="row g-5 align-items-center">
  <div class="col-lg-6 reveal"><span class="script fs-2">Beauty with heart</span><h2>More than a salon</h2>
    <p class="text-muted"><?= e(setting('about')) ?></p>
    <p class="text-muted">From everyday hair care to unforgettable bridal transformations, we combine modern techniques with a gentle, personal touch. Every service is performed using hygienic tools and carefully selected products.</p>
    <ul class="list-unstyled"><?php foreach (['Personalised consultation with every service', 'Certified, friendly professionals', 'Strict hygiene and sterilisation standards', 'Relaxing, private and comfortable environment'] as $x): ?><li class="mb-2"><i class="bi bi-check-circle-fill text-lav me-2"></i><?= $x ?></li><?php endforeach; ?></ul>
    <a href="<?= e(url('book.php')) ?>" class="btn btn-lav">Book a visit</a></div>
  <div class="col-lg-6 reveal"><img class="rounded-4 w-100 shadow" style="height:440px;object-fit:cover" src="<?= e(art_url('assets/img/banners/about.svg')) ?>" alt="About Blush &amp; Bloom"></div>
</div></div></section>
<section class="section bg-soft"><div class="container"><div class="row g-4 text-center">
  <?php foreach ([['bi-eye', 'Our Vision', 'To be the most trusted destination for beauty and self-care, where every guest feels confident and celebrated.'], ['bi-bullseye', 'Our Mission', 'Deliver exceptional, personalised beauty services with skill, care and integrity.'], ['bi-gem', 'Our Values', 'Elegance, hygiene, honesty and warmth - in everything we do.']] as $v): ?>
  <div class="col-md-4 reveal"><div class="card-bb p-4"><span class="feature-icon mb-3"><i class="bi <?= $v[0] ?>"></i></span><h4><?= $v[1] ?></h4><p class="text-muted mb-0"><?= $v[2] ?></p></div></div><?php endforeach; ?></div></div></section>
<section class="section"><div class="container"><?php section_title('Meet the artists', 'Our Experts'); ?><div class="row g-4">
  <?php foreach ($team as $m): ?><div class="col-sm-6 col-lg-3 reveal"><div class="card-bb team-card"><?= img_or_art($m['photo'], $m['name']) ?><h5 class="mt-3 mb-0"><?= e($m['name']) ?></h5><small class="text-lav"><?= e($m['position']) ?></small></div></div><?php endforeach; ?></div>
  <div class="text-center mt-4"><a href="<?= e(url('team.php')) ?>" class="btn btn-outline-lav">View full team</a></div></div></section>
<?php public_footer();
