<?php
require_once __DIR__ . '/_layout.php'; require_once __DIR__ . '/_crud.php';
require_role('admin');
crud_page([
    'table' => 'services', 'title' => 'Services', 'singular' => 'service', 'order' => 'category, name', 'search' => ['name', 'category', 'description'],
    'fields' => [
        ['name' => 'name', 'label' => 'Service name', 'required' => true],
        ['name' => 'category', 'label' => 'Category (Hair, Makeup, Skin, Nails, Body...)', 'required' => true, 'default' => 'Hair'],
        ['name' => 'price', 'label' => 'Price', 'type' => 'number', 'required' => true, 'min' => 0, 'col' => 4],
        ['name' => 'duration_minutes', 'label' => 'Duration (minutes)', 'type' => 'number', 'required' => true, 'min' => 5, 'col' => 4, 'default' => 60],
        ['name' => 'description', 'label' => 'Description', 'type' => 'textarea'],
        ['name' => 'image', 'label' => 'Photo', 'type' => 'file'],
        ['name' => 'is_featured', 'label' => 'Show on homepage', 'type' => 'checkbox', 'col' => 4],
        ['name' => 'is_active', 'label' => 'Active (bookable)', 'type' => 'checkbox', 'default' => 1, 'col' => 4],
    ],
    'list' => ['image' => ['', fn($v) => $v ? '<img src="' . e(str_starts_with($v, 'http') ? $v : url($v)) . '" style="width:60px;height:42px;object-fit:cover;border-radius:8px" alt="">' : ''], 'name' => 'Service', 'category' => 'Category', 'price' => ['Price', fn($v) => money($v)], 'duration_minutes' => ['Duration', fn($v) => (int)$v . ' min'],
        'is_featured' => ['Featured', fn($v) => $v ? '<span class="badge-soft">Yes</span>' : '-'], 'is_active' => ['Status', fn($v) => $v ? '<span class="st st-Completed">Active</span>' : '<span class="st st-Cancelled">Inactive</span>']],
]);
