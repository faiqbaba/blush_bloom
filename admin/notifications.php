<?php
require_once __DIR__ . '/_layout.php';
require_role('admin', 'receptionist');
if (is_post()) { check_csrf(); if (post('act') === 'send_reminders') {
    $tom = date('Y-m-d', strtotime('+1 day')); $n = 0;
    foreach (all("SELECT id FROM appointments WHERE appointment_date = ? AND status IN ('Pending','Confirmed') AND reminder_sent = 0", [$tom]) as $a) { notify_appointment((int)$a['id'], 'reminder'); q('UPDATE appointments SET reminder_sent = 1 WHERE id = ?', [$a['id']]); $n++; }
    flash('success', "Reminders created for $n appointment(s) happening tomorrow."); }
    elseif (post('act') === 'clear' && role() === 'admin') { q("DELETE FROM notifications WHERE channel <> 'contact'"); flash('success', 'Notification log cleared.'); }
    elseif (post('act') === 'read') q('UPDATE notifications SET is_read = 1 WHERE id = ?', [(int)post('id')]);
    redirect('admin/notifications.php'); }
$tab = get('tab', 'log'); $rows = $tab === 'inbox' ? all("SELECT * FROM notifications WHERE channel = 'contact' ORDER BY id DESC LIMIT 100") : all("SELECT * FROM notifications WHERE channel <> 'contact' ORDER BY id DESC LIMIT 100");
admin_header('Notifications'); ?>
<div class="panel"><div class="d-flex justify-content-between flex-wrap gap-2 mb-3"><ul class="nav nav-pills"><li class="nav-item"><a class="nav-link <?= $tab === 'log' ? 'active' : '' ?>" style="<?= $tab === 'log' ? 'background:var(--lav-dark)' : 'color:var(--lav-dark)' ?>" href="?tab=log">Email / SMS log</a></li><li class="nav-item"><a class="nav-link <?= $tab === 'inbox' ? 'active' : '' ?>" style="<?= $tab === 'inbox' ? 'background:var(--lav-dark)' : 'color:var(--lav-dark)' ?>" href="?tab=inbox">Contact inbox (<?= (int)val("SELECT COUNT(*) FROM notifications WHERE channel='contact' AND is_read=0") ?> new)</a></li></ul>
<form method="post" class="d-flex gap-2"><?= csrf_field() ?><button name="act" value="send_reminders" class="btn btn-lav btn-sm"><i class="bi bi-bell me-1"></i>Send reminders for tomorrow</button><?php if (role() === 'admin'): ?><button name="act" value="clear" class="btn btn-outline-danger btn-sm" onclick="return confirm('Clear the log?')">Clear log</button><?php endif; ?></form></div>
<p class="small text-muted">Email is sent through PHP mail() when "Email sending" is enabled in Settings; otherwise messages are recorded here as <em>queued</em>. SMS needs a gateway - see README.</p>
<div class="table-responsive"><table class="table table-sm"><thead><tr><th>When</th><th>Channel</th><th>To</th><th>Subject / Message</th><th>Status</th></tr></thead><tbody><?php foreach ($rows as $n): ?><tr class="<?= $tab === 'inbox' && !$n['is_read'] ? 'fw-bold' : '' ?>"><td class="text-nowrap"><?= e(date('d M H:i', strtotime($n['created_at']))) ?></td><td><?= e($n['channel']) ?></td><td><?= e($n['recipient']) ?></td><td><?= e($n['subject']) ?><br><small class="text-muted fw-normal"><?= nl2br(e(mb_substr($n['message'], 0, 300))) ?></small></td>
<td><?php if ($tab === 'inbox' && !$n['is_read']): ?><form method="post"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $n['id'] ?>"><button name="act" value="read" class="btn btn-sm btn-outline-lav">Mark read</button></form><?php else: ?><?= status_badge($tab === 'inbox' ? 'Completed' : $n['status']) ?><?php endif; ?></td></tr><?php endforeach; if (!$rows): ?><tr><td colspan="5" class="text-center text-muted py-4">Nothing here.</td></tr><?php endif; ?></tbody></table></div></div>
<?php admin_footer();
