<?php
require_once __DIR__ . '/includes/layout.php';
public_header('Service Prices', 'prices.php', 'Transparent pricing', 'Service Prices');
$rows = all('SELECT * FROM services WHERE is_active = 1 ORDER BY category, price');
$grouped = []; foreach ($rows as $r) $grouped[$r['category']][] = $r;
?>
<section class="section"><div class="container"><div class="row g-4">
  <?php foreach ($grouped as $cat => $list): ?><div class="col-lg-6 reveal"><div class="panel h-100"><img class="rounded-4 w-100 mb-3" style="height:120px;object-fit:cover" src="<?= e(art_url('assets/img/categories/' . strtolower($cat) . '.svg')) ?>" alt="<?= e($cat) ?>"><h4 class="text-lav mb-3"><?= e($cat) ?></h4>
    <?php foreach ($list as $s): ?><div class="d-flex justify-content-between align-items-start py-2 border-bottom"><div><strong><?= e($s['name']) ?></strong><br><small class="text-muted"><i class="bi bi-clock"></i> <?= (int)$s['duration_minutes'] ?> min</small></div><span class="price-tag"><?= money($s['price']) ?></span></div><?php endforeach; ?></div></div><?php endforeach; ?></div>
  <div class="text-center mt-5"><p class="text-muted">Prices are in <?= e(setting('currency')) ?> and may vary slightly with hair length or product used.</p><a href="<?= e(url('book.php')) ?>" class="btn btn-lav">Book your service</a></div>
</div></section>
<?php public_footer();
