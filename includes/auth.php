<?php
require_once __DIR__ . '/helpers.php';
ensure_schema();

function user(): ?array { return $_SESSION['user'] ?? null; }
function role(): string { return $_SESSION['user']['role'] ?? 'guest'; }
function logged_in(): bool { return isset($_SESSION['user']); }
function is_staff(): bool { return in_array(role(), ['admin', 'receptionist', 'stylist'], true); }

function attempt_login(string $email, string $password): ?string {
    $_SESSION['login_fail'] = array_filter($_SESSION['login_fail'] ?? [], fn($t) => $t > time() - 300);
    if (count($_SESSION['login_fail']) >= 5) return 'Too many failed attempts. Please wait 5 minutes and try again.';
    $u = one('SELECT u.*, r.name AS role FROM users u JOIN roles r ON r.id = u.role_id WHERE u.email = ?', [strtolower($email)]);
    if (!$u || !$u['is_active'] || !password_verify($password, $u['password_hash'])) {
        $_SESSION['login_fail'][] = time();
        return 'Invalid email or password.';
    }
    session_regenerate_id(true);
    unset($_SESSION['login_fail']);
    $_SESSION['user'] = ['id' => (int)$u['id'], 'name' => $u['name'], 'email' => $u['email'], 'role' => $u['role']];
    q('UPDATE users SET last_login = ? WHERE id = ?', [date('Y-m-d H:i:s'), $u['id']]);
    log_activity($u['name'] . ' logged in');
    return null;
}
function home_for_role(): string { return is_staff() ? 'admin/index.php' : 'account.php'; }

function require_login(): void {
    if (!logged_in()) { flash('warning', 'Please log in to continue.'); redirect('login.php'); }
}
function require_role(string ...$roles): void {
    require_login();
    if (!in_array(role(), $roles, true)) { http_response_code(403); die('<h2 style="font-family:sans-serif;color:#6B4C9A;text-align:center;margin-top:15vh">403 - You do not have permission to view this page.<br><a href="' . e(url('/')) . '">Back to home</a></h2>'); }
}
function current_employee_id(): ?int {
    static $id = false;
    if ($id === false) $id = user() ? (val('SELECT id FROM employees WHERE user_id = ?', [user()['id']]) ?: null) : null;
    return $id ? (int)$id : null;
}
function current_customer_id(): ?int {
    $c = user() ? val('SELECT id FROM customers WHERE user_id = ?', [user()['id']]) : null;
    return $c ? (int)$c : null;
}
