<?php
require_once __DIR__ . '/includes/layout.php';
$me = logged_in() && role() === 'customer' ? current_customer_id() : null;
if (logged_in() && is_staff()) { flash('info', 'Staff can create bookings from the dashboard.'); redirect('admin/appointment_form.php'); }
if (is_post()) {
    check_csrf();
    $cid = $me;
    if (!$cid) {
        $n = post('name'); $em = strtolower(post('email')); $ph = post('phone');
        if ($n === '' || !preg_match('/^[0-9+\-\s()]{7,20}$/', $ph) || ($em !== '' && !filter_var($em, FILTER_VALIDATE_EMAIL))) { flash('danger', 'Please enter your name, a valid phone number and (optionally) a valid email.'); goto render; }
        $ex = one('SELECT id FROM customers WHERE phone = ? OR (email IS NOT NULL AND email <> \'\' AND email = ?)', [$ph, $em]);
        $cid = $ex ? (int)$ex['id'] : insert('customers', ['name' => $n, 'phone' => $ph, 'email' => $em ?: null]);
    }
    $date = post('date');
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $date) || post('start_time') === '' || !(int)post('employee_id') || !(int)post('service_id')) { flash('danger', 'Please select service, stylist, date and time.'); goto render; }
    $adv = [];
    if (advance_enabled()) {
        $price = (float)val('SELECT price FROM services WHERE id = ? AND is_active = 1', [(int)post('service_id')]);
        $amt = advance_amount_for($price); $methods = advance_methods(); $ref = post('advance_reference');
        if ($amt > 0) {
            if (!in_array(post('advance_method'), $methods, true)) { flash('danger', 'Please choose how you paid the advance.'); goto render; }
            if (mb_strlen($ref) < 4 || mb_strlen($ref) > 100) { flash('danger', 'Please enter the transaction ID / reference of your advance payment.'); goto render; }
            $proof = save_upload('advance_proof', 'uploads/proofs');
            $adv = ['advance_amount' => $amt, 'advance_method' => post('advance_method'), 'advance_reference' => $ref, 'advance_proof' => $proof, 'advance_status' => 'Pending'];
        }
    }
    [$id, $err] = create_appointment(['customer_id' => $cid, 'employee_id' => (int)post('employee_id'), 'service_id' => (int)post('service_id'), 'date' => $date, 'start_time' => post('start_time'), 'notes' => post('notes'), 'status' => 'Pending'] + $adv);
    if ($err) { flash('danger', $err); goto render; }
    notify_appointment($id, 'booked'); log_activity("Online booking #$id created" . ($adv ? ' with advance ' . $adv['advance_amount'] : ''));
    $_SESSION['last_booking'] = $id; redirect('book.php?done=1');
}
render:
$services = all('SELECT * FROM services WHERE is_active = 1 ORDER BY category, name');
$selService = (int)(post('service_id') ?: get('service')); $selStylist = (int)(post('employee_id') ?: get('stylist'));
if ($selStylist && !$selService) { $selService = (int)val('SELECT service_id FROM employee_services WHERE employee_id = ? LIMIT 1', [$selStylist]); }
public_header('Book Appointment', 'book.php', 'Reserve your time', 'Book an Appointment');
if (get('done') && !empty($_SESSION['last_booking']) && ($a = appointment_full((int)$_SESSION['last_booking']))): ?>
<section class="section"><div class="container"><div class="auth-card text-center" style="max-width:560px"><span class="feature-icon mb-3" style="width:80px;height:80px;font-size:2.2rem"><i class="bi bi-check2-circle"></i></span>
  <h3>Booking received!</h3><p class="text-muted">We have reserved your slot. You will receive a confirmation once the salon confirms it.</p>
  <div class="text-start panel bg-soft"><strong><?= e($a['service_name']) ?></strong> with <?= e($a['employee_name']) ?><br><i class="bi bi-calendar3 me-1"></i><?= e(d_fmt($a['appointment_date'])) ?> at <?= e(t12($a['start_time'])) ?><br>Reference: <strong>#<?= (int)$a['id'] ?></strong> &middot; <span class="st st-<?= e($a['status']) ?>"><?= e($a['status']) ?></span>
    <?php if ((float)$a['advance_amount'] > 0): ?><hr class="my-2"><i class="bi bi-wallet2 me-1"></i>Advance paid: <strong><?= money($a['advance_amount']) ?></strong> via <?= e($a['advance_method']) ?> (Ref: <?= e($a['advance_reference']) ?>) &middot; <span class="st st-<?= e($a['advance_status']) ?>"><?= e($a['advance_status'] === 'Pending' ? 'Awaiting verification' : $a['advance_status']) ?></span><br><small class="text-muted">Balance to pay at the salon: <?= money(max(0, $a['price'] - $a['advance_amount'])) ?></small><?php endif; ?></div>
  <div class="mt-4 d-flex gap-2 justify-content-center"><a class="btn btn-lav" href="<?= e(url('index.php')) ?>">Back to home</a><?php if ($me): ?><a class="btn btn-outline-lav" href="<?= e(url('account.php')) ?>">My appointments</a><?php endif; ?></div></div></div></section>
<?php else: ?>
<section class="section"><div class="container"><div class="row justify-content-center"><div class="col-lg-8"><div class="panel p-4"><img class="rounded-4 w-100 mb-4" style="height:130px;object-fit:cover" src="<?= e(art_url('assets/img/banners/book.svg')) ?>" alt="">
  <form method="post" id="bookForm" enctype="multipart/form-data" data-api="<?= e(url('api/slots.php')) ?>" data-selected="<?= e(post('start_time')) ?>"><?= csrf_field() ?>
  <div class="row g-3">
    <?php if (!$me): ?><div class="col-md-6"><label class="form-label">Your name *</label><input class="form-control" name="name" required value="<?= e(post('name')) ?>"></div>
    <div class="col-md-6"><label class="form-label">Phone *</label><input class="form-control" name="phone" required value="<?= e(post('phone')) ?>"></div>
    <div class="col-12"><label class="form-label">Email (for confirmation)</label><input type="email" class="form-control" name="email" value="<?= e(post('email')) ?>"></div>
    <?php else: ?><div class="col-12"><div class="alert alert-light border mb-0">Booking as <strong><?= e(user()['name']) ?></strong></div></div><?php endif; ?>
    <div class="col-md-6"><label class="form-label">Service *</label><select class="form-select" name="service_id" required><option value="">Choose service</option>
      <?php $cat = ''; foreach ($services as $s): if ($s['category'] !== $cat) { if ($cat !== '') echo '</optgroup>'; $cat = $s['category']; echo '<optgroup label="' . e($cat) . '">'; } ?>
      <option value="<?= $s['id'] ?>" data-price="<?= (float)$s['price'] ?>" <?= $selService === (int)$s['id'] ? 'selected' : '' ?>><?= e($s['name']) ?> - <?= money($s['price']) ?> (<?= (int)$s['duration_minutes'] ?> min)</option><?php endforeach; if ($cat !== '') echo '</optgroup>'; ?></select></div>
    <div class="col-md-6"><label class="form-label">Preferred stylist *</label><select class="form-select" name="employee_id" required data-current="<?= $selStylist ?>"><option value="">Select a service first</option></select></div>
    <div class="col-md-6"><label class="form-label">Date *</label><input type="date" class="form-control" name="date" required min="<?= date('Y-m-d') ?>" max="<?= date('Y-m-d', strtotime('+60 days')) ?>" value="<?= e(post('date')) ?>"></div>
    <div class="col-12"><label class="form-label">Available times *</label><div id="slots"><span class="text-muted">Select service, stylist and date to see available times.</span></div></div>
    <div class="col-12"><label class="form-label">Notes (optional)</label><textarea class="form-control" name="notes" rows="2" maxlength="500"><?= e(post('notes')) ?></textarea></div>
    <?php if (advance_enabled()): ?><div class="col-12"><div class="adv-box" id="advBox" data-pct="<?= e(advance_percent()) ?>" data-cur="<?= e(setting('currency', 'Rs.')) ?>">
      <div class="d-flex align-items-center gap-2 mb-2"><span class="feature-icon" style="width:42px;height:42px;font-size:1.2rem"><i class="bi bi-wallet2"></i></span><div><h6 class="mb-0">Advance payment (<?= e(rtrim(rtrim(number_format(advance_percent(), 2), '0'), '.')) ?>%)</h6><small class="text-muted">Pay the advance to secure your slot. The rest is paid at the salon.</small></div></div>
      <div class="row text-center g-2 mb-3"><div class="col-4"><small class="text-muted d-block">Service price</small><strong id="advPrice">-</strong></div><div class="col-4"><small class="text-muted d-block">Advance now</small><strong class="text-lav" id="advNow">-</strong></div><div class="col-4"><small class="text-muted d-block">Pay at salon</small><strong id="advRest">-</strong></div></div>
      <?php if (trim(setting('advance_accounts')) !== ''): ?><div class="small p-2 rounded-3 bg-white border mb-3"><strong>Send the advance to:</strong><br><?= nl2br(e(setting('advance_accounts'))) ?></div><?php endif; ?>
      <div class="row g-2"><div class="col-md-5"><label class="form-label">Paid via *</label><select class="form-select" name="advance_method" required><option value="">Choose method</option><?php foreach (advance_methods() as $m): ?><option <?= post('advance_method') === $m ? 'selected' : '' ?>><?= e($m) ?></option><?php endforeach; ?></select></div>
        <div class="col-md-7"><label class="form-label">Transaction ID / reference *</label><input class="form-control" name="advance_reference" required minlength="4" maxlength="100" value="<?= e(post('advance_reference')) ?>" placeholder="e.g. TID 123456789"></div>
        <div class="col-12"><label class="form-label">Payment screenshot (optional, JPG/PNG/WEBP)</label><input type="file" class="form-control" name="advance_proof" accept="image/jpeg,image/png,image/webp"></div></div>
      <small class="text-muted d-block mt-2"><i class="bi bi-info-circle me-1"></i>Your booking is confirmed once the salon verifies the payment.</small></div></div><?php endif; ?>
    <div class="col-12"><button class="btn btn-lav btn-lg w-100">Confirm Booking</button></div>
  </div></form></div></div></div></div></section>
<?php endif;
public_footer();
