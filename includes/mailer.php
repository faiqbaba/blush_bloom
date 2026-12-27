<?php
// Blush & Bloom - mail sending through PHPMailer (bundled in includes/PHPMailer, no Composer needed).
// SMTP details are edited in Admin -> Settings -> Email (SMTP).
use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception as MailException;

require_once __DIR__ . '/PHPMailer/Exception.php';
require_once __DIR__ . '/PHPMailer/PHPMailer.php';
require_once __DIR__ . '/PHPMailer/SMTP.php';

/** Last error message from send_mail() (empty when the last send worked). */
function mail_error(?string $set = null): string { static $err = ''; if ($set !== null) $err = $set; return $err; }

/** Wraps plain text in a small branded HTML email. */
function mail_html(string $subject, string $text): string {
    $name = e(setting('salon_name', 'Blush & Bloom'));
    $body = nl2br(e($text));
    return '<!doctype html><html><body style="margin:0;background:#F7F4FB;font-family:Arial,Helvetica,sans-serif;color:#2A1D45">'
        . '<table width="100%" cellpadding="0" cellspacing="0"><tr><td align="center" style="padding:24px 12px">'
        . '<table width="560" cellpadding="0" cellspacing="0" style="max-width:560px;background:#fff;border-radius:14px;overflow:hidden">'
        . '<tr><td style="background:linear-gradient(135deg,#7B5BAE,#C48BB0);padding:22px 28px;color:#fff;font-size:22px;font-family:Georgia,serif">' . $name . '</td></tr>'
        . '<tr><td style="padding:28px;line-height:1.6;font-size:15px"><h3 style="margin:0 0 14px;color:#4B3274">' . e($subject) . '</h3>' . $body . '</td></tr>'
        . '<tr><td style="padding:16px 28px;background:#F1EAFB;font-size:12px;color:#6B5A8C">' . e(setting('address')) . '<br>' . e(setting('phone')) . ' &middot; ' . e(setting('email')) . '</td></tr>'
        . '</table></td></tr></table></body></html>';
}

/**
 * Sends one email. Returns true on success. On failure returns false and mail_error() holds the reason.
 * $opts: reply_to (email), reply_name, html (bool, default true), attachments (array of file paths)
 */
function send_mail(string $to, string $subject, string $text, array $opts = []): bool {
    mail_error('');
    if (!filter_var($to, FILTER_VALIDATE_EMAIL)) { mail_error('Invalid recipient address.'); return false; }
    $m = new PHPMailer(true);
    try {
        $m->CharSet = 'UTF-8';
        $host = trim(setting('smtp_host'));
        if ($host !== '') {
            $m->isSMTP();
            $m->Host = $host;
            $m->Port = (int)(setting('smtp_port') ?: 587);
            $sec = strtolower(setting('smtp_secure', 'tls'));
            if ($sec === 'ssl') $m->SMTPSecure = PHPMailer::ENCRYPTION_SMTPS;
            elseif ($sec === 'tls') $m->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
            else { $m->SMTPSecure = ''; $m->SMTPAutoTLS = false; }
            $user = trim(setting('smtp_user'));
            if ($user !== '') { $m->SMTPAuth = true; $m->Username = $user; $m->Password = setting('smtp_pass'); }
            $m->Timeout = 15;
        } else {
            $m->isMail();   // falls back to PHP mail() / sendmail
        }
        $from = filter_var(setting('mail_from'), FILTER_VALIDATE_EMAIL) ? setting('mail_from') : (filter_var(setting('smtp_user'), FILTER_VALIDATE_EMAIL) ? setting('smtp_user') : 'no-reply@localhost.localdomain');
        $m->setFrom($from, setting('salon_name', 'Blush & Bloom'));
        $m->addAddress($to);
        if (!empty($opts['reply_to']) && filter_var($opts['reply_to'], FILTER_VALIDATE_EMAIL)) $m->addReplyTo($opts['reply_to'], $opts['reply_name'] ?? '');
        foreach ($opts['attachments'] ?? [] as $f) if (is_file($f)) $m->addAttachment($f);
        $m->Subject = $subject;
        if (($opts['html'] ?? true) === true) { $m->isHTML(true); $m->Body = mail_html($subject, $text); $m->AltBody = $text; }
        else { $m->isHTML(false); $m->Body = $text; }
        $m->send();
        return true;
    } catch (MailException $ex) {
        mail_error($m->ErrorInfo ?: $ex->getMessage());
        return false;
    } catch (Throwable $ex) {
        mail_error($ex->getMessage());
        return false;
    }
}
