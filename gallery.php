<?php
require_once __DIR__ . '/includes/layout.php';
public_header('Gallery', 'gallery.php', 'Our work', 'Gallery');
$items = all('SELECT * FROM gallery ORDER BY sort_order, id');
$cats = array_values(array_unique(array_column($items, 'category')));
?>
<section class="section"><div class="container">
  <div class="text-center mb-4 filter-pills"><button class="btn btn-sm btn-lav" data-filter="all">All</button><?php foreach ($cats as $c): ?><button class="btn btn-sm btn-outline-lav" data-filter="<?= e($c) ?>"><?= e($c) ?></button><?php endforeach; ?></div>
  <div class="row g-3"><?php foreach ($items as $g): ?><div class="col-6 col-md-4 col-lg-3 reveal in" data-cat="<?= e($g['category']) ?>"><div class="gal-item" data-title="<?= e($g['title']) ?>" data-sub="<?= e($g['category']) ?>"><?= img_or_art($g['image_url'], $g['title']) ?><div class="cap"><strong><?= e($g['title']) ?></strong><br><small><?= e($g['category']) ?></small></div></div></div><?php endforeach; ?></div>
  <?php if (!$items): ?><p class="text-center text-muted">Gallery coming soon.</p><?php endif; ?>
</div></section>
<div class="modal fade" id="lb" tabindex="-1"><div class="modal-dialog modal-dialog-centered modal-lg"><div class="modal-content border-0 bg-transparent"><div class="position-relative text-center">
<img id="lbImg" class="img-fluid rounded-4 shadow" alt=""><div class="text-white mt-2"><strong id="lbT"></strong> <small id="lbS" class="opacity-75"></small></div>
<button type="button" class="btn btn-light rounded-circle position-absolute top-50 start-0 translate-middle-y ms-2" id="lbPrev" aria-label="Previous"><i class="bi bi-chevron-left"></i></button>
<button type="button" class="btn btn-light rounded-circle position-absolute top-50 end-0 translate-middle-y me-2" id="lbNext" aria-label="Next"><i class="bi bi-chevron-right"></i></button>
<button type="button" class="btn-close btn-close-white position-absolute top-0 end-0 m-2" data-bs-dismiss="modal"></button></div></div></div></div>
<?php public_footer();
