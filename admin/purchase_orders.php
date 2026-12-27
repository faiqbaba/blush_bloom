<?php
require_once __DIR__ . '/_layout.php';
require_role('admin');
if (is_post()) {
    check_csrf(); $act = post('act');
    if ($act === 'create') {
        $sup = (int)post('supplier_id'); $items = [];
        foreach ((array)($_POST['qty'] ?? []) as $pid => $qty) { $qty = (int)$qty; if ($qty > 0) $items[(int)$pid] = $qty; }
        if (!$sup || !$items) flash('danger', 'Choose a supplier and enter a quantity for at least one product.');
        else {
            db()->beginTransaction(); $total = 0;
            $po = insert('purchase_orders', ['supplier_id' => $sup, 'po_number' => 'TMP' . bin2hex(random_bytes(4)), 'status' => 'Ordered', 'total' => 0, 'created_by' => user()['id']]);
            foreach ($items as $pid => $qty) { $pr = one('SELECT cost_price FROM products WHERE id = ?', [$pid]); if (!$pr) continue; insert('purchase_order_items', ['purchase_order_id' => $po, 'product_id' => $pid, 'quantity' => $qty, 'unit_cost' => $pr['cost_price']]); $total += $qty * $pr['cost_price']; }
            q('UPDATE purchase_orders SET po_number = ?, total = ? WHERE id = ?', [sprintf('PO-%05d', $po), $total, $po]); db()->commit();
            log_activity("Purchase order PO-" . sprintf('%05d', $po) . " created"); flash('success', 'Purchase order created.'); redirect('admin/purchase_orders.php?view=' . $po);
        }
    } elseif ($act === 'receive') {
        $po = one("SELECT * FROM purchase_orders WHERE id = ? AND status = 'Ordered'", [(int)post('id')]);
        if ($po) { db()->beginTransaction(); foreach (all('SELECT * FROM purchase_order_items WHERE purchase_order_id = ?', [$po['id']]) as $it) { q('UPDATE products SET quantity = quantity + ? WHERE id = ?', [$it['quantity'], $it['product_id']]); insert('inventory_logs', ['product_id' => $it['product_id'], 'change_qty' => $it['quantity'], 'reason' => 'Received ' . $po['po_number'], 'user_id' => user()['id']]); }
            q("UPDATE purchase_orders SET status = 'Received', received_at = ? WHERE id = ?", [date('Y-m-d H:i:s'), $po['id']]); db()->commit(); flash('success', 'Stock received and inventory updated.'); }
    } elseif ($act === 'cancel') { q("UPDATE purchase_orders SET status = 'Cancelled' WHERE id = ? AND status = 'Ordered'", [(int)post('id')]); flash('success', 'Purchase order cancelled.'); }
    redirect('admin/purchase_orders.php' . (post('id') ? '?view=' . (int)post('id') : ''));
}
if ($vid = (int)get('view')) {
    $po = one('SELECT po.*, s.name AS supplier_name, s.email AS supplier_email, s.phone AS supplier_phone, s.address AS supplier_address FROM purchase_orders po JOIN suppliers s ON s.id = po.supplier_id WHERE po.id = ?', [$vid]);
    if (!$po) redirect('admin/purchase_orders.php');
    $items = all('SELECT i.*, p.name, p.sku FROM purchase_order_items i JOIN products p ON p.id = i.product_id WHERE i.purchase_order_id = ?', [$vid]);
    admin_header('Purchase Order ' . $po['po_number']); ?>
<div class="panel" style="max-width:820px"><div class="d-flex justify-content-between"><div><h4><?= e($po['po_number']) ?></h4><small class="text-muted"><?= e(date('d M Y', strtotime($po['created_at']))) ?></small></div><div><?= status_badge($po['status']) ?></div></div><hr>
<p><strong>Supplier:</strong> <?= e($po['supplier_name']) ?><br><small class="text-muted"><?= e($po['supplier_phone']) ?> &middot; <?= e($po['supplier_email']) ?><br><?= e($po['supplier_address']) ?></small></p>
<table class="table"><thead><tr><th>Product</th><th>SKU</th><th>Qty</th><th>Unit cost</th><th class="text-end">Line total</th></tr></thead><tbody><?php foreach ($items as $i): ?><tr><td><?= e($i['name']) ?></td><td><?= e($i['sku']) ?></td><td><?= (int)$i['quantity'] ?></td><td><?= money2($i['unit_cost']) ?></td><td class="text-end"><?= money2($i['quantity'] * $i['unit_cost']) ?></td></tr><?php endforeach; ?><tr class="fw-bold"><td colspan="4" class="text-end">Total</td><td class="text-end"><?= money2($po['total']) ?></td></tr></tbody></table>
<div class="d-flex gap-2 no-print"><button class="btn btn-outline-lav" onclick="window.print()"><i class="bi bi-printer me-1"></i>Print</button>
<?php if ($po['status'] === 'Ordered'): ?><form method="post"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $vid ?>"><button name="act" value="receive" class="btn btn-lav">Mark received (add to stock)</button> <button name="act" value="cancel" class="btn btn-outline-danger" onclick="return confirm('Cancel this order?')">Cancel order</button></form><?php endif; ?><a class="btn btn-link" href="purchase_orders.php">Back</a></div></div>
<?php admin_footer(); exit; }
$suppliers = all('SELECT id, name FROM suppliers ORDER BY name'); $products = all('SELECT p.*, s.name AS supplier_name FROM products p LEFT JOIN suppliers s ON s.id = p.supplier_id ORDER BY (p.quantity <= p.reorder_level) DESC, p.name');
$orders = all('SELECT po.*, s.name AS supplier_name FROM purchase_orders po JOIN suppliers s ON s.id = po.supplier_id ORDER BY po.id DESC LIMIT 30');
admin_header('Purchase Orders'); ?>
<div class="row g-4"><div class="col-lg-7"><div class="panel"><h5>New purchase order</h5><p class="small text-muted">Low-stock items are listed first with a suggested quantity. Costs come from each product's cost price.</p>
<form method="post"><?= csrf_field() ?><input type="hidden" name="act" value="create"><div class="mb-3"><label class="form-label">Supplier *</label><select class="form-select" name="supplier_id" required><option value="">Select supplier</option><?php foreach ($suppliers as $s): ?><option value="<?= $s['id'] ?>"><?= e($s['name']) ?></option><?php endforeach; ?></select></div>
<div class="table-responsive"><table class="table table-sm"><thead><tr><th>Product</th><th>Supplier</th><th>Stock</th><th>Cost</th><th style="width:110px">Order qty</th></tr></thead><tbody>
<?php foreach ($products as $p): $low = $p['quantity'] <= $p['reorder_level']; ?><tr class="<?= $low ? 'table-warning' : '' ?>"><td><?= e($p['name']) ?></td><td class="small"><?= e($p['supplier_name']) ?></td><td><?= (int)$p['quantity'] ?><?= $low ? ' <span class="st st-Cancelled">low</span>' : '' ?></td><td><?= money($p['cost_price']) ?></td><td><input type="number" min="0" class="form-control form-control-sm" name="qty[<?= $p['id'] ?>]" value="<?= $low ? max(1, $p['reorder_level'] * 2 - $p['quantity']) : 0 ?>"></td></tr><?php endforeach; ?></tbody></table></div>
<button class="btn btn-lav">Generate purchase order</button></form></div></div>
<div class="col-lg-5"><div class="panel"><h5>Recent orders</h5><table class="table table-sm"><thead><tr><th>PO</th><th>Supplier</th><th>Total</th><th>Status</th></tr></thead><tbody><?php foreach ($orders as $o): ?><tr><td><a href="?view=<?= $o['id'] ?>"><?= e($o['po_number']) ?></a></td><td><?= e($o['supplier_name']) ?></td><td><?= money($o['total']) ?></td><td><?= status_badge($o['status']) ?></td></tr><?php endforeach; if (!$orders): ?><tr><td colspan="4" class="text-muted text-center">No orders yet.</td></tr><?php endif; ?></tbody></table></div></div></div>
<?php admin_footer();
