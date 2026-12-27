<?php
require_once __DIR__ . '/includes/layout.php';
public_header('Our Team', 'team.php', 'The artists', 'Meet Our Team');
$team = all('SELECT * FROM employees WHERE is_active = 1 ORDER BY id');
?>
<section class="section"><div class="container"><div class="row g-4">
  <?php foreach ($team as $m): $sv = all('SELECT s.name FROM services s JOIN employee_services es ON es.service_id = s.id WHERE es.employee_id = ? LIMIT 4', [$m['id']]); ?>
  <div class="col-sm-6 col-lg-3 reveal"><div class="card-bb team-card"><?= img_or_art($m['photo'], $m['name']) ?><div class="px-3"><h5 class="mt-3 mb-0"><?= e($m['name']) ?></h5><small class="text-lav d-block mb-2"><?= e($m['position']) ?></small>
    <p class="small text-muted"><?= e($m['bio']) ?></p><div class="mb-3"><?php foreach ($sv as $s): ?><span class="badge-soft me-1 mb-1 d-inline-block small"><?= e($s['name']) ?></span><?php endforeach; ?></div>
    <a class="btn btn-outline-lav btn-sm" href="<?= e(url('book.php?stylist=' . $m['id'])) ?>">Book with <?= e(explode(' ', $m['name'])[0]) ?></a></div></div></div><?php endforeach; ?></div></div></section>
<?php public_footer();
