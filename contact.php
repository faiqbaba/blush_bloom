<?php
require_once __DIR__ . '/includes/layout.php';
if (is_post()) {
    check_csrf();
    $n = post('name'); $em = post('email'); $sub = post('subject'); $msg = post('message');
    if ($n === '' || !filter_var($em, FILTER_VALIDATE_EMAIL) || mb_strlen($msg) < 5) flash('danger', 'Please fill in your name, a valid email and a message.');
    else { insert('notifications', ['channel' => 'contact', 'recipient' => $em, 'subject' => mb_substr(($sub ?: 'Website enquiry') . ' - from ' . $n, 0, 200), 'message' => mb_substr($msg, 0, 3000), 'status' => 'queued']);
        if (setting('smtp_enabled') === '1') {
            require_once __DIR__ . '/includes/mailer.php';
            $ok = send_mail(setting('email'), 'Website enquiry: ' . ($sub ?: 'New message') . ' - from ' . $n, "Name: $n\nEmail: $em\n\n$msg", ['reply_to' => $em, 'reply_name' => $n]);
            if ($ok) send_mail($em, 'We received your message - ' . setting('salon_name'), "Dear $n,\n\nThank you for contacting " . setting('salon_name') . ". We have received your message and will get back to you soon.\n\nYour message:\n$msg\n\n" . setting('phone'));
        }
        flash('success', 'Thank you! Your message has been sent. We will get back to you soon.'); redirect('contact.php'); }
}
public_header('Contact Us', 'contact.php', 'Say hello', 'Contact Us');
?>
<section class="section"><div class="container"><div class="row g-4">
  <div class="col-lg-5 reveal"><div class="panel h-100"><img class="rounded-4 w-100 mb-4" style="height:170px;object-fit:cover" src="<?= e(art_url('assets/img/banners/contact.svg')) ?>" alt="">
    <?php foreach ([['bi-geo-alt', 'Address', setting('address')], ['bi-telephone', 'Phone', setting('phone')], ['bi-envelope', 'Email', setting('email')], ['bi-clock', 'Opening hours', setting('hours')]] as $c): ?>
    <div class="d-flex gap-3 mb-4"><span class="feature-icon flex-none"><i class="bi <?= $c[0] ?>"></i></span><div><strong><?= $c[1] ?></strong><div class="text-muted"><?= e($c[2]) ?></div></div></div><?php endforeach; ?>
    <a class="btn btn-outline-lav" target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&query=<?= urlencode(setting('address')) ?>"><i class="bi bi-map me-1"></i>Open in Google Maps</a></div></div>
  <div class="col-lg-7 reveal"><div class="panel"><h4>Send us a message</h4><form method="post" class="row g-3"><?= csrf_field() ?>
    <div class="col-md-6"><label class="form-label">Name *</label><input class="form-control" name="name" required></div>
    <div class="col-md-6"><label class="form-label">Email *</label><input type="email" class="form-control" name="email" required></div>
    <div class="col-12"><label class="form-label">Subject</label><input class="form-control" name="subject" value="<?= e(get('subject')) ?>"></div>
    <div class="col-12"><label class="form-label">Message *</label><textarea class="form-control" rows="5" name="message" required></textarea></div>
    <div class="col-12"><button class="btn btn-lav">Send Message</button></div></form></div></div>
  <div class="col-12 reveal"><iframe title="Salon location" src="<?= e(setting('map_embed')) ?>" width="100%" height="380" style="border:0;border-radius:18px" loading="lazy" referrerpolicy="no-referrer-when-downgrade" allowfullscreen></iframe></div>
</div></div></section>
<?php public_footer();
