<?php
require_once __DIR__ . '/_layout.php';
require_role('admin');
$fields = ['salon_name' => 'Salon name', 'tagline' => 'Tagline', 'phone' => 'Phone', 'email' => 'Contact email', 'address' => 'Address', 'hours' => 'Opening hours text', 'currency' => 'Currency symbol', 'tax_percent' => 'Tax percent (0 = none)', 'payment_methods' => 'Payment methods (comma separated)', 'slot_minutes' => 'Booking slot step (minutes)', 'map_embed' => 'Google Maps embed URL', 'mail_from' => 'Email "from" address', 'ical_token' => 'iCal feed secret token'];
if (is_post()) { check_csrf();
    if (post('act') === 'ical') { set_setting('ical_token', bin2hex(random_bytes(12))); flash('success', 'New iCal token generated. Re-subscribe your calendar apps with the new link.'); redirect('admin/settings.php'); }
    if (post('act') === 'testmail') {
        require_once __DIR__ . '/../includes/mailer.php';
        $to = post('test_to') ?: setting('email');
        if (send_mail($to, 'Test email from ' . setting('salon_name'), "Hello!\n\nThis is a test email sent through PHPMailer. If you can read this, your email settings are working."))
            flash('success', "Test email sent to $to. Check the inbox (and spam folder).");
        else flash('danger', 'Test email failed: ' . mail_error());
        redirect('admin/settings.php');
    }
    $tax = post('tax_percent'); $slot = (int)post('slot_minutes'); $adv = post('advance_percent'); $port = post('smtp_port');
    if (post('salon_name') === '' || !is_numeric($tax) || $tax < 0 || $tax > 100 || !in_array($slot, [15, 20, 30, 45, 60], true)) flash('danger', 'Please check the values: name required, tax 0-100, slot 15/20/30/45/60.');
    elseif (post('mail_from') !== '' && !filter_var(post('mail_from'), FILTER_VALIDATE_EMAIL)) flash('danger', 'Invalid "from" email.');
    elseif (!is_numeric($adv) || $adv < 0 || $adv > 100) flash('danger', 'Advance percent must be between 0 and 100.');
    elseif ($port !== '' && (!ctype_digit($port) || (int)$port < 1 || (int)$port > 65535)) flash('danger', 'SMTP port must be a number (usually 587 or 465).');
    else { foreach ($fields as $k => $l) set_setting($k, post($k)); set_setting('about', post('about'));
        foreach (['smtp_host', 'smtp_port', 'smtp_user', 'advance_percent', 'advance_methods', 'advance_accounts'] as $k) set_setting($k, post($k));
        set_setting('smtp_secure', in_array(post('smtp_secure'), ['tls', 'ssl', 'none'], true) ? post('smtp_secure') : 'tls');
        if (post('smtp_pass') !== '') set_setting('smtp_pass', $_POST['smtp_pass']); elseif (isset($_POST['smtp_pass_clear'])) set_setting('smtp_pass', '');
        set_setting('advance_enabled', isset($_POST['advance_enabled']) ? '1' : '0'); set_setting('smtp_enabled', isset($_POST['smtp_enabled']) ? '1' : '0'); set_setting('sms_enabled', isset($_POST['sms_enabled']) ? '1' : '0'); log_activity('Settings updated'); flash('success', 'Settings saved.'); redirect('admin/settings.php'); }
}
admin_header('Settings & Website Content'); ?>
<div class="panel" style="max-width:900px"><form method="post"><?= csrf_field() ?><div class="row g-3">
<?php foreach ($fields as $k => $l): ?><div class="col-md-<?= in_array($k, ['address', 'map_embed', 'hours']) ? 12 : 6 ?>"><label class="form-label"><?= e($l) ?></label><input class="form-control" name="<?= $k ?>" value="<?= e(is_post() ? post($k) : setting($k)) ?>"></div><?php endforeach; ?>
<div class="col-12"><label class="form-label">About text (shown on Home &amp; About pages)</label><textarea class="form-control" rows="4" name="about"><?= e(setting('about')) ?></textarea></div>
<div class="col-md-6"><div class="form-check form-switch"><input class="form-check-input" type="checkbox" name="smtp_enabled" id="sm" <?= setting('smtp_enabled') === '1' ? 'checked' : '' ?>><label class="form-check-label" for="sm">Send emails (uses the PHPMailer SMTP settings below; leave host empty to use PHP mail())</label></div></div>
<div class="col-md-6"><div class="form-check form-switch"><input class="form-check-input" type="checkbox" name="sms_enabled" id="ss" <?= setting('sms_enabled') === '1' ? 'checked' : '' ?>><label class="form-check-label" for="ss">SMS enabled (add your gateway in includes/helpers.php &rarr; notify())</label></div></div>
<div class="col-12"><hr><h6 class="mb-0"><i class="bi bi-envelope-at me-1"></i>Email (SMTP via PHPMailer)</h6><small class="text-muted">Gmail: host smtp.gmail.com, port 587, TLS, your Gmail address + a 16-digit <em>App Password</em>. Leave host empty to use the server's PHP mail().</small></div>
<div class="col-md-6"><label class="form-label">SMTP host</label><input class="form-control" name="smtp_host" placeholder="smtp.gmail.com" value="<?= e(is_post() ? post('smtp_host') : setting('smtp_host')) ?>"></div>
<div class="col-md-3"><label class="form-label">SMTP port</label><input class="form-control" name="smtp_port" placeholder="587" value="<?= e(is_post() ? post('smtp_port') : setting('smtp_port', '587')) ?>"></div>
<div class="col-md-3"><label class="form-label">Encryption</label><select class="form-select" name="smtp_secure"><?php foreach (['tls' => 'TLS (587)', 'ssl' => 'SSL (465)', 'none' => 'None'] as $k => $l): ?><option value="<?= $k ?>" <?= setting('smtp_secure', 'tls') === $k ? 'selected' : '' ?>><?= $l ?></option><?php endforeach; ?></select></div>
<div class="col-md-6"><label class="form-label">SMTP username</label><input class="form-control" name="smtp_user" autocomplete="off" value="<?= e(is_post() ? post('smtp_user') : setting('smtp_user')) ?>"></div>
<div class="col-md-6"><label class="form-label">SMTP password / app password</label><input type="password" class="form-control" name="smtp_pass" autocomplete="new-password" placeholder="<?= setting('smtp_pass') !== '' ? '(saved - leave blank to keep)' : '' ?>"><?php if (setting('smtp_pass') !== ''): ?><div class="form-check mt-1"><input class="form-check-input" type="checkbox" name="smtp_pass_clear" id="spc"><label class="form-check-label small" for="spc">Remove saved password</label></div><?php endif; ?></div>
<div class="col-12"><hr><h6 class="mb-0"><i class="bi bi-wallet2 me-1"></i>Advance payment on online booking</h6><small class="text-muted">Customers pay this part of the service price in advance and enter the transaction ID. Staff verify it under Appointments.</small></div>
<div class="col-md-6"><div class="form-check form-switch mt-4"><input class="form-check-input" type="checkbox" name="advance_enabled" id="ae" <?= setting('advance_enabled', '1') === '1' ? 'checked' : '' ?>><label class="form-check-label" for="ae">Require advance payment when booking online</label></div></div>
<div class="col-md-6"><label class="form-label">Advance percent of service price (%)</label><input type="number" min="0" max="100" step="1" class="form-control" name="advance_percent" value="<?= e(is_post() ? post('advance_percent') : setting('advance_percent', '30')) ?>"></div>
<div class="col-12"><label class="form-label">Advance payment methods (comma separated)</label><input class="form-control" name="advance_methods" value="<?= e(is_post() ? post('advance_methods') : setting('advance_methods', 'Easypaisa,JazzCash,Bank Transfer')) ?>"></div>
<div class="col-12"><label class="form-label">Account details shown to the customer (one per line)</label><textarea class="form-control" rows="3" name="advance_accounts"><?= e(is_post() ? post('advance_accounts') : setting('advance_accounts')) ?></textarea></div>
<div class="col-12"><button class="btn btn-lav px-5">Save settings</button></div></div></form>
<form method="post" class="d-flex gap-2 align-items-center mt-3" style="max-width:520px"><?= csrf_field() ?><input type="hidden" name="act" value="testmail"><input type="email" class="form-control" name="test_to" placeholder="Send a test email to... (default: contact email)"><button class="btn btn-outline-lav text-nowrap"><i class="bi bi-send me-1"></i>Send test email</button></form>
<hr><h6>Calendar integration (iCal)</h6><p class="small text-muted">Subscribe in Google Calendar (<em>Other calendars &rarr; From URL</em>), Outlook or Apple Calendar using this private link. Your site must be reachable from the internet for Google to fetch it.</p>
<code class="d-block mb-2"><?= e((isset($_SERVER['HTTPS']) ? 'https' : 'http') . '://' . ($_SERVER['HTTP_HOST'] ?? 'localhost') . url('ical.php?token=' . setting('ical_token'))) ?></code>
<form method="post"><?= csrf_field() ?><button name="act" value="ical" class="btn btn-outline-lav btn-sm">Regenerate token</button></form></div>
<?php admin_footer();
