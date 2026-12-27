<?php
require_once __DIR__ . '/../includes/helpers.php';
header('Content-Type: application/json');
$action = get('action');
if ($action === 'stylists') {
    echo json_encode(all('SELECT e.id, e.name, e.position FROM employees e JOIN employee_services es ON es.employee_id = e.id WHERE es.service_id = ? AND e.is_active = 1 ORDER BY e.name', [(int)get('service_id')]));
} elseif ($action === 'slots') {
    $svc = one('SELECT duration_minutes FROM services WHERE id = ?', [(int)get('service_id')]);
    $date = get('date');
    if (!$svc || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $date)) { echo '[]'; exit; }
    $out = array_map(fn($s) => ['value' => $s, 'label' => t12($s)], available_slots((int)get('employee_id'), $date, (int)$svc['duration_minutes'], (int)get('exclude')));
    echo json_encode($out);
} else { echo '[]'; }
