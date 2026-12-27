<?php
require_once __DIR__ . '/includes/layout.php';
require_role('customer');
$cid = current_customer_id();
if (is_post()) {
    check_csrf();
    $a = one('SELECT * FROM appointments WHERE id = ? AND customer_id = ?', [(int)post('id'), $cid]);
    if ($a && in_array($a['status'], ['Pending', 'Confirmed'], true) && $a['appointment_date'] . ' ' . $a['start_time'] > date('Y-m-d H:i:s')) { set_appointment_status((int)$a['id'], 'Cancelled'); flash('success', 'Your appointment has been cancelled.'); }
    else flash('danger', 'This appointment can no longer be cancelled online. Please call the salon.');
    redirect('account.php');
}
$now = date('Y-m-d H:i:s');
$list = all('SELECT a.*, s.name AS service_name, e.name AS employee_name FROM appointments a JOIN services s ON s.id = a.service_id JOIN employees e ON e.id = a.employee_id WHERE a.customer_id = ? ORDER BY a.appointment_date DESC, a.start_time DESC', [$cid]);
$cust = one('SELECT * FROM customers WHERE id = ?', [$cid]);
public_header('My Account', 'login.php', 'Hello, ' . explode(' ', user()['name'])[0], 'My Appointments');
?>
<section class="section"><div class="container"><div class="row g-4">
  <div class="col-lg-4"><div class="panel"><h5>My details</h5><p class="mb-1"><strong><?= e($cust['name'] ?? '') ?></strong></p><p class="mb-1 text-muted"><i class="bi bi-telephone me-1"></i><?= e($cust['phone'] ?? '') ?></p><p class="text-muted"><i class="bi bi-envelope me-1"></i><?= e($cust['email'] ?? '') ?></p><a href="<?= e(url('book.php')) ?>" class="btn btn-lav w-100">Book new appointment</a></div></div>
  <div class="col-lg-8"><div class="panel"><div class="table-responsive"><table class="table"><thead><tr><th>Date &amp; time</th><th>Service</th><th>Stylist</th><th>Status</th><th></th></tr></thead><tbody>
    <?php foreach ($list as $a): $future = $a['appointment_date'] . ' ' . $a['start_time'] > $now && in_array($a['status'], ['Pending', 'Confirmed'], true); ?>
    <tr><td><?= e(d_fmt($a['appointment_date'])) ?><br><small class="text-muted"><?= e(t12($a['start_time'])) ?></small></td><td><?= e($a['service_name']) ?></td><td><?= e($a['employee_name']) ?></td><td><span class="st st-<?= e($a['status']) ?>"><?= e($a['status']) ?></span><?php if ((float)$a['advance_amount'] > 0): ?><br><small class="text-muted">Advance <?= e(money($a['advance_amount'])) ?>: <?= e($a['advance_status'] === 'Pending' ? 'awaiting verification' : strtolower($a['advance_status'])) ?></small><?php endif; ?></td>
      <td class="text-end text-nowrap"><?php if ($future): ?><a class="btn btn-outline-lav btn-sm" href="<?= e(url('reschedule.php?id=' . $a['id'])) ?>">Reschedule</a>
        <form method="post" class="d-inline" data-confirm="Cancel this appointment?"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $a['id'] ?>"><button class="btn btn-sm btn-outline-danger">Cancel</button></form><?php endif; ?></td></tr>
    <?php endforeach; if (!$list): ?><tr><td colspan="5" class="text-center text-muted py-4">No appointments yet.</td></tr><?php endif; ?></tbody></table></div></div></div>
</div></div></section>
<?php public_footer();
