KRSS ROLE PERMISSION DESIGN — IMPLEMENTATION CONTRACT
====================================================
This file defines the intended authorization model. The current application has
one CEO/admin session and does NOT yet enforce these roles end-to-end.

CEO: all branches, users, settings, approvals, audit log and reports.
OWNER: assigned branch operations; cannot create/delete CEO accounts or change global settings.
HR: employee profiles, recruitment, documents and attendance review; no payroll payment approval.
FINANCE: payroll preparation, ledger and payment reconciliation; cannot alter attendance or users.
FIELD_OFFICER: assigned sites, shift roster and attendance capture; no salary amounts or identity-document downloads.
GUARD: own profile, own roster, own attendance and own published payslips only.

Implementation requirements before staff credentials are issued:
- Enforce permissions on every server API route (never only hide UI buttons).
- Store password hashes using scrypt/Argon2id; never store plaintext passwords or OTPs.
- Use persistent, revocable sessions in the database/Redis; rotate session IDs after login.
- Require MFA/verified phone for privileged roles; OTP expiry <= 5 minutes and single use.
- Record all sensitive actions in append-only audit_log.
- Restrict employee documents by employee/role; malware-scan uploads and encrypt at rest.
- Scope OWNER/FIELD_OFFICER records by branch/site on every query.
