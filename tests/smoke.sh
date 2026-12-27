#!/bin/bash
# Smoke test: logs in as each role and requests every page, flagging PHP errors / non-200 codes.
B=${1:-http://127.0.0.1:8099}; fail=0
check(){ # jar path expect
  out=$(curl -s -b "$1" -c "$1" -o /tmp/smoke_body -w "%{http_code}" "$B$2")
  if [ "$out" != "${3:-200}" ] || grep -qiE "Fatal error|Warning:|Notice:|Deprecated:|Parse error|Uncaught" /tmp/smoke_body; then echo "FAIL [$out] $2"; grep -iE -m2 "Fatal error|Warning:|Notice:|Deprecated:|Uncaught" /tmp/smoke_body | head -2; fail=1; else echo "ok   [$out] $2"; fi
}
login(){ jar=$1; rm -f $jar; tok=$(curl -s -c $jar -b $jar $B/login.php | grep -o 'name="_csrf" value="[^"]*"' | head -1 | sed 's/.*value="//;s/"//'); curl -s -c $jar -b $jar -o /dev/null -w "login $2 -> %{http_code}\n" --data-urlencode "_csrf=$tok" --data-urlencode "email=$2" --data-urlencode "password=$3" $B/login.php; }
echo "== public"; J=/tmp/j_pub; rm -f $J
for p in / /index.php /about.php /services.php /services.php?cat=Hair /prices.php /gallery.php /packages.php /team.php /reviews.php /contact.php /feedback.php /login.php /register.php /book.php "/book.php?service=1" "/api/slots.php?action=stylists&service_id=1"; do check $J "$p"; done
check $J /account.php 302; check $J /admin/index.php 302
echo "== admin"; J=/tmp/j_admin; login $J admin@blushbloom.test 'Admin@123'
for p in /admin/index.php /admin/calendar.php "/admin/calendar.php?view=week" "/admin/calendar.php?view=day" /admin/appointments.php "/admin/appointments.php?status=Completed&s=a" /admin/appointment_form.php /admin/customers.php "/admin/customers.php?s=fat" "/admin/customer_view.php?id=1" /admin/payments.php "/admin/payments.php?invoice=1" "/admin/receipt.php?invoice=1" "/admin/receipt.php?payment=1" /admin/employees.php /admin/shifts.php "/admin/shifts.php?employee=2" /admin/commissions.php /admin/services.php /admin/products.php /admin/suppliers.php /admin/purchase_orders.php /admin/reports.php "/admin/reports.php?group=weekly" "/admin/reports.php?group=monthly" /admin/feedback.php /admin/content.php "/admin/content.php?t=packages" "/admin/content.php?t=gallery" /admin/users.php /admin/notifications.php "/admin/notifications.php?tab=inbox" /admin/settings.php; do check $J "$p"; done
echo "== receptionist"; J=/tmp/j_rec; login $J reception@blushbloom.test 'Reception@123'
for p in /admin/index.php /admin/appointments.php /admin/customers.php /admin/payments.php /admin/calendar.php /admin/notifications.php /admin/appointment_form.php; do check $J "$p"; done
for p in /admin/reports.php /admin/users.php /admin/employees.php /admin/products.php /admin/settings.php; do check $J "$p" 403; done
echo "== stylist"; J=/tmp/j_sty; login $J stylist@blushbloom.test 'Stylist@123'
for p in /admin/index.php /admin/appointments.php /admin/calendar.php /admin/customers.php /admin/shifts.php /admin/commissions.php "/admin/customer_view.php?id=1"; do check $J "$p"; done
for p in /admin/reports.php /admin/payments.php /admin/users.php /admin/appointment_form.php /admin/employees.php; do check $J "$p" 403; done
echo "== customer"; J=/tmp/j_cus; login $J customer@blushbloom.test 'Customer@123'
for p in /account.php /book.php; do check $J "$p"; done; check $J /admin/index.php 302
exit $fail
