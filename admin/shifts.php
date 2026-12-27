<?php
require_once __DIR__ . '/_layout.php';
require_role('admin', 'stylist');
$mine = role() === 'stylist' ? current_employee_id() : null;
if (role() === 'stylist' && !$mine) { admin_header('Shifts'); echo '<div class="alert alert-warning">Your account is not linked to an employee profile.</div>'; admin_footer(); exit; }
$eid = $mine ?: (int)get('employee', post('employee_id'));
$emps = all('SELECT id, name FROM employees WHERE is_active = 1 ORDER BY name');
if (!$eid && $emps) $eid = (int)$emps[0]['id'];
if (is_post()) {
    check_csrf(); $act = post('act');
    if ($act === 'add') {
        $from = post('from'); $to = post('to') ?: $from; $st = post('start') . ':00'; $en = post('end') . ':00'; $days = array_map('intval', (array)($_POST['days'] ?? []));
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $from) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $to) || $to < $from || post('start') === '' || post('end') === '' || $en <= $st) flash('danger', 'Enter a valid date range and start/end time.');
        elseif (strtotime($to) - strtotime($from) > 120 * 86400) flash('danger', 'Please add at most 120 days at a time.');
        else {
            $n = 0;
            for ($t = strtotime($from); $t <= strtotime($to); $t += 86400) {
                $d = date('Y-m-d', $t); if ($days && !in_array((int)date('w', $t), $days, true)) continue;
                if (val('SELECT COUNT(*) FROM shifts WHERE employee_id = ? AND shift_date = ? AND start_time < ? AND end_time > ?', [$eid, $d, $en, $st])) continue;
                insert('shifts', ['employee_id' => $eid, 'shift_date' => $d, 'start_time' => $st, 'end_time' => $en, 'note' => post('note') ?: null]); $n++;
            }
            log_activity("$n shifts added for employee #$eid"); flash('success', "$n shift(s) added.");
        }
    } else {
        $sh = one('SELECT * FROM shifts WHERE id = ? AND employee_id = ?', [(int)post('id'), $eid]);
        if ($sh) {
            $busy = (int)val("SELECT COUNT(*) FROM appointments WHERE employee_id = ? AND appointment_date = ? AND status IN ('Pending','Confirmed') AND start_time >= ? AND end_time <= ?", [$eid, $sh['shift_date'], $sh['start_time'], $sh['end_time']]);
            if ($act === 'toggle') { if ($sh['is_available'] && $busy) flash('danger', "$busy active appointment(s) fall in this shift. Reschedule them first."); else { q('UPDATE shifts SET is_available = ? WHERE id = ?', [$sh['is_available'] ? 0 : 1, $sh['id']]); flash('success', 'Availability updated.'); } }
            elseif ($act === 'delete') { if ($busy) flash('danger', "$busy active appointment(s) fall in this shift. Reschedule them first."); else { q('DELETE FROM shifts WHERE id = ?', [$sh['id']]); flash('success', 'Shift removed.'); } }
        }
    }
    redirect('admin/shifts.php?employee=' . $eid);
}
$from = get('from', date('Y-m-d'));
$shifts = all('SELECT * FROM shifts WHERE employee_id = ? AND shift_date >= ? ORDER BY shift_date, start_time LIMIT 60', [$eid, $from]);
admin_header('Shifts & Availability');
?>
<div class="row g-4"><div class="col-lg-4"><div class="panel"><h5>Add shifts</h5>
  <?php if (!$mine): ?><form method="get" class="mb-3"><label class="form-label">Employee</label><select class="form-select" name="employee" onchange="this.form.submit()"><?php foreach ($emps as $m): ?><option value="<?= $m['id'] ?>" <?= $eid === (int)$m['id'] ? 'selected' : '' ?>><?= e($m['name']) ?></option><?php endforeach; ?></select></form><?php endif; ?>
  <form method="post"><?= csrf_field() ?><input type="hidden" name="act" value="add"><input type="hidden" name="employee_id" value="<?= $eid ?>">
  <div class="row g-2"><div class="col-6"><label class="form-label">From</label><input type="date" class="form-control" name="from" required value="<?= date('Y-m-d') ?>"></div><div class="col-6"><label class="form-label">To</label><input type="date" class="form-control" name="to" value="<?= date('Y-m-d', strtotime('+13 days')) ?>"></div>
  <div class="col-6"><label class="form-label">Start</label><input type="time" class="form-control" name="start" value="10:00" required></div><div class="col-6"><label class="form-label">End</label><input type="time" class="form-control" name="end" value="18:00" required></div>
  <div class="col-12"><label class="form-label">Days</label><div class="d-flex flex-wrap gap-2"><?php foreach (['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'] as $i => $d): ?><label class="form-check"><input class="form-check-input" type="checkbox" name="days[]" value="<?= $i ?>" <?= $i !== 0 ? 'checked' : '' ?>> <?= $d ?></label><?php endforeach; ?></div></div>
  <div class="col-12"><input class="form-control" name="note" placeholder="Note (optional)"></div><div class="col-12"><button class="btn btn-lav w-100">Add shifts</button></div></div></form></div></div>
<div class="col-lg-8"><div class="panel"><h5>Upcoming shifts</h5><div class="table-responsive"><table class="table"><thead><tr><th>Date</th><th>Time</th><th>Status</th><th>Note</th><th class="text-end">Actions</th></tr></thead><tbody>
<?php foreach ($shifts as $s): ?><tr><td><?= e(d_fmt($s['shift_date'])) ?></td><td><?= e(t12($s['start_time'])) ?> - <?= e(t12($s['end_time'])) ?></td><td><?= $s['is_available'] ? '<span class="st st-Completed">Available</span>' : '<span class="st st-Cancelled">Unavailable</span>' ?></td><td><?= e($s['note']) ?></td>
  <td class="text-end text-nowrap"><form method="post" class="d-inline"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $s['id'] ?>"><input type="hidden" name="employee_id" value="<?= $eid ?>"><button name="act" value="toggle" class="btn btn-sm btn-outline-lav"><?= $s['is_available'] ? 'Mark unavailable' : 'Mark available' ?></button>
  <button name="act" value="delete" class="btn btn-sm btn-outline-danger" onclick="return confirm('Remove this shift?')"><i class="bi bi-trash"></i></button></form></td></tr><?php endforeach; ?>
<?php if (!$shifts): ?><tr><td colspan="5" class="text-center text-muted py-4">No upcoming shifts. Add some on the left.</td></tr><?php endif; ?></tbody></table></div></div></div></div>
<?php admin_footer();
