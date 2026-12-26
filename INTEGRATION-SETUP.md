EXTERNAL INTEGRATIONS — CREDENTIALS REQUIRED
============================================
OTP/SMS: choose an approved Indian SMS provider, complete sender ID/template approval,
set credentials only in Railway Variables, and verify delivery receipts. Never commit keys.

Payments: create a merchant account with a regulated payment provider. Configure server-side
order creation, signed webhook verification, idempotency, refund handling and reconciliation.
Never mark a payment PAID from a browser callback alone. Do not store card details.

WhatsApp: use the official WhatsApp Business Platform or an approved provider; obtain
business verification, approved templates and opt-in. Do not use unofficial automation.

Email: configure SMTP/API provider, SPF, DKIM and DMARC. Keep credentials in environment variables.

PostgreSQL: provision managed PostgreSQL, apply database/postgresql-schema.sql, then implement
and test a server-side data adapter plus a validated one-time JSON-to-PostgreSQL migration.
The current server continues to use private/data.json until that adapter is implemented.

Railway: attach a persistent volume for the current JSON store OR finish the PostgreSQL adapter.
Set NODE_ENV=production, PORT from Railway, ADMIN_PASSWORD_HASH, and HTTPS. Schedule encrypted
off-site backups and test restore. Do not upload .env or backups to GitHub.
