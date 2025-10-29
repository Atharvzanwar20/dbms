-- database.sql
-- Schema + sample inserts (compatible with SQLite; adjust types for MySQL if needed)

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS purchase_order_items;
DROP TABLE IF EXISTS purchase_orders;
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS medicines;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS categories;

CREATE TABLE users (
  user_id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL,
  role TEXT NOT NULL
);

CREATE TABLE medicines (
  medicine_id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  category_id INTEGER NOT NULL,
  price REAL NOT NULL,
  expiry_date DATE NOT NULL,
  stock INTEGER NOT NULL
  ,
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Normalized categories table (1NF/2NF/3NF example: move repeating/category text to own table)
CREATE TABLE categories (
  category_id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE customers (
  customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT,
  email TEXT
);

CREATE TABLE suppliers (
  supplier_id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  contact_no TEXT,
  address TEXT
);

CREATE TABLE orders (
  order_id INTEGER PRIMARY KEY AUTOINCREMENT,
  customer_id INTEGER NOT NULL,
  doctor_name TEXT,
  date DATE,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
  order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id INTEGER NOT NULL,
  medicine_id INTEGER NOT NULL,
  quantity INTEGER NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id)
);

CREATE TABLE messages (
  message_id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  message TEXT NOT NULL
);

-- 🆕 New tables for supplier purchase orders
CREATE TABLE purchase_orders (
  po_id INTEGER PRIMARY KEY AUTOINCREMENT,
  supplier_id INTEGER NOT NULL,
  date DATE,
  status TEXT DEFAULT 'Pending',
  FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE purchase_order_items (
  poi_id INTEGER PRIMARY KEY AUTOINCREMENT,
  po_id INTEGER NOT NULL,
  medicine_id INTEGER NOT NULL,
  quantity INTEGER NOT NULL,
  FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id),
  FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id)
);

-- Sample data
INSERT INTO users (name, email, password, role) VALUES
('Admin User', 'admin@pharma.com', '$pbkdf2:sha256$260000$sample$hashedadmin', 'admin'),
('Pharmacist One', 'pharma@pharma.com', '$pbkdf2:sha256$260000$sample$hashedpharma', 'pharmacist'),
('Dr. Smith', 'doctor@pharma.com', '$pbkdf2:sha256$260000$sample$hasheddoctor', 'doctor');

-- Note: Password hashes above are placeholders if using raw SQL.
-- The app seeds real hashed passwords automatically on first run.

INSERT INTO suppliers (name, contact_no, address) VALUES
('MediSupply Pvt Ltd', '+91-9876543210', 'Pune, MH'),
('HealthLine Distributors', '+91-9012345678', 'Mumbai, MH'),
('CarePharm Co.', '+91-9123456780', 'Delhi'),
('Wellness Traders', '+91-9988776655', 'Bengaluru, KA'),
('LifeMedic Suppliers', '+91-9090909090', 'Hyderabad, TS');

INSERT INTO customers (name, phone, email) VALUES
('Nandan', '+91-8888888888', 'nandan@example.com'),
('Asha Verma', '+91-7777777777', 'asha@example.com'),
('Rahul Mehta', '+91-6666666666', 'rahul@example.com'),
('Priya Singh', '+91-5555555555', 'priya@example.com'),
('Vikas Patil', '+91-4444444444', 'vikas@example.com');

-- Insert categories first, then use subselects to reference category_id (normalized)
INSERT INTO categories (name) VALUES
('Analgesic'),('Antibiotic'),('NSAID'),('Antihistamine'),('PPI'),('Antidiabetic'),('Antihypertensive'),('Supplement'),('Hormone');

INSERT INTO medicines (name, category_id, price, expiry_date, stock) VALUES
('Paracetamol 500mg', (SELECT category_id FROM categories WHERE name='Analgesic'), 25.0, DATE('now','+180 day'), 50),
('Amoxicillin 250mg', (SELECT category_id FROM categories WHERE name='Antibiotic'), 120.0, DATE('now','+60 day'), 8),
('Ibuprofen 200mg', (SELECT category_id FROM categories WHERE name='NSAID'), 45.0, DATE('now','+25 day'), 12),
('Cetirizine 10mg', (SELECT category_id FROM categories WHERE name='Antihistamine'), 30.0, DATE('now','+365 day'), 100),
('Omeprazole 20mg', (SELECT category_id FROM categories WHERE name='PPI'), 80.0, DATE('now','+90 day'), 9),
('Metformin 500mg', (SELECT category_id FROM categories WHERE name='Antidiabetic'), 60.0, DATE('now','+200 day'), 40),
('Azithromycin 500mg', (SELECT category_id FROM categories WHERE name='Antibiotic'), 150.0, DATE('now','+45 day'), 20),
('Losartan 50mg', (SELECT category_id FROM categories WHERE name='Antihypertensive'), 110.0, DATE('now','+400 day'), 60),
('Vitamin D3 60000 IU', (SELECT category_id FROM categories WHERE name='Supplement'), 90.0, DATE('now','+300 day'), 15),
('Insulin 100 IU/ml', (SELECT category_id FROM categories WHERE name='Hormone'), 350.0, DATE('now','+30 day'), 5);

-- Orders + items
INSERT INTO orders (customer_id, doctor_name, date) VALUES
(1, 'Dr. Smith', DATE('now')),
(2, 'Dr. Gupta', DATE('now')),
(3, 'Dr. Kumar', DATE('now'));

INSERT INTO order_items (order_id, medicine_id, quantity) VALUES
(1, 1, 2),
(1, 3, 1),
(2, 2, 1),
(3, 4, 3);

-- 🆕 Sample purchase orders
INSERT INTO purchase_orders (supplier_id, date, status) VALUES
(1, DATE('now'), 'Pending'),
(2, DATE('now','-7 day'), 'Received');

INSERT INTO purchase_order_items (po_id, medicine_id, quantity) VALUES
(1, 2, 50),
(1, 5, 30),
(2, 1, 100),
(2, 4, 40); 

-- ===== Indexes =====
-- Add indexes to speed up common lookups (non-unique indexes)
CREATE INDEX IF NOT EXISTS idx_medicines_name ON medicines(name);
CREATE INDEX IF NOT EXISTS idx_medicines_category ON medicines(category_id);
CREATE INDEX IF NOT EXISTS idx_customers_email ON customers(email);
CREATE INDEX IF NOT EXISTS idx_suppliers_name ON suppliers(name);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_order_items_medicine_id ON order_items(medicine_id);
CREATE INDEX IF NOT EXISTS idx_purchase_orders_supplier_id ON purchase_orders(supplier_id);
CREATE INDEX IF NOT EXISTS idx_purchase_order_items_medicine_id ON purchase_order_items(medicine_id);

-- ===== Audit / transaction log =====
CREATE TABLE IF NOT EXISTS transactions_log (
  log_id INTEGER PRIMARY KEY AUTOINCREMENT,
  table_name TEXT NOT NULL,
  operation TEXT NOT NULL,
  row_id INTEGER,
  changed_at DATETIME DEFAULT (datetime('now')),
  details TEXT
);

-- Audit triggers for medicines
CREATE TRIGGER IF NOT EXISTS trg_medicines_audit_insert
AFTER INSERT ON medicines
BEGIN
  INSERT INTO transactions_log(table_name, operation, row_id, details)
  VALUES ('medicines', 'INSERT', NEW.medicine_id, json_object('name', NEW.name, 'stock', NEW.stock, 'price', NEW.price));
END;

CREATE TRIGGER IF NOT EXISTS trg_medicines_audit_update
AFTER UPDATE ON medicines
BEGIN
  INSERT INTO transactions_log(table_name, operation, row_id, details)
  VALUES ('medicines', 'UPDATE', NEW.medicine_id, json_object('old_stock', OLD.stock, 'new_stock', NEW.stock, 'old_price', OLD.price, 'new_price', NEW.price));
END;

CREATE TRIGGER IF NOT EXISTS trg_medicines_audit_delete
AFTER DELETE ON medicines
BEGIN
  INSERT INTO transactions_log(table_name, operation, row_id, details)
  VALUES ('medicines', 'DELETE', OLD.medicine_id, json_object('name', OLD.name, 'stock', OLD.stock));
END;

-- ===== Stock-management triggers (prevent negative stock and keep stock consistent) =====

-- Before inserting an order_item: ensure medicine exists and enough stock, then decrement stock
CREATE TRIGGER IF NOT EXISTS trg_order_items_before_insert
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
  SELECT CASE
    WHEN (SELECT stock FROM medicines WHERE medicine_id = NEW.medicine_id) IS NULL
      THEN RAISE(ABORT, 'Medicine not found: ' || NEW.medicine_id)
    WHEN (SELECT stock FROM medicines WHERE medicine_id = NEW.medicine_id) < NEW.quantity
      THEN RAISE(ABORT, 'Insufficient stock for medicine_id=' || NEW.medicine_id)
  END;
  UPDATE medicines SET stock = stock - NEW.quantity WHERE medicine_id = NEW.medicine_id;
END;

-- Before updating an order_item: restore old quantity then apply new (handles medicine_id or quantity change)
CREATE TRIGGER IF NOT EXISTS trg_order_items_before_update
BEFORE UPDATE ON order_items
FOR EACH ROW
BEGIN
  -- return old qty to old medicine
  UPDATE medicines SET stock = stock + OLD.quantity WHERE medicine_id = OLD.medicine_id;

  -- check new medicine stock
  SELECT CASE
    WHEN (SELECT stock FROM medicines WHERE medicine_id = NEW.medicine_id) IS NULL
      THEN RAISE(ABORT, 'Medicine not found: ' || NEW.medicine_id)
    WHEN (SELECT stock FROM medicines WHERE medicine_id = NEW.medicine_id) < NEW.quantity
      THEN RAISE(ABORT, 'Insufficient stock for medicine_id=' || NEW.medicine_id)
  END;

  -- deduct new qty from new medicine
  UPDATE medicines SET stock = stock - NEW.quantity WHERE medicine_id = NEW.medicine_id;
END;

-- Before deleting an order_item: return qty back to stock
CREATE TRIGGER IF NOT EXISTS trg_order_items_before_delete
BEFORE DELETE ON order_items
FOR EACH ROW
BEGIN
  UPDATE medicines SET stock = stock + OLD.quantity WHERE medicine_id = OLD.medicine_id;
END;

-- When a purchase order's status becomes 'Received', add the purchase order items into stock (one-time application)
CREATE TRIGGER IF NOT EXISTS trg_purchase_orders_status_received
AFTER UPDATE OF status ON purchase_orders
WHEN NEW.status = 'Received' AND (OLD.status IS NULL OR OLD.status <> 'Received')
FOR EACH ROW
BEGIN
  -- Add all purchase order items quantities to their medicines
  UPDATE medicines
  SET stock = stock + (
    SELECT IFNULL(SUM(poi.quantity),0)
    FROM purchase_order_items poi
    WHERE poi.po_id = NEW.po_id AND poi.medicine_id = medicines.medicine_id
  )
  WHERE EXISTS (SELECT 1 FROM purchase_order_items poi WHERE poi.po_id = NEW.po_id AND poi.medicine_id = medicines.medicine_id);

  INSERT INTO transactions_log(table_name, operation, row_id, details)
  VALUES ('purchase_orders', 'RECEIVED', NEW.po_id, json_object('supplier_id', NEW.supplier_id));
END;

-- Audit triggers for order_items
CREATE TRIGGER IF NOT EXISTS trg_order_items_audit_insert AFTER INSERT ON order_items BEGIN
  INSERT INTO transactions_log(table_name, operation, row_id, details) VALUES ('order_items','INSERT', NEW.order_item_id, json_object('order_id', NEW.order_id, 'medicine_id', NEW.medicine_id, 'qty', NEW.quantity));
END;

CREATE TRIGGER IF NOT EXISTS trg_order_items_audit_delete AFTER DELETE ON order_items BEGIN
  INSERT INTO transactions_log(table_name, operation, row_id, details) VALUES ('order_items','DELETE', OLD.order_item_id, json_object('order_id', OLD.order_id, 'medicine_id', OLD.medicine_id, 'qty', OLD.quantity));
END;

-- ===== End additions =====