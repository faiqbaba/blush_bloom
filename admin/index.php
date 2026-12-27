<?php
require_once __DIR__ . '/_layout.php';
$today = date('Y-m-d'); $monthStart = date('Y-m-01') . ' 00:00:00';
if (role() === 'stylist') {
    $me = current_employee_id();
    if (!$me) { admin_header('Dashboard'); echo '<div class="alert alert-warning">Your account is not linked to an employee profile yet. Please ask the admin to link it.</div>'; admin_footer(); exit; }
    $emp = one('SELECT * FROM employees WHERE id = ?', [$me]);
    $todayN = (int)val("SELECT COUNT(*) FROM appointments WHERE employee_id = ? AND appointment_date = ? AND status <> 'Cancelled'", [$me, $today]);
    $upN = (int)val("SELECT COUNT(*) FROM appointments WHERE employee_id = ? AND appointment_date > ? AND status IN ('Pending','Confirmed')", [$me, $today]);
    $doneM = (int)val("SELECT COUNT(*) FROM appointments WHERE employee_id = ? AND status = 'Completed' AND appointment_date >= ?", [$me, date('Y-m-01')]);
    $comm = (float)val('SELECT COALESCE(SUM(amount),0) FROM commissions WHERE employee_id = ? AND created_at >= ?', [$me, $monthStart]);
    $unpaid = (float)val("SELECT COALESCE(SUM(amount),0) FROM commissions WHERE employee_id = ? AND status = 'Unpaid'", [$me]);
    $list = all("SELECT a.*, c.name AS customer_name, c.preferences, s.name AS service_name FROM appointments a JOIN customers c ON c.id = a.customer_id JOIN services s ON s.id = a.service_id WHERE a.employee_id = ? AND a.appointment_date >= ? AND a.status IN ('Pending','Confirmed') ORDER BY a.appointment_date, a.start_time LIMIT 12", [$me, $today]);
    admin_header('My Dashboard'); ?>
<div class="row g-3 mb-4">
<?php foreach ([['bi-calendar-day', 'ico-1', $todayN, "Today's appointments"], ['bi-calendar-week', 'ico-5', $upN, 'Upcoming appointments'], ['bi-check2-circle', 'ico-3', $doneM, 'Completed this month'], ['bi-cash-coin', 'ico-4', money($comm), 'Commission this month']] as $s): ?>
<div class="col-6 col-xl-3"><div class="stat"><span class="ico <?= $s[1] ?>"><i class="bi <?= $s[0] ?>"></i></span><div><div class="num"><?= $s[2] ?></div><div class="lbl"><?= $s[3] ?></div></div></div></div><?php endforeach; ?></div>
<div class="panel"><h5>My upcoming schedule <small class="text-muted">- unpaid commission: <?= money($unpaid) ?></small></h5><div class="table-responsive"><table class="table"><thead><tr><th>Date</th><th>Time</th><th>Customer</th><th>Service</th><th>Notes</th><th>Status</th></tr></thead><tbody>
<?php foreach ($list as $a): ?><tr><td><?= e(d_fmt($a['appointment_date'])) ?></td><td><?= e(t12($a['start_time'])) ?></td><td><?= e($a['customer_name']) ?></td><td><?= e($a['service_name']) ?></td><td class="small text-muted"><?= e($a['preferences']) ?></td><td><?= status_badge($a['status']) ?></td></tr><?php endforeach; if (!$list): ?><tr><td colspan="6" class="text-center text-muted py-4">No upcoming appointments.</td></tr><?php endif; ?></tbody></table></div>
<a class="btn btn-lav btn-sm" href="appointments.php">All my appointments</a> <a class="btn btn-outline-lav btn-sm" href="shifts.php">Manage my shifts</a></div>
<?php admin_footer(); exit; }


if (role() === 'receptionist') {
    $customers = (int)val('SELECT COUNT(*) FROM customers');
    $todayN = (int)val("SELECT COUNT(*) FROM appointments WHERE appointment_date = ? AND status <> 'Cancelled'", [$today]);
    $pending = (int)val("SELECT COUNT(*) FROM appointments WHERE status = 'Pending'");
    $confirmed = (int)val("SELECT COUNT(*) FROM appointments WHERE appointment_date = ? AND status = 'Confirmed'", [$today]);
    $todayRevenue = (float)val('SELECT COALESCE(SUM(amount),0) FROM payments WHERE paid_at >= ? AND paid_at < ?', [$today . ' 00:00:00', date('Y-m-d', strtotime($today . ' +1 day')) . ' 00:00:00']);
    $todayList = all("SELECT a.*, c.name AS customer_name, c.phone AS customer_phone, s.name AS service_name, e.name AS employee_name FROM appointments a JOIN customers c ON c.id = a.customer_id JOIN services s ON s.id = a.service_id JOIN employees e ON e.id = a.employee_id WHERE a.appointment_date = ? ORDER BY a.start_time", [$today]);
    admin_header('Reception Dashboard'); ?>
<div class="row g-3 mb-4">
<?php foreach ([['bi-calendar-day','ico-1',$todayN,"Today's bookings"],['bi-hourglass-split','ico-4',$pending,'Pending requests'],['bi-calendar-check','ico-5',$confirmed,'Confirmed today'],['bi-cash-stack','ico-3',money($todayRevenue),"Today's payments"],['bi-people','ico-2',$customers,'Registered customers']] as $st): ?>
<div class="col-6 col-xl-3"><div class="stat"><span class="ico <?= $st[1] ?>"><i class="bi <?= $st[0] ?>"></i></span><div><div class="num"><?= $st[2] ?></div><div class="lbl"><?= $st[3] ?></div></div></div></div><?php endforeach; ?></div>
<div class="panel mb-4"><h5>Reception Quick Actions</h5>
<a class="btn btn-lav btn-sm me-2 mb-2" href="appointment_form.php"><i class="bi bi-plus-circle"></i> New appointment</a>
<a class="btn btn-outline-lav btn-sm me-2 mb-2" href="appointments.php">Manage appointments</a>
<a class="btn btn-outline-lav btn-sm me-2 mb-2" href="customers.php">Customers</a>
<a class="btn btn-outline-lav btn-sm mb-2" href="payments.php">Invoices &amp; payments</a></div>
<div class="panel"><div class="d-flex justify-content-between align-items-center"><h5>Today's Reception Schedule</h5><a href="calendar.php" class="small">Open calendar</a></div><div class="table-responsive"><table class="table"><thead><tr><th>Time</th><th>Customer</th><th>Phone</th><th>Service</th><th>Stylist</th><th>Status</th><th>Action</th></tr></thead><tbody>
<?php foreach ($todayList as $a): ?><tr><td><?= e(t12($a['start_time'])) ?></td><td><?= e($a['customer_name']) ?></td><td><?= e($a['customer_phone'] ?? '') ?></td><td><?= e($a['service_name']) ?></td><td><?= e($a['employee_name']) ?></td><td><?= status_badge($a['status']) ?></td><td><a class="btn btn-sm btn-outline-lav" href="appointments.php">View</a></td></tr><?php endforeach; if (!$todayList): ?><tr><td colspan="7" class="text-center text-muted py-4">No appointments scheduled today.</td></tr><?php endif; ?></tbody></table></div></div>
<?php admin_footer(); exit; }

$customers = (int)val('SELECT COUNT(*) FROM customers'); $employees = (int)val('SELECT COUNT(*) FROM employees WHERE is_active = 1');
$todayN = (int)val("SELECT COUNT(*) FROM appointments WHERE appointment_date = ? AND status <> 'Cancelled'", [$today]);
$revenue = (float)val('SELECT COALESCE(SUM(amount),0) FROM payments WHERE paid_at >= ?', [$monthStart]);
$pending = (int)val("SELECT COUNT(*) FROM appointments WHERE status = 'Pending'"); $completed = (int)val("SELECT COUNT(*) FROM appointments WHERE status = 'Completed'");
$low = all('SELECT name, quantity, reorder_level FROM products WHERE quantity <= reorder_level ORDER BY quantity LIMIT 6'); $lowN = (int)val('SELECT COUNT(*) FROM products WHERE quantity <= reorder_level');
$days = []; for ($i = 13; $i >= 0; $i--) $days[date('Y-m-d', strtotime("-$i days"))] = 0;
foreach (all('SELECT SUBSTR(paid_at,1,10) AS d, SUM(amount) AS t FROM payments WHERE paid_at >= ? GROUP BY SUBSTR(paid_at,1,10)', [array_key_first($days) . ' 00:00:00']) as $r) if (isset($days[$r['d']])) $days[$r['d']] = (float)$r['t'];
$status = array_column(all('SELECT status, COUNT(*) AS n FROM appointments GROUP BY status'), 'n', 'status');
$todayList = all("SELECT a.*, c.name AS customer_name, s.name AS service_name, e.name AS employee_name FROM appointments a JOIN customers c ON c.id = a.customer_id JOIN services s ON s.id = a.service_id JOIN employees e ON e.id = a.employee_id WHERE a.appointment_date = ? ORDER BY a.start_time", [$today]);
$acts = all('SELECT a.*, u.name AS user_name FROM activity_log a LEFT JOIN users u ON u.id = a.user_id ORDER BY a.id DESC LIMIT 8');
admin_header('Dashboard'); ?>
<div class="row g-3 mb-4">
<?php foreach ([['bi-people', 'ico-1', $customers, 'Total customers'], ['bi-person-badge', 'ico-2', $employees, 'Total employees'], ['bi-calendar-day', 'ico-5', $todayN, "Today's appointments"], ['bi-cash-stack', 'ico-3', money($revenue), 'Monthly revenue'], ['bi-hourglass-split', 'ico-4', $pending, 'Pending bookings'], ['bi-check2-all', 'ico-3', $completed, 'Completed appointments'], ['bi-exclamation-triangle', 'ico-6', $lowN, 'Low-stock alerts'], ['bi-receipt', 'ico-1', money((float)val("SELECT COALESCE(SUM(i.total),0) - COALESCE((SELECT SUM(amount) FROM payments),0) FROM invoices i")), 'Pending payments']] as $s): ?>
<div class="col-6 col-xl-3"><div class="stat"><span class="ico <?= $s[1] ?>"><i class="bi <?= $s[0] ?>"></i></span><div><div class="num"><?= $s[2] ?></div><div class="lbl"><?= $s[3] ?></div></div></div></div><?php endforeach; ?></div>
<div class="row g-4 mb-4"><div class="col-lg-8"><div class="panel"><h5>Sales - last 14 days</h5><canvas id="salesChart" height="110"></canvas></div></div>
<div class="col-lg-4"><div class="panel"><h5>Appointments by status</h5><canvas id="statusChart" height="220"></canvas></div></div></div>
<div class="row g-4"><div class="col-lg-6"><div class="panel"><div class="d-flex justify-content-between"><h5>Today's schedule</h5><a href="appointments.php?date=<?= $today ?>" class="small">View all</a></div>
<?php foreach ($todayList as $a): ?><div class="d-flex justify-content-between border-bottom py-2"><div><strong><?= e(t12($a['start_time'])) ?></strong> &middot; <?= e($a['customer_name']) ?><br><small class="text-muted"><?= e($a['service_name']) ?> - <?= e($a['employee_name']) ?></small></div><div><?= status_badge($a['status']) ?></div></div><?php endforeach; if (!$todayList): ?><p class="text-muted mb-0">No appointments today.</p><?php endif; ?></div></div>
<div class="col-lg-3"><div class="panel h-100"><h5>Low stock</h5><?php foreach ($low as $l): ?><div class="d-flex justify-content-between small py-1 border-bottom"><span><?= e($l['name']) ?></span><span class="st st-Cancelled"><?= (int)$l['quantity'] ?> left</span></div><?php endforeach; if (!$low): ?><p class="text-muted mb-0">All stocked up.</p><?php else: ?><a class="btn btn-sm btn-outline-lav mt-3" href="purchase_orders.php">Order stock</a><?php endif; ?></div></div>
<div class="col-lg-3"><div class="panel h-100"><h5>Recent activity</h5><ul class="list-unstyled activity mb-0"><?php foreach ($acts as $a): ?><li><?= e($a['action']) ?><br><small class="text-muted"><?= e(date('d M H:i', strtotime($a['created_at']))) ?></small></li><?php endforeach; ?></ul></div></div></div>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
<script>
var css=getComputedStyle(document.documentElement);
new Chart(document.getElementById('salesChart'),{type:'line',data:{labels:<?= json_encode(array_map(fn($d) => date('d M', strtotime($d)), array_keys($days))) ?>,datasets:[{label:'Revenue',data:<?= json_encode(array_values($days)) ?>,borderColor:'#7B5BAE',backgroundColor:'rgba(185,160,220,.25)',fill:true,tension:.35,pointRadius:3}]},options:{plugins:{legend:{display:false}},scales:{y:{beginAtZero:true,grid:{color:'#EFE9F7'}},x:{grid:{display:false}}}}});
new Chart(document.getElementById('statusChart'),{type:'doughnut',data:{labels:<?= json_encode(array_keys($status)) ?>,datasets:[{data:<?= json_encode(array_values($status)) ?>,backgroundColor:<?= json_encode(array_map(fn($s) => ['Pending' => '#F2C46B', 'Confirmed' => '#8EB8E6', 'Completed' => '#7B5BAE', 'Cancelled' => '#E7A0B8'][$s] ?? '#ccc', array_keys($status))) ?>,borderWidth:0}]},options:{cutout:'62%',plugins:{legend:{position:'bottom'}}}});
</script>
<?php admin_footer();
