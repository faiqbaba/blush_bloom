<?php
require_once __DIR__ . '/_layout.php';
require_role('admin', 'receptionist');
$id = (int)get('id', post('id')); $appt = $id ? one('SELECT a.*, s.duration_minutes FROM appointments a JOIN services s ON s.id = a.service_id WHERE a.id = ?', [$id]) : null;
if ($id && !$appt) { flash('danger', 'Appointment not found.'); redirect('admin/appointments.php'); }
if (is_post()) {
    check_csrf();
    $cid = (int)post('customer_id'); $date = post('date'); $start = post('start_time'); $sid = (int)post('service_id'); $eid = (int)post('employee_id'); $status = post('status') ?: 'Pending';
    if (post('new_customer') === '1') {
        $n = post('c_name'); $ph = post('c_phone'); $em = strtolower(post('c_email'));
        if ($n === '' || !preg_match('/^[0-9+\-\s()]{7,20}$/', $ph) || ($em !== '' && !filter_var($em, FILTER_VALIDATE_EMAIL))) { flash('danger', 'New customer needs a name and a valid phone (and a valid email if given).'); goto render; }
        $cid = insert('customers', ['name' => $n, 'phone' => $ph, 'email' => $em ?: null]);
    }
    if (!$cid || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $date) || $start === '' || !$sid || !$eid) { flash('danger', 'Please complete customer, service, stylist, date and time.'); goto render; }
    if (!in_array($status, ['Pending', 'Confirmed', 'Completed', 'Cancelled'], true)) $status = 'Pending';
    if ($appt) {
        $svc = one('SELECT * FROM services WHERE id = ?', [$sid]); $st = hm($start) . ':00'; $en = add_minutes($st, (int)$svc['duration_minutes']);
        if (!val('SELECT 1 FROM employee_services WHERE employee_id = ? AND service_id = ?', [$eid, $sid])) { flash('danger', 'That stylist does not perform this service.'); goto render; }
        if (!within_shift($eid, $date, $st, $en)) { flash('danger', 'The stylist has no shift covering that time.'); goto render; }
        $pdo = db(); $pdo->beginTransaction();
        if (has_conflict($eid, $date, $st, $en, $id)) { $pdo->rollBack(); flash('danger', 'Double booking prevented: that slot is already taken.'); goto render; }
        $price = $sid === (int)$appt['service_id'] ? $appt['price'] : $svc['price'];
        update('appointments', $id, ['customer_id' => $cid, 'employee_id' => $eid, 'service_id' => $sid, 'appointment_date' => $date, 'start_time' => $st, 'end_time' => $en, 'notes' => post('notes') ?: null, 'price' => $price]);
        $pdo->commit();
        if ($status !== $appt['status']) set_appointment_status($id, $status);
        elseif ($date !== $appt['appointment_date'] || $st !== $appt['start_time']) notify_appointment($id, 'rescheduled');
        flash('success', 'Appointment updated.');
    } else {
        [$nid, $err] = create_appointment(['customer_id' => $cid, 'employee_id' => $eid, 'service_id' => $sid, 'date' => $date, 'start_time' => $start, 'notes' => post('notes'), 'status' => 'Pending']);
        if ($err) { flash('danger', $err); goto render; }
        if ($status !== 'Pending') set_appointment_status($nid, $status);
        notify_appointment($nid, 'booked'); log_activity("Appointment #$nid booked by staff"); flash('success', "Appointment #$nid booked.");
    }
    redirect('admin/appointments.php');
}
render:
$customers = all('SELECT id, name, phone FROM customers ORDER BY name');
$services = all('SELECT id, name, price, duration_minutes, category FROM services WHERE is_active = 1 ORDER BY category, name');
$v = fn($k, $d = '') => is_post() ? post($k, $d) : ($appt[$k] ?? $d);
$selDate = $v('date', $appt['appointment_date'] ?? get('date', date('Y-m-d')));
admin_header($appt ? 'Edit / Reschedule Appointment #' . $id : 'New Appointment');
?>
<div class="panel" style="max-width:860px"><form method="post" id="bookForm" data-api="<?= e(url('api/slots.php')) ?>" data-exclude="<?= $id ?>" data-selected="<?= e(hm($appt['start_time'] ?? post('start_time'))) ?>"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $id ?>"><div class="row g-3">
  <div class="col-md-8"><label class="form-label">Customer *</label><select class="form-select" name="customer_id" id="custSel"><option value="">Select customer</option><?php foreach ($customers as $c): ?><option value="<?= $c['id'] ?>" <?= (int)$v('customer_id', get('customer')) === (int)$c['id'] ? 'selected' : '' ?>><?= e($c['name']) ?> - <?= e($c['phone']) ?></option><?php endforeach; ?></select></div>
  <?php if (!$appt): ?><div class="col-md-4 d-flex align-items-end"><div class="form-check"><input class="form-check-input" type="checkbox" name="new_customer" value="1" id="newC" onchange="document.getElementById('newBox').classList.toggle('d-none',!this.checked)"><label class="form-check-label" for="newC">New customer</label></div></div>
  <div class="col-12 d-none" id="newBox"><div class="row g-2 p-3 rounded-4 bg-soft"><div class="col-md-4"><input class="form-control" name="c_name" placeholder="Name"></div><div class="col-md-4"><input class="form-control" name="c_phone" placeholder="Phone"></div><div class="col-md-4"><input class="form-control" name="c_email" placeholder="Email (optional)"></div></div></div><?php endif; ?>
  <div class="col-md-6"><label class="form-label">Service *</label><select class="form-select" name="service_id" required><option value="">Choose service</option><?php foreach ($services as $s): ?><option value="<?= $s['id'] ?>" <?= (int)$v('service_id') === (int)$s['id'] ? 'selected' : '' ?>><?= e($s['name']) ?> - <?= money($s['price']) ?> (<?= (int)$s['duration_minutes'] ?>m)</option><?php endforeach; ?></select></div>
  <div class="col-md-6"><label class="form-label">Stylist *</label><select class="form-select" name="employee_id" required data-current="<?= (int)$v('employee_id') ?>"><option value="">Select a service first</option></select></div>
  <div class="col-md-4"><label class="form-label">Date *</label><input type="date" class="form-control" name="date" required min="<?= $appt ? '' : date('Y-m-d') ?>" value="<?= e($selDate) ?>"></div>
  <div class="col-md-4"><label class="form-label">Status</label><select class="form-select" name="status"><?php foreach (['Pending', 'Confirmed', 'Completed', 'Cancelled'] as $x): ?><option <?= $v('status', 'Pending') === $x ? 'selected' : '' ?>><?= $x ?></option><?php endforeach; ?></select></div>
  <div class="col-12"><label class="form-label">Available times *</label><div id="slots"><span class="text-muted">Select service, stylist and date to see available times.</span></div></div>
  <div class="col-12"><label class="form-label">Notes</label><textarea class="form-control" rows="2" name="notes"><?= e($v('notes')) ?></textarea></div>
  <div class="col-12"><button class="btn btn-lav px-5"><?= $appt ? 'Save changes' : 'Book appointment' ?></button> <a href="appointments.php" class="btn btn-link">Cancel</a></div></div></form></div>
<?php admin_footer();
