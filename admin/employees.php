<?php
require_once __DIR__ . '/_layout.php';
require_role('admin');
if (is_post()) {
    check_csrf();
    if (post('act') === 'delete') {
        try { $uid = val('SELECT user_id FROM employees WHERE id = ?', [(int)post('id')]); q('DELETE FROM employees WHERE id = ?', [(int)post('id')]); flash('success', 'Employee deleted.'); }
        catch (PDOException $e) { flash('warning', 'This employee has appointment history and cannot be deleted. Mark them as inactive instead.'); }
        redirect('admin/employees.php');
    }
    $id = (int)post('id'); $name = post('name'); $email = strtolower(post('email')); $pct = post('commission_percent');
    $err = null;
    if ($name === '') $err = 'Name is required.';
    elseif ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) $err = 'Invalid email address.';
    elseif (!is_numeric($pct) || $pct < 0 || $pct > 100) $err = 'Commission must be between 0 and 100.';
    elseif (post('login_password') !== '' && (strlen(post('login_password')) < 8 || $email === '')) $err = 'To create a login, provide an email and a password of at least 8 characters.';
    if ($err) { flash('danger', $err); redirect('admin/employees.php'); }
    $data = ['name' => $name, 'position' => post('position') ?: 'Stylist', 'phone' => post('phone') ?: null, 'email' => $email ?: null, 'address' => post('address') ?: null, 'bio' => post('bio') ?: null,
        'commission_percent' => $pct, 'hire_date' => post('hire_date') ?: null, 'is_active' => isset($_POST['is_active']) ? 1 : 0];
    if ($ph = save_upload('photo')) $data['photo'] = $ph;
    try {
        db()->beginTransaction();
        if ($id) update('employees', $id, $data); else $id = insert('employees', $data);
        q('DELETE FROM employee_services WHERE employee_id = ?', [$id]);
        foreach ((array)($_POST['services'] ?? []) as $sid) q('INSERT INTO employee_services (employee_id, service_id) VALUES (?, ?)', [$id, (int)$sid]);
        if (post('login_password') !== '' && !val('SELECT user_id FROM employees WHERE id = ?', [$id])) {
            $uid = insert('users', ['role_id' => (int)val("SELECT id FROM roles WHERE name='stylist'"), 'name' => $name, 'email' => $email, 'phone' => $data['phone'], 'password_hash' => password_hash(post('login_password'), PASSWORD_DEFAULT)]);
            update('employees', $id, ['user_id' => $uid]);
        }
        db()->commit(); log_activity("Saved employee #$id"); flash('success', 'Employee saved.');
    } catch (PDOException $e) { if (db()->inTransaction()) db()->rollBack(); flash('danger', 'Could not save. The login email may already be in use.'); }
    redirect('admin/employees.php');
}
$emps = all('SELECT e.*, (SELECT COUNT(*) FROM appointments a WHERE a.employee_id = e.id AND a.status = \'Completed\') AS done FROM employees e ORDER BY e.is_active DESC, e.name');
$services = all('SELECT id, name, category FROM services WHERE is_active = 1 ORDER BY category, name');
$map = []; foreach (all('SELECT * FROM employee_services') as $r) $map[$r['employee_id']][] = (int)$r['service_id'];
admin_header('Employees');
?>
<div class="panel"><div class="d-flex justify-content-between mb-3"><p class="text-muted mb-0">Manage staff profiles, services each stylist performs, and commission rates.</p><button class="btn btn-lav" data-bs-toggle="modal" data-bs-target="#empModal" onclick="empEdit(null)"><i class="bi bi-plus-lg me-1"></i>Add employee</button></div>
<div class="table-responsive"><table class="table table-hover"><thead><tr><th>Employee</th><th>Position</th><th>Contact</th><th>Commission</th><th>Services</th><th>Completed</th><th>Status</th><th class="text-end">Actions</th></tr></thead><tbody>
<?php foreach ($emps as $m): $m['service_ids'] = $map[$m['id']] ?? []; ?><tr><td><div class="d-flex align-items-center gap-2"><?php if ($m['photo']): ?><img src="<?= e(str_starts_with($m['photo'], 'http') ? $m['photo'] : url($m['photo'])) ?>" style="width:44px;height:44px;object-fit:cover;border-radius:50%" alt=""><?php endif; ?><div><strong><?= e($m['name']) ?></strong><br><small class="text-muted"><?= $m['user_id'] ? 'Has login' : 'No login' ?></small></div></div></td><td><?= e($m['position']) ?></td><td><?= e($m['phone']) ?><br><small><?= e($m['email']) ?></small></td>
  <td><?= e(rtrim(rtrim($m['commission_percent'], '0'), '.')) ?>%</td><td><?= count($m['service_ids']) ?></td><td><?= (int)$m['done'] ?></td><td><?= $m['is_active'] ? '<span class="st st-Completed">Active</span>' : '<span class="st st-Cancelled">Inactive</span>' ?></td>
  <td class="text-end text-nowrap"><a class="btn btn-sm btn-outline-lav" href="shifts.php?employee=<?= $m['id'] ?>" title="Shifts"><i class="bi bi-clock"></i></a>
  <button class="btn btn-sm btn-outline-lav" data-bs-toggle="modal" data-bs-target="#empModal" onclick='empEdit(<?= e(json_encode($m)) ?>)'><i class="bi bi-pencil"></i></button>
  <form method="post" class="d-inline" data-confirm="Delete this employee?"><?= csrf_field() ?><input type="hidden" name="act" value="delete"><input type="hidden" name="id" value="<?= $m['id'] ?>"><button class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button></form></td></tr><?php endforeach; ?></tbody></table></div></div>

<div class="modal fade" id="empModal" tabindex="-1"><div class="modal-dialog modal-lg modal-dialog-scrollable"><form method="post" enctype="multipart/form-data" class="modal-content" style="border-radius:18px"><?= csrf_field() ?><input type="hidden" name="id" id="e_id">
  <div class="modal-header"><h5 class="modal-title" id="e_title">Employee</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div><div class="modal-body"><div class="row g-3">
  <div class="col-md-6"><label class="form-label">Full name *</label><input class="form-control" name="name" id="e_name" required></div>
  <div class="col-md-6"><label class="form-label">Position</label><input class="form-control" name="position" id="e_position" value="Stylist"></div>
  <div class="col-md-4"><label class="form-label">Phone</label><input class="form-control" name="phone" id="e_phone"></div>
  <div class="col-md-4"><label class="form-label">Email</label><input type="email" class="form-control" name="email" id="e_email"></div>
  <div class="col-md-4"><label class="form-label">Hire date</label><input type="date" class="form-control" name="hire_date" id="e_hire_date"></div>
  <div class="col-md-8"><label class="form-label">Address</label><input class="form-control" name="address" id="e_address"></div>
  <div class="col-md-4"><label class="form-label">Commission % *</label><input type="number" step="0.01" min="0" max="100" class="form-control" name="commission_percent" id="e_commission_percent" value="10" required></div>
  <div class="col-12"><label class="form-label">Bio (shown on website)</label><textarea class="form-control" rows="2" name="bio" id="e_bio"></textarea></div>
  <div class="col-md-6"><label class="form-label">Photo</label><input type="file" class="form-control" name="photo" accept="image/*"></div>
  <div class="col-md-6"><div class="form-check form-switch mt-4"><input class="form-check-input" type="checkbox" name="is_active" id="e_is_active" checked><label class="form-check-label" for="e_is_active">Active employee</label></div></div>
  <div class="col-12"><label class="form-label">Services this employee performs</label><div class="row g-1" style="max-height:180px;overflow:auto"><?php foreach ($services as $s): ?><div class="col-md-6"><div class="form-check"><input class="form-check-input svc" type="checkbox" name="services[]" value="<?= $s['id'] ?>" id="sv<?= $s['id'] ?>"><label class="form-check-label" for="sv<?= $s['id'] ?>"><?= e($s['name']) ?> <small class="text-muted">(<?= e($s['category']) ?>)</small></label></div></div><?php endforeach; ?></div></div>
  <div class="col-12" id="loginBox"><label class="form-label">Create stylist login (optional - needs email)</label><input type="password" class="form-control" name="login_password" placeholder="Password (min 8 characters)" autocomplete="new-password"></div>
  </div></div><div class="modal-footer"><button type="button" class="btn btn-outline-lav" data-bs-dismiss="modal">Cancel</button><button class="btn btn-lav">Save employee</button></div></form></div></div>
<script>
function empEdit(r){document.getElementById('e_id').value=r?r.id:'';document.getElementById('e_title').textContent=r?'Edit employee':'Add employee';
['name','position','phone','email','hire_date','address','commission_percent','bio'].forEach(function(k){document.getElementById('e_'+k).value=r&&r[k]!==null?r[k]:(k==='position'?'Stylist':(k==='commission_percent'?'10':''))});
document.getElementById('e_is_active').checked=r?r.is_active==1:true;document.querySelectorAll('.svc').forEach(function(c){c.checked=r?r.service_ids.indexOf(parseInt(c.value))>-1:false});
document.getElementById('loginBox').style.display=(r&&r.user_id)?'none':''}
</script>
<?php admin_footer();
