<?php
require_once __DIR__ . '/_layout.php';
$c = one('SELECT c.*, e.name AS stylist_name FROM customers c LEFT JOIN employees e ON e.id = c.preferred_stylist_id WHERE c.id = ?', [(int)get('id')]);
if (!$c) { flash('danger', 'Customer not found.'); redirect('admin/customers.php'); }
$me = role() === 'stylist' ? current_employee_id() : null;
if ($me && !val('SELECT 1 FROM appointments WHERE customer_id = ? AND employee_id = ?', [$c['id'], $me])) require_role('__none__');
$hist = all('SELECT a.*, s.name AS service_name, e.name AS employee_name FROM appointments a JOIN services s ON s.id = a.service_id JOIN employees e ON e.id = a.employee_id WHERE a.customer_id = ?' . ($me ? ' AND a.employee_id = ' . (int)$me : '') . ' ORDER BY a.appointment_date DESC, a.start_time DESC', [$c['id']]);
$spent = (float)val("SELECT COALESCE(SUM(p.amount),0) FROM payments p JOIN invoices i ON i.id = p.invoice_id WHERE i.customer_id = ?", [$c['id']]);
$fav = all("SELECT s.name, COUNT(*) AS n FROM appointments a JOIN services s ON s.id = a.service_id WHERE a.customer_id = ? AND a.status = 'Completed' GROUP BY s.name ORDER BY n DESC LIMIT 3", [$c['id']]);
admin_header('Customer: ' . $c['name']);
?>
<div class="row g-4"><div class="col-lg-4"><div class="panel"><h5><?= e($c['name']) ?></h5>
  <p class="mb-1"><i class="bi bi-telephone me-2 text-lav"></i><?= e($c['phone']) ?></p><p class="mb-1"><i class="bi bi-envelope me-2 text-lav"></i><?= e($c['email'] ?: '-') ?></p><p><i class="bi bi-geo-alt me-2 text-lav"></i><?= e($c['address'] ?: '-') ?></p>
  <hr><p class="mb-1"><strong>Preferred stylist:</strong> <?= e($c['stylist_name'] ?: '-') ?></p><p class="mb-1"><strong>Preferred services:</strong> <?= e($c['preferred_services'] ?: '-') ?></p><p><strong>Preferences:</strong><br><?= nl2br(e($c['preferences'] ?: '-')) ?></p>
  <?php if (!$me): ?><hr><p class="mb-1"><strong>Total paid:</strong> <?= money($spent) ?></p><?php if ($fav): ?><p class="mb-3"><strong>Most booked:</strong> <?= e(implode(', ', array_column($fav, 'name'))) ?></p><?php endif; ?>
  <?php if (in_array(role(), ['admin', 'receptionist'])): ?><a class="btn btn-lav w-100 mb-2" href="appointment_form.php?customer=<?= $c['id'] ?>"><i class="bi bi-calendar-plus me-1"></i>Book appointment</a><?php endif; ?><?php endif; ?>
  <a class="btn btn-outline-lav w-100" href="customers.php">Back to customers</a></div></div>
<div class="col-lg-8"><div class="panel"><h5>Appointment history (<?= count($hist) ?>)</h5><div class="table-responsive"><table class="table"><thead><tr><th>Date</th><th>Service</th><th>Stylist</th><th>Price</th><th>Status</th></tr></thead><tbody>
<?php foreach ($hist as $a): ?><tr><td><?= e(d_fmt($a['appointment_date'])) ?><br><small class="text-muted"><?= e(t12($a['start_time'])) ?></small></td><td><?= e($a['service_name']) ?></td><td><?= e($a['employee_name']) ?></td><td><?= money($a['price']) ?></td><td><?= status_badge($a['status']) ?></td></tr><?php endforeach; if (!$hist): ?><tr><td colspan="5" class="text-center text-muted py-4">No appointments yet.</td></tr><?php endif; ?></tbody></table></div></div></div></div>
<?php admin_footer();
