
<?php
require_once __DIR__ . '/includes/layout.php';
if (logged_in()) redirect(home_for_role());

if (is_post()) {
    check_csrf();
    $err = attempt_login(post('email'), (string)($_POST['password'] ?? ''));

    if ($err) flash('danger', $err);
    else {
        $next = $_SESSION['next'] ?? null;
        unset($_SESSION['next']);
        redirect($next ?: home_for_role());
    }
}

public_header('Login', 'login.php');
?>

<section class="section" style="background:linear-gradient(135deg,var(--lav-soft),var(--pink-soft))">
    <div class="container">
        <div class="row align-items-center g-4 justify-content-center">

            <div class="col-lg-5 d-none d-lg-block">
                <img class="rounded-4 w-100 shadow"
                     style="height:540px;object-fit:cover"
                     src="<?= e(art_url('assets/img/banners/login.svg')) ?>"
                     alt="">
            </div>

            <div class="col-lg-6 col-xl-5">
                <div class="auth-card">

                    <div class="text-center mb-3">
                        <img src="<?= e(url('assets/img/logo.png')) ?>"
                             alt="" style="height:90px">
                        <h3 class="mt-2">Welcome back</h3>
                        <p class="text-muted small">
                            Log in to manage your appointments or access the salon dashboard.
                        </p>
                    </div>

                    <form method="post">
                        <?= csrf_field() ?>

                        <div class="mb-3">
                            <label class="form-label">Email</label>
                            <input type="email"
                                   class="form-control"
                                   name="email"
                                   required
                                   autofocus
                                   value="<?= e(post('email')) ?>">
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Password</label>
                            <input type="password"
                                   class="form-control"
                                   name="password"
                                   required>
                        </div>

                        <button class="btn btn-lav w-100">Login</button>
                    </form>

                    <p class="text-center small mt-3 mb-0">
                        New here?
                        <a href="<?= e(url('register.php')) ?>">Create an account</a>
                    </p>

                </div>
            </div>

        </div>
    </div>
</section>

<?php public_footer(); ?>
