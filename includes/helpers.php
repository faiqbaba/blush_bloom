<?php
require_once __DIR__ . '/db.php';
if (session_status() === PHP_SESSION_NONE) {
    session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax']);
    session_start();
}
// Base URL (works in XAMPP sub-folders and on the PHP built-in server)
$__root = realpath($_SERVER['DOCUMENT_ROOT'] ?? '') ?: '';
$__app  = realpath(__DIR__ . '/..');
define('BASE', rtrim(str_replace('\\', '/', substr($__app, strlen($__root))), '/'));

function e($v): string { return htmlspecialchars((string)($v ?? ''), ENT_QUOTES, 'UTF-8'); }
function url(string $p = ''): string { return BASE . '/' . ltrim($p, '/'); }
function redirect(string $p): never { header('Location: ' . (str_starts_with($p, 'http') ? $p : url($p))); exit; }
function setting(string $k, string $d = ''): string {
    static $cache = null;
    if ($cache === null) { $cache = []; foreach (all('SELECT skey, svalue FROM settings') as $r) $cache[$r['skey']] = $r['svalue']; }
    return $cache[$k] ?? $d;
}
function set_setting(string $k, string $v): void {
    if (val('SELECT 1 FROM settings WHERE skey = ?', [$k])) q('UPDATE settings SET svalue = ? WHERE skey = ?', [$v, $k]);
    else q('INSERT INTO settings (skey, svalue) VALUES (?, ?)', [$k, $v]);
}
function money($n): string { return setting('currency', 'Rs.') . ' ' . number_format((float)$n, 0); }
function money2($n): string { return setting('currency', 'Rs.') . ' ' . number_format((float)$n, 2); }
function hm(string $t): string { return substr($t, 0, 5); }
function t12(string $t): string { return date('g:i A', strtotime($t)); }
function d_fmt(string $d): string { return date('D, d M Y', strtotime($d)); }

// Flash messages
function flash(string $type, string $msg): void { $_SESSION['flash'][] = [$type, $msg]; }
function flashes(): string {
    $h = '';
    foreach ($_SESSION['flash'] ?? [] as [$t, $m]) $h .= '<div class="alert alert-' . e($t) . ' alert-dismissible fade show" role="alert">' . e($m) . '<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>';
    unset($_SESSION['flash']);
    return $h;
}
// CSRF
function csrf(): string { return $_SESSION['csrf'] ??= bin2hex(random_bytes(32)); }
function csrf_field(): string { return '<input type="hidden" name="_csrf" value="' . e(csrf()) . '">'; }
function check_csrf(): void {
    if (!hash_equals($_SESSION['csrf'] ?? '', $_POST['_csrf'] ?? '')) { http_response_code(419); die('Security token expired. Please go back, refresh the page and try again.'); }
}
function is_post(): bool { return ($_SERVER['REQUEST_METHOD'] ?? '') === 'POST'; }
function post(string $k, $d = ''): string { return trim((string)($_POST[$k] ?? $d)); }
function get(string $k, $d = ''): string { return trim((string)($_GET[$k] ?? $d)); }

function log_activity(string $action): void {
    q('INSERT INTO activity_log (user_id, action) VALUES (?, ?)', [$_SESSION['user']['id'] ?? null, $action]);
}

// ---------- Notifications (email / SMS integration hook) ----------
function notify(?int $customerId, string $recipient, string $channel, string $subject, string $message): void {
    $status = 'queued';
    if ($channel === 'email' && setting('smtp_enabled') === '1' && filter_var($recipient, FILTER_VALIDATE_EMAIL)) {
        require_once __DIR__ . '/mailer.php';
        $status = send_mail($recipient, $subject, $message) ? 'sent' : 'failed';
        if ($status === 'failed') $message .= "\n\n[Mailer error: " . mail_error() . ']';
    } elseif ($channel === 'sms' && setting('sms_enabled') === '1') {
        // Plug your SMS gateway API call here (Twilio, local gateway, etc.). Marked as sent once your call succeeds.
        $status = 'queued';
    }
    insert('notifications', ['customer_id' => $customerId, 'channel' => $channel, 'recipient' => $recipient, 'subject' => $subject, 'message' => $message, 'status' => $status]);
}
function notify_appointment(int $apptId, string $kind): void {
    $a = appointment_full($apptId); if (!$a) return;
    $when = d_fmt($a['appointment_date']) . ' at ' . t12($a['start_time']);
    $subj = ['booked' => 'Booking received', 'confirmed' => 'Appointment confirmed', 'cancelled' => 'Appointment cancelled', 'rescheduled' => 'Appointment rescheduled', 'reminder' => 'Appointment reminder', 'advance_rejected' => 'Advance payment could not be verified'][$kind] ?? 'Appointment update';
    $adv = '';
    if ((float)($a['advance_amount'] ?? 0) > 0) {
        $advSt = ['Pending' => 'received, awaiting verification', 'Verified' => 'verified - thank you', 'Rejected' => 'could not be verified, please contact the salon'][$a['advance_status'] ?? ''] ?? '';
        $adv = "\nAdvance payment: " . money2($a['advance_amount']) . ($advSt ? " ($advSt)" : '') . '. Balance to pay at the salon: ' . money2(max(0, $a['price'] - $a['advance_amount'])) . '.';
    }
    $msg = "Dear {$a['customer_name']},\n{$subj}: {$a['service_name']} with {$a['employee_name']} on {$when}.\nStatus: {$a['status']}.{$adv}\n\n" . setting('salon_name') . "\n" . setting('phone');
    if ($a['customer_email']) notify((int)$a['customer_id'], $a['customer_email'], 'email', "$subj - " . setting('salon_name'), $msg);
    if ($a['customer_phone']) notify((int)$a['customer_id'], $a['customer_phone'], 'sms', $subj, $msg);
}

// ---------- Appointments ----------
function appointment_full(int $id): ?array {
    return one('SELECT a.*, c.name AS customer_name, c.phone AS customer_phone, c.email AS customer_email,
        e.name AS employee_name, s.name AS service_name, s.duration_minutes
        FROM appointments a JOIN customers c ON c.id = a.customer_id JOIN employees e ON e.id = a.employee_id JOIN services s ON s.id = a.service_id WHERE a.id = ?', [$id]);
}
function add_minutes(string $time, int $min): string { $t = strtotime("1970-01-01 " . hm($time)) + $min * 60; return date('H:i', $t) . ':00'; }
function has_conflict(int $emp, string $date, string $start, string $end, int $exclude = 0): bool {
    return (bool) val("SELECT COUNT(*) FROM appointments WHERE employee_id = ? AND appointment_date = ? AND status <> 'Cancelled'
        AND id <> ? AND start_time < ? AND end_time > ?", [$emp, $date, $exclude, $end, $start]);
}
function within_shift(int $emp, string $date, string $start, string $end): bool {
    return (bool) val("SELECT COUNT(*) FROM shifts WHERE employee_id = ? AND shift_date = ? AND is_available = 1 AND start_time <= ? AND end_time >= ?", [$emp, $date, $start, $end]);
}
/** Returns free start times (HH:MM) for an employee on a date for a service of $duration minutes. */
function available_slots(int $emp, string $date, int $duration, int $exclude = 0): array {
    $step = max(15, (int) setting('slot_minutes', '30'));
    $slots = [];
    $shifts = all('SELECT start_time, end_time FROM shifts WHERE employee_id = ? AND shift_date = ? AND is_available = 1', [$emp, $date]);
    $busy = all("SELECT start_time, end_time FROM appointments WHERE employee_id = ? AND appointment_date = ? AND status <> 'Cancelled' AND id <> ?", [$emp, $date, $exclude]);
    $now = date('Y-m-d H:i');
    foreach ($shifts as $sh) {
        $t = strtotime("1970-01-01 " . hm($sh['start_time'])); $end = strtotime("1970-01-01 " . hm($sh['end_time']));
        for (; $t + $duration * 60 <= $end; $t += $step * 60) {
            $s = date('H:i', $t); $e = date('H:i', $t + $duration * 60);
            if ($date . ' ' . $s <= $now) continue;
            $ok = true;
            foreach ($busy as $b) if (hm($b['start_time']) < $e && hm($b['end_time']) > $s) { $ok = false; break; }
            if ($ok) $slots[] = $s;
        }
    }
    return array_values(array_unique($slots));
}
/** Create an appointment safely (inside a transaction, re-checking conflicts). Returns [id|null, error|null]. */
function create_appointment(array $d): array {
    $svc = one('SELECT * FROM services WHERE id = ? AND is_active = 1', [$d['service_id']]);
    if (!$svc) return [null, 'Please choose a valid service.'];
    if (!val('SELECT 1 FROM employee_services WHERE employee_id = ? AND service_id = ?', [$d['employee_id'], $d['service_id']])) return [null, 'The selected stylist does not perform this service.'];
    $start = hm($d['start_time']) . ':00'; $end = add_minutes($start, (int)$svc['duration_minutes']);
    if ($d['date'] . ' ' . $start < date('Y-m-d H:i:s') && empty($d['allow_past'])) return [null, 'Please choose a future date and time.'];
    if (!within_shift((int)$d['employee_id'], $d['date'], $start, $end)) return [null, 'The stylist is not available at that time.'];
    $pdo = db(); $pdo->beginTransaction();
    try {
        if (has_conflict((int)$d['employee_id'], $d['date'], $start, $end)) { $pdo->rollBack(); return [null, 'Sorry, that time slot has just been taken. Please pick another.']; }
        $id = insert('appointments', ['customer_id' => $d['customer_id'], 'employee_id' => $d['employee_id'], 'service_id' => $d['service_id'],
            'appointment_date' => $d['date'], 'start_time' => $start, 'end_time' => $end, 'status' => $d['status'] ?? 'Pending',
            'notes' => $d['notes'] ?? null, 'price' => $svc['price'], 'created_by' => $_SESSION['user']['id'] ?? null]
            + (isset($d['advance_amount']) ? ['advance_amount' => $d['advance_amount'], 'advance_method' => $d['advance_method'] ?? null, 'advance_reference' => $d['advance_reference'] ?? null,
               'advance_proof' => $d['advance_proof'] ?? null, 'advance_status' => $d['advance_status'] ?? 'Pending'] : []));
        $pdo->commit();
        return [$id, null];
    } catch (Throwable $e) { if ($pdo->inTransaction()) $pdo->rollBack(); return [null, 'Could not save the appointment. Please try again.']; }
}

// ---------- Invoices & commissions ----------
function ensure_invoice(int $apptId): int {
    if ($id = val('SELECT id FROM invoices WHERE appointment_id = ?', [$apptId])) return (int)$id;
    $a = appointment_full($apptId);
    $tax = round($a['price'] * (float)setting('tax_percent', '0') / 100, 2);
    $id = insert('invoices', ['invoice_number' => 'TMP', 'appointment_id' => $apptId, 'customer_id' => $a['customer_id'], 'subtotal' => $a['price'], 'discount' => 0, 'tax' => $tax, 'total' => $a['price'] + $tax, 'status' => 'Pending']);
    q('UPDATE invoices SET invoice_number = ? WHERE id = ?', [sprintf('INV-%05d', $id), $id]);
    return $id;
}
function invoice_paid(int $invId): float { return (float) val('SELECT COALESCE(SUM(amount),0) FROM payments WHERE invoice_id = ?', [$invId]); }
function refresh_invoice_status(int $invId): void {
    $inv = one('SELECT total FROM invoices WHERE id = ?', [$invId]);
    $paid = invoice_paid($invId);
    $st = $paid <= 0 ? 'Pending' : ($paid + 0.001 >= (float)$inv['total'] ? 'Paid' : 'Partial');
    q('UPDATE invoices SET status = ? WHERE id = ?', [$st, $invId]);
}
function record_commission(int $apptId): void {
    if (val('SELECT 1 FROM commissions WHERE appointment_id = ?', [$apptId])) return;
    $a = one('SELECT a.employee_id, a.price, e.commission_percent FROM appointments a JOIN employees e ON e.id = a.employee_id WHERE a.id = ?', [$apptId]);
    if (!$a) return;
    insert('commissions', ['employee_id' => $a['employee_id'], 'appointment_id' => $apptId, 'service_amount' => $a['price'], 'percent' => $a['commission_percent'], 'amount' => round($a['price'] * $a['commission_percent'] / 100, 2)]);
}
function set_appointment_status(int $id, string $status): void {
    if (!in_array($status, ['Pending', 'Confirmed', 'Completed', 'Cancelled'], true)) return;
    q('UPDATE appointments SET status = ? WHERE id = ?', [$status, $id]);
    if ($status === 'Completed') { ensure_invoice($id); record_commission($id); }
    if ($status === 'Cancelled') q('DELETE FROM commissions WHERE appointment_id = ?', [$id]);
    if ($status === 'Confirmed') notify_appointment($id, 'confirmed');
    if ($status === 'Cancelled') notify_appointment($id, 'cancelled');
    log_activity("Appointment #$id marked $status");
}

// ---------- Advance payment ----------
function advance_enabled(): bool { return setting('advance_enabled', '1') === '1' && advance_percent() > 0; }
function advance_percent(): float { return max(0, min(100, (float)setting('advance_percent', '30'))); }
function advance_amount_for($price): float { return round((float)$price * advance_percent() / 100, 2); }
function advance_methods(): array { return array_values(array_filter(array_map('trim', explode(',', setting('advance_methods', 'Easypaisa,JazzCash,Bank Transfer'))))); }

/** Adds the advance-payment columns / settings to an existing database automatically (runs once, only if missing). */
function ensure_schema(): void {
    static $done = false; if ($done) return; $done = true;
    try { db()->query('SELECT advance_amount, advance_method, advance_reference, advance_proof, advance_status, advance_payment_id FROM appointments LIMIT 1')->closeCursor(); }
    catch (Throwable $e) {
        foreach (['advance_amount DECIMAL(10,2) NOT NULL DEFAULT 0', 'advance_method VARCHAR(40) NULL', 'advance_reference VARCHAR(100) NULL', 'advance_proof VARCHAR(255) NULL',
                  "advance_status VARCHAR(20) NOT NULL DEFAULT 'None'", 'advance_payment_id INT NULL'] as $col) {
            try { db()->exec('ALTER TABLE appointments ADD COLUMN ' . $col); } catch (Throwable $e2) { /* column already there */ }
        }
    }
    $defaults = ['advance_enabled' => '1', 'advance_percent' => '30', 'advance_methods' => 'Easypaisa,JazzCash,Bank Transfer',
        'advance_accounts' => "Easypaisa: 0300-1234567 (Blush & Bloom)\nJazzCash: 0300-1234567 (Blush & Bloom)\nBank: Meezan Bank - A/C 0123456789 - Title: Blush & Bloom Salon",
        'smtp_host' => '', 'smtp_port' => '587', 'smtp_secure' => 'tls', 'smtp_user' => '', 'smtp_pass' => '', 'mail_from_name' => ''];
    foreach ($defaults as $k => $v) if (val('SELECT 1 FROM settings WHERE skey = ?', [$k]) === null) q('INSERT INTO settings (skey, svalue) VALUES (?, ?)', [$k, $v]);
}

// ---------- Images / art ----------
// Resolves an image path: if the .svg is gone, uses the real photo (jpg/jpeg/webp/png) with the same name.
function art_url(string $path): string {
    if (str_ends_with($path, '.svg') && !is_file(__DIR__ . '/../' . $path))
        foreach (['jpg', 'jpeg', 'webp', 'png'] as $x) { $alt = substr($path, 0, -4) . '.' . $x; if (is_file(__DIR__ . '/../' . $alt)) { $path = $alt; break; } }
    return url($path);
}
function img_or_art(?string $path, string $label = '', string $class = ''): string {
    // Real photo override: if g5.svg is requested and g5.jpg / .jpeg / .webp / .png exists next to it, that photo is used instead.
    if ($path && !str_starts_with($path, 'http') && str_ends_with($path, '.svg'))
        foreach (['jpg', 'jpeg', 'webp', 'png'] as $x) { $alt = substr($path, 0, -4) . '.' . $x; if (is_file(__DIR__ . '/../' . $alt)) { $path = $alt; break; } }
    if ($path) return '<img class="' . e($class) . '" src="' . e(str_starts_with($path, 'http') ? $path : url($path)) . '" alt="' . e($label) . '" loading="lazy">';
    $h = abs(crc32($label)) % 4;
    return '<div class="art art-' . $h . ' ' . e($class) . '" role="img" aria-label="' . e($label) . '"><span>' . e(mb_substr($label, 0, 1)) . '</span></div>';
}
function save_upload(string $field, string $sub = 'uploads'): ?string {
    if (empty($_FILES[$field]['name']) || $_FILES[$field]['error'] !== UPLOAD_ERR_OK) return null;
    if ($_FILES[$field]['size'] > 4 * 1024 * 1024) { flash('warning', 'Image too large (max 4 MB).'); return null; }
    $info = @getimagesize($_FILES[$field]['tmp_name']);
    $ext = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'][$info['mime'] ?? ''] ?? null;
    if (!$ext) { flash('warning', 'Only JPG, PNG or WEBP images are allowed.'); return null; }
    $dir = __DIR__ . '/../' . $sub; if (!is_dir($dir)) mkdir($dir, 0755, true);
    $name = bin2hex(random_bytes(10)) . '.' . $ext;
    move_uploaded_file($_FILES[$field]['tmp_name'], "$dir/$name");
    return "$sub/$name";
}
