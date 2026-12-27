-- ============================================================
-- Blush & Bloom - COMPLETE DATABASE (single file)
-- Import ONLY this file: phpMyAdmin > Import, or: mysql -u root < blush_bloom.sql
-- Contains: schema + all data (89 services, 20 team, 128 gallery, settings, demo users)
-- ============================================================

-- Blush & Bloom Salon Management System - MySQL schema
-- Import via phpMyAdmin or: mysql -u root < database/schema.sql

CREATE DATABASE IF NOT EXISTS blush_bloom CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE blush_bloom;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS activity_log, notifications, feedback, commissions, invoices, payments,
  purchase_order_items, purchase_orders, inventory_logs, products, suppliers, appointments,
  shifts, employee_services, employees, customers, services, packages, offers, gallery,
  settings, users, roles;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE roles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(30) NOT NULL UNIQUE,
  label VARCHAR(60) NOT NULL
);

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  role_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  phone VARCHAR(30) NULL,
  password_hash VARCHAR(255) NOT NULL,
  is_active TINYINT NOT NULL DEFAULT 1,
  last_login DATETIME NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE customers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(30) NOT NULL,
  email VARCHAR(150) NULL,
  address VARCHAR(255) NULL,
  preferences TEXT NULL,
  preferred_stylist_id INT NULL,
  preferred_services VARCHAR(255) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE employees (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  name VARCHAR(100) NOT NULL,
  position VARCHAR(80) NOT NULL DEFAULT 'Stylist',
  phone VARCHAR(30) NULL,
  email VARCHAR(150) NULL,
  address VARCHAR(255) NULL,
  bio TEXT NULL,
  photo VARCHAR(255) NULL,
  commission_percent DECIMAL(5,2) NOT NULL DEFAULT 10.00,
  hire_date DATE NULL,
  is_active TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE services (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category VARCHAR(60) NOT NULL,
  name VARCHAR(120) NOT NULL,
  description TEXT NULL,
  price DECIMAL(10,2) NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 60,
  image VARCHAR(255) NULL,
  is_featured TINYINT NOT NULL DEFAULT 0,
  is_active TINYINT NOT NULL DEFAULT 1
);

CREATE TABLE employee_services (
  employee_id INT NOT NULL,
  service_id INT NOT NULL,
  PRIMARY KEY (employee_id, service_id),
  FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
  FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
);

CREATE TABLE shifts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NOT NULL,
  shift_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  is_available TINYINT NOT NULL DEFAULT 1,
  note VARCHAR(255) NULL,
  FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE
);

CREATE TABLE appointments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  employee_id INT NOT NULL,
  service_id INT NOT NULL,
  appointment_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  notes TEXT NULL,
  price DECIMAL(10,2) NOT NULL DEFAULT 0,
  reminder_sent TINYINT NOT NULL DEFAULT 0,
  advance_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
  advance_method VARCHAR(40) NULL,
  advance_reference VARCHAR(100) NULL,
  advance_proof VARCHAR(255) NULL,
  advance_status VARCHAR(20) NOT NULL DEFAULT 'None',
  advance_payment_id INT NULL,
  created_by INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
  FOREIGN KEY (employee_id) REFERENCES employees(id),
  FOREIGN KEY (service_id) REFERENCES services(id)
);
CREATE INDEX idx_appt_slot ON appointments (employee_id, appointment_date, start_time);

CREATE TABLE suppliers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  contact_person VARCHAR(100) NULL,
  phone VARCHAR(30) NULL,
  email VARCHAR(150) NULL,
  address VARCHAR(255) NULL
);

CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_id INT NULL,
  name VARCHAR(120) NOT NULL,
  sku VARCHAR(40) NULL,
  quantity INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 5,
  cost_price DECIMAL(10,2) NOT NULL DEFAULT 0,
  sale_price DECIMAL(10,2) NOT NULL DEFAULT 0,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);

CREATE TABLE inventory_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  change_qty INT NOT NULL,
  reason VARCHAR(120) NOT NULL,
  user_id INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE purchase_orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_id INT NOT NULL,
  po_number VARCHAR(30) NOT NULL UNIQUE,
  status VARCHAR(20) NOT NULL DEFAULT 'Ordered',
  total DECIMAL(10,2) NOT NULL DEFAULT 0,
  created_by INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  received_at DATETIME NULL,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
);

CREATE TABLE purchase_order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  purchase_order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_cost DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TABLE invoices (
  id INT AUTO_INCREMENT PRIMARY KEY,
  invoice_number VARCHAR(30) NOT NULL UNIQUE,
  appointment_id INT NOT NULL,
  customer_id INT NOT NULL,
  subtotal DECIMAL(10,2) NOT NULL,
  discount DECIMAL(10,2) NOT NULL DEFAULT 0,
  tax DECIMAL(10,2) NOT NULL DEFAULT 0,
  total DECIMAL(10,2) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE,
  FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

CREATE TABLE payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  invoice_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  method VARCHAR(40) NOT NULL DEFAULT 'Cash',
  reference VARCHAR(100) NULL,
  received_by INT NULL,
  paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
);

CREATE TABLE commissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NOT NULL,
  appointment_id INT NOT NULL UNIQUE,
  service_amount DECIMAL(10,2) NOT NULL,
  percent DECIMAL(5,2) NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Unpaid',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
  FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE
);

CREATE TABLE feedback (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NULL,
  rating TINYINT NOT NULL DEFAULT 5,
  message TEXT NOT NULL,
  is_published TINYINT NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  customer_id INT NULL,
  channel VARCHAR(10) NOT NULL DEFAULT 'email',
  recipient VARCHAR(150) NULL,
  subject VARCHAR(200) NOT NULL,
  message TEXT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'queued',
  is_read TINYINT NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE settings (
  skey VARCHAR(60) PRIMARY KEY,
  svalue TEXT NULL
);

CREATE TABLE gallery (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(120) NOT NULL,
  category VARCHAR(60) NOT NULL DEFAULT 'Salon',
  image_url VARCHAR(255) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0
);

CREATE TABLE offers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(120) NOT NULL,
  description VARCHAR(255) NULL,
  badge VARCHAR(40) NULL,
  is_active TINYINT NOT NULL DEFAULT 1
);

CREATE TABLE packages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  description TEXT NULL,
  includes TEXT NULL,
  price DECIMAL(10,2) NOT NULL,
  is_active TINYINT NOT NULL DEFAULT 1
);

CREATE TABLE activity_log (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  action VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------------- DATA ----------------

INSERT INTO roles (id,name,label) VALUES (1,'admin','Administrator');
INSERT INTO roles (id,name,label) VALUES (2,'receptionist','Receptionist');
INSERT INTO roles (id,name,label) VALUES (3,'stylist','Stylist');
INSERT INTO roles (id,name,label) VALUES (4,'customer','Customer');
INSERT INTO users (id,role_id,name,email,phone,password_hash) VALUES (1,1,'Aisha Khan','admin@blushbloom.test','0300-1111111','$2y$10$.amaWxzoWCybIElrh4F/Ke8btarj/Z2p6sizmxwm8GUP7LJLGLy2W');
INSERT INTO users (id,role_id,name,email,phone,password_hash) VALUES (2,2,'Sana Malik','reception@blushbloom.test','0300-2222222','$2y$10$rqrym70CyoDYes9iHGKPruxYVuOjU4WQG0p5QIvDXLIkyDcB2tiDW');
INSERT INTO users (id,role_id,name,email,phone,password_hash) VALUES (3,3,'Hina Raza','stylist@blushbloom.test','0300-3333333','$2y$10$2hbJqn/sh3oS.zH1se810O9nUxYJff0LtZ3qjqpazoOMUPGzLg1Ae');
INSERT INTO users (id,role_id,name,email,phone,password_hash) VALUES (4,3,'Maryam Siddiqui','maryam@blushbloom.test','0300-3333334','$2y$10$2hbJqn/sh3oS.zH1se810O9nUxYJff0LtZ3qjqpazoOMUPGzLg1Ae');
INSERT INTO users (id,role_id,name,email,phone,password_hash) VALUES (5,3,'Zara Ahmed','zara@blushbloom.test','0300-3333335','$2y$10$2hbJqn/sh3oS.zH1se810O9nUxYJff0LtZ3qjqpazoOMUPGzLg1Ae');
INSERT INTO users (id,role_id,name,email,phone,password_hash) VALUES (6,4,'Fatima Noor','customer@blushbloom.test','0321-4444444','$2y$10$jNwLdv95vt3pyrWC/xp9wuIpemdpE0FRhErALuDmhtKttI/8xcpLG');
INSERT INTO employees (id,user_id,name,position,phone,email,bio,commission_percent,hire_date) VALUES (1,3,'Hina Raza','Senior Hair Stylist','0300-3333333','stylist@blushbloom.test','Hair artist with 10 years of experience in cuts, colour and styling.',12.0,'2019-03-01');
INSERT INTO employees (id,user_id,name,position,phone,email,bio,commission_percent,hire_date) VALUES (2,4,'Maryam Siddiqui','Makeup & Bridal Artist','0300-3333334','maryam@blushbloom.test','Specialist in bridal, party and editorial makeup.',15.0,'2020-06-15');
INSERT INTO employees (id,user_id,name,position,phone,email,bio,commission_percent,hire_date) VALUES (3,5,'Zara Ahmed','Skin & Nail Specialist','0300-3333335','zara@blushbloom.test','Facials, manicure, pedicure and skin care treatments.',10.0,'2021-01-10');
INSERT INTO employees (id,user_id,name,position,phone,email,bio,commission_percent,hire_date) VALUES (4,NULL,'Nida Tariq','Hair Colourist','0300-3333336','nida@blushbloom.test','Balayage, highlights and creative colour expert.',12.0,'2022-09-01');
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (1,'Hair','Haircut & Blow Dry','Precision cut tailored to your face shape, finished with a smooth blow dry.',1500,60,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (2,'Hair','Hair Colour (Full)','Premium full-head colour with ammonia-free formulas.',6000,150,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (3,'Hair','Balayage & Highlights','Hand-painted highlights for a sun-kissed finish.',12000,180,0);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (4,'Hair','Keratin Treatment','Smoothing treatment for frizz-free, glossy hair.',9000,150,0);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (5,'Hair','Hair Spa','Deep nourishing spa with scalp massage.',3000,60,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (6,'Makeup','Party Makeup','Flawless long-lasting makeup for any occasion.',5000,75,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (7,'Makeup','Bridal Makeup','Complete bridal makeup with hair styling and dupatta setting.',25000,180,0);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (8,'Skin','Signature Facial','Cleansing, exfoliation, massage and glow mask.',3500,60,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (9,'Skin','Hydra Glow Facial','Deep hydration for radiant, plump skin.',5500,75,0);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (10,'Nails','Classic Manicure','Shaping, cuticle care, massage and polish.',1800,45,0);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (11,'Nails','Spa Pedicure','Soak, scrub, massage and polish.',2200,60,0);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (12,'Body','Waxing (Full Arms & Legs)','Gentle waxing with soothing finish.',2500,45,0);
INSERT INTO services (id,category,name,description,price,duration_minutes,is_featured) VALUES (13,'Body','Threading & Eyebrows','Precise brow shaping.',300,15,0);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,1);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,2);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,3);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,4);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,5);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,13);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,6);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,7);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,13);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,8);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,9);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,10);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,11);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,12);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,13);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,2);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,3);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,4);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,5);
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-11-23','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-11-24','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-11-25','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-11-26','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-11-27','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-11-28','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-11-30','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-01','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-02','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-03','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-04','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-05','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-07','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-08','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-09','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-10','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-11','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-12','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-14','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-15','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-16','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-17','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-18','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-19','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (1,'2026-12-21','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-11-23','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-11-24','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-11-25','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-11-26','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-11-27','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-11-28','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-11-30','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-01','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-02','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-03','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-04','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-05','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-07','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-08','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-09','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-10','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-11','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-12','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-14','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-15','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-16','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-17','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-18','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-19','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (2,'2026-12-21','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-11-23','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-11-24','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-11-25','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-11-26','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-11-27','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-11-28','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-11-30','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-01','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-02','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-03','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-04','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-05','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-07','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-08','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-09','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-10','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-11','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-12','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-14','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-15','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-16','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-17','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-18','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-19','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (3,'2026-12-21','10:00:00','18:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-11-23','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-11-24','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-11-25','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-11-26','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-11-27','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-11-28','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-11-30','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-01','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-02','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-03','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-04','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-05','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-07','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-08','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-09','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-10','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-11','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-12','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-14','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-15','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-16','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-17','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-18','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-19','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (4,'2026-12-21','12:00:00','20:00:00');
INSERT INTO customers (id,user_id,name,phone,email,address,preferences,preferred_stylist_id,preferred_services) VALUES (1,6,'Fatima Noor','0321-4444444','customer@blushbloom.test','Clifton, Karachi','Prefers organic products. Sensitive scalp.',1,'Haircut, Hair Spa');
INSERT INTO customers (id,user_id,name,phone,email,address,preferences,preferred_stylist_id,preferred_services) VALUES (2,NULL,'Ayesha Farooq','0333-1234567','ayesha@example.com','DHA Phase 6, Karachi','Likes natural makeup looks.',2,'Party Makeup');
INSERT INTO customers (id,user_id,name,phone,email,address,preferences,preferred_stylist_id,preferred_services) VALUES (3,NULL,'Rabia Hassan','0345-7654321','rabia@example.com','Gulshan-e-Iqbal, Karachi','Allergic to latex.',3,'Facial, Manicure');
INSERT INTO customers (id,user_id,name,phone,email,address,preferences,preferred_stylist_id,preferred_services) VALUES (4,NULL,'Mehwish Ali','0300-9876543','mehwish@example.com','PECHS, Karachi','Regular colour client.',4,'Hair Colour');
INSERT INTO customers (id,user_id,name,phone,email,address,preferences,preferred_stylist_id,preferred_services) VALUES (5,NULL,'Sadia Iqbal','0312-5551212','sadia@example.com','North Nazimabad, Karachi','',1,'Haircut');
INSERT INTO customers (id,user_id,name,phone,email,address,preferences,preferred_stylist_id,preferred_services) VALUES (6,NULL,'Laiba Shah','0322-8881234','laiba@example.com','Bahadurabad, Karachi','Bride-to-be, wedding in January.',2,'Bridal Makeup');
INSERT INTO suppliers (id,name,contact_person,phone,email,address) VALUES (1,'Glamour Beauty Supplies','Imran Qureshi','021-3456789','orders@glamoursupplies.test','Saddar, Karachi');
INSERT INTO suppliers (id,name,contact_person,phone,email,address) VALUES (2,'Pro Salon Distributors','Kamran Butt','021-3987654','sales@prosalon.test','Korangi, Karachi');
INSERT INTO suppliers (id,name,contact_person,phone,email,address) VALUES (3,'Nail Art House','Saima Yousuf','021-3112233','info@nailarthouse.test','Tariq Road, Karachi');
INSERT INTO products (id,supplier_id,name,sku,quantity,reorder_level,cost_price,sale_price) VALUES (1,1,'Professional Shampoo 1L','SH-001',24,8,900,1500);
INSERT INTO products (id,supplier_id,name,sku,quantity,reorder_level,cost_price,sale_price) VALUES (2,1,'Conditioner 1L','CN-001',3,8,950,1600);
INSERT INTO products (id,supplier_id,name,sku,quantity,reorder_level,cost_price,sale_price) VALUES (3,2,'Hair Colour Tube - Brown','HC-101',40,10,450,0);
INSERT INTO products (id,supplier_id,name,sku,quantity,reorder_level,cost_price,sale_price) VALUES (4,2,'Developer 20 Vol 1L','DV-020',6,6,600,0);
INSERT INTO products (id,supplier_id,name,sku,quantity,reorder_level,cost_price,sale_price) VALUES (5,1,'Hydra Facial Serum','FS-010',12,5,1800,3200);
INSERT INTO products (id,supplier_id,name,sku,quantity,reorder_level,cost_price,sale_price) VALUES (6,3,'Nail Polish - Lavender','NP-201',30,10,250,550);
INSERT INTO products (id,supplier_id,name,sku,quantity,reorder_level,cost_price,sale_price) VALUES (7,3,'Gel Remover 500ml','NR-050',4,6,400,750);
INSERT INTO products (id,supplier_id,name,sku,quantity,reorder_level,cost_price,sale_price) VALUES (8,2,'Keratin Treatment Kit','KT-300',8,4,4500,0);
INSERT INTO inventory_logs (product_id,change_qty,reason,user_id) VALUES (1,24,'Opening stock',1);
INSERT INTO inventory_logs (product_id,change_qty,reason,user_id) VALUES (2,3,'Opening stock',1);
INSERT INTO inventory_logs (product_id,change_qty,reason,user_id) VALUES (3,40,'Opening stock',1);
INSERT INTO inventory_logs (product_id,change_qty,reason,user_id) VALUES (4,6,'Opening stock',1);
INSERT INTO inventory_logs (product_id,change_qty,reason,user_id) VALUES (5,12,'Opening stock',1);
INSERT INTO inventory_logs (product_id,change_qty,reason,user_id) VALUES (6,30,'Opening stock',1);
INSERT INTO inventory_logs (product_id,change_qty,reason,user_id) VALUES (7,4,'Opening stock',1);
INSERT INTO inventory_logs (product_id,change_qty,reason,user_id) VALUES (8,8,'Opening stock',1);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (1,6,2,7,'2026-11-10','13:00:00','16:00:00','Completed',25000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (2,1,1,5,'2026-11-10','14:30:00','15:30:00','Completed',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (3,2,1,5,'2026-11-11','11:30:00','12:30:00','Completed',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (4,4,1,4,'2026-11-11','14:30:00','17:00:00','Completed',9000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (5,5,2,6,'2026-11-11','11:30:00','12:45:00','Completed',5000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (6,6,1,2,'2026-11-12','11:30:00','14:00:00','Cancelled',6000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (7,2,4,2,'2026-11-13','16:00:00','18:30:00','Completed',6000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (8,4,2,7,'2026-11-14','13:00:00','16:00:00','Completed',25000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (9,3,1,5,'2026-11-14','14:30:00','15:30:00','Cancelled',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (10,5,2,6,'2026-11-14','11:30:00','12:45:00','Cancelled',5000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (11,1,2,7,'2026-11-16','13:00:00','16:00:00','Cancelled',25000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (12,1,1,5,'2026-11-16','14:30:00','15:30:00','Cancelled',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (13,6,2,7,'2026-11-16','11:30:00','14:30:00','Cancelled',25000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (14,5,3,11,'2026-11-17','14:30:00','15:30:00','Completed',2200);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (15,2,3,10,'2026-11-17','10:00:00','10:45:00','Completed',1800);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (16,5,2,6,'2026-11-18','13:00:00','14:15:00','Completed',5000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (17,6,4,4,'2026-11-18','11:30:00','14:00:00','Completed',9000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (18,1,3,12,'2026-11-18','13:00:00','13:45:00','Completed',2500);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (19,3,4,3,'2026-11-19','16:00:00','19:00:00','Completed',12000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (20,1,4,5,'2026-11-19','11:30:00','12:30:00','Completed',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (21,6,3,10,'2026-11-19','13:00:00','13:45:00','Completed',1800);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (22,1,4,5,'2026-11-20','16:00:00','17:00:00','Completed',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (23,6,3,11,'2026-11-20','10:00:00','11:00:00','Completed',2200);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (24,6,1,13,'2026-11-20','10:00:00','10:15:00','Completed',300);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (25,6,4,4,'2026-11-21','16:00:00','18:30:00','Completed',9000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (26,4,3,8,'2026-11-21','10:00:00','11:00:00','Completed',3500);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (27,1,2,13,'2026-11-21','11:30:00','11:45:00','Completed',300);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (28,2,2,7,'2026-11-23','13:00:00','16:00:00','Completed',25000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (29,1,4,5,'2026-11-24','16:00:00','17:00:00','Completed',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (30,5,4,5,'2026-11-24','11:30:00','12:30:00','Completed',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (31,6,4,4,'2026-11-25','16:00:00','18:30:00','Completed',9000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (32,2,4,3,'2026-11-26','16:00:00','19:00:00','Completed',12000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (33,2,2,6,'2026-11-26','16:00:00','17:15:00','Completed',5000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (34,3,4,3,'2026-11-27','16:00:00','19:00:00','Completed',12000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (35,5,2,7,'2026-11-28','13:00:00','16:00:00','Completed',25000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (36,1,1,1,'2026-11-30','10:00:00','11:00:00','Confirmed',1500);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (37,2,2,6,'2026-11-30','11:30:00','12:45:00','Confirmed',5000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (38,3,3,8,'2026-11-30','13:00:00','14:00:00','Pending',3500);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (39,4,4,2,'2026-11-30','14:30:00','17:00:00','Confirmed',6000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (40,6,3,9,'2026-12-01','11:30:00','12:45:00','Pending',5500);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (41,4,4,5,'2026-12-02','13:00:00','14:00:00','Confirmed',3000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (42,4,4,2,'2026-12-03','14:30:00','17:00:00','Confirmed',6000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (43,1,1,2,'2026-12-04','16:00:00','18:30:00','Pending',6000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (44,1,4,3,'2026-12-05','10:00:00','13:00:00','Confirmed',12000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (45,1,1,1,'2026-12-07','13:00:00','14:00:00','Pending',1500);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (46,5,1,3,'2026-12-08','14:30:00','17:30:00','Pending',12000);
INSERT INTO appointments (id,customer_id,employee_id,service_id,appointment_date,start_time,end_time,status,price) VALUES (47,5,1,2,'2026-12-09','16:00:00','18:30:00','Confirmed',6000);
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (1,'INV-00001',1,6,25000,0,0,25000,'Paid','2026-11-10 16:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (1,25000,'Bank Transfer',2,'2026-11-10 16:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (2,1,25000,15,3750.0,'Unpaid','2026-11-10 16:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (2,'INV-00002',2,1,3000,0,0,3000,'Paid','2026-11-10 15:30:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (2,3000,'JazzCash',2,'2026-11-10 15:30:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (1,2,3000,12,360.0,'Unpaid','2026-11-10 15:30:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (3,'INV-00003',3,2,3000,0,0,3000,'Paid','2026-11-11 12:30:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (3,3000,'Cash',2,'2026-11-11 12:30:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (1,3,3000,12,360.0,'Unpaid','2026-11-11 12:30:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (4,'INV-00004',4,4,9000,0,0,9000,'Pending','2026-11-11 17:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (1,4,9000,12,1080.0,'Unpaid','2026-11-11 17:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (5,'INV-00005',5,5,5000,0,0,5000,'Paid','2026-11-11 12:45:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (5,5000,'Easypaisa',2,'2026-11-11 12:45:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (2,5,5000,15,750.0,'Unpaid','2026-11-11 12:45:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (6,'INV-00006',7,2,6000,0,0,6000,'Paid','2026-11-13 18:30:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (6,6000,'Bank Transfer',2,'2026-11-13 18:30:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,7,6000,12,720.0,'Unpaid','2026-11-13 18:30:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (7,'INV-00007',8,4,25000,0,0,25000,'Pending','2026-11-14 16:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (2,8,25000,15,3750.0,'Unpaid','2026-11-14 16:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (8,'INV-00008',14,5,2200,0,0,2200,'Pending','2026-11-17 15:30:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (3,14,2200,10,220.0,'Unpaid','2026-11-17 15:30:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (9,'INV-00009',15,2,1800,0,0,1800,'Paid','2026-11-17 10:45:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (9,1800,'Bank Transfer',2,'2026-11-17 10:45:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (3,15,1800,10,180.0,'Unpaid','2026-11-17 10:45:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (10,'INV-00010',16,5,5000,0,0,5000,'Paid','2026-11-18 14:15:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (10,5000,'Card',2,'2026-11-18 14:15:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (2,16,5000,15,750.0,'Unpaid','2026-11-18 14:15:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (11,'INV-00011',17,6,9000,0,0,9000,'Paid','2026-11-18 14:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (11,9000,'Card',2,'2026-11-18 14:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,17,9000,12,1080.0,'Unpaid','2026-11-18 14:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (12,'INV-00012',18,1,2500,0,0,2500,'Paid','2026-11-18 13:45:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (12,2500,'JazzCash',2,'2026-11-18 13:45:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (3,18,2500,10,250.0,'Unpaid','2026-11-18 13:45:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (13,'INV-00013',19,3,12000,0,0,12000,'Paid','2026-11-19 19:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (13,12000,'JazzCash',2,'2026-11-19 19:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,19,12000,12,1440.0,'Unpaid','2026-11-19 19:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (14,'INV-00014',20,1,3000,0,0,3000,'Paid','2026-11-19 12:30:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (14,3000,'JazzCash',2,'2026-11-19 12:30:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,20,3000,12,360.0,'Unpaid','2026-11-19 12:30:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (15,'INV-00015',21,6,1800,0,0,1800,'Paid','2026-11-19 13:45:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (15,1800,'Cash',2,'2026-11-19 13:45:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (3,21,1800,10,180.0,'Unpaid','2026-11-19 13:45:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (16,'INV-00016',22,1,3000,0,0,3000,'Paid','2026-11-20 17:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (16,3000,'Bank Transfer',2,'2026-11-20 17:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,22,3000,12,360.0,'Unpaid','2026-11-20 17:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (17,'INV-00017',23,6,2200,0,0,2200,'Paid','2026-11-20 11:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (17,2200,'Card',2,'2026-11-20 11:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (3,23,2200,10,220.0,'Unpaid','2026-11-20 11:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (18,'INV-00018',24,6,300,0,0,300,'Paid','2026-11-20 10:15:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (18,300,'Card',2,'2026-11-20 10:15:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (1,24,300,12,36.0,'Unpaid','2026-11-20 10:15:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (19,'INV-00019',25,6,9000,0,0,9000,'Paid','2026-11-21 18:30:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (19,9000,'JazzCash',2,'2026-11-21 18:30:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,25,9000,12,1080.0,'Unpaid','2026-11-21 18:30:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (20,'INV-00020',26,4,3500,0,0,3500,'Paid','2026-11-21 11:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (20,3500,'Card',2,'2026-11-21 11:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (3,26,3500,10,350.0,'Unpaid','2026-11-21 11:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (21,'INV-00021',27,1,300,0,0,300,'Paid','2026-11-21 11:45:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (21,300,'Card',2,'2026-11-21 11:45:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (2,27,300,15,45.0,'Unpaid','2026-11-21 11:45:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (22,'INV-00022',28,2,25000,0,0,25000,'Paid','2026-11-23 16:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (22,25000,'Easypaisa',2,'2026-11-23 16:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (2,28,25000,15,3750.0,'Unpaid','2026-11-23 16:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (23,'INV-00023',29,1,3000,0,0,3000,'Paid','2026-11-24 17:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (23,3000,'Card',2,'2026-11-24 17:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,29,3000,12,360.0,'Unpaid','2026-11-24 17:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (24,'INV-00024',30,5,3000,0,0,3000,'Paid','2026-11-24 12:30:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (24,3000,'Easypaisa',2,'2026-11-24 12:30:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,30,3000,12,360.0,'Unpaid','2026-11-24 12:30:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (25,'INV-00025',31,6,9000,0,0,9000,'Paid','2026-11-25 18:30:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (25,9000,'Cash',2,'2026-11-25 18:30:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,31,9000,12,1080.0,'Unpaid','2026-11-25 18:30:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (26,'INV-00026',32,2,12000,0,0,12000,'Paid','2026-11-26 19:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (26,12000,'Bank Transfer',2,'2026-11-26 19:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,32,12000,12,1440.0,'Unpaid','2026-11-26 19:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (27,'INV-00027',33,2,5000,0,0,5000,'Paid','2026-11-26 17:15:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (27,5000,'Card',2,'2026-11-26 17:15:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (2,33,5000,15,750.0,'Unpaid','2026-11-26 17:15:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (28,'INV-00028',34,3,12000,0,0,12000,'Paid','2026-11-27 19:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (28,12000,'Bank Transfer',2,'2026-11-27 19:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (4,34,12000,12,1440.0,'Unpaid','2026-11-27 19:00:00');
INSERT INTO invoices (id,invoice_number,appointment_id,customer_id,subtotal,discount,tax,total,status,created_at) VALUES (29,'INV-00029',35,5,25000,0,0,25000,'Paid','2026-11-28 16:00:00');
INSERT INTO payments (invoice_id,amount,method,received_by,paid_at) VALUES (29,25000,'Bank Transfer',2,'2026-11-28 16:00:00');
INSERT INTO commissions (employee_id,appointment_id,service_amount,percent,amount,status,created_at) VALUES (2,35,25000,15,3750.0,'Unpaid','2026-11-28 16:00:00');
INSERT INTO feedback (name,email,rating,message,is_published) VALUES ('Fatima Noor','customer@blushbloom.test',5,'Absolutely loved my haircut! The ambiance is so calming and the staff is wonderful.',1);
INSERT INTO feedback (name,email,rating,message,is_published) VALUES ('Ayesha Farooq','ayesha@example.com',5,'Maryam did my party makeup and I received so many compliments. Highly recommend!',1);
INSERT INTO feedback (name,email,rating,message,is_published) VALUES ('Rabia Hassan','rabia@example.com',4,'Lovely facial and very hygienic setup. Will come back soon.',1);
INSERT INTO feedback (name,email,rating,message,is_published) VALUES ('Mehwish Ali','mehwish@example.com',5,'Best colour work in town. Nida is a true artist.',1);
INSERT INTO feedback (name,email,rating,message,is_published) VALUES ('Sadia Iqbal','sadia@example.com',4,'Great service, slightly busy on weekends so book ahead.',0);
INSERT INTO settings (skey,svalue) VALUES ('salon_name','Blush & Bloom - Beauty & Salon');
INSERT INTO settings (skey,svalue) VALUES ('tagline','Where beauty blossoms');
INSERT INTO settings (skey,svalue) VALUES ('phone','+92 300 1234567');
INSERT INTO settings (skey,svalue) VALUES ('email','hello@blushbloom.test');
INSERT INTO settings (skey,svalue) VALUES ('address','Shop 12, Elegance Plaza, Khayaban-e-Ittehad, DHA Phase 6, Karachi, Pakistan');
INSERT INTO settings (skey,svalue) VALUES ('hours','Mon-Sat: 10:00 AM - 8:00 PM | Sun: Closed');
INSERT INTO settings (skey,svalue) VALUES ('currency','Rs.');
INSERT INTO settings (skey,svalue) VALUES ('tax_percent','0');
INSERT INTO settings (skey,svalue) VALUES ('payment_methods','Cash,Card,Bank Transfer,Easypaisa,JazzCash');
INSERT INTO settings (skey,svalue) VALUES ('open_time','10:00:00');
INSERT INTO settings (skey,svalue) VALUES ('close_time','20:00:00');
INSERT INTO settings (skey,svalue) VALUES ('slot_minutes','30');
INSERT INTO settings (skey,svalue) VALUES ('map_embed','https://www.google.com/maps?q=DHA+Phase+6+Karachi&output=embed');
INSERT INTO settings (skey,svalue) VALUES ('about','Blush & Bloom is a luxury beauty salon dedicated to helping every guest feel confident and radiant. Our expert stylists, premium products and serene atmosphere make every visit a pampering experience.');
INSERT INTO settings (skey,svalue) VALUES ('smtp_enabled','0');
INSERT INTO settings (skey,svalue) VALUES ('mail_from','hello@blushbloom.test');
INSERT INTO settings (skey,svalue) VALUES ('sms_enabled','0');
INSERT INTO settings (skey,svalue) VALUES ('ical_token','blushbloom-demo-token');
INSERT INTO offers (title,description,badge) VALUES ('Bridal Season Special','Book a bridal package this month and get a free pre-bridal facial.','20% OFF');
INSERT INTO offers (title,description,badge) VALUES ('Weekday Glow','Enjoy 15% off on facials from Monday to Thursday.','15% OFF');
INSERT INTO offers (title,description,badge) VALUES ('Refer a Friend','Bring a friend and both of you get a complimentary hair spa upgrade.','FREE UPGRADE');
INSERT INTO packages (name,description,includes,price) VALUES ('Classic Bride','Elegant bridal look for your big day.','Bridal makeup
Hair styling
Dupatta setting
Signature facial (2 days before)',25000);
INSERT INTO packages (name,description,includes,price) VALUES ('Royal Bride','Our most loved package for a complete transformation.','Bridal makeup with lashes
Hair styling & extensions
Hydra Glow facial
Manicure & pedicure
Pre-bridal hair spa',45000);
INSERT INTO packages (name,description,includes,price) VALUES ('Bridal Party','Gorgeous looks for the bride''s family and friends.','Party makeup x3
Hair styling x3
Blow dry
Complimentary refreshments',18000);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Elegant Updo','Hair','assets/img/gallery/g1.svg',1);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Glam','Bridal','assets/img/gallery/g2.svg',2);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Soft Glam Makeup','Makeup','assets/img/gallery/g3.svg',3);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Balayage Blonde','Hair','assets/img/gallery/g4.svg',4);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Lavender Nails','Nails','assets/img/gallery/g5.svg',5);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Glow Facial','Skin','assets/img/gallery/g6.svg',6);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Salon Interior','Salon','assets/img/gallery/g7.svg',7);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Mehndi Look','Bridal','assets/img/gallery/g8.svg',8);
INSERT INTO activity_log (user_id,action) VALUES (1,'System installed with sample data');


-- More services + pictures
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (14,'Hair','Kids Haircut','Gentle, fun haircut for children under 12.',800,30,'assets/img/services/s14.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (15,'Hair','Men''s Haircut','Clean, modern cut with neck trim and styling.',1000,30,'assets/img/services/s15.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (16,'Hair','Hair Trimming','Light trim to remove split ends and keep your length.',700,30,'assets/img/services/s16.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (17,'Hair','Hair Wash & Blow Dry','Relaxing wash with conditioning and a smooth blow dry.',1000,40,'assets/img/services/s17.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (18,'Hair','Hair Styling & Curls','Waves, curls or sleek straight styling for any occasion.',2000,45,'assets/img/services/s18.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (19,'Hair','Hair Straightening (Iron)','Heat styling for a sleek, shiny straight finish.',1500,40,'assets/img/services/s19.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (20,'Hair','Hair Rebonding','Permanent straightening for silky, pin-straight hair.',12000,240,'assets/img/services/s20.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (21,'Hair','Hair Smoothening','Long-lasting smoothening for soft, manageable hair.',10000,200,'assets/img/services/s21.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (22,'Hair','Protein Treatment','Strengthening treatment that repairs dry, damaged hair.',5000,90,'assets/img/services/s22.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (23,'Hair','Hair Botox','Deep repair treatment for frizz control and shine.',11000,180,'assets/img/services/s23.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (24,'Hair','Partial Highlights','Face-framing highlights for a subtle lift.',6000,120,'assets/img/services/s24.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (25,'Hair','Root Touch-up','Colour touch-up for regrowth, perfectly blended.',3500,75,'assets/img/services/s25.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (26,'Hair','Henna Application','Natural henna colour and conditioning treatment.',2500,90,'assets/img/services/s26.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (27,'Hair','Scalp Treatment','Deep cleansing scalp therapy for a healthy hair base.',3500,60,'assets/img/services/s27.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (28,'Hair','Hair Extensions','Clip-in or tape-in extensions for length and volume.',8000,120,'assets/img/services/s28.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (29,'Hair','Hair Oil Massage','Warm oil head massage for relaxation and growth.',1200,30,'assets/img/services/s29.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (30,'Hair','Dandruff Treatment','Targeted treatment to clear dandruff and soothe the scalp.',3000,60,'assets/img/services/s30.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (31,'Hair','Hair Fall Treatment','Nourishing programme to reduce hair fall and boost strength.',4500,75,'assets/img/services/s31.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (32,'Hair','Party Hairstyle','Elegant updos, braids and curls for events.',3000,60,'assets/img/services/s32.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (33,'Hair','Bridal Hairstyle','Stunning bridal hairstyle with accessories setting.',8000,120,'assets/img/services/s33.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (34,'Hair','Hair Braiding','Classic and fancy braids, French or fishtail.',1500,40,'assets/img/services/s34.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (35,'Makeup','Engagement Makeup','Soft, glowing makeup for your engagement ceremony.',15000,150,'assets/img/services/s35.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (36,'Makeup','Mehndi Makeup','Bright, festive makeup for mehndi night.',12000,120,'assets/img/services/s36.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (37,'Makeup','Walima Makeup','Elegant, radiant look for the walima celebration.',20000,150,'assets/img/services/s37.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (38,'Makeup','HD Makeup','High-definition makeup that photographs beautifully.',8000,90,'assets/img/services/s38.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (39,'Makeup','Airbrush Makeup','Lightweight airbrushed finish for flawless skin.',12000,100,'assets/img/services/s39.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (40,'Makeup','Natural Day Makeup','Fresh, natural look for daytime events.',3000,45,'assets/img/services/s40.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (41,'Makeup','Eye Makeup','Smokey, glitter or classic eye looks.',2000,30,'assets/img/services/s41.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (42,'Makeup','Lash Extensions','Semi-permanent lashes for fuller, longer lashes.',4000,90,'assets/img/services/s42.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (43,'Makeup','Saree & Dupatta Draping','Professional draping and pinning for a perfect fit.',1500,30,'assets/img/services/s43.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (44,'Makeup','Makeup Lesson','One-to-one lesson to learn your own best look.',6000,90,'assets/img/services/s44.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (45,'Skin','Fruit Facial','Refreshing fruit facial for soft, nourished skin.',2500,50,'assets/img/services/s45.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (46,'Skin','Gold Facial','Luxurious gold facial for a radiant glow.',4500,60,'assets/img/services/s46.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (47,'Skin','Skin Brightening Facial','Brightening treatment for an even, luminous complexion.',5000,60,'assets/img/services/s47.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (48,'Skin','Anti-Acne Facial','Deep cleanse that calms breakouts and clears pores.',4000,60,'assets/img/services/s48.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (49,'Skin','Anti-Aging Facial','Firming facial that reduces fine lines and boosts collagen.',6500,75,'assets/img/services/s49.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (50,'Skin','Deep Cleansing Facial','Thorough cleansing and extraction for clear skin.',2800,50,'assets/img/services/s50.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (51,'Skin','Face Clean-up','Quick cleansing, scrub and massage.',1500,30,'assets/img/services/s51.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (52,'Skin','Chemical Peel','Gentle peel to renew skin and fade pigmentation.',6000,45,'assets/img/services/s52.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (53,'Skin','Microdermabrasion','Exfoliating treatment for smoother, brighter skin.',7000,60,'assets/img/services/s53.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (54,'Skin','Dermaplaning','Removes dead skin and peach fuzz for instant glow.',4500,45,'assets/img/services/s54.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (55,'Skin','Skin Polishing','Polishing treatment for soft, even-toned skin.',3500,50,'assets/img/services/s55.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (56,'Skin','Face Bleach','Gentle bleach to lighten facial hair and brighten.',1200,25,'assets/img/services/s56.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (57,'Skin','De-Tan Treatment','Removes sun tan and restores natural skin tone.',1800,40,'assets/img/services/s57.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (58,'Nails','Gel Polish','Long-lasting glossy gel polish, chip-free for weeks.',2500,45,'assets/img/services/s58.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (59,'Nails','French Manicure','Timeless French tips with a polished finish.',2200,50,'assets/img/services/s59.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (60,'Nails','Paraffin Manicure','Warm paraffin wax manicure for silky soft hands.',2800,55,'assets/img/services/s60.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (61,'Nails','Paraffin Pedicure','Warm paraffin pedicure for soft, smooth feet.',3200,65,'assets/img/services/s61.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (62,'Nails','Medicated Pedicure','Deep-care pedicure for cracked heels and tired feet.',3500,70,'assets/img/services/s62.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (63,'Nails','Acrylic Nail Extensions','Full set of acrylic extensions in your shape and length.',5000,120,'assets/img/services/s63.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (64,'Nails','Gel Nail Extensions','Lightweight, natural-looking gel extensions.',4500,110,'assets/img/services/s64.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (65,'Nails','Nail Art','Custom nail art, stones and designs.',1500,45,'assets/img/services/s65.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (66,'Nails','Nail Removal','Safe removal of gel, acrylic or extensions.',800,30,'assets/img/services/s66.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (67,'Body','Full Body Wax','Complete smooth skin treatment, head to toe.',7000,90,'assets/img/services/s67.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (68,'Body','Full Arms Wax','Smooth arms with gentle waxing.',1200,25,'assets/img/services/s68.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (69,'Body','Full Legs Wax','Smooth legs with gentle waxing.',1800,35,'assets/img/services/s69.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (70,'Body','Half Legs Wax','Smooth lower legs.',1200,25,'assets/img/services/s70.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (71,'Body','Underarms Wax','Quick and comfortable underarm waxing.',500,15,'assets/img/services/s71.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (72,'Body','Face Waxing','Gentle waxing for the face.',800,20,'assets/img/services/s72.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (73,'Body','Upper Lip Threading','Precise upper lip hair removal.',150,10,'assets/img/services/s73.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (74,'Body','Forehead Threading','Quick and neat forehead threading.',150,10,'assets/img/services/s74.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (75,'Body','Full Face Threading','Eyebrows, upper lip, forehead and sides.',700,25,'assets/img/services/s75.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (76,'Body','Body Polishing','Full body polish for soft, glowing skin.',6500,90,'assets/img/services/s76.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (77,'Body','Body Scrub','Exfoliating scrub that leaves skin smooth.',4500,60,'assets/img/services/s77.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (78,'Spa','Full Body Massage','Relaxing full body massage with warm oils.',5000,60,'assets/img/services/s78.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (79,'Spa','Aromatherapy Massage','Essential-oil massage to melt away stress.',6000,75,'assets/img/services/s79.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (80,'Spa','Head & Shoulder Massage','Quick relief for tension in head, neck and shoulders.',2000,30,'assets/img/services/s80.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (81,'Spa','Foot Reflexology','Pressure-point foot massage for deep relaxation.',2500,40,'assets/img/services/s81.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (82,'Spa','Hot Stone Massage','Heated stones to ease sore muscles.',7000,75,'assets/img/services/s82.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (83,'Bridal','Pre-Bridal Glow Treatment','Complete skin and body prep before the big day.',15000,180,'assets/img/services/s83.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (84,'Bridal','Bridal Facial','Special facial for a flawless bridal glow.',8000,75,'assets/img/services/s84.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (85,'Bridal','Bridal Manicure & Pedicure','Luxury hand and foot care for the bride.',5000,100,'assets/img/services/s85.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (86,'Bridal','Bridal Waxing','Full body waxing for brides.',6000,75,'assets/img/services/s86.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (87,'Mehndi','Simple Mehndi','Light, elegant henna designs for hands.',1500,45,'assets/img/services/s87.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (88,'Mehndi','Arabic Mehndi','Flowing Arabic patterns for hands and feet.',3000,60,'assets/img/services/s88.svg',0,1);
INSERT INTO services (id,category,name,description,price,duration_minutes,image,is_featured,is_active) VALUES (89,'Mehndi','Bridal Mehndi','Detailed bridal henna for hands and feet.',8000,180,'assets/img/services/s89.svg',0,1);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,14);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,14);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,15);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,15);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,16);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,16);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,17);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,17);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,18);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,18);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,19);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,19);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,20);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,20);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,21);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,21);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,22);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,22);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,23);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,23);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,24);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,24);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,25);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,25);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,26);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,26);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,27);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,27);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,28);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,28);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,29);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,29);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,30);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,30);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,31);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,31);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,32);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,32);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,33);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,33);
INSERT INTO employee_services (employee_id,service_id) VALUES (1,34);
INSERT INTO employee_services (employee_id,service_id) VALUES (4,34);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,35);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,36);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,37);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,38);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,39);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,40);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,41);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,42);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,43);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,44);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,45);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,46);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,47);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,48);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,49);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,50);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,51);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,52);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,53);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,54);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,55);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,56);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,57);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,58);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,59);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,60);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,61);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,62);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,63);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,64);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,65);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,66);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,67);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,68);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,69);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,70);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,71);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,72);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,73);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,74);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,75);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,76);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,77);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,78);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,79);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,80);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,81);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,82);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,83);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,83);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,84);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,84);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,85);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,85);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,86);
INSERT INTO employee_services (employee_id,service_id) VALUES (3,86);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,87);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,88);
INSERT INTO employee_services (employee_id,service_id) VALUES (2,89);
UPDATE services SET image='assets/img/services/s1.svg' WHERE id=1;
UPDATE services SET image='assets/img/services/s2.svg' WHERE id=2;
UPDATE services SET image='assets/img/services/s3.svg' WHERE id=3;
UPDATE services SET image='assets/img/services/s4.svg' WHERE id=4;
UPDATE services SET image='assets/img/services/s5.svg' WHERE id=5;
UPDATE services SET image='assets/img/services/s6.svg' WHERE id=6;
UPDATE services SET image='assets/img/services/s7.svg' WHERE id=7;
UPDATE services SET image='assets/img/services/s8.svg' WHERE id=8;
UPDATE services SET image='assets/img/services/s9.svg' WHERE id=9;
UPDATE services SET image='assets/img/services/s10.svg' WHERE id=10;
UPDATE services SET image='assets/img/services/s11.svg' WHERE id=11;
UPDATE services SET image='assets/img/services/s12.svg' WHERE id=12;
UPDATE services SET image='assets/img/services/s13.svg' WHERE id=13;
UPDATE gallery SET image_url='assets/img/gallery/g1.svg' WHERE title='Elegant Updo';
UPDATE gallery SET image_url='assets/img/gallery/g2.svg' WHERE title='Bridal Glam';
UPDATE gallery SET image_url='assets/img/gallery/g3.svg' WHERE title='Soft Glam Makeup';
UPDATE gallery SET image_url='assets/img/gallery/g4.svg' WHERE title='Balayage Blonde';
UPDATE gallery SET image_url='assets/img/gallery/g5.svg' WHERE title='Lavender Nails';
UPDATE gallery SET image_url='assets/img/gallery/g6.svg' WHERE title='Glow Facial';
UPDATE gallery SET image_url='assets/img/gallery/g7.svg' WHERE title='Salon Interior';
UPDATE gallery SET image_url='assets/img/gallery/g8.svg' WHERE title='Bridal Mehndi Look';
UPDATE employees SET photo='assets/img/team/t1.svg' WHERE id=1 AND (photo IS NULL OR photo='');
UPDATE employees SET photo='assets/img/team/t2.svg' WHERE id=2 AND (photo IS NULL OR photo='');
UPDATE employees SET photo='assets/img/team/t3.svg' WHERE id=3 AND (photo IS NULL OR photo='');
UPDATE employees SET photo='assets/img/team/t4.svg' WHERE id=4 AND (photo IS NULL OR photo='');

-- More gallery pictures
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Sleek Straight Hair','Hair','assets/img/gallery/g9.svg',9);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Rose Gold Colour','Hair','assets/img/gallery/g10.svg',10);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Curls & Waves','Hair','assets/img/gallery/g11.svg',11);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Updo','Bridal','assets/img/gallery/g12.svg',12);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Royal Bridal Look','Bridal','assets/img/gallery/g13.svg',13);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Engagement Glow','Makeup','assets/img/gallery/g14.svg',14);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Smokey Eyes','Makeup','assets/img/gallery/g15.svg',15);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Party Glam','Makeup','assets/img/gallery/g16.svg',16);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Gel Nail Art','Nails','assets/img/gallery/g17.svg',17);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('French Tips','Nails','assets/img/gallery/g18.svg',18);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Gold Facial Glow','Skin','assets/img/gallery/g19.svg',19);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Hydra Facial Session','Skin','assets/img/gallery/g20.svg',20);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Relaxing Massage','Spa','assets/img/gallery/g21.svg',21);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Reception & Lounge','Salon','assets/img/gallery/g22.svg',22);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Styling Stations','Salon','assets/img/gallery/g23.svg',23);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Arabic Mehndi','Mehndi','assets/img/gallery/g24.svg',24);


-- Team, shifts, gallery, feedback
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (5,NULL,'Sidra Javed','Senior Hair Stylist','0300-5550105','sidra@blushbloom.test','Creative cuts and styling with a flair for modern, easy-care looks.','assets/img/team/t5.svg',12,'2020-02-10',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 5, id FROM services WHERE is_active=1 AND (category='Hair' AND (name LIKE '%cut%' OR name LIKE '%Blow%' OR name LIKE '%Styl%' OR name LIKE '%Trim%' OR name LIKE '%Straight%' OR name LIKE '%Braid%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (6,NULL,'Kiran Basit','Hair Stylist','0300-5550106','kiran@blushbloom.test','Specialist in layered cuts, curls and everyday party styling.','assets/img/team/t6.svg',10,'2021-05-03',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 6, id FROM services WHERE is_active=1 AND (category='Hair' AND (name LIKE '%cut%' OR name LIKE '%Wash%' OR name LIKE '%Styl%' OR name LIKE '%Curl%' OR name LIKE '%Trim%' OR name LIKE '%Oil%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (7,NULL,'Areeba Qadir','Hair Colour Expert','0300-5550107','areeba@blushbloom.test','Balayage, highlights and fashion colours with healthy-hair care.','assets/img/team/t7.svg',14,'2019-09-20',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 7, id FROM services WHERE is_active=1 AND (category='Hair' AND (name LIKE '%Colour%' OR name LIKE '%Highlight%' OR name LIKE '%Balayage%' OR name LIKE '%Root%' OR name LIKE '%Henna%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (8,NULL,'Sana Rehman','Hair Treatment Specialist','0300-5550108','sana@blushbloom.test','Keratin, botox, rebonding and repair treatments for damaged hair.','assets/img/team/t8.svg',14,'2018-11-12',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 8, id FROM services WHERE is_active=1 AND (category='Hair' AND (name LIKE '%Keratin%' OR name LIKE '%Smooth%' OR name LIKE '%Botox%' OR name LIKE '%Protein%' OR name LIKE '%Rebond%' OR name LIKE '%Scalp%' OR name LIKE '%Dandruff%' OR name LIKE '%Fall%' OR name LIKE '%Spa%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (9,NULL,'Bushra Naeem','Bridal Hair Stylist','0300-5550109','bushra@blushbloom.test','Bridal and party hairstyles, extensions and finishing touches.','assets/img/team/t9.svg',15,'2019-01-15',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 9, id FROM services WHERE is_active=1 AND (category='Hair' AND (name LIKE '%Bridal%' OR name LIKE '%Party%' OR name LIKE '%Extension%' OR name LIKE '%Styl%' OR name LIKE '%Braid%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (10,NULL,'Mahnoor Aslam','Makeup Artist','0300-5550110','mahnoor@blushbloom.test','Natural, HD and glam makeup that lasts through the longest events.','assets/img/team/t10.svg',14,'2020-07-01',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 10, id FROM services WHERE is_active=1 AND (category='Makeup' AND (name LIKE '%Party%' OR name LIKE '%HD%' OR name LIKE '%Natural%' OR name LIKE '%Eye%' OR name LIKE '%Lash%' OR name LIKE '%Engagement%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (11,NULL,'Iqra Shahid','Bridal Makeup Artist','0300-5550111','iqra@blushbloom.test','Award-winning bridal looks - soft, radiant and camera-ready.','assets/img/team/t11.svg',16,'2017-03-22',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 11, id FROM services WHERE is_active=1 AND (category IN ('Makeup','Bridal') AND (name LIKE '%Bridal%' OR name LIKE '%Walima%' OR name LIKE '%Engagement%' OR name LIKE '%Mehndi Makeup%' OR name LIKE '%Airbrush%' OR name LIKE '%Drap%' OR name LIKE '%Pre-Bridal%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (12,NULL,'Hajra Mirza','Makeup Artist','0300-5550112','hajra@blushbloom.test','Evening glam, airbrush finishes and makeup lessons.','assets/img/team/t12.svg',13,'2021-10-18',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 12, id FROM services WHERE is_active=1 AND (category='Makeup' AND (name LIKE '%Airbrush%' OR name LIKE '%HD%' OR name LIKE '%Party%' OR name LIKE '%Lesson%' OR name LIKE '%Eye%' OR name LIKE '%Lash%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (13,NULL,'Noor Fatima','Facial & Skin Therapist','0300-5550113','noor@blushbloom.test','Facials and skin treatments tailored to your skin type.','assets/img/team/t13.svg',11,'2020-04-06',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 13, id FROM services WHERE is_active=1 AND (category='Skin' AND (name LIKE '%Facial%' OR name LIKE '%Clean%' OR name LIKE '%Bleach%' OR name LIKE '%Polish%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (14,NULL,'Anam Chaudhry','Skin Care Specialist','0300-5550114','anam@blushbloom.test','Peels, dermaplaning and corrective treatments for clear, glowing skin.','assets/img/team/t14.svg',12,'2019-08-30',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 14, id FROM services WHERE is_active=1 AND (category IN ('Skin') AND (name LIKE '%Peel%' OR name LIKE '%Derma%' OR name LIKE '%Acne%' OR name LIKE '%Aging%' OR name LIKE '%Tan%' OR name LIKE '%Brighten%') OR name = 'Bridal Facial');
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (15,NULL,'Rimsha Khalid','Nail Technician','0300-5550115','rimsha@blushbloom.test','Precise manicures, pedicures and long-lasting gel finishes.','assets/img/team/t15.svg',10,'2021-02-14',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 15, id FROM services WHERE is_active=1 AND (category='Nails' AND (name LIKE '%Manicure%' OR name LIKE '%Pedicure%' OR name LIKE '%Gel Polish%' OR name LIKE '%Removal%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (16,NULL,'Alina Yousaf','Nail Artist','0300-5550116','alina@blushbloom.test','Acrylic and gel extensions with creative nail art.','assets/img/team/t16.svg',11,'2022-01-10',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 16, id FROM services WHERE is_active=1 AND (category='Nails' AND (name LIKE '%Extension%' OR name LIKE '%Art%' OR name LIKE '%Gel%' OR name LIKE '%French%'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (17,NULL,'Samina Butt','Spa & Massage Therapist','0300-5550117','samina@blushbloom.test','Deeply relaxing massage and body treatments.','assets/img/team/t17.svg',12,'2018-06-25',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 17, id FROM services WHERE is_active=1 AND (category IN ('Spa') OR name IN ('Body Polishing','Body Scrub'));
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (18,NULL,'Farah Zahid','Waxing & Threading Specialist','0300-5550118','farah@blushbloom.test','Gentle, quick and hygienic waxing and threading.','assets/img/team/t18.svg',10,'2020-12-01',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 18, id FROM services WHERE is_active=1 AND (category='Body' AND (name LIKE '%Wax%' OR name LIKE '%Thread%') OR name = 'Bridal Waxing' OR name = 'Threading & Eyebrows');
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (19,NULL,'Tahira Begum','Mehndi Artist','0300-5550119','tahira@blushbloom.test','Traditional, Arabic and bridal henna with fine detail work.','assets/img/team/t19.svg',13,'2016-09-09',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 19, id FROM services WHERE is_active=1 AND (category='Mehndi');
INSERT INTO employees (id,user_id,name,position,phone,email,bio,photo,commission_percent,hire_date,is_active) VALUES (20,NULL,'Komal Riaz','Kids & Men''s Stylist','0300-5550120','komal@blushbloom.test','Friendly cuts and grooming for kids and men.','assets/img/team/t20.svg',9,'2022-06-20',1);
INSERT INTO employee_services (employee_id,service_id) SELECT 20, id FROM services WHERE is_active=1 AND (name LIKE 'Kids Haircut' OR name LIKE 'Men%Haircut' OR name IN ('Hair Trimming','Hair Wash & Blow Dry','Hair Oil Massage','Head & Shoulder Massage','Full Face Threading'));
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (5,'2026-12-01','10:00:00','18:00:00'),(6,'2026-12-01','12:00:00','20:00:00'),(7,'2026-12-01','10:00:00','18:00:00'),(8,'2026-12-01','12:00:00','20:00:00'),(9,'2026-12-01','10:00:00','18:00:00'),(10,'2026-12-01','12:00:00','20:00:00'),(11,'2026-12-01','10:00:00','18:00:00'),(12,'2026-12-01','12:00:00','20:00:00'),(13,'2026-12-01','10:00:00','18:00:00'),(14,'2026-12-01','12:00:00','20:00:00'),(15,'2026-12-01','10:00:00','18:00:00'),(16,'2026-12-01','12:00:00','20:00:00'),(17,'2026-12-01','10:00:00','18:00:00'),(18,'2026-12-01','12:00:00','20:00:00'),(19,'2026-12-01','10:00:00','18:00:00'),(20,'2026-12-01','12:00:00','20:00:00'),(5,'2026-12-02','10:00:00','18:00:00'),(6,'2026-12-02','12:00:00','20:00:00'),(7,'2026-12-02','10:00:00','18:00:00'),(8,'2026-12-02','12:00:00','20:00:00'),(9,'2026-12-02','10:00:00','18:00:00'),(10,'2026-12-02','12:00:00','20:00:00'),(11,'2026-12-02','10:00:00','18:00:00'),(12,'2026-12-02','12:00:00','20:00:00'),(13,'2026-12-02','10:00:00','18:00:00'),(14,'2026-12-02','12:00:00','20:00:00'),(15,'2026-12-02','10:00:00','18:00:00'),(16,'2026-12-02','12:00:00','20:00:00'),(17,'2026-12-02','10:00:00','18:00:00'),(18,'2026-12-02','12:00:00','20:00:00'),(19,'2026-12-02','10:00:00','18:00:00'),(20,'2026-12-02','12:00:00','20:00:00'),(5,'2026-12-03','10:00:00','18:00:00'),(6,'2026-12-03','12:00:00','20:00:00'),(7,'2026-12-03','10:00:00','18:00:00'),(8,'2026-12-03','12:00:00','20:00:00'),(9,'2026-12-03','10:00:00','18:00:00'),(10,'2026-12-03','12:00:00','20:00:00'),(11,'2026-12-03','10:00:00','18:00:00'),(12,'2026-12-03','12:00:00','20:00:00'),(13,'2026-12-03','10:00:00','18:00:00'),(14,'2026-12-03','12:00:00','20:00:00'),(15,'2026-12-03','10:00:00','18:00:00'),(16,'2026-12-03','12:00:00','20:00:00'),(17,'2026-12-03','10:00:00','18:00:00'),(18,'2026-12-03','12:00:00','20:00:00'),(19,'2026-12-03','10:00:00','18:00:00'),(20,'2026-12-03','12:00:00','20:00:00'),(5,'2026-12-04','10:00:00','18:00:00'),(6,'2026-12-04','12:00:00','20:00:00'),(7,'2026-12-04','10:00:00','18:00:00'),(8,'2026-12-04','12:00:00','20:00:00'),(9,'2026-12-04','10:00:00','18:00:00'),(10,'2026-12-04','12:00:00','20:00:00'),(11,'2026-12-04','10:00:00','18:00:00'),(12,'2026-12-04','12:00:00','20:00:00'),(13,'2026-12-04','10:00:00','18:00:00'),(14,'2026-12-04','12:00:00','20:00:00'),(15,'2026-12-04','10:00:00','18:00:00'),(16,'2026-12-04','12:00:00','20:00:00'),(17,'2026-12-04','10:00:00','18:00:00'),(18,'2026-12-04','12:00:00','20:00:00'),(19,'2026-12-04','10:00:00','18:00:00'),(20,'2026-12-04','12:00:00','20:00:00'),(5,'2026-12-05','10:00:00','18:00:00'),(6,'2026-12-05','12:00:00','20:00:00'),(7,'2026-12-05','10:00:00','18:00:00'),(8,'2026-12-05','12:00:00','20:00:00'),(9,'2026-12-05','10:00:00','18:00:00'),(10,'2026-12-05','12:00:00','20:00:00'),(11,'2026-12-05','10:00:00','18:00:00'),(12,'2026-12-05','12:00:00','20:00:00'),(13,'2026-12-05','10:00:00','18:00:00'),(14,'2026-12-05','12:00:00','20:00:00'),(15,'2026-12-05','10:00:00','18:00:00'),(16,'2026-12-05','12:00:00','20:00:00'),(17,'2026-12-05','10:00:00','18:00:00'),(18,'2026-12-05','12:00:00','20:00:00'),(19,'2026-12-05','10:00:00','18:00:00'),(20,'2026-12-05','12:00:00','20:00:00'),(5,'2026-12-07','10:00:00','18:00:00'),(6,'2026-12-07','12:00:00','20:00:00'),(7,'2026-12-07','10:00:00','18:00:00'),(8,'2026-12-07','12:00:00','20:00:00'),(9,'2026-12-07','10:00:00','18:00:00'),(10,'2026-12-07','12:00:00','20:00:00'),(11,'2026-12-07','10:00:00','18:00:00'),(12,'2026-12-07','12:00:00','20:00:00'),(13,'2026-12-07','10:00:00','18:00:00'),(14,'2026-12-07','12:00:00','20:00:00'),(15,'2026-12-07','10:00:00','18:00:00'),(16,'2026-12-07','12:00:00','20:00:00'),(17,'2026-12-07','10:00:00','18:00:00'),(18,'2026-12-07','12:00:00','20:00:00'),(19,'2026-12-07','10:00:00','18:00:00'),(20,'2026-12-07','12:00:00','20:00:00'),(5,'2026-12-08','10:00:00','18:00:00'),(6,'2026-12-08','12:00:00','20:00:00'),(7,'2026-12-08','10:00:00','18:00:00'),(8,'2026-12-08','12:00:00','20:00:00'),(9,'2026-12-08','10:00:00','18:00:00'),(10,'2026-12-08','12:00:00','20:00:00'),(11,'2026-12-08','10:00:00','18:00:00'),(12,'2026-12-08','12:00:00','20:00:00'),(13,'2026-12-08','10:00:00','18:00:00'),(14,'2026-12-08','12:00:00','20:00:00'),(15,'2026-12-08','10:00:00','18:00:00'),(16,'2026-12-08','12:00:00','20:00:00'),(17,'2026-12-08','10:00:00','18:00:00'),(18,'2026-12-08','12:00:00','20:00:00'),(19,'2026-12-08','10:00:00','18:00:00'),(20,'2026-12-08','12:00:00','20:00:00'),(5,'2026-12-09','10:00:00','18:00:00'),(6,'2026-12-09','12:00:00','20:00:00'),(7,'2026-12-09','10:00:00','18:00:00'),(8,'2026-12-09','12:00:00','20:00:00'),(9,'2026-12-09','10:00:00','18:00:00'),(10,'2026-12-09','12:00:00','20:00:00'),(11,'2026-12-09','10:00:00','18:00:00'),(12,'2026-12-09','12:00:00','20:00:00'),(13,'2026-12-09','10:00:00','18:00:00'),(14,'2026-12-09','12:00:00','20:00:00'),(15,'2026-12-09','10:00:00','18:00:00'),(16,'2026-12-09','12:00:00','20:00:00'),(17,'2026-12-09','10:00:00','18:00:00'),(18,'2026-12-09','12:00:00','20:00:00'),(19,'2026-12-09','10:00:00','18:00:00'),(20,'2026-12-09','12:00:00','20:00:00'),(5,'2026-12-10','10:00:00','18:00:00'),(6,'2026-12-10','12:00:00','20:00:00'),(7,'2026-12-10','10:00:00','18:00:00'),(8,'2026-12-10','12:00:00','20:00:00'),(9,'2026-12-10','10:00:00','18:00:00'),(10,'2026-12-10','12:00:00','20:00:00'),(11,'2026-12-10','10:00:00','18:00:00'),(12,'2026-12-10','12:00:00','20:00:00'),(13,'2026-12-10','10:00:00','18:00:00'),(14,'2026-12-10','12:00:00','20:00:00'),(15,'2026-12-10','10:00:00','18:00:00'),(16,'2026-12-10','12:00:00','20:00:00'),(17,'2026-12-10','10:00:00','18:00:00'),(18,'2026-12-10','12:00:00','20:00:00'),(19,'2026-12-10','10:00:00','18:00:00'),(20,'2026-12-10','12:00:00','20:00:00'),(5,'2026-12-11','10:00:00','18:00:00'),(6,'2026-12-11','12:00:00','20:00:00'),(7,'2026-12-11','10:00:00','18:00:00'),(8,'2026-12-11','12:00:00','20:00:00'),(9,'2026-12-11','10:00:00','18:00:00'),(10,'2026-12-11','12:00:00','20:00:00'),(11,'2026-12-11','10:00:00','18:00:00'),(12,'2026-12-11','12:00:00','20:00:00'),(13,'2026-12-11','10:00:00','18:00:00'),(14,'2026-12-11','12:00:00','20:00:00'),(15,'2026-12-11','10:00:00','18:00:00'),(16,'2026-12-11','12:00:00','20:00:00'),(17,'2026-12-11','10:00:00','18:00:00'),(18,'2026-12-11','12:00:00','20:00:00'),(19,'2026-12-11','10:00:00','18:00:00'),(20,'2026-12-11','12:00:00','20:00:00'),(5,'2026-12-12','10:00:00','18:00:00'),(6,'2026-12-12','12:00:00','20:00:00'),(7,'2026-12-12','10:00:00','18:00:00'),(8,'2026-12-12','12:00:00','20:00:00'),(9,'2026-12-12','10:00:00','18:00:00'),(10,'2026-12-12','12:00:00','20:00:00'),(11,'2026-12-12','10:00:00','18:00:00'),(12,'2026-12-12','12:00:00','20:00:00'),(13,'2026-12-12','10:00:00','18:00:00'),(14,'2026-12-12','12:00:00','20:00:00'),(15,'2026-12-12','10:00:00','18:00:00'),(16,'2026-12-12','12:00:00','20:00:00'),(17,'2026-12-12','10:00:00','18:00:00'),(18,'2026-12-12','12:00:00','20:00:00'),(19,'2026-12-12','10:00:00','18:00:00'),(20,'2026-12-12','12:00:00','20:00:00'),(5,'2026-12-14','10:00:00','18:00:00'),(6,'2026-12-14','12:00:00','20:00:00'),(7,'2026-12-14','10:00:00','18:00:00'),(8,'2026-12-14','12:00:00','20:00:00'),(9,'2026-12-14','10:00:00','18:00:00'),(10,'2026-12-14','12:00:00','20:00:00'),(11,'2026-12-14','10:00:00','18:00:00'),(12,'2026-12-14','12:00:00','20:00:00'),(13,'2026-12-14','10:00:00','18:00:00'),(14,'2026-12-14','12:00:00','20:00:00'),(15,'2026-12-14','10:00:00','18:00:00'),(16,'2026-12-14','12:00:00','20:00:00'),(17,'2026-12-14','10:00:00','18:00:00'),(18,'2026-12-14','12:00:00','20:00:00'),(19,'2026-12-14','10:00:00','18:00:00'),(20,'2026-12-14','12:00:00','20:00:00'),(5,'2026-12-15','10:00:00','18:00:00'),(6,'2026-12-15','12:00:00','20:00:00'),(7,'2026-12-15','10:00:00','18:00:00'),(8,'2026-12-15','12:00:00','20:00:00'),(9,'2026-12-15','10:00:00','18:00:00'),(10,'2026-12-15','12:00:00','20:00:00'),(11,'2026-12-15','10:00:00','18:00:00'),(12,'2026-12-15','12:00:00','20:00:00'),(13,'2026-12-15','10:00:00','18:00:00'),(14,'2026-12-15','12:00:00','20:00:00'),(15,'2026-12-15','10:00:00','18:00:00'),(16,'2026-12-15','12:00:00','20:00:00'),(17,'2026-12-15','10:00:00','18:00:00'),(18,'2026-12-15','12:00:00','20:00:00'),(19,'2026-12-15','10:00:00','18:00:00'),(20,'2026-12-15','12:00:00','20:00:00'),(5,'2026-12-16','10:00:00','18:00:00'),(6,'2026-12-16','12:00:00','20:00:00'),(7,'2026-12-16','10:00:00','18:00:00'),(8,'2026-12-16','12:00:00','20:00:00'),(9,'2026-12-16','10:00:00','18:00:00'),(10,'2026-12-16','12:00:00','20:00:00'),(11,'2026-12-16','10:00:00','18:00:00'),(12,'2026-12-16','12:00:00','20:00:00'),(13,'2026-12-16','10:00:00','18:00:00'),(14,'2026-12-16','12:00:00','20:00:00'),(15,'2026-12-16','10:00:00','18:00:00'),(16,'2026-12-16','12:00:00','20:00:00'),(17,'2026-12-16','10:00:00','18:00:00'),(18,'2026-12-16','12:00:00','20:00:00'),(19,'2026-12-16','10:00:00','18:00:00'),(20,'2026-12-16','12:00:00','20:00:00'),(5,'2026-12-17','10:00:00','18:00:00'),(6,'2026-12-17','12:00:00','20:00:00'),(7,'2026-12-17','10:00:00','18:00:00'),(8,'2026-12-17','12:00:00','20:00:00'),(9,'2026-12-17','10:00:00','18:00:00'),(10,'2026-12-17','12:00:00','20:00:00'),(11,'2026-12-17','10:00:00','18:00:00'),(12,'2026-12-17','12:00:00','20:00:00'),(13,'2026-12-17','10:00:00','18:00:00'),(14,'2026-12-17','12:00:00','20:00:00'),(15,'2026-12-17','10:00:00','18:00:00'),(16,'2026-12-17','12:00:00','20:00:00'),(17,'2026-12-17','10:00:00','18:00:00'),(18,'2026-12-17','12:00:00','20:00:00'),(19,'2026-12-17','10:00:00','18:00:00'),(20,'2026-12-17','12:00:00','20:00:00'),(5,'2026-12-18','10:00:00','18:00:00'),(6,'2026-12-18','12:00:00','20:00:00'),(7,'2026-12-18','10:00:00','18:00:00'),(8,'2026-12-18','12:00:00','20:00:00'),(9,'2026-12-18','10:00:00','18:00:00'),(10,'2026-12-18','12:00:00','20:00:00'),(11,'2026-12-18','10:00:00','18:00:00'),(12,'2026-12-18','12:00:00','20:00:00'),(13,'2026-12-18','10:00:00','18:00:00'),(14,'2026-12-18','12:00:00','20:00:00'),(15,'2026-12-18','10:00:00','18:00:00'),(16,'2026-12-18','12:00:00','20:00:00'),(17,'2026-12-18','10:00:00','18:00:00'),(18,'2026-12-18','12:00:00','20:00:00'),(19,'2026-12-18','10:00:00','18:00:00'),(20,'2026-12-18','12:00:00','20:00:00'),(5,'2026-12-19','10:00:00','18:00:00'),(6,'2026-12-19','12:00:00','20:00:00'),(7,'2026-12-19','10:00:00','18:00:00'),(8,'2026-12-19','12:00:00','20:00:00'),(9,'2026-12-19','10:00:00','18:00:00'),(10,'2026-12-19','12:00:00','20:00:00'),(11,'2026-12-19','10:00:00','18:00:00'),(12,'2026-12-19','12:00:00','20:00:00'),(13,'2026-12-19','10:00:00','18:00:00'),(14,'2026-12-19','12:00:00','20:00:00'),(15,'2026-12-19','10:00:00','18:00:00'),(16,'2026-12-19','12:00:00','20:00:00'),(17,'2026-12-19','10:00:00','18:00:00'),(18,'2026-12-19','12:00:00','20:00:00'),(19,'2026-12-19','10:00:00','18:00:00'),(20,'2026-12-19','12:00:00','20:00:00'),(5,'2026-12-21','10:00:00','18:00:00'),(6,'2026-12-21','12:00:00','20:00:00'),(7,'2026-12-21','10:00:00','18:00:00'),(8,'2026-12-21','12:00:00','20:00:00'),(9,'2026-12-21','10:00:00','18:00:00'),(10,'2026-12-21','12:00:00','20:00:00'),(11,'2026-12-21','10:00:00','18:00:00'),(12,'2026-12-21','12:00:00','20:00:00'),(13,'2026-12-21','10:00:00','18:00:00'),(14,'2026-12-21','12:00:00','20:00:00'),(15,'2026-12-21','10:00:00','18:00:00'),(16,'2026-12-21','12:00:00','20:00:00'),(17,'2026-12-21','10:00:00','18:00:00'),(18,'2026-12-21','12:00:00','20:00:00'),(19,'2026-12-21','10:00:00','18:00:00'),(20,'2026-12-21','12:00:00','20:00:00'),(5,'2026-12-22','10:00:00','18:00:00'),(6,'2026-12-22','12:00:00','20:00:00'),(7,'2026-12-22','10:00:00','18:00:00'),(8,'2026-12-22','12:00:00','20:00:00'),(9,'2026-12-22','10:00:00','18:00:00'),(10,'2026-12-22','12:00:00','20:00:00'),(11,'2026-12-22','10:00:00','18:00:00'),(12,'2026-12-22','12:00:00','20:00:00'),(13,'2026-12-22','10:00:00','18:00:00'),(14,'2026-12-22','12:00:00','20:00:00'),(15,'2026-12-22','10:00:00','18:00:00'),(16,'2026-12-22','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (17,'2026-12-22','10:00:00','18:00:00'),(18,'2026-12-22','12:00:00','20:00:00'),(19,'2026-12-22','10:00:00','18:00:00'),(20,'2026-12-22','12:00:00','20:00:00'),(5,'2026-12-23','10:00:00','18:00:00'),(6,'2026-12-23','12:00:00','20:00:00'),(7,'2026-12-23','10:00:00','18:00:00'),(8,'2026-12-23','12:00:00','20:00:00'),(9,'2026-12-23','10:00:00','18:00:00'),(10,'2026-12-23','12:00:00','20:00:00'),(11,'2026-12-23','10:00:00','18:00:00'),(12,'2026-12-23','12:00:00','20:00:00'),(13,'2026-12-23','10:00:00','18:00:00'),(14,'2026-12-23','12:00:00','20:00:00'),(15,'2026-12-23','10:00:00','18:00:00'),(16,'2026-12-23','12:00:00','20:00:00'),(17,'2026-12-23','10:00:00','18:00:00'),(18,'2026-12-23','12:00:00','20:00:00'),(19,'2026-12-23','10:00:00','18:00:00'),(20,'2026-12-23','12:00:00','20:00:00'),(5,'2026-12-24','10:00:00','18:00:00'),(6,'2026-12-24','12:00:00','20:00:00'),(7,'2026-12-24','10:00:00','18:00:00'),(8,'2026-12-24','12:00:00','20:00:00'),(9,'2026-12-24','10:00:00','18:00:00'),(10,'2026-12-24','12:00:00','20:00:00'),(11,'2026-12-24','10:00:00','18:00:00'),(12,'2026-12-24','12:00:00','20:00:00'),(13,'2026-12-24','10:00:00','18:00:00'),(14,'2026-12-24','12:00:00','20:00:00'),(15,'2026-12-24','10:00:00','18:00:00'),(16,'2026-12-24','12:00:00','20:00:00'),(17,'2026-12-24','10:00:00','18:00:00'),(18,'2026-12-24','12:00:00','20:00:00'),(19,'2026-12-24','10:00:00','18:00:00'),(20,'2026-12-24','12:00:00','20:00:00'),(5,'2026-12-25','10:00:00','18:00:00'),(6,'2026-12-25','12:00:00','20:00:00'),(7,'2026-12-25','10:00:00','18:00:00'),(8,'2026-12-25','12:00:00','20:00:00'),(9,'2026-12-25','10:00:00','18:00:00'),(10,'2026-12-25','12:00:00','20:00:00'),(11,'2026-12-25','10:00:00','18:00:00'),(12,'2026-12-25','12:00:00','20:00:00'),(13,'2026-12-25','10:00:00','18:00:00'),(14,'2026-12-25','12:00:00','20:00:00'),(15,'2026-12-25','10:00:00','18:00:00'),(16,'2026-12-25','12:00:00','20:00:00'),(17,'2026-12-25','10:00:00','18:00:00'),(18,'2026-12-25','12:00:00','20:00:00'),(19,'2026-12-25','10:00:00','18:00:00'),(20,'2026-12-25','12:00:00','20:00:00'),(5,'2026-12-26','10:00:00','18:00:00'),(6,'2026-12-26','12:00:00','20:00:00'),(7,'2026-12-26','10:00:00','18:00:00'),(8,'2026-12-26','12:00:00','20:00:00'),(9,'2026-12-26','10:00:00','18:00:00'),(10,'2026-12-26','12:00:00','20:00:00'),(11,'2026-12-26','10:00:00','18:00:00'),(12,'2026-12-26','12:00:00','20:00:00'),(13,'2026-12-26','10:00:00','18:00:00'),(14,'2026-12-26','12:00:00','20:00:00'),(15,'2026-12-26','10:00:00','18:00:00'),(16,'2026-12-26','12:00:00','20:00:00'),(17,'2026-12-26','10:00:00','18:00:00'),(18,'2026-12-26','12:00:00','20:00:00'),(19,'2026-12-26','10:00:00','18:00:00'),(20,'2026-12-26','12:00:00','20:00:00'),(5,'2026-12-28','10:00:00','18:00:00'),(6,'2026-12-28','12:00:00','20:00:00'),(7,'2026-12-28','10:00:00','18:00:00'),(8,'2026-12-28','12:00:00','20:00:00'),(9,'2026-12-28','10:00:00','18:00:00'),(10,'2026-12-28','12:00:00','20:00:00'),(11,'2026-12-28','10:00:00','18:00:00'),(12,'2026-12-28','12:00:00','20:00:00'),(13,'2026-12-28','10:00:00','18:00:00'),(14,'2026-12-28','12:00:00','20:00:00'),(15,'2026-12-28','10:00:00','18:00:00'),(16,'2026-12-28','12:00:00','20:00:00'),(17,'2026-12-28','10:00:00','18:00:00'),(18,'2026-12-28','12:00:00','20:00:00'),(19,'2026-12-28','10:00:00','18:00:00'),(20,'2026-12-28','12:00:00','20:00:00'),(5,'2026-12-29','10:00:00','18:00:00'),(6,'2026-12-29','12:00:00','20:00:00'),(7,'2026-12-29','10:00:00','18:00:00'),(8,'2026-12-29','12:00:00','20:00:00'),(9,'2026-12-29','10:00:00','18:00:00'),(10,'2026-12-29','12:00:00','20:00:00'),(11,'2026-12-29','10:00:00','18:00:00'),(12,'2026-12-29','12:00:00','20:00:00'),(13,'2026-12-29','10:00:00','18:00:00'),(14,'2026-12-29','12:00:00','20:00:00'),(15,'2026-12-29','10:00:00','18:00:00'),(16,'2026-12-29','12:00:00','20:00:00'),(17,'2026-12-29','10:00:00','18:00:00'),(18,'2026-12-29','12:00:00','20:00:00'),(19,'2026-12-29','10:00:00','18:00:00'),(20,'2026-12-29','12:00:00','20:00:00'),(5,'2026-12-30','10:00:00','18:00:00'),(6,'2026-12-30','12:00:00','20:00:00'),(7,'2026-12-30','10:00:00','18:00:00'),(8,'2026-12-30','12:00:00','20:00:00'),(9,'2026-12-30','10:00:00','18:00:00'),(10,'2026-12-30','12:00:00','20:00:00'),(11,'2026-12-30','10:00:00','18:00:00'),(12,'2026-12-30','12:00:00','20:00:00'),(13,'2026-12-30','10:00:00','18:00:00'),(14,'2026-12-30','12:00:00','20:00:00'),(15,'2026-12-30','10:00:00','18:00:00'),(16,'2026-12-30','12:00:00','20:00:00'),(17,'2026-12-30','10:00:00','18:00:00'),(18,'2026-12-30','12:00:00','20:00:00'),(19,'2026-12-30','10:00:00','18:00:00'),(20,'2026-12-30','12:00:00','20:00:00'),(5,'2026-12-31','10:00:00','18:00:00'),(6,'2026-12-31','12:00:00','20:00:00'),(7,'2026-12-31','10:00:00','18:00:00'),(8,'2026-12-31','12:00:00','20:00:00'),(9,'2026-12-31','10:00:00','18:00:00'),(10,'2026-12-31','12:00:00','20:00:00'),(11,'2026-12-31','10:00:00','18:00:00'),(12,'2026-12-31','12:00:00','20:00:00'),(13,'2026-12-31','10:00:00','18:00:00'),(14,'2026-12-31','12:00:00','20:00:00'),(15,'2026-12-31','10:00:00','18:00:00'),(16,'2026-12-31','12:00:00','20:00:00'),(17,'2026-12-31','10:00:00','18:00:00'),(18,'2026-12-31','12:00:00','20:00:00'),(19,'2026-12-31','10:00:00','18:00:00'),(20,'2026-12-31','12:00:00','20:00:00'),(5,'2027-01-01','10:00:00','18:00:00'),(6,'2027-01-01','12:00:00','20:00:00'),(7,'2027-01-01','10:00:00','18:00:00'),(8,'2027-01-01','12:00:00','20:00:00'),(9,'2027-01-01','10:00:00','18:00:00'),(10,'2027-01-01','12:00:00','20:00:00'),(11,'2027-01-01','10:00:00','18:00:00'),(12,'2027-01-01','12:00:00','20:00:00'),(13,'2027-01-01','10:00:00','18:00:00'),(14,'2027-01-01','12:00:00','20:00:00'),(15,'2027-01-01','10:00:00','18:00:00'),(16,'2027-01-01','12:00:00','20:00:00'),(17,'2027-01-01','10:00:00','18:00:00'),(18,'2027-01-01','12:00:00','20:00:00'),(19,'2027-01-01','10:00:00','18:00:00'),(20,'2027-01-01','12:00:00','20:00:00'),(5,'2027-01-02','10:00:00','18:00:00'),(6,'2027-01-02','12:00:00','20:00:00'),(7,'2027-01-02','10:00:00','18:00:00'),(8,'2027-01-02','12:00:00','20:00:00'),(9,'2027-01-02','10:00:00','18:00:00'),(10,'2027-01-02','12:00:00','20:00:00'),(11,'2027-01-02','10:00:00','18:00:00'),(12,'2027-01-02','12:00:00','20:00:00'),(13,'2027-01-02','10:00:00','18:00:00'),(14,'2027-01-02','12:00:00','20:00:00'),(15,'2027-01-02','10:00:00','18:00:00'),(16,'2027-01-02','12:00:00','20:00:00'),(17,'2027-01-02','10:00:00','18:00:00'),(18,'2027-01-02','12:00:00','20:00:00'),(19,'2027-01-02','10:00:00','18:00:00'),(20,'2027-01-02','12:00:00','20:00:00'),(5,'2027-01-04','10:00:00','18:00:00'),(6,'2027-01-04','12:00:00','20:00:00'),(7,'2027-01-04','10:00:00','18:00:00'),(8,'2027-01-04','12:00:00','20:00:00'),(9,'2027-01-04','10:00:00','18:00:00'),(10,'2027-01-04','12:00:00','20:00:00'),(11,'2027-01-04','10:00:00','18:00:00'),(12,'2027-01-04','12:00:00','20:00:00'),(13,'2027-01-04','10:00:00','18:00:00'),(14,'2027-01-04','12:00:00','20:00:00'),(15,'2027-01-04','10:00:00','18:00:00'),(16,'2027-01-04','12:00:00','20:00:00'),(17,'2027-01-04','10:00:00','18:00:00'),(18,'2027-01-04','12:00:00','20:00:00'),(19,'2027-01-04','10:00:00','18:00:00'),(20,'2027-01-04','12:00:00','20:00:00'),(5,'2027-01-05','10:00:00','18:00:00'),(6,'2027-01-05','12:00:00','20:00:00'),(7,'2027-01-05','10:00:00','18:00:00'),(8,'2027-01-05','12:00:00','20:00:00'),(9,'2027-01-05','10:00:00','18:00:00'),(10,'2027-01-05','12:00:00','20:00:00'),(11,'2027-01-05','10:00:00','18:00:00'),(12,'2027-01-05','12:00:00','20:00:00'),(13,'2027-01-05','10:00:00','18:00:00'),(14,'2027-01-05','12:00:00','20:00:00'),(15,'2027-01-05','10:00:00','18:00:00'),(16,'2027-01-05','12:00:00','20:00:00'),(17,'2027-01-05','10:00:00','18:00:00'),(18,'2027-01-05','12:00:00','20:00:00'),(19,'2027-01-05','10:00:00','18:00:00'),(20,'2027-01-05','12:00:00','20:00:00'),(5,'2027-01-06','10:00:00','18:00:00'),(6,'2027-01-06','12:00:00','20:00:00'),(7,'2027-01-06','10:00:00','18:00:00'),(8,'2027-01-06','12:00:00','20:00:00'),(9,'2027-01-06','10:00:00','18:00:00'),(10,'2027-01-06','12:00:00','20:00:00'),(11,'2027-01-06','10:00:00','18:00:00'),(12,'2027-01-06','12:00:00','20:00:00'),(13,'2027-01-06','10:00:00','18:00:00'),(14,'2027-01-06','12:00:00','20:00:00'),(15,'2027-01-06','10:00:00','18:00:00'),(16,'2027-01-06','12:00:00','20:00:00'),(17,'2027-01-06','10:00:00','18:00:00'),(18,'2027-01-06','12:00:00','20:00:00'),(19,'2027-01-06','10:00:00','18:00:00'),(20,'2027-01-06','12:00:00','20:00:00'),(5,'2027-01-07','10:00:00','18:00:00'),(6,'2027-01-07','12:00:00','20:00:00'),(7,'2027-01-07','10:00:00','18:00:00'),(8,'2027-01-07','12:00:00','20:00:00'),(9,'2027-01-07','10:00:00','18:00:00'),(10,'2027-01-07','12:00:00','20:00:00'),(11,'2027-01-07','10:00:00','18:00:00'),(12,'2027-01-07','12:00:00','20:00:00'),(13,'2027-01-07','10:00:00','18:00:00'),(14,'2027-01-07','12:00:00','20:00:00'),(15,'2027-01-07','10:00:00','18:00:00'),(16,'2027-01-07','12:00:00','20:00:00'),(17,'2027-01-07','10:00:00','18:00:00'),(18,'2027-01-07','12:00:00','20:00:00'),(19,'2027-01-07','10:00:00','18:00:00'),(20,'2027-01-07','12:00:00','20:00:00'),(5,'2027-01-08','10:00:00','18:00:00'),(6,'2027-01-08','12:00:00','20:00:00'),(7,'2027-01-08','10:00:00','18:00:00'),(8,'2027-01-08','12:00:00','20:00:00'),(9,'2027-01-08','10:00:00','18:00:00'),(10,'2027-01-08','12:00:00','20:00:00'),(11,'2027-01-08','10:00:00','18:00:00'),(12,'2027-01-08','12:00:00','20:00:00'),(13,'2027-01-08','10:00:00','18:00:00'),(14,'2027-01-08','12:00:00','20:00:00'),(15,'2027-01-08','10:00:00','18:00:00'),(16,'2027-01-08','12:00:00','20:00:00'),(17,'2027-01-08','10:00:00','18:00:00'),(18,'2027-01-08','12:00:00','20:00:00'),(19,'2027-01-08','10:00:00','18:00:00'),(20,'2027-01-08','12:00:00','20:00:00'),(5,'2027-01-09','10:00:00','18:00:00'),(6,'2027-01-09','12:00:00','20:00:00'),(7,'2027-01-09','10:00:00','18:00:00'),(8,'2027-01-09','12:00:00','20:00:00'),(9,'2027-01-09','10:00:00','18:00:00'),(10,'2027-01-09','12:00:00','20:00:00'),(11,'2027-01-09','10:00:00','18:00:00'),(12,'2027-01-09','12:00:00','20:00:00'),(13,'2027-01-09','10:00:00','18:00:00'),(14,'2027-01-09','12:00:00','20:00:00'),(15,'2027-01-09','10:00:00','18:00:00'),(16,'2027-01-09','12:00:00','20:00:00'),(17,'2027-01-09','10:00:00','18:00:00'),(18,'2027-01-09','12:00:00','20:00:00'),(19,'2027-01-09','10:00:00','18:00:00'),(20,'2027-01-09','12:00:00','20:00:00'),(5,'2027-01-11','10:00:00','18:00:00'),(6,'2027-01-11','12:00:00','20:00:00'),(7,'2027-01-11','10:00:00','18:00:00'),(8,'2027-01-11','12:00:00','20:00:00'),(9,'2027-01-11','10:00:00','18:00:00'),(10,'2027-01-11','12:00:00','20:00:00'),(11,'2027-01-11','10:00:00','18:00:00'),(12,'2027-01-11','12:00:00','20:00:00'),(13,'2027-01-11','10:00:00','18:00:00'),(14,'2027-01-11','12:00:00','20:00:00'),(15,'2027-01-11','10:00:00','18:00:00'),(16,'2027-01-11','12:00:00','20:00:00'),(17,'2027-01-11','10:00:00','18:00:00'),(18,'2027-01-11','12:00:00','20:00:00'),(19,'2027-01-11','10:00:00','18:00:00'),(20,'2027-01-11','12:00:00','20:00:00'),(5,'2027-01-12','10:00:00','18:00:00'),(6,'2027-01-12','12:00:00','20:00:00'),(7,'2027-01-12','10:00:00','18:00:00'),(8,'2027-01-12','12:00:00','20:00:00'),(9,'2027-01-12','10:00:00','18:00:00'),(10,'2027-01-12','12:00:00','20:00:00'),(11,'2027-01-12','10:00:00','18:00:00'),(12,'2027-01-12','12:00:00','20:00:00'),(13,'2027-01-12','10:00:00','18:00:00'),(14,'2027-01-12','12:00:00','20:00:00'),(15,'2027-01-12','10:00:00','18:00:00'),(16,'2027-01-12','12:00:00','20:00:00'),(17,'2027-01-12','10:00:00','18:00:00'),(18,'2027-01-12','12:00:00','20:00:00'),(19,'2027-01-12','10:00:00','18:00:00'),(20,'2027-01-12','12:00:00','20:00:00'),(5,'2027-01-13','10:00:00','18:00:00'),(6,'2027-01-13','12:00:00','20:00:00'),(7,'2027-01-13','10:00:00','18:00:00'),(8,'2027-01-13','12:00:00','20:00:00'),(9,'2027-01-13','10:00:00','18:00:00'),(10,'2027-01-13','12:00:00','20:00:00'),(11,'2027-01-13','10:00:00','18:00:00'),(12,'2027-01-13','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (13,'2027-01-13','10:00:00','18:00:00'),(14,'2027-01-13','12:00:00','20:00:00'),(15,'2027-01-13','10:00:00','18:00:00'),(16,'2027-01-13','12:00:00','20:00:00'),(17,'2027-01-13','10:00:00','18:00:00'),(18,'2027-01-13','12:00:00','20:00:00'),(19,'2027-01-13','10:00:00','18:00:00'),(20,'2027-01-13','12:00:00','20:00:00'),(5,'2027-01-14','10:00:00','18:00:00'),(6,'2027-01-14','12:00:00','20:00:00'),(7,'2027-01-14','10:00:00','18:00:00'),(8,'2027-01-14','12:00:00','20:00:00'),(9,'2027-01-14','10:00:00','18:00:00'),(10,'2027-01-14','12:00:00','20:00:00'),(11,'2027-01-14','10:00:00','18:00:00'),(12,'2027-01-14','12:00:00','20:00:00'),(13,'2027-01-14','10:00:00','18:00:00'),(14,'2027-01-14','12:00:00','20:00:00'),(15,'2027-01-14','10:00:00','18:00:00'),(16,'2027-01-14','12:00:00','20:00:00'),(17,'2027-01-14','10:00:00','18:00:00'),(18,'2027-01-14','12:00:00','20:00:00'),(19,'2027-01-14','10:00:00','18:00:00'),(20,'2027-01-14','12:00:00','20:00:00'),(5,'2027-01-15','10:00:00','18:00:00'),(6,'2027-01-15','12:00:00','20:00:00'),(7,'2027-01-15','10:00:00','18:00:00'),(8,'2027-01-15','12:00:00','20:00:00'),(9,'2027-01-15','10:00:00','18:00:00'),(10,'2027-01-15','12:00:00','20:00:00'),(11,'2027-01-15','10:00:00','18:00:00'),(12,'2027-01-15','12:00:00','20:00:00'),(13,'2027-01-15','10:00:00','18:00:00'),(14,'2027-01-15','12:00:00','20:00:00'),(15,'2027-01-15','10:00:00','18:00:00'),(16,'2027-01-15','12:00:00','20:00:00'),(17,'2027-01-15','10:00:00','18:00:00'),(18,'2027-01-15','12:00:00','20:00:00'),(19,'2027-01-15','10:00:00','18:00:00'),(20,'2027-01-15','12:00:00','20:00:00'),(5,'2027-01-16','10:00:00','18:00:00'),(6,'2027-01-16','12:00:00','20:00:00'),(7,'2027-01-16','10:00:00','18:00:00'),(8,'2027-01-16','12:00:00','20:00:00'),(9,'2027-01-16','10:00:00','18:00:00'),(10,'2027-01-16','12:00:00','20:00:00'),(11,'2027-01-16','10:00:00','18:00:00'),(12,'2027-01-16','12:00:00','20:00:00'),(13,'2027-01-16','10:00:00','18:00:00'),(14,'2027-01-16','12:00:00','20:00:00'),(15,'2027-01-16','10:00:00','18:00:00'),(16,'2027-01-16','12:00:00','20:00:00'),(17,'2027-01-16','10:00:00','18:00:00'),(18,'2027-01-16','12:00:00','20:00:00'),(19,'2027-01-16','10:00:00','18:00:00'),(20,'2027-01-16','12:00:00','20:00:00'),(5,'2027-01-18','10:00:00','18:00:00'),(6,'2027-01-18','12:00:00','20:00:00'),(7,'2027-01-18','10:00:00','18:00:00'),(8,'2027-01-18','12:00:00','20:00:00'),(9,'2027-01-18','10:00:00','18:00:00'),(10,'2027-01-18','12:00:00','20:00:00'),(11,'2027-01-18','10:00:00','18:00:00'),(12,'2027-01-18','12:00:00','20:00:00'),(13,'2027-01-18','10:00:00','18:00:00'),(14,'2027-01-18','12:00:00','20:00:00'),(15,'2027-01-18','10:00:00','18:00:00'),(16,'2027-01-18','12:00:00','20:00:00'),(17,'2027-01-18','10:00:00','18:00:00'),(18,'2027-01-18','12:00:00','20:00:00'),(19,'2027-01-18','10:00:00','18:00:00'),(20,'2027-01-18','12:00:00','20:00:00'),(5,'2027-01-19','10:00:00','18:00:00'),(6,'2027-01-19','12:00:00','20:00:00'),(7,'2027-01-19','10:00:00','18:00:00'),(8,'2027-01-19','12:00:00','20:00:00'),(9,'2027-01-19','10:00:00','18:00:00'),(10,'2027-01-19','12:00:00','20:00:00'),(11,'2027-01-19','10:00:00','18:00:00'),(12,'2027-01-19','12:00:00','20:00:00'),(13,'2027-01-19','10:00:00','18:00:00'),(14,'2027-01-19','12:00:00','20:00:00'),(15,'2027-01-19','10:00:00','18:00:00'),(16,'2027-01-19','12:00:00','20:00:00'),(17,'2027-01-19','10:00:00','18:00:00'),(18,'2027-01-19','12:00:00','20:00:00'),(19,'2027-01-19','10:00:00','18:00:00'),(20,'2027-01-19','12:00:00','20:00:00'),(5,'2027-01-20','10:00:00','18:00:00'),(6,'2027-01-20','12:00:00','20:00:00'),(7,'2027-01-20','10:00:00','18:00:00'),(8,'2027-01-20','12:00:00','20:00:00'),(9,'2027-01-20','10:00:00','18:00:00'),(10,'2027-01-20','12:00:00','20:00:00'),(11,'2027-01-20','10:00:00','18:00:00'),(12,'2027-01-20','12:00:00','20:00:00'),(13,'2027-01-20','10:00:00','18:00:00'),(14,'2027-01-20','12:00:00','20:00:00'),(15,'2027-01-20','10:00:00','18:00:00'),(16,'2027-01-20','12:00:00','20:00:00'),(17,'2027-01-20','10:00:00','18:00:00'),(18,'2027-01-20','12:00:00','20:00:00'),(19,'2027-01-20','10:00:00','18:00:00'),(20,'2027-01-20','12:00:00','20:00:00'),(5,'2027-01-21','10:00:00','18:00:00'),(6,'2027-01-21','12:00:00','20:00:00'),(7,'2027-01-21','10:00:00','18:00:00'),(8,'2027-01-21','12:00:00','20:00:00'),(9,'2027-01-21','10:00:00','18:00:00'),(10,'2027-01-21','12:00:00','20:00:00'),(11,'2027-01-21','10:00:00','18:00:00'),(12,'2027-01-21','12:00:00','20:00:00'),(13,'2027-01-21','10:00:00','18:00:00'),(14,'2027-01-21','12:00:00','20:00:00'),(15,'2027-01-21','10:00:00','18:00:00'),(16,'2027-01-21','12:00:00','20:00:00'),(17,'2027-01-21','10:00:00','18:00:00'),(18,'2027-01-21','12:00:00','20:00:00'),(19,'2027-01-21','10:00:00','18:00:00'),(20,'2027-01-21','12:00:00','20:00:00'),(5,'2027-01-22','10:00:00','18:00:00'),(6,'2027-01-22','12:00:00','20:00:00'),(7,'2027-01-22','10:00:00','18:00:00'),(8,'2027-01-22','12:00:00','20:00:00'),(9,'2027-01-22','10:00:00','18:00:00'),(10,'2027-01-22','12:00:00','20:00:00'),(11,'2027-01-22','10:00:00','18:00:00'),(12,'2027-01-22','12:00:00','20:00:00'),(13,'2027-01-22','10:00:00','18:00:00'),(14,'2027-01-22','12:00:00','20:00:00'),(15,'2027-01-22','10:00:00','18:00:00'),(16,'2027-01-22','12:00:00','20:00:00'),(17,'2027-01-22','10:00:00','18:00:00'),(18,'2027-01-22','12:00:00','20:00:00'),(19,'2027-01-22','10:00:00','18:00:00'),(20,'2027-01-22','12:00:00','20:00:00'),(5,'2027-01-23','10:00:00','18:00:00'),(6,'2027-01-23','12:00:00','20:00:00'),(7,'2027-01-23','10:00:00','18:00:00'),(8,'2027-01-23','12:00:00','20:00:00'),(9,'2027-01-23','10:00:00','18:00:00'),(10,'2027-01-23','12:00:00','20:00:00'),(11,'2027-01-23','10:00:00','18:00:00'),(12,'2027-01-23','12:00:00','20:00:00'),(13,'2027-01-23','10:00:00','18:00:00'),(14,'2027-01-23','12:00:00','20:00:00'),(15,'2027-01-23','10:00:00','18:00:00'),(16,'2027-01-23','12:00:00','20:00:00'),(17,'2027-01-23','10:00:00','18:00:00'),(18,'2027-01-23','12:00:00','20:00:00'),(19,'2027-01-23','10:00:00','18:00:00'),(20,'2027-01-23','12:00:00','20:00:00'),(5,'2027-01-25','10:00:00','18:00:00'),(6,'2027-01-25','12:00:00','20:00:00'),(7,'2027-01-25','10:00:00','18:00:00'),(8,'2027-01-25','12:00:00','20:00:00'),(9,'2027-01-25','10:00:00','18:00:00'),(10,'2027-01-25','12:00:00','20:00:00'),(11,'2027-01-25','10:00:00','18:00:00'),(12,'2027-01-25','12:00:00','20:00:00'),(13,'2027-01-25','10:00:00','18:00:00'),(14,'2027-01-25','12:00:00','20:00:00'),(15,'2027-01-25','10:00:00','18:00:00'),(16,'2027-01-25','12:00:00','20:00:00'),(17,'2027-01-25','10:00:00','18:00:00'),(18,'2027-01-25','12:00:00','20:00:00'),(19,'2027-01-25','10:00:00','18:00:00'),(20,'2027-01-25','12:00:00','20:00:00'),(5,'2027-01-26','10:00:00','18:00:00'),(6,'2027-01-26','12:00:00','20:00:00'),(7,'2027-01-26','10:00:00','18:00:00'),(8,'2027-01-26','12:00:00','20:00:00'),(9,'2027-01-26','10:00:00','18:00:00'),(10,'2027-01-26','12:00:00','20:00:00'),(11,'2027-01-26','10:00:00','18:00:00'),(12,'2027-01-26','12:00:00','20:00:00'),(13,'2027-01-26','10:00:00','18:00:00'),(14,'2027-01-26','12:00:00','20:00:00'),(15,'2027-01-26','10:00:00','18:00:00'),(16,'2027-01-26','12:00:00','20:00:00'),(17,'2027-01-26','10:00:00','18:00:00'),(18,'2027-01-26','12:00:00','20:00:00'),(19,'2027-01-26','10:00:00','18:00:00'),(20,'2027-01-26','12:00:00','20:00:00'),(5,'2027-01-27','10:00:00','18:00:00'),(6,'2027-01-27','12:00:00','20:00:00'),(7,'2027-01-27','10:00:00','18:00:00'),(8,'2027-01-27','12:00:00','20:00:00'),(9,'2027-01-27','10:00:00','18:00:00'),(10,'2027-01-27','12:00:00','20:00:00'),(11,'2027-01-27','10:00:00','18:00:00'),(12,'2027-01-27','12:00:00','20:00:00'),(13,'2027-01-27','10:00:00','18:00:00'),(14,'2027-01-27','12:00:00','20:00:00'),(15,'2027-01-27','10:00:00','18:00:00'),(16,'2027-01-27','12:00:00','20:00:00'),(17,'2027-01-27','10:00:00','18:00:00'),(18,'2027-01-27','12:00:00','20:00:00'),(19,'2027-01-27','10:00:00','18:00:00'),(20,'2027-01-27','12:00:00','20:00:00'),(5,'2027-01-28','10:00:00','18:00:00'),(6,'2027-01-28','12:00:00','20:00:00'),(7,'2027-01-28','10:00:00','18:00:00'),(8,'2027-01-28','12:00:00','20:00:00'),(9,'2027-01-28','10:00:00','18:00:00'),(10,'2027-01-28','12:00:00','20:00:00'),(11,'2027-01-28','10:00:00','18:00:00'),(12,'2027-01-28','12:00:00','20:00:00'),(13,'2027-01-28','10:00:00','18:00:00'),(14,'2027-01-28','12:00:00','20:00:00'),(15,'2027-01-28','10:00:00','18:00:00'),(16,'2027-01-28','12:00:00','20:00:00'),(17,'2027-01-28','10:00:00','18:00:00'),(18,'2027-01-28','12:00:00','20:00:00'),(19,'2027-01-28','10:00:00','18:00:00'),(20,'2027-01-28','12:00:00','20:00:00'),(5,'2027-01-29','10:00:00','18:00:00'),(6,'2027-01-29','12:00:00','20:00:00'),(7,'2027-01-29','10:00:00','18:00:00'),(8,'2027-01-29','12:00:00','20:00:00'),(9,'2027-01-29','10:00:00','18:00:00'),(10,'2027-01-29','12:00:00','20:00:00'),(11,'2027-01-29','10:00:00','18:00:00'),(12,'2027-01-29','12:00:00','20:00:00'),(13,'2027-01-29','10:00:00','18:00:00'),(14,'2027-01-29','12:00:00','20:00:00'),(15,'2027-01-29','10:00:00','18:00:00'),(16,'2027-01-29','12:00:00','20:00:00'),(17,'2027-01-29','10:00:00','18:00:00'),(18,'2027-01-29','12:00:00','20:00:00'),(19,'2027-01-29','10:00:00','18:00:00'),(20,'2027-01-29','12:00:00','20:00:00'),(5,'2027-01-30','10:00:00','18:00:00'),(6,'2027-01-30','12:00:00','20:00:00'),(7,'2027-01-30','10:00:00','18:00:00'),(8,'2027-01-30','12:00:00','20:00:00'),(9,'2027-01-30','10:00:00','18:00:00'),(10,'2027-01-30','12:00:00','20:00:00'),(11,'2027-01-30','10:00:00','18:00:00'),(12,'2027-01-30','12:00:00','20:00:00'),(13,'2027-01-30','10:00:00','18:00:00'),(14,'2027-01-30','12:00:00','20:00:00'),(15,'2027-01-30','10:00:00','18:00:00'),(16,'2027-01-30','12:00:00','20:00:00'),(17,'2027-01-30','10:00:00','18:00:00'),(18,'2027-01-30','12:00:00','20:00:00'),(19,'2027-01-30','10:00:00','18:00:00'),(20,'2027-01-30','12:00:00','20:00:00'),(5,'2027-02-01','10:00:00','18:00:00'),(6,'2027-02-01','12:00:00','20:00:00'),(7,'2027-02-01','10:00:00','18:00:00'),(8,'2027-02-01','12:00:00','20:00:00'),(9,'2027-02-01','10:00:00','18:00:00'),(10,'2027-02-01','12:00:00','20:00:00'),(11,'2027-02-01','10:00:00','18:00:00'),(12,'2027-02-01','12:00:00','20:00:00'),(13,'2027-02-01','10:00:00','18:00:00'),(14,'2027-02-01','12:00:00','20:00:00'),(15,'2027-02-01','10:00:00','18:00:00'),(16,'2027-02-01','12:00:00','20:00:00'),(17,'2027-02-01','10:00:00','18:00:00'),(18,'2027-02-01','12:00:00','20:00:00'),(19,'2027-02-01','10:00:00','18:00:00'),(20,'2027-02-01','12:00:00','20:00:00'),(5,'2027-02-02','10:00:00','18:00:00'),(6,'2027-02-02','12:00:00','20:00:00'),(7,'2027-02-02','10:00:00','18:00:00'),(8,'2027-02-02','12:00:00','20:00:00'),(9,'2027-02-02','10:00:00','18:00:00'),(10,'2027-02-02','12:00:00','20:00:00'),(11,'2027-02-02','10:00:00','18:00:00'),(12,'2027-02-02','12:00:00','20:00:00'),(13,'2027-02-02','10:00:00','18:00:00'),(14,'2027-02-02','12:00:00','20:00:00'),(15,'2027-02-02','10:00:00','18:00:00'),(16,'2027-02-02','12:00:00','20:00:00'),(17,'2027-02-02','10:00:00','18:00:00'),(18,'2027-02-02','12:00:00','20:00:00'),(19,'2027-02-02','10:00:00','18:00:00'),(20,'2027-02-02','12:00:00','20:00:00'),(5,'2027-02-03','10:00:00','18:00:00'),(6,'2027-02-03','12:00:00','20:00:00'),(7,'2027-02-03','10:00:00','18:00:00'),(8,'2027-02-03','12:00:00','20:00:00'),(9,'2027-02-03','10:00:00','18:00:00'),(10,'2027-02-03','12:00:00','20:00:00'),(11,'2027-02-03','10:00:00','18:00:00'),(12,'2027-02-03','12:00:00','20:00:00'),(13,'2027-02-03','10:00:00','18:00:00'),(14,'2027-02-03','12:00:00','20:00:00'),(15,'2027-02-03','10:00:00','18:00:00'),(16,'2027-02-03','12:00:00','20:00:00'),(17,'2027-02-03','10:00:00','18:00:00'),(18,'2027-02-03','12:00:00','20:00:00'),(19,'2027-02-03','10:00:00','18:00:00'),(20,'2027-02-03','12:00:00','20:00:00'),(5,'2027-02-04','10:00:00','18:00:00'),(6,'2027-02-04','12:00:00','20:00:00'),(7,'2027-02-04','10:00:00','18:00:00'),(8,'2027-02-04','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (9,'2027-02-04','10:00:00','18:00:00'),(10,'2027-02-04','12:00:00','20:00:00'),(11,'2027-02-04','10:00:00','18:00:00'),(12,'2027-02-04','12:00:00','20:00:00'),(13,'2027-02-04','10:00:00','18:00:00'),(14,'2027-02-04','12:00:00','20:00:00'),(15,'2027-02-04','10:00:00','18:00:00'),(16,'2027-02-04','12:00:00','20:00:00'),(17,'2027-02-04','10:00:00','18:00:00'),(18,'2027-02-04','12:00:00','20:00:00'),(19,'2027-02-04','10:00:00','18:00:00'),(20,'2027-02-04','12:00:00','20:00:00'),(5,'2027-02-05','10:00:00','18:00:00'),(6,'2027-02-05','12:00:00','20:00:00'),(7,'2027-02-05','10:00:00','18:00:00'),(8,'2027-02-05','12:00:00','20:00:00'),(9,'2027-02-05','10:00:00','18:00:00'),(10,'2027-02-05','12:00:00','20:00:00'),(11,'2027-02-05','10:00:00','18:00:00'),(12,'2027-02-05','12:00:00','20:00:00'),(13,'2027-02-05','10:00:00','18:00:00'),(14,'2027-02-05','12:00:00','20:00:00'),(15,'2027-02-05','10:00:00','18:00:00'),(16,'2027-02-05','12:00:00','20:00:00'),(17,'2027-02-05','10:00:00','18:00:00'),(18,'2027-02-05','12:00:00','20:00:00'),(19,'2027-02-05','10:00:00','18:00:00'),(20,'2027-02-05','12:00:00','20:00:00'),(5,'2027-02-06','10:00:00','18:00:00'),(6,'2027-02-06','12:00:00','20:00:00'),(7,'2027-02-06','10:00:00','18:00:00'),(8,'2027-02-06','12:00:00','20:00:00'),(9,'2027-02-06','10:00:00','18:00:00'),(10,'2027-02-06','12:00:00','20:00:00'),(11,'2027-02-06','10:00:00','18:00:00'),(12,'2027-02-06','12:00:00','20:00:00'),(13,'2027-02-06','10:00:00','18:00:00'),(14,'2027-02-06','12:00:00','20:00:00'),(15,'2027-02-06','10:00:00','18:00:00'),(16,'2027-02-06','12:00:00','20:00:00'),(17,'2027-02-06','10:00:00','18:00:00'),(18,'2027-02-06','12:00:00','20:00:00'),(19,'2027-02-06','10:00:00','18:00:00'),(20,'2027-02-06','12:00:00','20:00:00'),(5,'2027-02-08','10:00:00','18:00:00'),(6,'2027-02-08','12:00:00','20:00:00'),(7,'2027-02-08','10:00:00','18:00:00'),(8,'2027-02-08','12:00:00','20:00:00'),(9,'2027-02-08','10:00:00','18:00:00'),(10,'2027-02-08','12:00:00','20:00:00'),(11,'2027-02-08','10:00:00','18:00:00'),(12,'2027-02-08','12:00:00','20:00:00'),(13,'2027-02-08','10:00:00','18:00:00'),(14,'2027-02-08','12:00:00','20:00:00'),(15,'2027-02-08','10:00:00','18:00:00'),(16,'2027-02-08','12:00:00','20:00:00'),(17,'2027-02-08','10:00:00','18:00:00'),(18,'2027-02-08','12:00:00','20:00:00'),(19,'2027-02-08','10:00:00','18:00:00'),(20,'2027-02-08','12:00:00','20:00:00'),(5,'2027-02-09','10:00:00','18:00:00'),(6,'2027-02-09','12:00:00','20:00:00'),(7,'2027-02-09','10:00:00','18:00:00'),(8,'2027-02-09','12:00:00','20:00:00'),(9,'2027-02-09','10:00:00','18:00:00'),(10,'2027-02-09','12:00:00','20:00:00'),(11,'2027-02-09','10:00:00','18:00:00'),(12,'2027-02-09','12:00:00','20:00:00'),(13,'2027-02-09','10:00:00','18:00:00'),(14,'2027-02-09','12:00:00','20:00:00'),(15,'2027-02-09','10:00:00','18:00:00'),(16,'2027-02-09','12:00:00','20:00:00'),(17,'2027-02-09','10:00:00','18:00:00'),(18,'2027-02-09','12:00:00','20:00:00'),(19,'2027-02-09','10:00:00','18:00:00'),(20,'2027-02-09','12:00:00','20:00:00'),(5,'2027-02-10','10:00:00','18:00:00'),(6,'2027-02-10','12:00:00','20:00:00'),(7,'2027-02-10','10:00:00','18:00:00'),(8,'2027-02-10','12:00:00','20:00:00'),(9,'2027-02-10','10:00:00','18:00:00'),(10,'2027-02-10','12:00:00','20:00:00'),(11,'2027-02-10','10:00:00','18:00:00'),(12,'2027-02-10','12:00:00','20:00:00'),(13,'2027-02-10','10:00:00','18:00:00'),(14,'2027-02-10','12:00:00','20:00:00'),(15,'2027-02-10','10:00:00','18:00:00'),(16,'2027-02-10','12:00:00','20:00:00'),(17,'2027-02-10','10:00:00','18:00:00'),(18,'2027-02-10','12:00:00','20:00:00'),(19,'2027-02-10','10:00:00','18:00:00'),(20,'2027-02-10','12:00:00','20:00:00'),(5,'2027-02-11','10:00:00','18:00:00'),(6,'2027-02-11','12:00:00','20:00:00'),(7,'2027-02-11','10:00:00','18:00:00'),(8,'2027-02-11','12:00:00','20:00:00'),(9,'2027-02-11','10:00:00','18:00:00'),(10,'2027-02-11','12:00:00','20:00:00'),(11,'2027-02-11','10:00:00','18:00:00'),(12,'2027-02-11','12:00:00','20:00:00'),(13,'2027-02-11','10:00:00','18:00:00'),(14,'2027-02-11','12:00:00','20:00:00'),(15,'2027-02-11','10:00:00','18:00:00'),(16,'2027-02-11','12:00:00','20:00:00'),(17,'2027-02-11','10:00:00','18:00:00'),(18,'2027-02-11','12:00:00','20:00:00'),(19,'2027-02-11','10:00:00','18:00:00'),(20,'2027-02-11','12:00:00','20:00:00'),(5,'2027-02-12','10:00:00','18:00:00'),(6,'2027-02-12','12:00:00','20:00:00'),(7,'2027-02-12','10:00:00','18:00:00'),(8,'2027-02-12','12:00:00','20:00:00'),(9,'2027-02-12','10:00:00','18:00:00'),(10,'2027-02-12','12:00:00','20:00:00'),(11,'2027-02-12','10:00:00','18:00:00'),(12,'2027-02-12','12:00:00','20:00:00'),(13,'2027-02-12','10:00:00','18:00:00'),(14,'2027-02-12','12:00:00','20:00:00'),(15,'2027-02-12','10:00:00','18:00:00'),(16,'2027-02-12','12:00:00','20:00:00'),(17,'2027-02-12','10:00:00','18:00:00'),(18,'2027-02-12','12:00:00','20:00:00'),(19,'2027-02-12','10:00:00','18:00:00'),(20,'2027-02-12','12:00:00','20:00:00'),(5,'2027-02-13','10:00:00','18:00:00'),(6,'2027-02-13','12:00:00','20:00:00'),(7,'2027-02-13','10:00:00','18:00:00'),(8,'2027-02-13','12:00:00','20:00:00'),(9,'2027-02-13','10:00:00','18:00:00'),(10,'2027-02-13','12:00:00','20:00:00'),(11,'2027-02-13','10:00:00','18:00:00'),(12,'2027-02-13','12:00:00','20:00:00'),(13,'2027-02-13','10:00:00','18:00:00'),(14,'2027-02-13','12:00:00','20:00:00'),(15,'2027-02-13','10:00:00','18:00:00'),(16,'2027-02-13','12:00:00','20:00:00'),(17,'2027-02-13','10:00:00','18:00:00'),(18,'2027-02-13','12:00:00','20:00:00'),(19,'2027-02-13','10:00:00','18:00:00'),(20,'2027-02-13','12:00:00','20:00:00'),(5,'2027-02-15','10:00:00','18:00:00'),(6,'2027-02-15','12:00:00','20:00:00'),(7,'2027-02-15','10:00:00','18:00:00'),(8,'2027-02-15','12:00:00','20:00:00'),(9,'2027-02-15','10:00:00','18:00:00'),(10,'2027-02-15','12:00:00','20:00:00'),(11,'2027-02-15','10:00:00','18:00:00'),(12,'2027-02-15','12:00:00','20:00:00'),(13,'2027-02-15','10:00:00','18:00:00'),(14,'2027-02-15','12:00:00','20:00:00'),(15,'2027-02-15','10:00:00','18:00:00'),(16,'2027-02-15','12:00:00','20:00:00'),(17,'2027-02-15','10:00:00','18:00:00'),(18,'2027-02-15','12:00:00','20:00:00'),(19,'2027-02-15','10:00:00','18:00:00'),(20,'2027-02-15','12:00:00','20:00:00'),(5,'2027-02-16','10:00:00','18:00:00'),(6,'2027-02-16','12:00:00','20:00:00'),(7,'2027-02-16','10:00:00','18:00:00'),(8,'2027-02-16','12:00:00','20:00:00'),(9,'2027-02-16','10:00:00','18:00:00'),(10,'2027-02-16','12:00:00','20:00:00'),(11,'2027-02-16','10:00:00','18:00:00'),(12,'2027-02-16','12:00:00','20:00:00'),(13,'2027-02-16','10:00:00','18:00:00'),(14,'2027-02-16','12:00:00','20:00:00'),(15,'2027-02-16','10:00:00','18:00:00'),(16,'2027-02-16','12:00:00','20:00:00'),(17,'2027-02-16','10:00:00','18:00:00'),(18,'2027-02-16','12:00:00','20:00:00'),(19,'2027-02-16','10:00:00','18:00:00'),(20,'2027-02-16','12:00:00','20:00:00'),(5,'2027-02-17','10:00:00','18:00:00'),(6,'2027-02-17','12:00:00','20:00:00'),(7,'2027-02-17','10:00:00','18:00:00'),(8,'2027-02-17','12:00:00','20:00:00'),(9,'2027-02-17','10:00:00','18:00:00'),(10,'2027-02-17','12:00:00','20:00:00'),(11,'2027-02-17','10:00:00','18:00:00'),(12,'2027-02-17','12:00:00','20:00:00'),(13,'2027-02-17','10:00:00','18:00:00'),(14,'2027-02-17','12:00:00','20:00:00'),(15,'2027-02-17','10:00:00','18:00:00'),(16,'2027-02-17','12:00:00','20:00:00'),(17,'2027-02-17','10:00:00','18:00:00'),(18,'2027-02-17','12:00:00','20:00:00'),(19,'2027-02-17','10:00:00','18:00:00'),(20,'2027-02-17','12:00:00','20:00:00'),(5,'2027-02-18','10:00:00','18:00:00'),(6,'2027-02-18','12:00:00','20:00:00'),(7,'2027-02-18','10:00:00','18:00:00'),(8,'2027-02-18','12:00:00','20:00:00'),(9,'2027-02-18','10:00:00','18:00:00'),(10,'2027-02-18','12:00:00','20:00:00'),(11,'2027-02-18','10:00:00','18:00:00'),(12,'2027-02-18','12:00:00','20:00:00'),(13,'2027-02-18','10:00:00','18:00:00'),(14,'2027-02-18','12:00:00','20:00:00'),(15,'2027-02-18','10:00:00','18:00:00'),(16,'2027-02-18','12:00:00','20:00:00'),(17,'2027-02-18','10:00:00','18:00:00'),(18,'2027-02-18','12:00:00','20:00:00'),(19,'2027-02-18','10:00:00','18:00:00'),(20,'2027-02-18','12:00:00','20:00:00'),(5,'2027-02-19','10:00:00','18:00:00'),(6,'2027-02-19','12:00:00','20:00:00'),(7,'2027-02-19','10:00:00','18:00:00'),(8,'2027-02-19','12:00:00','20:00:00'),(9,'2027-02-19','10:00:00','18:00:00'),(10,'2027-02-19','12:00:00','20:00:00'),(11,'2027-02-19','10:00:00','18:00:00'),(12,'2027-02-19','12:00:00','20:00:00'),(13,'2027-02-19','10:00:00','18:00:00'),(14,'2027-02-19','12:00:00','20:00:00'),(15,'2027-02-19','10:00:00','18:00:00'),(16,'2027-02-19','12:00:00','20:00:00'),(17,'2027-02-19','10:00:00','18:00:00'),(18,'2027-02-19','12:00:00','20:00:00'),(19,'2027-02-19','10:00:00','18:00:00'),(20,'2027-02-19','12:00:00','20:00:00'),(5,'2027-02-20','10:00:00','18:00:00'),(6,'2027-02-20','12:00:00','20:00:00'),(7,'2027-02-20','10:00:00','18:00:00'),(8,'2027-02-20','12:00:00','20:00:00'),(9,'2027-02-20','10:00:00','18:00:00'),(10,'2027-02-20','12:00:00','20:00:00'),(11,'2027-02-20','10:00:00','18:00:00'),(12,'2027-02-20','12:00:00','20:00:00'),(13,'2027-02-20','10:00:00','18:00:00'),(14,'2027-02-20','12:00:00','20:00:00'),(15,'2027-02-20','10:00:00','18:00:00'),(16,'2027-02-20','12:00:00','20:00:00'),(17,'2027-02-20','10:00:00','18:00:00'),(18,'2027-02-20','12:00:00','20:00:00'),(19,'2027-02-20','10:00:00','18:00:00'),(20,'2027-02-20','12:00:00','20:00:00'),(5,'2027-02-22','10:00:00','18:00:00'),(6,'2027-02-22','12:00:00','20:00:00'),(7,'2027-02-22','10:00:00','18:00:00'),(8,'2027-02-22','12:00:00','20:00:00'),(9,'2027-02-22','10:00:00','18:00:00'),(10,'2027-02-22','12:00:00','20:00:00'),(11,'2027-02-22','10:00:00','18:00:00'),(12,'2027-02-22','12:00:00','20:00:00'),(13,'2027-02-22','10:00:00','18:00:00'),(14,'2027-02-22','12:00:00','20:00:00'),(15,'2027-02-22','10:00:00','18:00:00'),(16,'2027-02-22','12:00:00','20:00:00'),(17,'2027-02-22','10:00:00','18:00:00'),(18,'2027-02-22','12:00:00','20:00:00'),(19,'2027-02-22','10:00:00','18:00:00'),(20,'2027-02-22','12:00:00','20:00:00'),(5,'2027-02-23','10:00:00','18:00:00'),(6,'2027-02-23','12:00:00','20:00:00'),(7,'2027-02-23','10:00:00','18:00:00'),(8,'2027-02-23','12:00:00','20:00:00'),(9,'2027-02-23','10:00:00','18:00:00'),(10,'2027-02-23','12:00:00','20:00:00'),(11,'2027-02-23','10:00:00','18:00:00'),(12,'2027-02-23','12:00:00','20:00:00'),(13,'2027-02-23','10:00:00','18:00:00'),(14,'2027-02-23','12:00:00','20:00:00'),(15,'2027-02-23','10:00:00','18:00:00'),(16,'2027-02-23','12:00:00','20:00:00'),(17,'2027-02-23','10:00:00','18:00:00'),(18,'2027-02-23','12:00:00','20:00:00'),(19,'2027-02-23','10:00:00','18:00:00'),(20,'2027-02-23','12:00:00','20:00:00'),(5,'2027-02-24','10:00:00','18:00:00'),(6,'2027-02-24','12:00:00','20:00:00'),(7,'2027-02-24','10:00:00','18:00:00'),(8,'2027-02-24','12:00:00','20:00:00'),(9,'2027-02-24','10:00:00','18:00:00'),(10,'2027-02-24','12:00:00','20:00:00'),(11,'2027-02-24','10:00:00','18:00:00'),(12,'2027-02-24','12:00:00','20:00:00'),(13,'2027-02-24','10:00:00','18:00:00'),(14,'2027-02-24','12:00:00','20:00:00'),(15,'2027-02-24','10:00:00','18:00:00'),(16,'2027-02-24','12:00:00','20:00:00'),(17,'2027-02-24','10:00:00','18:00:00'),(18,'2027-02-24','12:00:00','20:00:00'),(19,'2027-02-24','10:00:00','18:00:00'),(20,'2027-02-24','12:00:00','20:00:00'),(5,'2027-02-25','10:00:00','18:00:00'),(6,'2027-02-25','12:00:00','20:00:00'),(7,'2027-02-25','10:00:00','18:00:00'),(8,'2027-02-25','12:00:00','20:00:00'),(9,'2027-02-25','10:00:00','18:00:00'),(10,'2027-02-25','12:00:00','20:00:00'),(11,'2027-02-25','10:00:00','18:00:00'),(12,'2027-02-25','12:00:00','20:00:00'),(13,'2027-02-25','10:00:00','18:00:00'),(14,'2027-02-25','12:00:00','20:00:00'),(15,'2027-02-25','10:00:00','18:00:00'),(16,'2027-02-25','12:00:00','20:00:00'),(17,'2027-02-25','10:00:00','18:00:00'),(18,'2027-02-25','12:00:00','20:00:00'),(19,'2027-02-25','10:00:00','18:00:00'),(20,'2027-02-25','12:00:00','20:00:00');
INSERT INTO shifts (employee_id,shift_date,start_time,end_time) VALUES (5,'2027-02-26','10:00:00','18:00:00'),(6,'2027-02-26','12:00:00','20:00:00'),(7,'2027-02-26','10:00:00','18:00:00'),(8,'2027-02-26','12:00:00','20:00:00'),(9,'2027-02-26','10:00:00','18:00:00'),(10,'2027-02-26','12:00:00','20:00:00'),(11,'2027-02-26','10:00:00','18:00:00'),(12,'2027-02-26','12:00:00','20:00:00'),(13,'2027-02-26','10:00:00','18:00:00'),(14,'2027-02-26','12:00:00','20:00:00'),(15,'2027-02-26','10:00:00','18:00:00'),(16,'2027-02-26','12:00:00','20:00:00'),(17,'2027-02-26','10:00:00','18:00:00'),(18,'2027-02-26','12:00:00','20:00:00'),(19,'2027-02-26','10:00:00','18:00:00'),(20,'2027-02-26','12:00:00','20:00:00'),(5,'2027-02-27','10:00:00','18:00:00'),(6,'2027-02-27','12:00:00','20:00:00'),(7,'2027-02-27','10:00:00','18:00:00'),(8,'2027-02-27','12:00:00','20:00:00'),(9,'2027-02-27','10:00:00','18:00:00'),(10,'2027-02-27','12:00:00','20:00:00'),(11,'2027-02-27','10:00:00','18:00:00'),(12,'2027-02-27','12:00:00','20:00:00'),(13,'2027-02-27','10:00:00','18:00:00'),(14,'2027-02-27','12:00:00','20:00:00'),(15,'2027-02-27','10:00:00','18:00:00'),(16,'2027-02-27','12:00:00','20:00:00'),(17,'2027-02-27','10:00:00','18:00:00'),(18,'2027-02-27','12:00:00','20:00:00'),(19,'2027-02-27','10:00:00','18:00:00'),(20,'2027-02-27','12:00:00','20:00:00'),(1,'2026-12-22','10:00:00','18:00:00'),(2,'2026-12-22','12:00:00','20:00:00'),(3,'2026-12-22','10:00:00','18:00:00'),(4,'2026-12-22','12:00:00','20:00:00'),(1,'2026-12-23','10:00:00','18:00:00'),(2,'2026-12-23','12:00:00','20:00:00'),(3,'2026-12-23','10:00:00','18:00:00'),(4,'2026-12-23','12:00:00','20:00:00'),(1,'2026-12-24','10:00:00','18:00:00'),(2,'2026-12-24','12:00:00','20:00:00'),(3,'2026-12-24','10:00:00','18:00:00'),(4,'2026-12-24','12:00:00','20:00:00'),(1,'2026-12-25','10:00:00','18:00:00'),(2,'2026-12-25','12:00:00','20:00:00'),(3,'2026-12-25','10:00:00','18:00:00'),(4,'2026-12-25','12:00:00','20:00:00'),(1,'2026-12-26','10:00:00','18:00:00'),(2,'2026-12-26','12:00:00','20:00:00'),(3,'2026-12-26','10:00:00','18:00:00'),(4,'2026-12-26','12:00:00','20:00:00'),(1,'2026-12-28','10:00:00','18:00:00'),(2,'2026-12-28','12:00:00','20:00:00'),(3,'2026-12-28','10:00:00','18:00:00'),(4,'2026-12-28','12:00:00','20:00:00'),(1,'2026-12-29','10:00:00','18:00:00'),(2,'2026-12-29','12:00:00','20:00:00'),(3,'2026-12-29','10:00:00','18:00:00'),(4,'2026-12-29','12:00:00','20:00:00'),(1,'2026-12-30','10:00:00','18:00:00'),(2,'2026-12-30','12:00:00','20:00:00'),(3,'2026-12-30','10:00:00','18:00:00'),(4,'2026-12-30','12:00:00','20:00:00'),(1,'2026-12-31','10:00:00','18:00:00'),(2,'2026-12-31','12:00:00','20:00:00'),(3,'2026-12-31','10:00:00','18:00:00'),(4,'2026-12-31','12:00:00','20:00:00'),(1,'2027-01-01','10:00:00','18:00:00'),(2,'2027-01-01','12:00:00','20:00:00'),(3,'2027-01-01','10:00:00','18:00:00'),(4,'2027-01-01','12:00:00','20:00:00'),(1,'2027-01-02','10:00:00','18:00:00'),(2,'2027-01-02','12:00:00','20:00:00'),(3,'2027-01-02','10:00:00','18:00:00'),(4,'2027-01-02','12:00:00','20:00:00'),(1,'2027-01-04','10:00:00','18:00:00'),(2,'2027-01-04','12:00:00','20:00:00'),(3,'2027-01-04','10:00:00','18:00:00'),(4,'2027-01-04','12:00:00','20:00:00'),(1,'2027-01-05','10:00:00','18:00:00'),(2,'2027-01-05','12:00:00','20:00:00'),(3,'2027-01-05','10:00:00','18:00:00'),(4,'2027-01-05','12:00:00','20:00:00'),(1,'2027-01-06','10:00:00','18:00:00'),(2,'2027-01-06','12:00:00','20:00:00'),(3,'2027-01-06','10:00:00','18:00:00'),(4,'2027-01-06','12:00:00','20:00:00'),(1,'2027-01-07','10:00:00','18:00:00'),(2,'2027-01-07','12:00:00','20:00:00'),(3,'2027-01-07','10:00:00','18:00:00'),(4,'2027-01-07','12:00:00','20:00:00'),(1,'2027-01-08','10:00:00','18:00:00'),(2,'2027-01-08','12:00:00','20:00:00'),(3,'2027-01-08','10:00:00','18:00:00'),(4,'2027-01-08','12:00:00','20:00:00'),(1,'2027-01-09','10:00:00','18:00:00'),(2,'2027-01-09','12:00:00','20:00:00'),(3,'2027-01-09','10:00:00','18:00:00'),(4,'2027-01-09','12:00:00','20:00:00'),(1,'2027-01-11','10:00:00','18:00:00'),(2,'2027-01-11','12:00:00','20:00:00'),(3,'2027-01-11','10:00:00','18:00:00'),(4,'2027-01-11','12:00:00','20:00:00'),(1,'2027-01-12','10:00:00','18:00:00'),(2,'2027-01-12','12:00:00','20:00:00'),(3,'2027-01-12','10:00:00','18:00:00'),(4,'2027-01-12','12:00:00','20:00:00'),(1,'2027-01-13','10:00:00','18:00:00'),(2,'2027-01-13','12:00:00','20:00:00'),(3,'2027-01-13','10:00:00','18:00:00'),(4,'2027-01-13','12:00:00','20:00:00'),(1,'2027-01-14','10:00:00','18:00:00'),(2,'2027-01-14','12:00:00','20:00:00'),(3,'2027-01-14','10:00:00','18:00:00'),(4,'2027-01-14','12:00:00','20:00:00'),(1,'2027-01-15','10:00:00','18:00:00'),(2,'2027-01-15','12:00:00','20:00:00'),(3,'2027-01-15','10:00:00','18:00:00'),(4,'2027-01-15','12:00:00','20:00:00'),(1,'2027-01-16','10:00:00','18:00:00'),(2,'2027-01-16','12:00:00','20:00:00'),(3,'2027-01-16','10:00:00','18:00:00'),(4,'2027-01-16','12:00:00','20:00:00'),(1,'2027-01-18','10:00:00','18:00:00'),(2,'2027-01-18','12:00:00','20:00:00'),(3,'2027-01-18','10:00:00','18:00:00'),(4,'2027-01-18','12:00:00','20:00:00'),(1,'2027-01-19','10:00:00','18:00:00'),(2,'2027-01-19','12:00:00','20:00:00'),(3,'2027-01-19','10:00:00','18:00:00'),(4,'2027-01-19','12:00:00','20:00:00'),(1,'2027-01-20','10:00:00','18:00:00'),(2,'2027-01-20','12:00:00','20:00:00'),(3,'2027-01-20','10:00:00','18:00:00'),(4,'2027-01-20','12:00:00','20:00:00'),(1,'2027-01-21','10:00:00','18:00:00'),(2,'2027-01-21','12:00:00','20:00:00'),(3,'2027-01-21','10:00:00','18:00:00'),(4,'2027-01-21','12:00:00','20:00:00'),(1,'2027-01-22','10:00:00','18:00:00'),(2,'2027-01-22','12:00:00','20:00:00'),(3,'2027-01-22','10:00:00','18:00:00'),(4,'2027-01-22','12:00:00','20:00:00'),(1,'2027-01-23','10:00:00','18:00:00'),(2,'2027-01-23','12:00:00','20:00:00'),(3,'2027-01-23','10:00:00','18:00:00'),(4,'2027-01-23','12:00:00','20:00:00'),(1,'2027-01-25','10:00:00','18:00:00'),(2,'2027-01-25','12:00:00','20:00:00'),(3,'2027-01-25','10:00:00','18:00:00'),(4,'2027-01-25','12:00:00','20:00:00'),(1,'2027-01-26','10:00:00','18:00:00'),(2,'2027-01-26','12:00:00','20:00:00'),(3,'2027-01-26','10:00:00','18:00:00'),(4,'2027-01-26','12:00:00','20:00:00'),(1,'2027-01-27','10:00:00','18:00:00'),(2,'2027-01-27','12:00:00','20:00:00'),(3,'2027-01-27','10:00:00','18:00:00'),(4,'2027-01-27','12:00:00','20:00:00'),(1,'2027-01-28','10:00:00','18:00:00'),(2,'2027-01-28','12:00:00','20:00:00'),(3,'2027-01-28','10:00:00','18:00:00'),(4,'2027-01-28','12:00:00','20:00:00'),(1,'2027-01-29','10:00:00','18:00:00'),(2,'2027-01-29','12:00:00','20:00:00'),(3,'2027-01-29','10:00:00','18:00:00'),(4,'2027-01-29','12:00:00','20:00:00'),(1,'2027-01-30','10:00:00','18:00:00'),(2,'2027-01-30','12:00:00','20:00:00'),(3,'2027-01-30','10:00:00','18:00:00'),(4,'2027-01-30','12:00:00','20:00:00'),(1,'2027-02-01','10:00:00','18:00:00'),(2,'2027-02-01','12:00:00','20:00:00'),(3,'2027-02-01','10:00:00','18:00:00'),(4,'2027-02-01','12:00:00','20:00:00'),(1,'2027-02-02','10:00:00','18:00:00'),(2,'2027-02-02','12:00:00','20:00:00'),(3,'2027-02-02','10:00:00','18:00:00'),(4,'2027-02-02','12:00:00','20:00:00'),(1,'2027-02-03','10:00:00','18:00:00'),(2,'2027-02-03','12:00:00','20:00:00'),(3,'2027-02-03','10:00:00','18:00:00'),(4,'2027-02-03','12:00:00','20:00:00'),(1,'2027-02-04','10:00:00','18:00:00'),(2,'2027-02-04','12:00:00','20:00:00'),(3,'2027-02-04','10:00:00','18:00:00'),(4,'2027-02-04','12:00:00','20:00:00'),(1,'2027-02-05','10:00:00','18:00:00'),(2,'2027-02-05','12:00:00','20:00:00'),(3,'2027-02-05','10:00:00','18:00:00'),(4,'2027-02-05','12:00:00','20:00:00'),(1,'2027-02-06','10:00:00','18:00:00'),(2,'2027-02-06','12:00:00','20:00:00'),(3,'2027-02-06','10:00:00','18:00:00'),(4,'2027-02-06','12:00:00','20:00:00'),(1,'2027-02-08','10:00:00','18:00:00'),(2,'2027-02-08','12:00:00','20:00:00'),(3,'2027-02-08','10:00:00','18:00:00'),(4,'2027-02-08','12:00:00','20:00:00'),(1,'2027-02-09','10:00:00','18:00:00'),(2,'2027-02-09','12:00:00','20:00:00'),(3,'2027-02-09','10:00:00','18:00:00'),(4,'2027-02-09','12:00:00','20:00:00'),(1,'2027-02-10','10:00:00','18:00:00'),(2,'2027-02-10','12:00:00','20:00:00'),(3,'2027-02-10','10:00:00','18:00:00'),(4,'2027-02-10','12:00:00','20:00:00'),(1,'2027-02-11','10:00:00','18:00:00'),(2,'2027-02-11','12:00:00','20:00:00'),(3,'2027-02-11','10:00:00','18:00:00'),(4,'2027-02-11','12:00:00','20:00:00'),(1,'2027-02-12','10:00:00','18:00:00'),(2,'2027-02-12','12:00:00','20:00:00'),(3,'2027-02-12','10:00:00','18:00:00'),(4,'2027-02-12','12:00:00','20:00:00'),(1,'2027-02-13','10:00:00','18:00:00'),(2,'2027-02-13','12:00:00','20:00:00'),(3,'2027-02-13','10:00:00','18:00:00'),(4,'2027-02-13','12:00:00','20:00:00'),(1,'2027-02-15','10:00:00','18:00:00'),(2,'2027-02-15','12:00:00','20:00:00'),(3,'2027-02-15','10:00:00','18:00:00'),(4,'2027-02-15','12:00:00','20:00:00'),(1,'2027-02-16','10:00:00','18:00:00'),(2,'2027-02-16','12:00:00','20:00:00'),(3,'2027-02-16','10:00:00','18:00:00'),(4,'2027-02-16','12:00:00','20:00:00'),(1,'2027-02-17','10:00:00','18:00:00'),(2,'2027-02-17','12:00:00','20:00:00'),(3,'2027-02-17','10:00:00','18:00:00'),(4,'2027-02-17','12:00:00','20:00:00'),(1,'2027-02-18','10:00:00','18:00:00'),(2,'2027-02-18','12:00:00','20:00:00'),(3,'2027-02-18','10:00:00','18:00:00'),(4,'2027-02-18','12:00:00','20:00:00'),(1,'2027-02-19','10:00:00','18:00:00'),(2,'2027-02-19','12:00:00','20:00:00'),(3,'2027-02-19','10:00:00','18:00:00'),(4,'2027-02-19','12:00:00','20:00:00'),(1,'2027-02-20','10:00:00','18:00:00'),(2,'2027-02-20','12:00:00','20:00:00'),(3,'2027-02-20','10:00:00','18:00:00'),(4,'2027-02-20','12:00:00','20:00:00'),(1,'2027-02-22','10:00:00','18:00:00'),(2,'2027-02-22','12:00:00','20:00:00'),(3,'2027-02-22','10:00:00','18:00:00'),(4,'2027-02-22','12:00:00','20:00:00'),(1,'2027-02-23','10:00:00','18:00:00'),(2,'2027-02-23','12:00:00','20:00:00'),(3,'2027-02-23','10:00:00','18:00:00'),(4,'2027-02-23','12:00:00','20:00:00'),(1,'2027-02-24','10:00:00','18:00:00'),(2,'2027-02-24','12:00:00','20:00:00'),(3,'2027-02-24','10:00:00','18:00:00'),(4,'2027-02-24','12:00:00','20:00:00'),(1,'2027-02-25','10:00:00','18:00:00'),(2,'2027-02-25','12:00:00','20:00:00'),(3,'2027-02-25','10:00:00','18:00:00'),(4,'2027-02-25','12:00:00','20:00:00'),(1,'2027-02-26','10:00:00','18:00:00'),(2,'2027-02-26','12:00:00','20:00:00'),(3,'2027-02-26','10:00:00','18:00:00'),(4,'2027-02-26','12:00:00','20:00:00'),(1,'2027-02-27','10:00:00','18:00:00'),(2,'2027-02-27','12:00:00','20:00:00'),(3,'2027-02-27','10:00:00','18:00:00'),(4,'2027-02-27','12:00:00','20:00:00');
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Aromatherapy','Spa','assets/img/gallery/g25.svg',25);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Hot Stone Therapy','Spa','assets/img/gallery/g26.svg',26);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Simple Mehndi','Mehndi','assets/img/gallery/g27.svg',27);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Red Bridal Makeup','Bridal','assets/img/gallery/g28.svg',28);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Pink Ombre Nails','Nails','assets/img/gallery/g29.svg',29);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Fruit Facial','Skin','assets/img/gallery/g30.svg',30);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Wash Area','Salon','assets/img/gallery/g31.svg',31);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Foot Reflexology','Spa','assets/img/gallery/g32.svg',32);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Floral Mehndi','Mehndi','assets/img/gallery/g33.svg',33);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Pastel Bridal Look','Bridal','assets/img/gallery/g34.svg',34);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Natural Day Makeup','Makeup','assets/img/gallery/g35.svg',35);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Chrome Nails','Nails','assets/img/gallery/g36.svg',36);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Anti-Acne Care','Skin','assets/img/gallery/g37.svg',37);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Makeup Studio','Salon','assets/img/gallery/g38.svg',38);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Head & Shoulder Massage','Spa','assets/img/gallery/g39.svg',39);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Full Hand Mehndi','Mehndi','assets/img/gallery/g40.svg',40);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Layered Cut','Hair','assets/img/gallery/g41.svg',41);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Barat Day Look','Bridal','assets/img/gallery/g42.svg',42);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Glitter Eyes','Makeup','assets/img/gallery/g43.svg',43);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Glitter Nails','Nails','assets/img/gallery/g44.svg',44);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Anti-Aging Facial','Skin','assets/img/gallery/g45.svg',45);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Suite','Salon','assets/img/gallery/g46.svg',46);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Body Scrub','Spa','assets/img/gallery/g47.svg',47);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Feet Mehndi','Mehndi','assets/img/gallery/g48.svg',48);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Chocolate Brown Colour','Hair','assets/img/gallery/g49.svg',49);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Nikkah Look','Bridal','assets/img/gallery/g50.svg',50);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bold Red Lips','Makeup','assets/img/gallery/g51.svg',51);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Floral Nail Art','Nails','assets/img/gallery/g52.svg',52);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Deep Cleansing','Skin','assets/img/gallery/g53.svg',53);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Nail Bar','Salon','assets/img/gallery/g54.svg',54);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Body Polishing','Spa','assets/img/gallery/g55.svg',55);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Mehndi Night Look','Mehndi','assets/img/gallery/g56.svg',56);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Caramel Highlights','Hair','assets/img/gallery/g57.svg',57);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Dupatta Setting','Bridal','assets/img/gallery/g58.svg',58);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Nude Lip Look','Makeup','assets/img/gallery/g59.svg',59);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Nude Gel Polish','Nails','assets/img/gallery/g60.svg',60);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Brightening Facial','Skin','assets/img/gallery/g61.svg',61);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Facial Rooms','Salon','assets/img/gallery/g62.svg',62);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Herbal Steam','Spa','assets/img/gallery/g63.svg',63);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Peacock Design','Mehndi','assets/img/gallery/g64.svg',64);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Keratin Shine','Hair','assets/img/gallery/g65.svg',65);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Jewellery Setting','Bridal','assets/img/gallery/g66.svg',66);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Cut Crease Eyes','Makeup','assets/img/gallery/g67.svg',67);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Acrylic Extensions','Nails','assets/img/gallery/g68.svg',68);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Skin Polishing','Skin','assets/img/gallery/g69.svg',69);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Waiting Lounge','Salon','assets/img/gallery/g70.svg',70);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Candle & Oils','Spa','assets/img/gallery/g71.svg',71);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Mandala Mehndi','Mehndi','assets/img/gallery/g72.svg',72);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Fishtail Braid','Hair','assets/img/gallery/g73.svg',73);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Portrait','Bridal','assets/img/gallery/g74.svg',74);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Winged Liner','Makeup','assets/img/gallery/g75.svg',75);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Pastel Manicure','Nails','assets/img/gallery/g76.svg',76);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Chemical Peel Care','Skin','assets/img/gallery/g77.svg',77);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Product Display','Salon','assets/img/gallery/g78.svg',78);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Calm Spa Corner','Spa','assets/img/gallery/g79.svg',79);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Fine Line Mehndi','Mehndi','assets/img/gallery/g80.svg',80);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Beach Waves','Hair','assets/img/gallery/g81.svg',81);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Trial Session','Bridal','assets/img/gallery/g82.svg',82);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('HD Finish','Makeup','assets/img/gallery/g83.svg',83);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Marble Nails','Nails','assets/img/gallery/g84.svg',84);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Dermaplaning Glow','Skin','assets/img/gallery/g85.svg',85);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Mirror Corner','Salon','assets/img/gallery/g86.svg',86);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Back Massage','Spa','assets/img/gallery/g87.svg',87);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Back Hand','Mehndi','assets/img/gallery/g88.svg',88);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Pixie Cut','Hair','assets/img/gallery/g89.svg',89);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Hair Accessories','Bridal','assets/img/gallery/g90.svg',90);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Airbrush Flawless','Makeup','assets/img/gallery/g91.svg',91);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Stiletto Nails','Nails','assets/img/gallery/g92.svg',92);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Face Mask Therapy','Skin','assets/img/gallery/g93.svg',93);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Entrance','Salon','assets/img/gallery/g94.svg',94);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Relaxing Facial Spa','Spa','assets/img/gallery/g95.svg',95);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Kids Mehndi','Mehndi','assets/img/gallery/g96.svg',96);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Hair Spa Glow','Hair','assets/img/gallery/g97.svg',97);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Glow Facial','Bridal','assets/img/gallery/g98.svg',98);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Evening Glam','Makeup','assets/img/gallery/g99.svg',99);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Pearl Nail Art','Nails','assets/img/gallery/g100.svg',100);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('De-Tan Treatment','Skin','assets/img/gallery/g101.svg',101);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Spa Room','Salon','assets/img/gallery/g102.svg',102);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Scalp Massage','Spa','assets/img/gallery/g103.svg',103);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Henna Cones','Mehndi','assets/img/gallery/g104.svg',104);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Ombre Blend','Hair','assets/img/gallery/g105.svg',105);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Hands & Feet','Bridal','assets/img/gallery/g106.svg',106);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Dewy Glow Makeup','Makeup','assets/img/gallery/g107.svg',107);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Paraffin Hands','Nails','assets/img/gallery/g108.svg',108);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Clean-up Session','Skin','assets/img/gallery/g109.svg',109);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Our Team at Work','Salon','assets/img/gallery/g110.svg',110);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Hand Massage','Spa','assets/img/gallery/g111.svg',111);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Dulha Dulhan Mehndi','Mehndi','assets/img/gallery/g112.svg',112);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Half-Up Style','Hair','assets/img/gallery/g113.svg',113);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Party Looks','Bridal','assets/img/gallery/g114.svg',114);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Lash Lift Look','Makeup','assets/img/gallery/g115.svg',115);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Spa Pedicure','Nails','assets/img/gallery/g116.svg',116);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Radiant Skin Result','Skin','assets/img/gallery/g117.svg',117);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Treatment Beds','Salon','assets/img/gallery/g118.svg',118);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Detox Wrap','Spa','assets/img/gallery/g119.svg',119);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Eid Mehndi','Mehndi','assets/img/gallery/g120.svg',120);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Silky Smooth Finish','Hair','assets/img/gallery/g121.svg',121);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Veil Styling','Bridal','assets/img/gallery/g122.svg',122);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Festive Makeup','Makeup','assets/img/gallery/g123.svg',123);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Bridal Nails','Nails','assets/img/gallery/g124.svg',124);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Eye Care Treatment','Skin','assets/img/gallery/g125.svg',125);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Luxury Details','Salon','assets/img/gallery/g126.svg',126);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Peaceful Retreat','Spa','assets/img/gallery/g127.svg',127);
INSERT INTO gallery (title,category,image_url,sort_order) VALUES ('Modern Mehndi','Mehndi','assets/img/gallery/g128.svg',128);
UPDATE gallery SET category='Mehndi' WHERE title='Bridal Mehndi Look';
UPDATE feedback SET is_published = 1;

-- Pictures for the first 13 services (cards) + mailer / advance-payment settings
UPDATE services SET image='assets/img/services/s1.svg' WHERE id=1 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s2.svg' WHERE id=2 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s3.svg' WHERE id=3 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s4.svg' WHERE id=4 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s5.svg' WHERE id=5 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s6.svg' WHERE id=6 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s7.svg' WHERE id=7 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s8.svg' WHERE id=8 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s9.svg' WHERE id=9 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s10.svg' WHERE id=10 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s11.svg' WHERE id=11 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s12.svg' WHERE id=12 AND (image IS NULL OR image='');
UPDATE services SET image='assets/img/services/s13.svg' WHERE id=13 AND (image IS NULL OR image='');
INSERT INTO settings (skey,svalue) VALUES ('smtp_host','');
INSERT INTO settings (skey,svalue) VALUES ('smtp_port','587');
INSERT INTO settings (skey,svalue) VALUES ('smtp_secure','tls');
INSERT INTO settings (skey,svalue) VALUES ('smtp_user','');
INSERT INTO settings (skey,svalue) VALUES ('smtp_pass','');
INSERT INTO settings (skey,svalue) VALUES ('advance_enabled','1');
INSERT INTO settings (skey,svalue) VALUES ('advance_percent','30');
INSERT INTO settings (skey,svalue) VALUES ('advance_methods','Easypaisa,JazzCash,Bank Transfer');
INSERT INTO settings (skey,svalue) VALUES ('advance_accounts','Easypaisa: 0300-1234567 (Blush & Bloom)
JazzCash: 0300-1234567 (Blush & Bloom)
Bank: Meezan Bank - A/C 0123456789 - Title: Blush & Bloom Salon');
