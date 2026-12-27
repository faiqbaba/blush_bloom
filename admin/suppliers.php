<?php
require_once __DIR__ . '/_layout.php'; require_once __DIR__ . '/_crud.php';
require_role('admin');
crud_page([
    'table' => 'suppliers', 'title' => 'Suppliers', 'singular' => 'supplier', 'order' => 'name', 'search' => ['name', 'contact_person', 'email', 'phone'],
    'fields' => [
        ['name' => 'name', 'label' => 'Supplier name', 'required' => true], ['name' => 'contact_person', 'label' => 'Contact person'],
        ['name' => 'phone', 'label' => 'Phone'], ['name' => 'email', 'label' => 'Email', 'type' => 'email'], ['name' => 'address', 'label' => 'Address', 'col' => 12],
    ],
    'list' => ['name' => 'Supplier', 'contact_person' => 'Contact', 'phone' => 'Phone', 'email' => 'Email'],
]);
