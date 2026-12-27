<?php
require_once __DIR__ . '/includes/layout.php';
public_header('Customer Reviews', 'reviews.php', 'Kind words', 'Customer Reviews');
$rv = all('SELECT * FROM feedback WHERE is_published = 1 ORDER BY id DESC');
$avg = $rv ? round(array_sum(array_column($rv, 'rating')) / count($rv), 1) : 0;
?>
<section class="section"><div class="container">
  <?php if ($rv): ?><div class="text-center mb-5"><div class="display-4 text-lav"><?= $avg ?></div><?= stars((int)round($avg)) ?><div class="text-muted">Based on <?= count($rv) ?> reviews</div></div><?php endif; ?>
  <div class="row g-4"><?php foreach ($rv as $r): ?><div class="col-md-6 col-lg-4 reveal"><div class="quote"><?= stars((int)$r['rating']) ?><p class="mt-3 text-muted"><?= e($r['message']) ?></p><?= avatar($r['name']) ?><strong><?= e($r['name']) ?></strong> <small class="text-muted d-block"><?= e(date('d M Y', strtotime($r['created_at']))) ?></small></div></div><?php endforeach; ?></div>
  <?php if (!$rv): ?><p class="text-center text-muted">No reviews yet - be the first!</p><?php endif; ?>
  <div class="text-center mt-5"><a href="<?= e(url('feedback.php')) ?>" class="btn btn-lav">Write a review</a></div>
</div></section>
<?php public_footer();
