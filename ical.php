<?php
// iCal feed: subscribe from Google Calendar (Other calendars > From URL), Outlook or Apple Calendar.
require_once __DIR__ . '/includes/helpers.php';
$tok = setting('ical_token');
if ($tok === '' || !hash_equals($tok, (string)($_GET['token'] ?? ''))) { http_response_code(403); exit('Forbidden'); }
header('Content-Type: text/calendar; charset=utf-8'); header('Content-Disposition: inline; filename="blush-bloom.ics"');
$esc = fn($s) => str_replace(["\\", ";", ",", "\n"], ["\\\\", "\;", "\\,", "\\n"], (string)$s);
echo "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//Blush and Bloom//Salon//EN\r\nCALSCALE:GREGORIAN\r\nX-WR-CALNAME:Blush & Bloom Appointments\r\n";
foreach (all("SELECT a.*, c.name AS cn, s.name AS sn, e.name AS en FROM appointments a JOIN customers c ON c.id = a.customer_id JOIN services s ON s.id = a.service_id JOIN employees e ON e.id = a.employee_id WHERE a.status <> 'Cancelled' AND a.appointment_date >= ? ORDER BY a.appointment_date", [date('Y-m-d', strtotime('-30 days'))]) as $a) {
    $s = date('Ymd\THis', strtotime($a['appointment_date'] . ' ' . $a['start_time'])); $e = date('Ymd\THis', strtotime($a['appointment_date'] . ' ' . $a['end_time']));
    echo "BEGIN:VEVENT\r\nUID:appt-{$a['id']}@blushbloom\r\nDTSTAMP:" . gmdate('Ymd\THis\Z') . "\r\nDTSTART;TZID=" . $GLOBALS['BB_CONFIG']['timezone'] . ":$s\r\nDTEND;TZID=" . $GLOBALS['BB_CONFIG']['timezone'] . ":$e\r\nSUMMARY:" . $esc($a['sn'] . ' - ' . $a['cn']) . "\r\nDESCRIPTION:" . $esc('Stylist: ' . $a['en'] . '\\nStatus: ' . $a['status']) . "\r\nSTATUS:" . ($a['status'] === 'Confirmed' || $a['status'] === 'Completed' ? 'CONFIRMED' : 'TENTATIVE') . "\r\nEND:VEVENT\r\n";
}
echo "END:VCALENDAR\r\n";
