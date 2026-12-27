<?php
require_once __DIR__ . '/includes/layout.php';
if (logged_in()) redirect(home_for_role());
if (is_post()) {
    check_csrf();
    $name = post('name'); $email = strtolower(post('email')); $phone = post('phone'); $pw = (string)($_POST['password'] ?? '');
    if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL) || !preg_match('/^[0-9+\-\s()]{7,20}$/', $phone)) flash('danger', 'Please enter a valid name, email and phone number.');
    elseif (strlen($pw) < 8) flash('danger', 'Password must be at least 8 characters.');
    elseif ($pw !== ($_POST['password2'] ?? '')) flash('danger', 'Passwords do not match.');
    elseif (val('SELECT 1 FROM users WHERE email = ?', [$email])) flash('danger', 'An account with this email already exists. Please log in.');
    else {
        $rid = (int)val("SELECT id FROM roles WHERE name = 'customer'");
        $uid = insert('users', ['role_id' => $rid, 'name' => $name, 'email' => $email, 'phone' => $phone, 'password_hash' => password_hash($pw, PASSWORD_DEFAULT)]);
        $cust = one('SELECT id FROM customers WHERE user_id IS NULL AND (email = ? OR phone = ?)', [$email, $phone]);
        if ($cust) update('customers', (int)$cust['id'], ['user_id' => $uid]);
        else insert('customers', ['user_id' => $uid, 'name' => $name, 'phone' => $phone, 'email' => $email]);
        attempt_login($email, $pw);
        flash('success', 'Welcome to Blush & Bloom! Your account is ready.');
        redirect('account.php');
    }
}
public_header('Register', 'login.php');
?>
<section class="section" style="background:linear-gradient(135deg,var(--lav-soft),var(--pink-soft))"><div class="container"><div class="row align-items-center g-4 justify-content-center"><div class="col-lg-5 d-none d-lg-block"><img class="rounded-4 w-100 shadow" style="height:540px;object-fit:cover" src="<?= e(art_url('assets/img/banners/login.svg')) ?>" alt=""></div><div class="col-lg-6 col-xl-5"><div class="auth-card">
  <div class="text-center mb-3"><h3>Create your account</h3><p class="text-muted small">Book faster and manage your appointments online.</p></div>
  <form method="post"><?= csrf_field() ?>
    <div class="mb-3"><label class="form-label">Full name</label><input class="form-control" name="name" required value="<?= e(post('name')) ?>"></div>
    <div class="mb-3"><label class="form-label">Email</label><input type="email" class="form-control" name="email" required value="<?= e(post('email')) ?>"></div>
    <div class="mb-3"><label class="form-label">Phone</label><input class="form-control" name="phone" required value="<?= e(post('phone')) ?>"></div>
    <div class="row g-3 mb-3"><div class="col-6"><label class="form-label">Password</label><input type="password" class="form-control" name="password" required minlength="8"></div><div class="col-6"><label class="form-label">Confirm</label><input type="password" class="form-control" name="password2" required minlength="8"></div></div>
    <button class="btn btn-lav w-100">Register</button></form>
  <p class="text-center small mt-3 mb-0">Already registered? <a href="<?= e(url('login.php')) ?>">Login</a></p>
</div></div></div></div></section>
<?php public_footer();
