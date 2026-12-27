<?php
require_once __DIR__ . '/_layout.php'; require_once __DIR__ . '/_crud.php';
require_role('admin');
$roles = array_column(all('SELECT id, label FROM roles ORDER BY id'), 'label', 'id');
crud_page([
    'table' => 'users', 'title' => 'User Accounts', 'singular' => 'user', 'order' => 'u.id', 'search' => ['u.name', 'u.email'],
    'from' => 'users u JOIN roles r ON r.id = u.role_id', 'select' => 'u.*, r.label AS role_label',
    'fields' => [
        ['name' => 'name', 'label' => 'Full name', 'required' => true], ['name' => 'email', 'label' => 'Email (login)', 'type' => 'email', 'required' => true],
        ['name' => 'phone', 'label' => 'Phone'], ['name' => 'role_id', 'label' => 'Role', 'type' => 'select', 'options' => $roles, 'required' => true],
        ['name' => 'password_hash', 'label' => 'Password', 'type' => 'password', 'required' => true], ['name' => 'is_active', 'label' => 'Account active', 'type' => 'checkbox', 'default' => 1],
    ],
    'before_save' => function (&$d, $id) { if ($id === (int)user()['id'] && isset($d['is_active']) && !$d['is_active']) return 'You cannot deactivate your own account.'; if ($id === (int)user()['id'] && (int)$d['role_id'] !== (int)val('SELECT id FROM roles WHERE name = ?', [role()])) return 'You cannot change your own role.'; return null; },
    'can_delete' => true,
    'list' => ['name' => 'Name', 'email' => 'Email', 'role_label' => ['Role', fn($v) => '<span class="badge-soft">' . e($v) . '</span>'], 'last_login' => ['Last login', fn($v) => $v ? e(date('d M Y H:i', strtotime($v))) : '-'], 'is_active' => ['Status', fn($v) => $v ? '<span class="st st-Completed">Active</span>' : '<span class="st st-Cancelled">Disabled</span>']],
]);
