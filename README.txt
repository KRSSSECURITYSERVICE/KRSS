KRSS ENTERPRISE 4.0 — OPERATIONS UPGRADE
========================================
This release preserves the existing KRSS website pages, Black/Gold design, images,
job application, service enquiry, attendance, salary ledger and Chatworks pages.

NEW IN 3.0
----------
- CEO-only Operations Register in /admin for Clients, Duty Sites, Incidents,
  Training Records, Compliance Tracker, Contracts, Leave Requests and Gujarat Branches.
- Server-side protected read/create API routes for those registers.
- Operational create actions recorded in a capped audit log.
- Public visitor chat now requires a random per-chat access token. Only a hash of
  the token is stored on the server; the token is held in the visitor's browser.
  This closes the previous issue where anyone who guessed/obtained a chat ID could
  read or add messages to that conversation.
- Admin login aliases limited to Amit Tiwari / CEO; both use the configured
  ADMIN_PASSWORD_HASH. Remove old shared/weak credentials and set a new secret.
- CEO-only profile directory in /admin for Finance, Field Officer, Guard and Client records, with View Profile details.
- PostgreSQL schema extended for the new operational registers.

LOCAL RUN
---------
1. Install Node.js 18+.
2. Run npm install (there are no runtime package dependencies at present).
3. Run `npm run hash-password` and use a unique password of at least 12 characters.
4. Set the printed ADMIN_PASSWORD_HASH in Railway Variables. Never put the hash
   or plaintext password in GitHub.
5. Set NODE_ENV=production and use HTTPS.
6. Run `npm start`; check /healthz and /admin.

IMPORTANT LIMITATIONS — DO NOT CLAIM THESE ARE LIVE
--------------------------------------------------
- The application still uses private/data.json. The PostgreSQL SQL file is a
  schema only; no PostgreSQL adapter or JSON-to-PostgreSQL migration is connected.
- Login sessions are stored in process memory and are lost on restart. Use a
  persistent session store before production multi-user operation.
- CEO is the only implemented login/management role. The Finance, Field Officer,
  Guard and Client entries are CEO-managed profile records only; they do NOT yet
  have separate logins, self-service profile access or role-based permissions.
- The Operations Register currently supports create/list. It is not a full
  approval/workflow system and does not implement edit/delete or branch scoping.
- No SMS/OTP, WhatsApp, email provider, live payment gateway, automatic cloud
  backup, GPS geofence verification or automatic payslip PDF is active.
  These require provider credentials, approved templates/webhooks and additional
  server-side integration and testing.
- Payroll ledger entries are records only; do not treat them as legally-compliant
  payroll calculations, statutory deductions, or proof of payment.
- Uploaded applicant documents need malware scanning, encryption, access controls
  and a retention policy before collecting real identity documents.
- Compliance tracker is a reminder register, not a legal compliance opinion.
  Verify PSARA, labour, GST, privacy and other applicable requirements with
  qualified local professionals before operating.

BEFORE REAL STAFF / CLIENT DATA
-------------------------------
[ ] Attach a persistent Railway volume or implement and test PostgreSQL adapter.
[ ] Replace in-memory sessions with persistent, revocable sessions.
[ ] Add individual accounts, MFA and role/branch/site authorization.
[ ] Add audit coverage to every sensitive mutation, not just new operational records.
[ ] Add file malware scanning, encryption and strict document access rules.
[ ] Configure SMS/OTP, payments and signed webhooks only after provider onboarding.
[ ] Configure encrypted off-site backups and perform a restore drill.
[ ] Complete privacy notice, consent forms, employment forms and retention rules.
[ ] Test on private staging with dummy data before public launch.

HEALTH CHECK
------------
Set Railway health check path to /healthz. Expected response: {"ok":true,...}.


MEMBER EMAIL LOGIN (added):
- CEO/Admin first creates a Finance, Field Officer, Guard or Client profile in /admin and enters that person's unique email address.
- The person opens /login, chooses Create Account, enters that same email and creates a password (minimum 8 characters).
- On future visits they use email + password at /login. After login, /my-profile shows only their own profile.
- Role is taken from the CEO-created profile; users cannot choose or change their role during signup.
- Inactive profiles cannot create accounts or log in. Passwords are stored as scrypt hashes.


4.0 PATCH NOTES
---------------
- Fixed email validation regex for member registration and profile email checks.
- CEO/Owner display name standardized to Tiwari Amit (legacy Amit Tiwari login alias remains accepted).
- Added file-backed session persistence in private/sessions.json; mount private/ on a persistent Railway volume.
- Verified Node.js syntax and smoke-tested /healthz, invalid email rejection and CEO login in an isolated test copy.

NOT YET LIVE / REQUIRES FURTHER ENGINEERING OR PROVIDER ACCESS
-------------------------------------------------------------
PostgreSQL adapter and migration, multi-role authorization, persistent shared session
store for multi-instance deployments, email verification/OTP delivery, WhatsApp,
payment gateway, GPS geofencing, malware scanning, encrypted off-site backup and
restore automation are not activated by this patch. Configure real credentials and
complete security/legal review before production use.
