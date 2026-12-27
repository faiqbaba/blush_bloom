<?php
require_once __DIR__ . '/includes/layout.php';
public_header('Bridal Packages', 'packages.php', 'Your special day', 'Bridal Packages');
$pk = all('SELECT * FROM packages WHERE is_active = 1 ORDER BY price');
?>
<section class="section"><div class="container"><div class="row g-4 justify-content-center">
  <?php foreach ($pk as $i => $p): ?><div class="col-md-6 col-lg-4 reveal"><div class="card-bb text-center p-4 position-relative <?= $i === 1 ? 'border-2' : '' ?>" style="<?= $i === 1 ? 'border-color:var(--lav-dark);' : '' ?>">
    <?php if ($i === 1): ?><span class="badge-soft position-absolute top-0 start-50 translate-middle" style="background:var(--lav-dark);color:#fff">Most popular</span><?php endif; ?>
    <img class="rounded-4 w-100 mb-3" style="height:160px;object-fit:cover" src="<?= e(art_url('assets/img/packages/p' . ($i % 3 + 1) . '.svg')) ?>" alt="<?= e($p['name']) ?>"><span class="script fs-2">Package</span><h3><?= e($p['name']) ?></h3><div class="price-tag fs-2 my-2"><?= money($p['price']) ?></div><p class="text-muted"><?= e($p['description']) ?></p>
    <ul class="list-unstyled text-start mx-auto my-3" style="max-width:260px"><?php foreach (preg_split('/\R/', (string)$p['includes']) as $inc) if (trim($inc) !== ''): ?><li class="mb-2"><i class="bi bi-check2-circle text-lav me-2"></i><?= e($inc) ?></li><?php endif; ?></ul>
    <a href="<?= e(url('contact.php?subject=' . urlencode('Bridal enquiry: ' . $p['name']))) ?>" class="btn <?= $i === 1 ? 'btn-lav' : 'btn-outline-lav' ?>">Enquire now</a></div></div><?php endforeach; ?></div>
  <?php if (!$pk): ?><p class="text-center text-muted">Packages coming soon.</p><?php endif; ?></div></section>
<?php public_footer();
