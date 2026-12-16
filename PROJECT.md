# PROJECT: Subscription Admin (private)

## Purpose
Manage stock accounts, sales, customers, warranty and end-date alerts. Alert means: change the account password.

## Stack
Cloudflare Pages (vanilla HTML/CSS/JS, mobile-first), Pages Functions, D1, Cloudflare secrets, Cloudflare Access. No framework, no build step.

## Folders
- public/ : frontend
- functions/ : API (functions/api/...)
- shared/ : crypto, auth, validation (from Module 2)
- migrations/ : numbered SQL, never edit old ones
- templates/ : CSV template (Module 9)

## Tables
users, user_permissions, sessions, login_attempts, vendors, stock_accounts, slots, warranties, customers, sales, alerts, activity_log

## Data rules
- Money: integer minor units (x100) in *_minor columns. Currency: PKR, USD, USDT.
- Profit only if currency = cost_currency, or exchange_rate is entered (1 unit of cost currency = X units of sale currency).
- Timestamps in UTC, shown in PKT (UTC+5). buy/sale/end dates are PKT calendar dates.
- Private account = 1 slot; shared = many. One active sale per slot.
- stock_accounts.password and sales.login_given: AES-GCM, separate random IV each.
- Soft delete (deleted_at) on main tables; restore and permanent delete are admin only. Logs, sessions, permissions are excluded.
- Due alert: status='pending', enabled=1, alert_at <= now, account alerts_on=1, not deleted. Snooze moves alert_at (original_alert_at kept). notified_at is reserved for a future Cron Worker (Telegram/email).

## Permissions
view_passwords, add_stock, edit_stock, delete, add_sales, edit_sales, view_customers, manage_alerts, export_data, view_vendors

## Security rules
Server-side permission checks, hashed staff passwords, login rate limit, CSRF, input validation, output escaping, log every password reveal, never log secrets or decrypted passwords.

## Secrets and bindings
DB (D1 binding), ENCRYPTION_KEY (base64, 32 bytes), SESSION_SECRET

## Modules
1 Structure + schema + secrets; 2 Login; 3 Permissions; 4 Vendors + Stock; 5 Customers + Sales; 6 Alerts; 7 Dashboard; 8 Search/renew/replace; 9 CSV import/export/backup; 10 Security review + deploy

## Working rules
One module at a time. Complete files with exact paths. After each module: what was built, 3-5 tests, PROGRESS.md, PROJECT.md, changed files. No real secrets in files or chat. "HANDOFF NOW" = stop and hand off. Setup steps in simple Roman Urdu.
