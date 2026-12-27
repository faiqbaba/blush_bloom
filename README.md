# Blush & Bloom – Beauty & Salon Management System
PHP 8 + MySQL + Bootstrap 5 (plain PHP, PDO prepared statements – no Composer needed).

## Setup (XAMPP)
1. Install XAMPP, start **Apache** and **MySQL**.
2. Copy the `blush-bloom` folder to `C:\xampp\htdocs\`.
3. Open http://localhost/phpmyadmin → **Import** → choose `database/blush_bloom.sql` → Go. (Ek hi file, sab kuch isme hai.)
   (or CLI: `mysql -u root < database/blush_bloom.sql`)
4. If your MySQL has a password, edit `includes/config.php`.
5. Open http://localhost/blush-bloom/

## Demo logins
| Role | Email | Password |
|---|---|---|
| Admin | admin@blushbloom.test | Admin@123 |
| Receptionist | reception@blushbloom.test | Reception@123 |
| Stylist | stylist@blushbloom.test | Stylist@123 |
| Customer | customer@blushbloom.test | Customer@123 |

Staff go to `/admin/`; customers get "My Account".

## Modules
- Public site: Home, About, Services, Prices, Gallery, Bridal Packages, Team, Reviews, Contact (+Google Maps), Feedback, Login/Register, Online booking.
- Appointments: service → stylist → live free slots; double-booking prevented (transaction + conflict check + shift check); reschedule/cancel; Pending/Confirmed/Completed/Cancelled.
- Clients, Employees (services, commission %), Shifts, Calendar (day/week/month + iCal feed), Inventory (low-stock, stock adjust, suppliers, purchase orders → receive stock), Invoices/Payments/Receipts (print), Commissions (auto on completion), Reports with charts + CSV, Feedback moderation, Offers/Packages/Gallery CMS, Users, Settings.
- Security: bcrypt passwords, CSRF tokens, PDO prepared statements, output escaping, role guards (403), login throttling, session regeneration, image upload validation.

## Email / SMS / Calendar
- Notifications are always logged (Admin → Notifications). Enable *Settings → Send emails via mail()* with a configured mail server to really send. SMS: put your gateway call in `notify()` in `includes/helpers.php`.
- iCal: Admin → Calendar → "iCal feed" (or Settings) – subscribe in Google Calendar via URL (site must be public).
- Reminders: Notifications → "Send reminders for tomorrow".

## Images
Stock photos could not be downloaded here, so pages show lavender artwork tiles. Upload real photos in Admin → Services / Employees / Website Content → Gallery.

## Testing
`tests/smoke.sh` logs in as each role and loads every page (uses SQLite via `tests/build_sqlite.py`; production uses MySQL).

## Database
Sirf ek file: `database/blush_bloom.sql` (schema + saara data). Purani update files merge ho chuki hain; naye columns app khud bhi add kar leti hai.


## New: PHPMailer, pictures, advance payment
- **Email (PHPMailer, bundled in `includes/PHPMailer`)**: Admin -> Settings -> *Email (SMTP via PHPMailer)*. Gmail: host `smtp.gmail.com`, port 587, TLS, your address + App Password. Tick "Send emails", then press *Send test email*. Booking emails and contact-form mails (to the salon + auto-reply to the customer) use it. `includes/mailer.php` has `send_mail()`.
- **Pictures**: every gallery item (128), service card (89), package, offer, category and home-page background now has a picture matching its name (`assets/img/...`). Replace any of them with real photos from Admin if you like.
- **Advance payment**: online booking asks for the advance (default 30% - change in Settings), payment method, transaction ID and optional screenshot. Staff verify it in Admin -> Appointments (Verify / Reject). Verify records a payment on the invoice and confirms the booking; the balance is collected later as before.
- Existing database: the new columns/settings are added automatically on first page load. `database/update_mailer_advance_images.sql` does the same manually and also sets pictures for the first 8 gallery items and first 13 services.

### Using real photos of people
Drop your photos next to the pictures with the same name and a .jpg/.webp/.png extension, e.g. `assets/img/gallery/g5.jpg` replaces `g5.svg`, `assets/img/services/s3.jpg`, `assets/img/team/t2.jpg`. No code or database change needed.
