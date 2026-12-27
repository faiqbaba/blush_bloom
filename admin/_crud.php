<?php
/**
 * Generic CRUD page. $cfg keys:
 *  table, title, singular, fields[], list[] (column => label), search[] (columns), order, roles, before_save(callable &$data,$id), extra_html, can_delete
 * field: name,label,type(text|textarea|number|select|checkbox|email|date|password|file),required,options(array),col,step,default
 */
function crud_page(array $cfg): void {
    $table = $cfg['table']; $fields = $cfg['fields']; $perPage = 15;
    if (is_post()) {
        check_csrf();
        $act = post('act');
        if ($act === 'delete' && ($cfg['can_delete'] ?? true)) {
            try { q("DELETE FROM $table WHERE id = ?", [(int)post('id')]); log_activity("Deleted {$cfg['singular']} #" . (int)post('id')); flash('success', ucfirst($cfg['singular']) . ' deleted.'); }
            catch (PDOException $e) { flash('warning', 'This record is in use elsewhere and cannot be deleted. You can deactivate it instead.'); }
            redirect('admin/' . basename($_SERVER['SCRIPT_NAME']));
        }
        if ($act === 'save') {
            $id = (int)post('id'); $data = []; $err = null;
            foreach ($fields as $f) {
                $n = $f['name']; $t = $f['type'] ?? 'text';
                if ($t === 'file') { $up = save_upload($n); if ($up) $data[$n] = $up; elseif (post($n . '_url') !== '') $data[$n] = post($n . '_url'); continue; }
                if ($t === 'checkbox') { $data[$n] = isset($_POST[$n]) ? 1 : 0; continue; }
                $v = post($n);
                if ($t === 'password') { if ($v !== '') { if (strlen($v) < 8) $err = 'Password must be at least 8 characters.'; else $data[$n] = password_hash($v, PASSWORD_DEFAULT); } elseif (!$id && !empty($f['required'])) $err = 'Password is required.'; continue; }
                if (!empty($f['required']) && $v === '') { $err = $f['label'] . ' is required.'; break; }
                if ($t === 'number' && $v !== '' && !is_numeric($v)) { $err = $f['label'] . ' must be a number.'; break; }
                if ($t === 'number' && $v !== '' && isset($f['min']) && (float)$v < $f['min']) { $err = $f['label'] . ' must be at least ' . $f['min'] . '.'; break; }
                if ($t === 'email' && $v !== '' && !filter_var($v, FILTER_VALIDATE_EMAIL)) { $err = 'Please enter a valid email.'; break; }
                if ($t === 'select' && $v !== '' && !isset($f['options'][$v])) { $err = 'Invalid ' . $f['label'] . '.'; break; }
                $data[$n] = $v === '' ? ($t === 'number' ? 0 : null) : $v;
                if ($t === 'email' && $data[$n]) $data[$n] = strtolower($data[$n]);
            }
            if (!$err && isset($cfg['before_save'])) $err = $cfg['before_save']($data, $id);
            if ($err) { flash('danger', $err); }
            else {
                try {
                    if ($id) { update($table, $id, $data); flash('success', ucfirst($cfg['singular']) . ' updated.'); }
                    else { $id = insert($table, $data); flash('success', ucfirst($cfg['singular']) . ' added.'); }
                    if (isset($cfg['after_save'])) $cfg['after_save']($id, $data);
                    log_activity("Saved {$cfg['singular']} #$id");
                } catch (PDOException $e) { flash('danger', 'Could not save - a record with the same unique value (e.g. email) may already exist.'); }
            }
            redirect('admin/' . basename($_SERVER['SCRIPT_NAME']));
        }
    }
    $s = get('s'); $page = max(1, (int)get('page', 1)); $where = ''; $p = [];
    if ($s !== '' && !empty($cfg['search'])) { $where = ' WHERE ' . implode(' OR ', array_map(fn($c) => "$c LIKE ?", $cfg['search'])); $p = array_fill(0, count($cfg['search']), "%$s%"); }
    $from = $cfg['from'] ?? $table; $sel = $cfg['select'] ?? '*';
    $total = (int)val("SELECT COUNT(*) FROM $from$where", $p);
    $rows = all("SELECT $sel FROM $from$where ORDER BY " . ($cfg['order'] ?? 'id DESC') . " LIMIT $perPage OFFSET " . (($page - 1) * $perPage), $p);
    admin_header($cfg['title']);
    ?>
<div class="panel"><div class="d-flex justify-content-between flex-wrap gap-2 mb-3">
  <form class="d-flex gap-2"><input class="form-control" name="s" placeholder="Search..." value="<?= e($s) ?>"><button class="btn btn-outline-lav"><i class="bi bi-search"></i></button><?php if ($s): ?><a class="btn btn-link" href="?">Clear</a><?php endif; ?></form>
  <button class="btn btn-lav" data-bs-toggle="modal" data-bs-target="#crudModal" onclick="crudEdit(null)"><i class="bi bi-plus-lg me-1"></i>Add <?= e($cfg['singular']) ?></button></div>
  <?= $cfg['extra_html'] ?? '' ?>
  <div class="table-responsive"><table class="table table-hover"><thead><tr><?php foreach ($cfg['list'] as $label): ?><th><?= e(is_array($label) ? $label[0] : $label) ?></th><?php endforeach; ?><th class="text-end">Actions</th></tr></thead><tbody>
  <?php foreach ($rows as $r): ?><tr>
    <?php foreach ($cfg['list'] as $col => $label): $fmt = is_array($label) ? $label[1] : null; $v = $r[$col] ?? ''; ?><td><?= $fmt ? $fmt($v, $r) : e($v) ?></td><?php endforeach; ?>
    <td class="text-end text-nowrap"><button class="btn btn-sm btn-outline-lav" data-bs-toggle="modal" data-bs-target="#crudModal" onclick='crudEdit(<?= e(json_encode($r)) ?>)'><i class="bi bi-pencil"></i></button>
    <?php if ($cfg['can_delete'] ?? true): ?><form method="post" class="d-inline" data-confirm="Delete this <?= e($cfg['singular']) ?>?"><?= csrf_field() ?><input type="hidden" name="act" value="delete"><input type="hidden" name="id" value="<?= (int)$r['id'] ?>"><button class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button></form><?php endif; ?></td></tr><?php endforeach; ?>
  <?php if (!$rows): ?><tr><td colspan="<?= count($cfg['list']) + 1 ?>" class="text-center text-muted py-4">Nothing here yet.</td></tr><?php endif; ?></tbody></table></div>
  <?= pager($total, $perPage, $page, $s !== '' ? 's=' . urlencode($s) . '&' : '') ?></div>

<div class="modal fade" id="crudModal" tabindex="-1"><div class="modal-dialog modal-lg modal-dialog-scrollable"><form method="post" enctype="multipart/form-data" class="modal-content" style="border-radius:18px"><?= csrf_field() ?>
  <input type="hidden" name="act" value="save"><input type="hidden" name="id" id="f_id">
  <div class="modal-header"><h5 class="modal-title" id="crudTitle"></h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
  <div class="modal-body"><div class="row g-3">
  <?php foreach ($fields as $f): $t = $f['type'] ?? 'text'; $col = $f['col'] ?? 6; if (in_array($t, ['textarea', 'file'])) $col = 12; ?>
    <div class="col-md-<?= $col ?>"><?php if ($t === 'checkbox'): ?><div class="form-check form-switch mt-4"><input class="form-check-input" type="checkbox" name="<?= $f['name'] ?>" id="f_<?= $f['name'] ?>" value="1"><label class="form-check-label" for="f_<?= $f['name'] ?>"><?= e($f['label']) ?></label></div>
    <?php else: ?><label class="form-label"><?= e($f['label']) ?><?= !empty($f['required']) ? ' *' : '' ?></label>
      <?php if ($t === 'textarea'): ?><textarea class="form-control" rows="3" name="<?= $f['name'] ?>" id="f_<?= $f['name'] ?>" <?= !empty($f['required']) ? 'required' : '' ?>></textarea>
      <?php elseif ($t === 'select'): ?><select class="form-select" name="<?= $f['name'] ?>" id="f_<?= $f['name'] ?>" <?= !empty($f['required']) ? 'required' : '' ?>><?php if (empty($f['required'])): ?><option value="">-</option><?php endif; foreach ($f['options'] as $k => $o): ?><option value="<?= e($k) ?>"><?= e($o) ?></option><?php endforeach; ?></select>
      <?php elseif ($t === 'file'): ?><input type="file" class="form-control mb-1" name="<?= $f['name'] ?>" accept="image/*"><input class="form-control" name="<?= $f['name'] ?>_url" id="f_<?= $f['name'] ?>_url" placeholder="...or paste an image URL / leave empty to keep current">
      <?php else: ?><input class="form-control" type="<?= $t ?>" name="<?= $f['name'] ?>" id="f_<?= $f['name'] ?>" <?= isset($f['step']) ? 'step="' . $f['step'] . '"' : ($t === 'number' ? 'step="any"' : '') ?> <?= isset($f['min']) ? 'min="' . $f['min'] . '"' : '' ?> <?= !empty($f['required']) && $t !== 'password' ? 'required' : '' ?> <?= $t === 'password' ? 'autocomplete="new-password" placeholder="Leave blank to keep current"' : '' ?>><?php endif; endif; ?></div>
  <?php endforeach; ?></div></div>
  <div class="modal-footer"><button type="button" class="btn btn-outline-lav" data-bs-dismiss="modal">Cancel</button><button class="btn btn-lav">Save</button></div></form></div></div>
<script>
var CRUD_FIELDS=<?= json_encode(array_map(fn($f) => ['name' => $f['name'], 'type' => $f['type'] ?? 'text', 'default' => $f['default'] ?? ''], $fields)) ?>, SING=<?= json_encode($cfg['singular']) ?>;
function crudEdit(r){document.getElementById('crudTitle').textContent=(r?'Edit ':'Add ')+SING;document.getElementById('f_id').value=r?r.id:'';
 CRUD_FIELDS.forEach(function(f){if(f.type==='file'){var u=document.getElementById('f_'+f.name+'_url');if(u)u.value='';return}var el=document.getElementById('f_'+f.name);if(!el)return;
  if(f.type==='checkbox'){el.checked=r?r[f.name]==1:(f.default===1||f.default==='1')}else if(f.type==='password'){el.value=''}else{el.value=r&&r[f.name]!==null?r[f.name]:f.default}})}
</script>
<?php admin_footer(); }
