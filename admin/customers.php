<?php
require_once __DIR__ . '/_layout.php'; require_once __DIR__ . '/_crud.php';
if (role() === 'stylist') {
    $me = current_employee_id(); $s = get('s');
    $rows = $me ? all('SELECT c.*, COUNT(a.id) AS visits, MAX(a.appointment_date) AS last_visit FROM customers c JOIN appointments a ON a.customer_id = c.id WHERE a.employee_id = ? AND (c.name LIKE ? OR c.phone LIKE ?) GROUP BY c.id ORDER BY c.name', [$me, "%$s%", "%$s%"]) : [];
    admin_header('My Customers'); ?>
<div class="panel"><form class="d-flex gap-2 mb-3"><input class="form-control" name="s" placeholder="Search..." value="<?= e($s) ?>"><button class="btn btn-outline-lav"><i class="bi bi-search"></i></button></form>
<div class="table-responsive"><table class="table table-hover"><thead><tr><th>Customer</th><th>Phone</th><th>Preferences</th><th>Visits</th><th>Last visit</th><th></th></tr></thead><tbody>
<?php foreach ($rows as $c): ?><tr><td><strong><?= e($c['name']) ?></strong></td><td><?= e($c['phone']) ?></td><td class="small"><?= e($c['preferences']) ?></td><td><?= (int)$c['visits'] ?></td><td><?= e($c['last_visit']) ?></td><td><a class="btn btn-sm btn-outline-lav" href="customer_view.php?id=<?= $c['id'] ?>">View</a></td></tr><?php endforeach; if (!$rows): ?><tr><td colspan="6" class="text-center text-muted py-4">No customers assigned yet.</td></tr><?php endif; ?></tbody></table></div></div>
<?php admin_footer(); exit; }
$stylists = array_column(all('SELECT id, name FROM employees WHERE is_active = 1 ORDER BY name'), 'name', 'id');
crud_page([
    'table' => 'customers', 'title' => 'Customers', 'singular' => 'customer', 'order' => 'c.id DESC', 'search' => ['c.name', 'c.phone', 'c.email'],
    'from' => 'customers c LEFT JOIN employees e ON e.id = c.preferred_stylist_id', 'select' => 'c.*, e.name AS stylist_name, (SELECT COUNT(*) FROM appointments a WHERE a.customer_id = c.id) AS visits',
    'fields' => [
        ['name' => 'name', 'label' => 'Full name', 'required' => true], ['name' => 'phone', 'label' => 'Phone', 'required' => true],
        ['name' => 'email', 'label' => 'Email', 'type' => 'email'], ['name' => 'address', 'label' => 'Address'],
        ['name' => 'preferred_stylist_id', 'label' => 'Preferred stylist', 'type' => 'select', 'options' => $stylists], ['name' => 'preferred_services', 'label' => 'Preferred services'],
        ['name' => 'preferences', 'label' => 'Preferences / notes (allergies, likes, style)', 'type' => 'textarea'],
    ],
    'before_save' => function (&$d, $id) { if (!preg_match('/^[0-9+\-\s()]{7,20}$/', (string)$d['phone'])) return 'Please enter a valid phone number.'; return null; },
    'list' => ['name' => ['Customer', fn($v, $r) => '<a href="customer_view.php?id=' . (int)$r['id'] . '"><strong>' . e($v) . '</strong></a>'], 'phone' => 'Phone', 'email' => 'Email', 'stylist_name' => 'Preferred stylist', 'visits' => 'Visits',
        'created_at' => ['Joined', fn($v) => e(date('d M Y', strtotime($v)))]],
]);
