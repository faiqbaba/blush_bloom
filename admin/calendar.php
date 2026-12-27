<?php
require_once __DIR__ . '/_layout.php';
$myEmp = role() === 'stylist' ? current_employee_id() : null;
$view = in_array(get('view'), ['day', 'week', 'month'], true) ? get('view') : 'month';
$date = preg_match('/^\d{4}-\d{2}-\d{2}$/', get('date')) ? get('date') : date('Y-m-d');
$ts = strtotime($date);
if ($view === 'month') { $start = date('Y-m-01', $ts); $end = date('Y-m-t', $ts); $gridStart = strtotime('last sunday', strtotime($start . ' +1 day')); $gridEnd = strtotime('next saturday', strtotime($end . ' -1 day')); $prev = date('Y-m-d', strtotime('-1 month', $ts)); $next = date('Y-m-d', strtotime('+1 month', $ts)); $label = date('F Y', $ts); }
elseif ($view === 'week') { $gridStart = strtotime('last sunday', $ts + 86400); $gridEnd = $gridStart + 6 * 86400; $prev = date('Y-m-d', $ts - 7 * 86400); $next = date('Y-m-d', $ts + 7 * 86400); $label = date('d M', $gridStart) . ' - ' . date('d M Y', $gridEnd); }
else { $gridStart = $gridEnd = $ts; $prev = date('Y-m-d', $ts - 86400); $next = date('Y-m-d', $ts + 86400); $label = date('l, d F Y', $ts); }
$p = [date('Y-m-d', $gridStart), date('Y-m-d', $gridEnd)]; $w = '';
if ($myEmp) { $w = ' AND a.employee_id = ?'; $p[] = $myEmp; }
$ev = []; foreach (all("SELECT a.*, c.name AS customer_name, s.name AS service_name, e.name AS employee_name FROM appointments a JOIN customers c ON c.id = a.customer_id JOIN services s ON s.id = a.service_id JOIN employees e ON e.id = a.employee_id WHERE a.appointment_date BETWEEN ? AND ? $w ORDER BY a.start_time", $p) as $a) $ev[$a['appointment_date']][] = $a;
$shiftsBy = []; $sp = [date('Y-m-d', $gridStart), date('Y-m-d', $gridEnd)]; $sw = ''; if ($myEmp) { $sw = ' AND sh.employee_id = ?'; $sp[] = $myEmp; }
foreach (all("SELECT sh.*, e.name AS employee_name FROM shifts sh JOIN employees e ON e.id = sh.employee_id WHERE sh.shift_date BETWEEN ? AND ? $sw ORDER BY sh.start_time", $sp) as $s) $shiftsBy[$s['shift_date']][] = $s;
$lnk = fn($v, $d) => '?view=' . $v . '&date=' . $d;
$canBook = in_array(role(), ['admin', 'receptionist'], true);
admin_header('Calendar');
?>
<div class="panel"><div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
  <div class="btn-group"><?php foreach (['day' => 'Day', 'week' => 'Week', 'month' => 'Month'] as $k => $l): ?><a class="btn btn-sm <?= $view === $k ? 'btn-lav' : 'btn-outline-lav' ?>" href="<?= $lnk($k, $date) ?>"><?= $l ?></a><?php endforeach; ?></div>
  <div class="d-flex align-items-center gap-2"><a class="btn btn-sm btn-outline-lav" href="<?= $lnk($view, $prev) ?>"><i class="bi bi-chevron-left"></i></a><h5 class="mb-0"><?= e($label) ?></h5><a class="btn btn-sm btn-outline-lav" href="<?= $lnk($view, $next) ?>"><i class="bi bi-chevron-right"></i></a><a class="btn btn-sm btn-outline-lav" href="<?= $lnk($view, date('Y-m-d')) ?>">Today</a></div>
  <div><a class="btn btn-sm btn-outline-secondary" href="<?= e(url('ical.php?token=' . urlencode(setting('ical_token')))) ?>" title="Subscribe in Google Calendar / Outlook / Apple Calendar"><i class="bi bi-calendar-plus me-1"></i>iCal feed</a></div></div>
<?php if ($view === 'day'): $d = date('Y-m-d', $ts); ?>
  <div class="row g-3"><div class="col-lg-8"><h6>Appointments</h6><?php foreach ($ev[$d] ?? [] as $a): ?><div class="d-flex justify-content-between align-items-center border rounded-4 p-3 mb-2"><div><strong><?= e(t12($a['start_time'])) ?> - <?= e(t12($a['end_time'])) ?></strong> &middot; <?= e($a['service_name']) ?><br><small class="text-muted"><?= e($a['customer_name']) ?> with <?= e($a['employee_name']) ?></small></div><div><?= status_badge($a['status']) ?> <?php if ($canBook && in_array($a['status'], ['Pending', 'Confirmed'])): ?><a class="btn btn-sm btn-outline-lav" href="appointment_form.php?id=<?= $a['id'] ?>">Edit</a><?php endif; ?></div></div><?php endforeach; if (empty($ev[$d])): ?><p class="text-muted">No appointments on this day.</p><?php endif; ?>
  <?php if ($canBook): ?><a class="btn btn-lav btn-sm" href="appointment_form.php?date=<?= $d ?>"><i class="bi bi-plus-lg"></i> Book on this day</a><?php endif; ?></div>
  <div class="col-lg-4"><h6>Staff shifts</h6><?php foreach ($shiftsBy[$d] ?? [] as $s): ?><div class="border rounded-4 p-2 mb-2 <?= $s['is_available'] ? '' : 'opacity-50' ?>"><strong><?= e($s['employee_name']) ?></strong><br><small><?= e(t12($s['start_time'])) ?> - <?= e(t12($s['end_time'])) ?> <?= $s['is_available'] ? '' : '(unavailable)' ?></small></div><?php endforeach; if (empty($shiftsBy[$d])): ?><p class="text-muted">No shifts scheduled.</p><?php endif; ?></div></div>
<?php else: ?>
  <div class="cal-grid"><?php foreach (['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'] as $d): ?><div class="cal-head"><?= $d ?></div><?php endforeach;
  for ($t = $gridStart; $t <= $gridEnd; $t += 86400): $d = date('Y-m-d', $t); $other = $view === 'month' && date('m', $t) !== date('m', $ts); ?>
    <div class="cal-cell <?= $other ? 'other' : '' ?> <?= $d === date('Y-m-d') ? 'today' : '' ?>" style="<?= $view === 'week' ? 'min-height:260px' : '' ?>"><a class="d" href="<?= $lnk('day', $d) ?>"><?= date('j', $t) ?></a><?php if (!empty($shiftsBy[$d])): ?><small class="text-muted float-end" title="Staff on shift"><i class="bi bi-person-check"></i> <?= count($shiftsBy[$d]) ?></small><?php endif; ?>
    <?php foreach (array_slice($ev[$d] ?? [], 0, $view === 'week' ? 20 : 3) as $a): ?><a class="cal-ev <?= e($a['status']) ?>" href="<?= $canBook && in_array($a['status'], ['Pending', 'Confirmed']) ? 'appointment_form.php?id=' . $a['id'] : $lnk('day', $d) ?>" title="<?= e($a['customer_name'] . ' - ' . $a['service_name'] . ' (' . $a['employee_name'] . ')') ?>"><?= e(date('g:ia', strtotime($a['start_time']))) ?> <?= e($a['customer_name']) ?></a><?php endforeach;
    if ($view === 'month' && count($ev[$d] ?? []) > 3): ?><a class="small" href="<?= $lnk('day', $d) ?>">+<?= count($ev[$d]) - 3 ?> more</a><?php endif; ?></div>
  <?php endfor; ?></div><?php endif; ?></div>
<?php admin_footer();
