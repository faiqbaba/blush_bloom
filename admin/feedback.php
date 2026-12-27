<?php
require_once __DIR__ . '/_layout.php';
require_role('admin');
if (is_post()) { check_csrf(); $id = (int)post('id');
    if (post('act') === 'publish') q('UPDATE feedback SET is_published = ? WHERE id = ?', [(int)post('val'), $id]);
    elseif (post('act') === 'delete') q('DELETE FROM feedback WHERE id = ?', [$id]);
    flash('success', 'Feedback updated.'); redirect('admin/feedback.php'); }
$rows = all('SELECT * FROM feedback ORDER BY id DESC'); $avg = $rows ? round(array_sum(array_column($rows, 'rating')) / count($rows), 1) : 0;
admin_header('Customer Feedback'); ?>
<div class="panel"><p class="text-muted">Average rating: <strong><?= $avg ?>/5</strong> from <?= count($rows) ?> responses. New feedback is published on the website (Reviews page, Feedback page and homepage) automatically - use Unpublish to hide any entry.</p>
<div class="table-responsive"><table class="table"><thead><tr><th>Date</th><th>Name</th><th>Rating</th><th>Message</th><th>Website</th><th class="text-end">Actions</th></tr></thead><tbody>
<?php foreach ($rows as $r): ?><tr><td><?= e(date('d M Y', strtotime($r['created_at']))) ?></td><td><?= e($r['name']) ?><br><small class="text-muted"><?= e($r['email']) ?></small></td><td><?= stars_html((int)$r['rating']) ?></td><td style="max-width:360px"><?= e($r['message']) ?></td><td><?= $r['is_published'] ? '<span class="st st-Completed">Published</span>' : '<span class="st st-Pending">Hidden</span>' ?></td>
 <td class="text-end text-nowrap"><form method="post" class="d-inline"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $r['id'] ?>"><input type="hidden" name="act" value="publish"><input type="hidden" name="val" value="<?= $r['is_published'] ? 0 : 1 ?>"><button class="btn btn-sm btn-outline-lav"><?= $r['is_published'] ? 'Unpublish' : 'Publish' ?></button></form>
 <form method="post" class="d-inline" data-confirm="Delete this feedback?"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $r['id'] ?>"><input type="hidden" name="act" value="delete"><button class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button></form></td></tr><?php endforeach; if (!$rows): ?><tr><td colspan="6" class="text-center text-muted py-4">No feedback yet.</td></tr><?php endif; ?></tbody></table></div></div>
<?php function stars_html(int $n): string { return '<span class="stars">' . str_repeat('★', $n) . str_repeat('☆', 5 - $n) . '</span>'; } admin_footer();
