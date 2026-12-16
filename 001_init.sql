CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT NOT NULL COLLATE NOCASE,
  name TEXT NOT NULL,
  email TEXT,
  role TEXT NOT NULL DEFAULT 'staff' CHECK (role IN ('admin','staff')),
  password_hash TEXT NOT NULL,
  password_salt TEXT NOT NULL,
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0,1)),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  deleted_at TEXT
);

CREATE TABLE user_permissions (
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  permission TEXT NOT NULL,
  PRIMARY KEY (user_id, permission)
);

CREATE TABLE sessions (
  token_hash TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  csrf_token TEXT NOT NULL,
  expires_at TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE login_attempts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT NOT NULL,
  ip TEXT NOT NULL,
  success INTEGER NOT NULL,
  attempted_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE vendors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  contact TEXT,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  deleted_at TEXT
);

CREATE TABLE stock_accounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  service_name TEXT NOT NULL,
  plan TEXT,
  login TEXT NOT NULL,
  password_enc TEXT NOT NULL,
  password_iv TEXT NOT NULL,
  vendor_id INTEGER REFERENCES vendors(id),
  buy_date TEXT,
  end_date TEXT,
  price_paid_minor INTEGER NOT NULL DEFAULT 0 CHECK (price_paid_minor >= 0),
  currency TEXT NOT NULL DEFAULT 'PKR' CHECK (currency IN ('PKR','USD','USDT')),
  type TEXT NOT NULL CHECK (type IN ('private','shared')),
  total_slots INTEGER NOT NULL DEFAULT 1 CHECK (total_slots >= 1),
  status TEXT NOT NULL DEFAULT 'available' CHECK (status IN ('available','sold','expired','suspended')),
  alerts_on INTEGER NOT NULL DEFAULT 1 CHECK (alerts_on IN (0,1)),
  replaces_account_id INTEGER REFERENCES stock_accounts(id),
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  deleted_at TEXT,
  CHECK (type = 'shared' OR total_slots = 1)
);

CREATE TABLE slots (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL REFERENCES stock_accounts(id) ON DELETE CASCADE,
  slot_no INTEGER NOT NULL,
  label TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  deleted_at TEXT,
  UNIQUE (account_id, slot_no),
  UNIQUE (id, account_id)
);

CREATE TABLE warranties (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL REFERENCES stock_accounts(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('subscription','suspend','replacement','other')),
  vendor_id INTEGER REFERENCES vendors(id),
  details TEXT,
  end_date TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  deleted_at TEXT
);

CREATE TABLE customers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT,
  whatsapp TEXT,
  telegram TEXT,
  email TEXT,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  deleted_at TEXT
);

CREATE TABLE sales (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  customer_id INTEGER NOT NULL REFERENCES customers(id),
  account_id INTEGER NOT NULL REFERENCES stock_accounts(id),
  slot_id INTEGER NOT NULL,
  login_given_enc TEXT,
  login_given_iv TEXT,
  service_name TEXT NOT NULL,
  plan TEXT,
  duration_days INTEGER,
  sale_date TEXT NOT NULL,
  end_date TEXT NOT NULL,
  price_minor INTEGER NOT NULL DEFAULT 0 CHECK (price_minor >= 0),
  currency TEXT NOT NULL DEFAULT 'PKR' CHECK (currency IN ('PKR','USD','USDT')),
  cost_minor INTEGER NOT NULL DEFAULT 0 CHECK (cost_minor >= 0),
  cost_currency TEXT NOT NULL DEFAULT 'PKR' CHECK (cost_currency IN ('PKR','USD','USDT')),
  exchange_rate REAL CHECK (exchange_rate > 0),
  payment_status TEXT NOT NULL DEFAULT 'unpaid' CHECK (payment_status IN ('unpaid','partial','paid','refunded')),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','ended','renewed','cancelled')),
  renewed_from_id INTEGER REFERENCES sales(id),
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  deleted_at TEXT,
  FOREIGN KEY (slot_id, account_id) REFERENCES slots(id, account_id),
  CHECK ((login_given_enc IS NULL) = (login_given_iv IS NULL))
);

CREATE TABLE alerts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sale_id INTEGER NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
  alert_at TEXT NOT NULL,
  original_alert_at TEXT NOT NULL,
  enabled INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0,1)),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','done')),
  message TEXT NOT NULL,
  done_by INTEGER REFERENCES users(id),
  done_at TEXT,
  notified_at TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  deleted_at TEXT
);

CREATE TABLE activity_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  username TEXT,
  action TEXT NOT NULL,
  entity TEXT,
  entity_id INTEGER,
  details TEXT,
  ip TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE UNIQUE INDEX ux_users_username ON users(username) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX ux_sales_active_slot ON sales(slot_id) WHERE status = 'active' AND deleted_at IS NULL;
CREATE INDEX ix_stock_status ON stock_accounts(status, end_date) WHERE deleted_at IS NULL;
CREATE INDEX ix_sales_end ON sales(status, end_date) WHERE deleted_at IS NULL;
CREATE INDEX ix_sales_customer ON sales(customer_id);
CREATE INDEX ix_alerts_due ON alerts(status, enabled, alert_at) WHERE deleted_at IS NULL;
CREATE INDEX ix_login_attempts ON login_attempts(username, ip, attempted_at);
CREATE INDEX ix_log_time ON activity_log(created_at);
