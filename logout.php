<?php
require_once __DIR__ . '/includes/helpers.php';
$_SESSION = []; session_destroy();
session_start(); flash('success', 'You have been logged out.');
redirect('login.php');
