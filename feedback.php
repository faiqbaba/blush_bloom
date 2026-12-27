<?php
require_once __DIR__ . '/includes/layout.php';
if (is_post()) {
    check_csrf();
    $name = post('name'); $email = post('email'); $rating = max(1, min(5, (int)post('rating', 5))); $msg = post('message');
    if ($name === '' || mb_strlen($msg) < 5) flash('danger', 'Please enter your name and a message (at least 5 characters).');
    elseif ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) flash('danger', 'Please enter a valid email address.');
    else { insert('feedback', ['name' => mb_substr($name, 0, 100), 'email' => $email ?: null, 'rating' => $rating, 'message' => mb_substr($msg, 0, 2000), 'is_published' => 1]); flash('success', 'Thank you! Your feedback has been published on our Reviews page.'); redirect('reviews.php'); }
}
public_header('Submit Feedback', 'feedback.php', 'We value your voice', 'Submit Feedback');
?>
<section class="section"><div class="container"><div class="auth-card" style="max-width:640px"><img class="rounded-4 w-100 mb-4" style="height:140px;object-fit:cover" src="<?= e(art_url('assets/img/banners/feedback.svg')) ?>" alt=""><form method="post" class="row g-3"><?= csrf_field() ?>
  <div class="col-md-6"><label class="form-label">Your name *</label><input class="form-control" name="name" required maxlength="100" value="<?= e(user()['name'] ?? post('name')) ?>"></div>
  <div class="col-md-6"><label class="form-label">Email</label><input type="email" class="form-control" name="email" value="<?= e(user()['email'] ?? post('email')) ?>"></div>
  <div class="col-12"><label class="form-label">Rating</label><select class="form-select" name="rating"><?php for ($i = 5; $i >= 1; $i--): ?><option value="<?= $i ?>"><?= str_repeat('★', $i) . str_repeat('☆', 5 - $i) ?> (<?= $i ?>)</option><?php endfor; ?></select></div>
  <div class="col-12"><label class="form-label">Your message *</label><textarea class="form-control" name="message" rows="5" required minlength="5" maxlength="2000"><?= e(post('message')) ?></textarea></div>
  <div class="col-12"><button class="btn btn-lav w-100">Submit Feedback</button></div></form></div></div></section>
<?php $recent = all('SELECT * FROM feedback WHERE is_published = 1 ORDER BY id DESC LIMIT 6'); if ($recent): ?>
<section class="section bg-soft"><div class="container"><?php section_title('Recently shared', 'What Others Are Saying'); ?>
<div class="row g-4"><?php foreach ($recent as $r): ?><div class="col-md-6 col-lg-4"><div class="quote"><?= stars((int)$r['rating']) ?><p class="mt-3 text-muted"><?= e($r['message']) ?></p><?= avatar($r['name']) ?><strong><?= e($r['name']) ?></strong> <small class="text-muted d-block mt-1"><?= e(date('d M Y', strtotime($r['created_at']))) ?></small></div></div><?php endforeach; ?></div>
<div class="text-center mt-4"><a href="<?= e(url('reviews.php')) ?>" class="btn btn-outline-lav btn-sm">See all reviews</a></div></div></section>
<?php endif; public_footer();
