<?php
require_once __DIR__ . '/_layout.php';
$myEmp = role() === 'stylist' ? current_employee_id() : null;
if (role() === 'stylist' && !$myEmp) { admin_header('Appointments'); echo '<div class="alert alert-warning">Your account is not linked to an employee profile. Please ask the admin.</div>'; admin_footer(); exit; }
if (is_post()) {
    check_csrf();
    $id = (int)post('id'); $a = one('SELECT * FROM appointments WHERE id = ?', [$id]);
    if (!$a || ($myEmp && (int)$a['employee_id'] !== $myEmp)) { flash('danger', 'Appointment not found.'); redirect('admin/appointments.php'); }
    $act = post('act');
    if ($act === 'status') {
        $new = post('status');
        if ($myEmp && !in_array($new, ['Confirmed', 'Completed'], true)) flash('danger', 'Stylists can only confirm or complete appointments.');
        else { set_appointment_status($id, $new); flash('success', "Appointment #$id marked $new."); if ($new === 'Cancelled' && $a['advance_status'] === 'Verified') flash('warning', 'An advance of ' . money($a['advance_amount']) . ' was already collected for this booking - refund or adjust it manually.'); }
    } elseif ($act === 'delete' && role() === 'admin') { q('DELETE FROM appointments WHERE id = ?', [$id]); log_activity("Appointment #$id deleted"); flash('success', 'Appointment deleted.'); }
    elseif (in_array($act, ['advance_verify', 'advance_reject'], true) && !$myEmp) {
        if ($a['advance_status'] !== 'Pending') flash('warning', 'This advance payment was already handled.');
        elseif ($act === 'advance_verify') {
            $inv = ensure_invoice($id);
            $pid = insert('payments', ['invoice_id' => $inv, 'amount' => min((float)$a['advance_amount'], max(0, (float)val('SELECT total FROM invoices WHERE id = ?', [$inv]) - invoice_paid($inv))), 'method' => $a['advance_method'] ?: 'Cash', 'reference' => 'Advance' . ($a['advance_reference'] ? ' - ' . $a['advance_reference'] : ''), 'received_by' => user()['id']]);
            refresh_invoice_status($inv);
            q('UPDATE appointments SET advance_status = ?, advance_payment_id = ? WHERE id = ?', ['Verified', $pid, $id]);
            log_activity("Advance of {$a['advance_amount']} verified for appointment #$id");
            if ($a['status'] === 'Pending') set_appointment_status($id, 'Confirmed'); else notify_appointment($id, 'confirmed');
            flash('success', "Advance verified and recorded as a payment. Appointment #$id is confirmed.");
        } else {
            q('UPDATE appointments SET advance_status = ? WHERE id = ?', ['Rejected', $id]); log_activity("Advance rejected for appointment #$id"); notify_appointment($id, 'advance_rejected');
            flash('warning', "Advance payment for #$id marked as rejected. Please contact the customer.");
        }
    }
    elseif ($act === 'reminder' && !$myEmp) { notify_appointment($id, 'reminder'); q('UPDATE appointments SET reminder_sent = 1 WHERE id = ?', [$id]); flash('success', 'Reminder queued/sent to the customer.'); }
    redirect('admin/appointments.php?' . http_build_query(array_filter(['date' => post('f_date'), 'status' => post('f_status'), 'employee' => post('f_employee'), 's' => post('f_s')])));
}
$fd = get('date'); $fs = get('status'); $fe = (int)get('employee'); $s = get('s'); $page = max(1, (int)get('page', 1)); $per = 15;
$where = ['1=1']; $p = [];
if ($myEmp) { $where[] = 'a.employee_id = ?'; $p[] = $myEmp; } elseif ($fe) { $where[] = 'a.employee_id = ?'; $p[] = $fe; }
if (preg_match('/^\d{4}-\d{2}-\d{2}$/', $fd)) { $where[] = 'a.appointment_date = ?'; $p[] = $fd; }
if (in_array($fs, ['Pending', 'Confirmed', 'Completed', 'Cancelled'], true)) { $where[] = 'a.status = ?'; $p[] = $fs; }
if ($s !== '') { $where[] = '(c.name LIKE ? OR c.phone LIKE ? OR s.name LIKE ?)'; array_push($p, "%$s%", "%$s%", "%$s%"); }
$base = 'FROM appointments a JOIN customers c ON c.id = a.customer_id JOIN employees e ON e.id = a.employee_id JOIN services s ON s.id = a.service_id WHERE ' . implode(' AND ', $where);
$total = (int)val("SELECT COUNT(*) $base", $p);
$rows = all("SELECT a.*, c.name AS customer_name, c.phone AS customer_phone, e.name AS employee_name, s.name AS service_name $base ORDER BY a.appointment_date DESC, a.start_time DESC LIMIT $per OFFSET " . (($page - 1) * $per), $p);
$emps = all('SELECT id, name FROM employees ORDER BY name');
$qs = http_build_query(array_filter(['date' => $fd, 'status' => $fs, 'employee' => $fe ?: '', 's' => $s]));
admin_header('Appointments');
?>
<div class="panel">
<form class="row g-2 mb-3"><div class="col-md-3"><input class="form-control" name="s" placeholder="Search customer, phone, service" value="<?= e($s) ?>"></div>
  <div class="col-md-2"><input type="date" class="form-control" name="date" value="<?= e($fd) ?>"></div>
  <div class="col-md-2"><select class="form-select" name="status"><option value="">All statuses</option><?php foreach (['Pending', 'Confirmed', 'Completed', 'Cancelled'] as $x): ?><option <?= $fs === $x ? 'selected' : '' ?>><?= $x ?></option><?php endforeach; ?></select></div>
  <?php if (!$myEmp): ?><div class="col-md-2"><select class="form-select" name="employee"><option value="">All stylists</option><?php foreach ($emps as $m): ?><option value="<?= $m['id'] ?>" <?= $fe === (int)$m['id'] ? 'selected' : '' ?>><?= e($m['name']) ?></option><?php endforeach; ?></select></div><?php endif; ?>
  <div class="col-auto"><button class="btn btn-outline-lav"><i class="bi bi-funnel"></i> Filter</button> <a href="?" class="btn btn-link">Reset</a></div>
  <?php if (!$myEmp): ?><div class="col text-end"><a class="btn btn-lav" href="appointment_form.php"><i class="bi bi-plus-lg me-1"></i>New appointment</a></div><?php endif; ?></form>
<div class="table-responsive"><table class="table table-hover"><thead><tr><th>#</th><th>Date &amp; time</th><th>Customer</th><th>Service</th><th>Stylist</th><th>Price</th><th>Advance</th><th>Status</th><th class="text-end">Actions</th></tr></thead><tbody>
<?php foreach ($rows as $a): ?><tr><td><?= (int)$a['id'] ?></td><td><?= e(d_fmt($a['appointment_date'])) ?><br><small class="text-muted"><?= e(t12($a['start_time'])) ?> - <?= e(t12($a['end_time'])) ?></small></td>
  <td><?= e($a['customer_name']) ?><br><small class="text-muted"><?= e($a['customer_phone']) ?></small></td><td><?= e($a['service_name']) ?></td><td><?= e($a['employee_name']) ?></td><td><?= money($a['price']) ?></td>
  <td><?php if ((float)$a['advance_amount'] > 0): ?><?= money($a['advance_amount']) ?><br><?= status_badge($a['advance_status']) ?><br><small class="text-muted"><?= e($a['advance_method']) ?> &middot; <?= e($a['advance_reference']) ?></small><?php if ($a['advance_proof']): ?><br><a href="<?= e(url($a['advance_proof'])) ?>" target="_blank" class="small"><i class="bi bi-image"></i> Screenshot</a><?php endif; ?>
    <?php if (!$myEmp && $a['advance_status'] === 'Pending'): ?><form method="post" class="mt-1 d-flex gap-1"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $a['id'] ?>"><button name="act" value="advance_verify" class="btn btn-sm btn-success py-0">Verify</button><button name="act" value="advance_reject" class="btn btn-sm btn-outline-danger py-0" onclick="return confirm('Reject this advance payment?')">Reject</button></form><?php endif; ?>
    <?php else: ?><span class="text-muted">-</span><?php endif; ?></td><td><?= status_badge($a['status']) ?></td>
  <td class="text-end text-nowrap">
   <form method="post" class="d-inline"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $a['id'] ?>"><input type="hidden" name="act" value="status"><input type="hidden" name="f_date" value="<?= e($fd) ?>"><input type="hidden" name="f_status" value="<?= e($fs) ?>"><input type="hidden" name="f_employee" value="<?= $fe ?: '' ?>"><input type="hidden" name="f_s" value="<?= e($s) ?>">
    <?php if ($a['status'] === 'Pending'): ?><button name="status" value="Confirmed" class="btn btn-sm btn-outline-primary" title="Confirm"><i class="bi bi-check2"></i></button><?php endif; ?>
    <?php if (in_array($a['status'], ['Pending', 'Confirmed'])): ?><button name="status" value="Completed" class="btn btn-sm btn-outline-success" title="Mark completed"><i class="bi bi-check2-all"></i></button><?php endif; ?>
    <?php if (!$myEmp && in_array($a['status'], ['Pending', 'Confirmed'])): ?><button name="status" value="Cancelled" class="btn btn-sm btn-outline-danger" title="Cancel" onclick="return confirm('Cancel this appointment?')"><i class="bi bi-x-lg"></i></button><?php endif; ?></form>
   <?php if (!$myEmp): ?><?php if (in_array($a['status'], ['Pending', 'Confirmed'])): ?><a class="btn btn-sm btn-outline-lav" href="appointment_form.php?id=<?= $a['id'] ?>" title="Edit / reschedule"><i class="bi bi-pencil"></i></a>
   <form method="post" class="d-inline"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $a['id'] ?>"><input type="hidden" name="act" value="reminder"><button class="btn btn-sm btn-outline-secondary" title="Send reminder"><i class="bi bi-bell"></i></button></form><?php endif; ?>
   <?php if ($a['status'] === 'Completed'): ?><a class="btn btn-sm btn-outline-lav" href="payments.php?appointment=<?= $a['id'] ?>" title="Invoice / payment"><i class="bi bi-receipt"></i></a><?php endif; ?>
   <?php if (role() === 'admin'): ?><form method="post" class="d-inline" data-confirm="Permanently delete appointment #<?= $a['id'] ?>?"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $a['id'] ?>"><input type="hidden" name="act" value="delete"><button class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button></form><?php endif; endif; ?></td></tr><?php endforeach; ?>
<?php if (!$rows): ?><tr><td colspan="9" class="text-center text-muted py-4">No appointments found.</td></tr><?php endif; ?></tbody></table></div>
<?= pager($total, $per, $page, $qs ? $qs . '&' : '') ?></div>
<?php admin_footer();
