<?php
require_once __DIR__ . '/includes/layout.php';
public_header('Our Services', 'services.php', 'Indulge yourself', 'Our Services');
$cats = array_column(all('SELECT DISTINCT category FROM services WHERE is_active = 1 ORDER BY category'), 'category');
$cat = get('cat'); $params = []; $sql = 'SELECT * FROM services WHERE is_active = 1';
if ($cat !== '' && in_array($cat, $cats, true)) { $sql .= ' AND category = ?'; $params[] = $cat; }
$services = all($sql . ' ORDER BY category, name', $params);
?>
<section class="section"><div class="container">
  <div class="text-center mb-4 filter-pills"><a class="btn btn-sm <?= $cat === '' ? 'btn-lav' : 'btn-outline-lav' ?>" href="<?= e(url('services.php')) ?>">All</a>
    <?php foreach ($cats as $c): ?><a class="btn btn-sm <?= $cat === $c ? 'btn-lav' : 'btn-outline-lav' ?>" href="<?= e(url('services.php?cat=' . urlencode($c))) ?>"><?= e($c) ?></a><?php endforeach; ?></div>
  <div class="row g-4"><?php foreach ($services as $s) echo service_card($s); ?></div>
  <?php if (!$services): ?><p class="text-center text-muted">No services found.</p><?php endif; ?>
</div></section>
<?php public_footer();
