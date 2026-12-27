<?php
require_once __DIR__ . '/_layout.php';
require_role('admin', 'receptionist');
if ($ap = (int)get('appointment')) { $a = one("SELECT id, status FROM appointments WHERE id = ?", [$ap]); if ($a && $a['status'] === 'Completed') redirect('admin/payments.php?invoice=' . ensure_invoice($ap)); flash('warning', 'An invoice can be created once the appointment is completed.'); redirect('admin/payments.php'); }
if (is_post()) {
    check_csrf(); $inv = one('SELECT * FROM invoices WHERE id = ?', [(int)post('invoice_id')]);
    if (!$inv) { flash('danger', 'Invoice not found.'); redirect('admin/payments.php'); }
    $act = post('act');
    if ($act === 'pay') {
        $amt = (float)post('amount'); $due = round($inv['total'] - invoice_paid((int)$inv['id']), 2); $methods = array_map('trim', explode(',', setting('payment_methods', 'Cash')));
        if ($amt <= 0) flash('danger', 'Enter a payment amount greater than zero.');
        elseif ($amt > $due + 0.001) flash('danger', 'Amount exceeds the balance due (' . money2($due) . ').');
        elseif (!in_array(post('method'), $methods, true)) flash('danger', 'Invalid payment method.');
        else { $pid = insert('payments', ['invoice_id' => $inv['id'], 'amount' => $amt, 'method' => post('method'), 'reference' => post('reference') ?: null, 'received_by' => user()['id']]); refresh_invoice_status((int)$inv['id']); log_activity("Payment of $amt recorded on {$inv['invoice_number']}"); flash('success', 'Payment recorded.'); redirect('admin/receipt.php?payment=' . $pid); }
    } elseif ($act === 'discount' && role() === 'admin') {
        $disc = max(0, min((float)post('discount'), (float)$inv['subtotal']));
        $tax = round(($inv['subtotal'] - $disc) * (float)setting('tax_percent', '0') / 100, 2);
        q('UPDATE invoices SET discount = ?, tax = ?, total = ? WHERE id = ?', [$disc, $tax, $inv['subtotal'] - $disc + $tax, $inv['id']]); refresh_invoice_status((int)$inv['id']); flash('success', 'Discount applied.');
    }
    redirect('admin/payments.php?invoice=' . $inv['id']);
}
if ($iid = (int)get('invoice')) {
    $inv = one('SELECT i.*, c.name AS customer_name, c.phone AS customer_phone, a.appointment_date, s.name AS service_name, e.name AS employee_name FROM invoices i JOIN customers c ON c.id = i.customer_id JOIN appointments a ON a.id = i.appointment_id JOIN services s ON s.id = a.service_id JOIN employees e ON e.id = a.employee_id WHERE i.id = ?', [$iid]);
    if (!$inv) { flash('danger', 'Invoice not found.'); redirect('admin/payments.php'); }
    $pays = all('SELECT * FROM payments WHERE invoice_id = ? ORDER BY id', [$iid]); $paid = invoice_paid($iid); $due = max(0, $inv['total'] - $paid); $methods = array_map('trim', explode(',', setting('payment_methods', 'Cash')));
    admin_header('Invoice ' . $inv['invoice_number']); ?>
<div class="row g-4"><div class="col-lg-7"><div class="panel"><div class="d-flex justify-content-between"><div><h5 class="mb-0"><?= e($inv['invoice_number']) ?></h5><small class="text-muted"><?= e(date('d M Y', strtotime($inv['created_at']))) ?></small></div><div><?= status_badge($inv['status']) ?> <a class="btn btn-sm btn-outline-lav" target="_blank" href="receipt.php?invoice=<?= $iid ?>"><i class="bi bi-printer"></i> Print invoice</a></div></div><hr>
  <p class="mb-1"><strong><?= e($inv['customer_name']) ?></strong> &middot; <?= e($inv['customer_phone']) ?></p><p class="text-muted"><?= e($inv['service_name']) ?> with <?= e($inv['employee_name']) ?> on <?= e(d_fmt($inv['appointment_date'])) ?></p>
  <table class="table table-sm w-auto ms-auto"><tr><td>Subtotal</td><td class="text-end"><?= money2($inv['subtotal']) ?></td></tr><tr><td>Discount</td><td class="text-end">- <?= money2($inv['discount']) ?></td></tr><tr><td>Tax</td><td class="text-end"><?= money2($inv['tax']) ?></td></tr><tr class="fw-bold"><td>Total</td><td class="text-end"><?= money2($inv['total']) ?></td></tr><tr><td>Paid</td><td class="text-end text-success"><?= money2($paid) ?></td></tr><tr class="fw-bold"><td>Balance due</td><td class="text-end text-danger"><?= money2($due) ?></td></tr></table>
  <h6 class="mt-3">Payment history</h6><table class="table table-sm"><thead><tr><th>Date</th><th>Method</th><th>Reference</th><th class="text-end">Amount</th><th></th></tr></thead><tbody><?php foreach ($pays as $p): ?><tr><td><?= e(date('d M Y H:i', strtotime($p['paid_at']))) ?></td><td><?= e($p['method']) ?></td><td><?= e($p['reference']) ?></td><td class="text-end"><?= money2($p['amount']) ?></td><td><a target="_blank" href="receipt.php?payment=<?= $p['id'] ?>">Receipt</a></td></tr><?php endforeach; if (!$pays): ?><tr><td colspan="5" class="text-muted">No payments yet.</td></tr><?php endif; ?></tbody></table></div></div>
<div class="col-lg-5"><?php if ($due > 0): ?><div class="panel mb-3"><h5>Record payment</h5><form method="post"><?= csrf_field() ?><input type="hidden" name="invoice_id" value="<?= $iid ?>"><input type="hidden" name="act" value="pay">
  <div class="mb-2"><label class="form-label">Amount</label><input type="number" step="0.01" min="0.01" max="<?= $due ?>" class="form-control" name="amount" value="<?= $due ?>" required></div>
  <div class="mb-2"><label class="form-label">Method</label><select class="form-select" name="method"><?php foreach ($methods as $m): ?><option><?= e($m) ?></option><?php endforeach; ?></select></div>
  <div class="mb-3"><label class="form-label">Reference (optional)</label><input class="form-control" name="reference" placeholder="Transaction / receipt no."></div><button class="btn btn-lav w-100">Save payment &amp; print receipt</button></form></div>
  <?php if (role() === 'admin' && !$pays): ?><div class="panel"><h6>Apply discount</h6><form method="post" class="d-flex gap-2"><?= csrf_field() ?><input type="hidden" name="invoice_id" value="<?= $iid ?>"><input type="hidden" name="act" value="discount"><input type="number" step="0.01" min="0" class="form-control" name="discount" value="<?= $inv['discount'] ?>"><button class="btn btn-outline-lav">Apply</button></form></div><?php endif; ?>
  <?php else: ?><div class="alert alert-success">This invoice is fully paid. Thank you!</div><?php endif; ?><a href="payments.php" class="btn btn-link">&larr; All invoices</a></div></div>
<?php admin_footer(); exit; }
$st = get('status'); $s = get('s'); $page = max(1, (int)get('page', 1)); $per = 15; $w = ['1=1']; $p = [];
if (in_array($st, ['Pending', 'Partial', 'Paid'], true)) { $w[] = 'i.status = ?'; $p[] = $st; }
if ($s !== '') { $w[] = '(c.name LIKE ? OR i.invoice_number LIKE ?)'; array_push($p, "%$s%", "%$s%"); }
$from = 'FROM invoices i JOIN customers c ON c.id = i.customer_id WHERE ' . implode(' AND ', $w);
$total = (int)val("SELECT COUNT(*) $from", $p);
$rows = all("SELECT i.*, c.name AS customer_name, (SELECT COALESCE(SUM(amount),0) FROM payments WHERE invoice_id = i.id) AS paid $from ORDER BY i.id DESC LIMIT $per OFFSET " . (($page - 1) * $per), $p);
$tot = one("SELECT COALESCE(SUM(total),0) AS t FROM invoices"); $collected = (float)val('SELECT COALESCE(SUM(amount),0) FROM payments');
$pending = (float)$tot['t'] - $collected;
$need = all("SELECT a.id, a.appointment_date, c.name AS customer_name, s.name AS service_name FROM appointments a JOIN customers c ON c.id = a.customer_id JOIN services s ON s.id = a.service_id WHERE a.status = 'Completed' AND NOT EXISTS (SELECT 1 FROM invoices i WHERE i.appointment_id = a.id) ORDER BY a.appointment_date DESC LIMIT 10");
admin_header('Invoices & Payments'); ?>
<div class="row g-3 mb-4"><div class="col-md-4"><div class="stat"><span class="ico ico-3"><i class="bi bi-cash-stack"></i></span><div><div class="num"><?= money($collected) ?></div><div class="lbl">Total collected</div></div></div></div>
<div class="col-md-4"><div class="stat"><span class="ico ico-4"><i class="bi bi-hourglass-split"></i></span><div><div class="num"><?= money($pending) ?></div><div class="lbl">Pending payments</div></div></div></div>
<div class="col-md-4"><div class="stat"><span class="ico ico-1"><i class="bi bi-receipt"></i></span><div><div class="num"><?= (int)val('SELECT COUNT(*) FROM invoices') ?></div><div class="lbl">Invoices</div></div></div></div></div>
<?php if ($need): ?><div class="alert alert-info"><strong>Completed appointments without an invoice:</strong> <?php foreach ($need as $n): ?><a class="badge-soft me-1 text-decoration-none" href="payments.php?appointment=<?= $n['id'] ?>">#<?= $n['id'] ?> <?= e($n['customer_name']) ?> - create invoice</a><?php endforeach; ?></div><?php endif; ?>
<div class="panel"><form class="row g-2 mb-3"><div class="col-md-4"><input class="form-control" name="s" placeholder="Search invoice # or customer" value="<?= e($s) ?>"></div><div class="col-md-3"><select class="form-select" name="status"><option value="">All</option><?php foreach (['Pending', 'Partial', 'Paid'] as $x): ?><option <?= $st === $x ? 'selected' : '' ?>><?= $x ?></option><?php endforeach; ?></select></div><div class="col-auto"><button class="btn btn-outline-lav">Filter</button></div></form>
<div class="table-responsive"><table class="table table-hover"><thead><tr><th>Invoice</th><th>Date</th><th>Customer</th><th>Total</th><th>Paid</th><th>Balance</th><th>Status</th><th></th></tr></thead><tbody>
<?php foreach ($rows as $i): ?><tr><td><strong><?= e($i['invoice_number']) ?></strong></td><td><?= e(date('d M Y', strtotime($i['created_at']))) ?></td><td><?= e($i['customer_name']) ?></td><td><?= money($i['total']) ?></td><td><?= money($i['paid']) ?></td><td><?= money(max(0, $i['total'] - $i['paid'])) ?></td><td><?= status_badge($i['status']) ?></td><td class="text-end"><a class="btn btn-sm btn-outline-lav" href="?invoice=<?= $i['id'] ?>"><?= $i['status'] === 'Paid' ? 'View' : 'Collect payment' ?></a></td></tr><?php endforeach; if (!$rows): ?><tr><td colspan="8" class="text-center text-muted py-4">No invoices yet.</td></tr><?php endif; ?></tbody></table></div>
<?= pager($total, $per, $page, http_build_query(array_filter(['s' => $s, 'status' => $st])) . ($s . $st !== '' ? '&' : '')) ?></div>
<?php admin_footer();
