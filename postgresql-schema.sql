-- KRSS Enterprise PostgreSQL foundation. Apply to a NEW managed database.
-- The current server still uses private/data.json; this schema is a migration target,
-- not an active database adapter. Do not delete JSON data after applying this file.
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE IF NOT EXISTS staff_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name VARCHAR(120) NOT NULL,
  username VARCHAR(60) UNIQUE NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(254),
  role VARCHAR(30) NOT NULL CHECK (role IN ('CEO','OWNER','HR','FINANCE','FIELD_OFFICER','GUARD')),
  password_hash TEXT NOT NULL,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  branch_code VARCHAR(30),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS branches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_code VARCHAR(30) UNIQUE NOT NULL,
  branch_name VARCHAR(120) NOT NULL,
  district VARCHAR(80) NOT NULL,
  state VARCHAR(80) NOT NULL DEFAULT 'Gujarat',
  address TEXT,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS employees (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  employee_code VARCHAR(40) UNIQUE NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  role VARCHAR(30) NOT NULL,
  branch_id UUID REFERENCES branches(id),
  joining_date DATE,
  status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' CHECK(status IN ('ACTIVE','INACTIVE','SUSPENDED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS attendance (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  employee_id UUID NOT NULL REFERENCES employees(id),
  shift_date DATE NOT NULL,
  check_in TIMESTAMPTZ,
  check_out TIMESTAMPTZ,
  status VARCHAR(20) NOT NULL CHECK(status IN ('PRESENT','ABSENT','LEAVE','HALF_DAY')),
  site_name VARCHAR(160),
  location_accuracy_m NUMERIC(8,2),
  created_by UUID REFERENCES staff_accounts(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(employee_id, shift_date)
);
CREATE TABLE IF NOT EXISTS payroll_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  employee_id UUID NOT NULL REFERENCES employees(id),
  pay_period VARCHAR(7) NOT NULL,
  gross_amount NUMERIC(12,2) NOT NULL CHECK(gross_amount >= 0),
  deductions NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK(deductions >= 0),
  net_amount NUMERIC(12,2) NOT NULL CHECK(net_amount >= 0),
  status VARCHAR(20) NOT NULL DEFAULT 'DRAFT' CHECK(status IN ('DRAFT','PENDING_APPROVAL','APPROVED','PAID','CANCELLED')),
  approved_by UUID REFERENCES staff_accounts(id),
  paid_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(employee_id, pay_period)
);
CREATE TABLE IF NOT EXISTS audit_log (
  id BIGSERIAL PRIMARY KEY,
  actor_id UUID REFERENCES staff_accounts(id),
  actor_role VARCHAR(30),
  action VARCHAR(100) NOT NULL,
  entity_type VARCHAR(60),
  entity_id VARCHAR(80),
  ip_address INET,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_attendance_date ON attendance(shift_date);
CREATE INDEX IF NOT EXISTS idx_payroll_period ON payroll_records(pay_period);
CREATE INDEX IF NOT EXISTS idx_audit_created ON audit_log(created_at DESC);


-- Operational registers used by KRSS Enterprise 3.0 UI.
-- These tables are schema preparation only; server.js still uses JSON storage.
CREATE TABLE IF NOT EXISTS clients (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), name VARCHAR(160) NOT NULL,
  contact VARCHAR(120), phone VARCHAR(30), district VARCHAR(80), service VARCHAR(120),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS sites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), name VARCHAR(160) NOT NULL,
  client VARCHAR(160), district VARCHAR(80) NOT NULL, address TEXT, supervisor VARCHAR(120),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS incidents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), site VARCHAR(160) NOT NULL,
  incident_date DATE NOT NULL, severity VARCHAR(20) NOT NULL, reported_by VARCHAR(120),
  description TEXT NOT NULL, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS training_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), employee VARCHAR(120) NOT NULL,
  topic VARCHAR(160) NOT NULL, training_date DATE, trainer VARCHAR(120), result TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS compliance_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), item VARCHAR(160) NOT NULL,
  reference VARCHAR(120), due_date DATE, status VARCHAR(30) NOT NULL DEFAULT 'Pending',
  notes TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS contracts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), client VARCHAR(160) NOT NULL,
  start_date DATE, end_date DATE, contract_value NUMERIC(14,2),
  status VARCHAR(30) NOT NULL DEFAULT 'Draft', created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS leave_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), employee VARCHAR(120) NOT NULL,
  from_date DATE NOT NULL, to_date DATE NOT NULL, reason TEXT,
  status VARCHAR(20) NOT NULL DEFAULT 'Pending', created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS operational_branches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), name VARCHAR(120) NOT NULL,
  district VARCHAR(80) NOT NULL, manager VARCHAR(120), phone VARCHAR(30), address TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS operational_audit_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(), actor VARCHAR(120) NOT NULL,
  action VARCHAR(40) NOT NULL, entity_type VARCHAR(60) NOT NULL,
  entity_id VARCHAR(80), created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
