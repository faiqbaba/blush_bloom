<?php
// Blush & Bloom - configuration
// Edit these values to match your XAMPP/MySQL setup.
return [
    'driver'   => getenv('BB_DRIVER') ?: 'mysql',   // 'mysql' (default) or 'sqlite' (testing only)
    'host'     => getenv('BB_DB_HOST') ?: '127.0.0.1',
    'port'     => getenv('BB_DB_PORT') ?: '3306',
    'database' => getenv('BB_DB_NAME') ?: 'blush_bloom',
    'username' => getenv('BB_DB_USER') ?: 'root',
    'password' => getenv('BB_DB_PASS') ?: '',
    'sqlite_path' => getenv('BB_SQLITE') ?: __DIR__ . '/../database/test.sqlite',
    'timezone' => 'Asia/Karachi',
];
