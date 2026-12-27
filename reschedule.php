<?php
require_once __DIR__ . '/includes/layout.php';
require_role('customer');
$a = one('SELECT a.*, s.name AS service_name, s.duration_minutes, e.name AS employee_name FROM appointments a JOIN services s ON s.id = a.service_id JOIN employees e ON e.id = a.employee_id WHERE a.id = ? AND a.customer_id = ?', [(int)get('id', post('id')), current_customer_id()]);
if (!$a || !in_array($a['status'], ['Pending', 'Confirmed'], true)) { flash('danger', 'Appointment not found or cannot be rescheduled.'); redirect('account.php'); }
if (is_post()) {
    check_csrf();
    $date = post('date'); $start = post('start_time') . ':00';
    $end = add_minutes($start, (int)$a['duration_minutes']);
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $date) || post('start_time') === '') flash('danger', 'Please choose a date and time.');
    elseif ($date . ' ' . $start <= date('Y-m-d H:i:s')) flash('danger', 'Please choose a future time.');
    elseif (!within_shift((int)$a['employee_id'], $date, $start, $end)) flash('danger', 'The stylist is not available at that time.');
    else {
        $pdo = db(); $pdo->beginTransaction();
        if (has_conflict((int)$a['employee_id'], $date, $start, $end, (int)$a['id'])) { $pdo->rollBack(); flash('danger', 'That slot was just taken. Please pick another.'); }
        else { q("UPDATE appointments SET appointment_date = ?, start_time = ?, end_time = ?, status = 'Pending' WHERE id = ?", [$date, $start, $end, $a['id']]); $pdo->commit(); notify_appointment((int)$a['id'], 'rescheduled'); log_activity("Appointment #{$a['id']} rescheduled by customer"); flash('success', 'Your appointment has been rescheduled and is pending confirmation.'); redirect('account.php'); }
    }
}
public_header('Reschedule', 'login.php', 'Change of plans?', 'Reschedule Appointment');
?>
<section class="section"><div class="container"><div class="auth-card" style="max-width:600px">
  <p><strong><?= e($a['service_name']) ?></strong> with <?= e($a['employee_name']) ?><br><small class="text-muted">Currently: <?= e(d_fmt($a['appointment_date'])) ?> at <?= e(t12($a['start_time'])) ?></small></p>
  <form method="post" id="bookForm" data-api="<?= e(url('api/slots.php')) ?>" data-exclude="<?= (int)$a['id'] ?>"><?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$a['id'] ?>">
    <input type="hidden" name="service_id" value="<?= (int)$a['service_id'] ?>"><input type="hidden" name="employee_id" value="<?= (int)$a['employee_id'] ?>">
    <div class="mb-3"><label class="form-label">New date</label><input type="date" class="form-control" name="date" required min="<?= date('Y-m-d') ?>" value="<?= e(post('date')) ?>"></div>
    <div class="mb-3"><label class="form-label">Available times</label><div id="slots"><span class="text-muted">Pick a date.</span></div></div>
    <button class="btn btn-lav w-100">Save new time</button> <a href="<?= e(url('account.php')) ?>" class="btn btn-link w-100 mt-1">Back</a></form></div></div></section>
<?php public_footer();
