<?php
require_once __DIR__ . '/_layout.php'; require_once __DIR__ . '/_crud.php';
require_role('admin');
if (is_post() && post('act') === 'adjust') {
    check_csrf();
    $pid = (int)post('product_id'); $qty = (int)post('qty'); $reason = post('reason') ?: 'Manual adjustment';
    $p = one('SELECT quantity FROM products WHERE id = ?', [$pid]);
    if (!$p || $qty === 0) flash('danger', 'Choose a product and a non-zero quantity (use a negative number to remove stock).');
    elseif ($p['quantity'] + $qty < 0) flash('danger', 'Stock cannot go below zero.');
    else { q('UPDATE products SET quantity = quantity + ? WHERE id = ?', [$qty, $pid]); insert('inventory_logs', ['product_id' => $pid, 'change_qty' => $qty, 'reason' => $reason, 'user_id' => user()['id']]); log_activity("Stock adjusted for product #$pid ($qty)"); flash('success', 'Stock updated.'); }
    redirect('admin/products.php');
}
$low = all('SELECT p.name, p.quantity, p.reorder_level FROM products p WHERE p.quantity <= p.reorder_level ORDER BY p.quantity');
$all = all('SELECT id, name FROM products ORDER BY name');
ob_start(); ?>
<?php if ($low): ?><div class="alert alert-warning"><strong><i class="bi bi-exclamation-triangle me-1"></i>Low stock:</strong> <?= e(implode(', ', array_map(fn($l) => "{$l['name']} ({$l['quantity']})", $low))) ?>. <a href="purchase_orders.php">Create purchase order</a></div><?php endif; ?>
<form method="post" class="row g-2 mb-3 p-3 rounded-4 bg-soft align-items-end"><?= csrf_field() ?><input type="hidden" name="act" value="adjust">
  <div class="col-md-4"><label class="form-label small">Quick stock adjustment</label><select class="form-select form-select-sm" name="product_id" required><option value="">Product</option><?php foreach ($all as $a): ?><option value="<?= $a['id'] ?>"><?= e($a['name']) ?></option><?php endforeach; ?></select></div>
  <div class="col-md-2"><input class="form-control form-control-sm" type="number" name="qty" placeholder="+10 / -2" required></div>
  <div class="col-md-4"><input class="form-control form-control-sm" name="reason" placeholder="Reason (e.g. used in service, damaged)"></div>
  <div class="col-md-2"><button class="btn btn-lav btn-sm w-100">Update</button></div></form>
<?php $extra = ob_get_clean();
$sup = array_column(all('SELECT id, name FROM suppliers ORDER BY name'), 'name', 'id');
crud_page([
    'table' => 'products', 'title' => 'Products & Stock', 'singular' => 'product', 'order' => 'p.name', 'search' => ['p.name', 'p.sku'],
    'from' => 'products p LEFT JOIN suppliers sp ON sp.id = p.supplier_id', 'select' => 'p.*, sp.name AS supplier_name', 'extra_html' => $extra,
    'fields' => [
        ['name' => 'name', 'label' => 'Product name', 'required' => true], ['name' => 'sku', 'label' => 'SKU / Code'],
        ['name' => 'supplier_id', 'label' => 'Supplier', 'type' => 'select', 'options' => $sup],
        ['name' => 'quantity', 'label' => 'Quantity in stock', 'type' => 'number', 'required' => true, 'min' => 0, 'col' => 3, 'default' => 0],
        ['name' => 'reorder_level', 'label' => 'Low-stock level', 'type' => 'number', 'required' => true, 'min' => 0, 'col' => 3, 'default' => 5],
        ['name' => 'cost_price', 'label' => 'Cost price', 'type' => 'number', 'min' => 0, 'col' => 3], ['name' => 'sale_price', 'label' => 'Sale price', 'type' => 'number', 'min' => 0, 'col' => 3],
    ],
    'after_save' => function ($id, $d) { if (is_post() && !(int)post('id')) insert('inventory_logs', ['product_id' => $id, 'change_qty' => (int)$d['quantity'], 'reason' => 'Opening stock', 'user_id' => user()['id']]); },
    'list' => ['name' => 'Product', 'sku' => 'SKU', 'supplier_name' => 'Supplier',
        'quantity' => ['Stock', fn($v, $r) => $v <= $r['reorder_level'] ? '<span class="st st-Cancelled">' . (int)$v . ' - LOW</span>' : '<strong>' . (int)$v . '</strong>'],
        'cost_price' => ['Cost', fn($v) => money($v)], 'sale_price' => ['Sale price', fn($v) => $v > 0 ? money($v) : '-']],
]);
