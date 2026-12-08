-- ============================================================
-- CLOVE — Your Style, Your Story
-- Database Schema & Initial Seed Data (17 Tables)
-- Engine: MySQL 8 / MariaDB (XAMPP / phpMyAdmin)
-- ============================================================

CREATE DATABASE IF NOT EXISTS clove_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE clove_db;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS store_settings;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS shipments;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS vouchers;
DROP TABLE IF EXISTS addresses;
DROP TABLE IF EXISTS wishlists;
DROP TABLE IF EXISTS cart_items;
DROP TABLE IF EXISTS carts;
DROP TABLE IF EXISTS product_variants;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. users
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  username VARCHAR(60) NOT NULL UNIQUE,
  email VARCHAR(140) NOT NULL UNIQUE,
  phone VARCHAR(30) DEFAULT '',
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('customer', 'admin') NOT NULL DEFAULT 'customer',
  avatar_url VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. categories
CREATE TABLE categories (
  id VARCHAR(40) PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  gender_group ENUM('women', 'men', 'accessories') NOT NULL,
  description TEXT
);

-- 3. products
CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id VARCHAR(40) NOT NULL,
  name VARCHAR(160) NOT NULL,
  slug VARCHAR(180) NOT NULL UNIQUE,
  price DECIMAL(12,2) NOT NULL,
  original_price DECIMAL(12,2) NOT NULL,
  discount_percent INT NOT NULL DEFAULT 0,
  description TEXT NOT NULL,
  material VARCHAR(120) DEFAULT '',
  visual_type VARCHAR(50) DEFAULT 'oversize-tee',
  rating DECIMAL(3,2) DEFAULT 5.00,
  review_count INT DEFAULT 0,
  sold_count INT DEFAULT 0,
  is_featured TINYINT(1) DEFAULT 0,
  is_new TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT
);

-- 4. product_images
CREATE TABLE product_images (
  id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  image_url VARCHAR(255) NOT NULL,
  is_primary TINYINT(1) DEFAULT 0,
  sort_order INT DEFAULT 0,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 5. product_variants
CREATE TABLE product_variants (
  id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  size ENUM('S', 'M', 'L', 'XL') NOT NULL,
  color_name VARCHAR(60) NOT NULL,
  color_hex VARCHAR(12) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 6. carts
CREATE TABLE carts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 7. cart_items
CREATE TABLE cart_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cart_id INT NOT NULL,
  product_id INT NOT NULL,
  size ENUM('S', 'M', 'L', 'XL') NOT NULL,
  color_name VARCHAR(60) NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  selected TINYINT(1) DEFAULT 1,
  FOREIGN KEY (cart_id) REFERENCES carts(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 8. wishlists
CREATE TABLE wishlists (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  product_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_wishlist (user_id, product_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 9. addresses
CREATE TABLE addresses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  label VARCHAR(60) NOT NULL,
  recipient_name VARCHAR(120) NOT NULL,
  phone VARCHAR(30) NOT NULL,
  street VARCHAR(255) NOT NULL,
  city VARCHAR(100) NOT NULL,
  province VARCHAR(100) NOT NULL,
  postal_code VARCHAR(15) NOT NULL,
  is_default TINYINT(1) DEFAULT 0,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 10. vouchers
CREATE TABLE vouchers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(40) NOT NULL UNIQUE,
  title VARCHAR(120) NOT NULL,
  description TEXT,
  discount_type ENUM('percent', 'fixed', 'shipping') NOT NULL,
  value DECIMAL(12,2) NOT NULL,
  max_discount DECIMAL(12,2) NOT NULL,
  min_spend DECIMAL(12,2) NOT NULL DEFAULT 0,
  is_active TINYINT(1) DEFAULT 1
);

-- 11. orders
CREATE TABLE orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_number VARCHAR(32) NOT NULL UNIQUE,
  user_id INT NOT NULL,
  address_snapshot TEXT NOT NULL,
  voucher_code VARCHAR(40) DEFAULT NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  shipping_fee DECIMAL(12,2) NOT NULL DEFAULT 0,
  discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  total_amount DECIMAL(12,2) NOT NULL,
  note_to_seller TEXT,
  status ENUM('Menunggu pembayaran', 'Diproses', 'Dikemas', 'Dikirim', 'Selesai', 'Dibatalkan') DEFAULT 'Menunggu pembayaran',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 12. order_items
CREATE TABLE order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  product_name VARCHAR(160) NOT NULL,
  size VARCHAR(10) NOT NULL,
  color_name VARCHAR(60) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  quantity INT NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
);

-- 13. payments
CREATE TABLE payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL UNIQUE,
  method ENUM('Transfer Bank', 'E-Wallet (OVO, DANA, GoPay)', 'COD (Bayar di Tempat)') NOT NULL,
  status ENUM('Menunggu', 'Terverifikasi', 'COD') DEFAULT 'Menunggu',
  payment_code VARCHAR(60),
  paid_at TIMESTAMP NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);

-- 14. shipments
CREATE TABLE shipments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL UNIQUE,
  courier_name VARCHAR(80) NOT NULL,
  tracking_number VARCHAR(60) NOT NULL,
  shipped_at TIMESTAMP NULL,
  delivered_at TIMESTAMP NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);

-- 15. reviews
CREATE TABLE reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  user_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 16. notifications
CREATE TABLE notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  target_role ENUM('customer', 'admin', 'all') NOT NULL,
  user_id INT NULL,
  title VARCHAR(140) NOT NULL,
  message TEXT NOT NULL,
  category ENUM('order', 'payment', 'stock', 'promo') NOT NULL,
  is_read TINYINT(1) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 17. store_settings
CREATE TABLE store_settings (
  id INT PRIMARY KEY DEFAULT 1,
  store_name VARCHAR(80) NOT NULL,
  tagline VARCHAR(140) NOT NULL,
  contact_phone VARCHAR(40),
  contact_email VARCHAR(120),
  operational_hours VARCHAR(120),
  store_address TEXT,
  banner_title VARCHAR(160),
  banner_subtitle TEXT,
  about_intro TEXT,
  vision TEXT,
  missions_json TEXT
);

-- ============================================================
-- SEED DATA
-- ============================================================

INSERT INTO users (id, name, username, email, phone, password_hash, role) VALUES
  (1, 'Maulidina Nuraeni', 'maulidina', 'maulidina@gmail.com', '0812-8890-4311', '$2y$10$demoHashCustomer', 'customer'),
  (2, 'Admin CLOVE', 'admin', 'admin@clove.id', '0811-2026-0001', '$2y$10$demoHashAdmin', 'admin'),
  (3, 'Rafi Pratama', 'rafipratama', 'rafi.pratama@gmail.com', '0813-4421-9810', '$2y$10$demoHashCustomer', 'customer'),
  (4, 'Siti Rahmawati', 'sitirahma', 'siti.rahma@gmail.com', '0856-9120-3342', '$2y$10$demoHashCustomer', 'customer');

INSERT INTO categories (id, name, gender_group, description) VALUES
  ('cat-w-atasan', 'Atasan', 'women', 'Atasan kasual hingga semi-formal dengan siluet modern.'),
  ('cat-w-kemeja', 'Kemeja', 'women', 'Kemeja linen dan katun breathable untuk aktivitas harian.'),
  ('cat-w-blouse', 'Blouse', 'women', 'Blouse feminin dengan detail drape yang anggun.'),
  ('cat-w-celana', 'Celana', 'women', 'Celana high-waist, kulot, dan utility pants nyaman.'),
  ('cat-w-rok', 'Rok', 'women', 'Rok midi lipit dan A-line dengan potongan rapi.'),
  ('cat-w-dress', 'Dress', 'women', 'Dress midi dan maxi untuk gaya santai maupun acara khusus.'),
  ('cat-w-outerwear', 'Outerwear', 'women', 'Blazer, cardigan, dan jaket ringan pelengkap gaya.'),
  ('cat-m-kaos', 'Kaos', 'men', 'Kaos katun combed 24s dengan potongan oversize dan reguler.'),
  ('cat-m-kemeja', 'Kemeja', 'men', 'Kemeja oxford dan linen berstruktur rapi.'),
  ('cat-m-jaket', 'Jaket', 'men', 'Field jacket dan coach jacket tahan angin.'),
  ('cat-m-hoodie', 'Hoodie', 'men', 'Hoodie fleece heavyweight yang hangat dan terstruktur.'),
  ('cat-m-celana', 'Celana', 'men', 'Cargo pants dan chino reguler untuk mobilitas tinggi.'),
  ('cat-m-outerwear', 'Outerwear', 'men', 'Trench coat dan overshirt premium.'),
  ('cat-acc-bags', 'Tas & Tote', 'accessories', 'Tas kanvas, tote bag, dan tas selempang fungsional.'),
  ('cat-acc-caps', 'Topi', 'accessories', 'Topi katun twill kasual untuk aktivitas luar ruang.'),
  ('cat-acc-belts', 'Sabuk & Kulit', 'accessories', 'Sabuk kulit full-grain dengan gesper kuningan minimalis.');

INSERT INTO products (id, category_id, name, slug, price, original_price, discount_percent, description, material, visual_type, rating, review_count, sold_count, is_featured, is_new) VALUES
  (1, 'cat-m-kaos', 'CLOVE Oversize T-Shirt', 'clove-oversize-t-shirt', 99000, 149000, 34, 'Kaos oversize premium dengan bahan katun combed 24s yang adem dan nyaman dipakai seharian. Dilengkapi jahitan rantai rapi pada bahu serta bordir logo CLOVE tonal yang elegan.', '100% Cotton Combed 24s (210 GSM)', 'oversize-tee', 4.8, 12000, 1250, 1, 1),
  (2, 'cat-m-celana', 'Cargo Pants Utility', 'cargo-pants-utility', 129000, 179000, 28, 'Celana cargo potongan relaxed tapered berbahan cotton twill stretch yang kokoh namun lentur. Hadir dengan enam saku fungsional dan pinggang elastis tersembunyi.', 'Cotton Twill Stretch 260 GSM', 'cargo-pants', 4.9, 842, 910, 1, 1),
  (3, 'cat-w-blouse', 'Blouse Elegan Sage', 'blouse-elegan-sage', 99000, 139000, 29, 'Blouse wanita berpotongan lembut dengan kerah lipit minimalis dan kancing mutiara matte. Bahan rayon-linen ringan memberikan jatuhan yang anggun untuk ke kantor maupun akhir pekan.', 'Rayon Linen Blend', 'sage-blouse', 4.8, 615, 740, 1, 1),
  (4, 'cat-w-kemeja', 'Linen Oversized Shirt', 'linen-oversized-shirt', 165000, 210000, 21, 'Kemeja wanita potongan relaxed fit berbahan katun linen premium yang sejuk di iklim tropis. Cocok dipadukan sebagai atasan utama maupun outer tipis.', '55% Linen, 45% Organic Cotton', 'linen-shirt', 4.7, 380, 520, 0, 1),
  (5, 'cat-w-outerwear', 'Forest Tailored Outerwear', 'forest-tailored-outerwear', 289000, 360000, 20, 'Outerwear blazer semi-terstruktur dalam palet khas Forest Green CLOVE. Dilengkapi furing halus breathable dan saku paspoal minimalis.', 'Poly-Viscose Suiting Twill', 'forest-outerwear', 4.9, 245, 390, 1, 0),
  (6, 'cat-w-rok', 'Pleated Midi Skirt Ivory', 'pleated-midi-skirt-ivory', 145000, 185000, 22, 'Rok midi lipit permanen dengan pinggang karet tersembunyi yang nyaman dan siluet A-line anggun.', 'Matte Crepe Silk-Touch', 'pleated-skirt', 4.8, 198, 310, 0, 1),
  (7, 'cat-w-dress', 'Botanical Midi Dress', 'botanical-midi-dress', 249000, 320000, 22, 'Dress midi berlengan puff ringan dengan tali pinggang lepas-pasang yang membentuk siluet proporsional.', 'Organic Poplin Cotton', 'midi-dress', 4.9, 312, 415, 1, 1),
  (8, 'cat-w-atasan', 'Ribbed Knit Atasan', 'ribbed-knit-atasan', 119000, 149000, 20, 'Atasan rajut ribbed halus dengan kerah boatneck modern. Elastis, lembut di kulit, dan tidak mudah melar.', 'Fine Viscose Knit', 'knit-top', 4.7, 164, 280, 0, 0),
  (9, 'cat-w-celana', 'High-Waist Wide Trousers', 'high-waist-wide-trousers', 175000, 225000, 22, 'Celana wide-leg berpinggang tinggi dengan lipatan depan rapi untuk siluet jenjang dan nyaman.', 'Semi-Wool Breathable', 'cargo-pants', 4.8, 210, 340, 0, 0),
  (10, 'cat-m-kemeja', 'Oxford Casual Kemeja', 'oxford-casual-kemeja', 179000, 229000, 22, 'Kemeja pria oxford katun bertekstur halus dengan kerah button-down klasik dan saku dada tunggal.', '100% Brushed Cotton Oxford', 'oxford-shirt', 4.8, 412, 590, 1, 0),
  (11, 'cat-m-jaket', 'Canvas Field Jaket', 'canvas-field-jaket', 315000, 399000, 21, 'Jaket kanvas utility dengan kerah korduroi kontras, resleting logam dua arah, dan empat saku depan.', 'Heavy Washed Cotton Canvas', 'field-jacket', 4.9, 185, 270, 0, 1),
  (12, 'cat-m-hoodie', 'Heavyweight Forest Hoodie', 'heavyweight-forest-hoodie', 229000, 289000, 21, 'Hoodie fleece katun 360 GSM dengan tudung ganda yang kokoh dan saku kanguru tersembunyi.', '100% Cotton Fleece 360 GSM', 'forest-hoodie', 4.9, 530, 680, 1, 0),
  (13, 'cat-m-outerwear', 'Tailored Trench Outerwear', 'tailored-trench-outerwear', 349000, 450000, 22, 'Outerwear trench panjang selutut dengan lapisan tahan gerimis ringan dan siluet bersih modern.', 'Water-Repellent Cotton Gabardine', 'trench-coat', 4.8, 92, 140, 0, 1),
  (14, 'cat-acc-bags', 'Minimalist Canvas Tote', 'minimalist-canvas-tote', 139000, 179000, 22, 'Tas tote kanvas tebal dengan kompartemen laptop 14 inci, pengait kunci internal, dan tali bahu ergonomis.', 'Organic Cotton Canvas 16oz', 'canvas-tote', 4.9, 280, 430, 0, 1),
  (15, 'cat-m-kaos', 'CLOVE Knit Polo Shirt', 'clove-knit-polo-shirt', 189000, 245000, 23, 'Polo rajut berkerah terbuka dengan tekstur katun piqué halus yang adem dan berkelas untuk tampilan smart-casual.', '100% Textured Cotton Knit', 'polo-knit', 4.9, 318, 495, 1, 1),
  (16, 'cat-m-celana', 'Tailored Cotton Chino Pants', 'tailored-cotton-chino-pants', 199000, 259000, 23, 'Celana chino potongan tapered modern dengan bahan twill katun elastis ringan serta kancing tanduk alami.', '98% Cotton Twill, 2% Elastane', 'chino-pants', 4.8, 410, 620, 1, 1),
  (17, 'cat-m-celana', 'Relaxed Selvedge Denim Jeans', 'relaxed-selvedge-denim-jeans', 269000, 349000, 23, 'Celana jeans denim indigo washed potongan straight-relaxed dengan jahitan rantai kokoh dan patch kulit autentik.', '13.5oz Organic Selvedge Denim', 'denim-jeans', 4.9, 274, 460, 1, 1),
  (18, 'cat-w-celana', 'Straight Vintage Denim Women', 'straight-vintage-denim-women', 259000, 329000, 21, 'Celana jeans high-rise berpotongan lurus yang memberi kesan kaki jenjang dan nyaman untuk gaya kasual harian.', '12oz Soft Washed Cotton Denim', 'denim-jeans', 4.8, 230, 380, 0, 1),
  (19, 'cat-w-celana', 'Pleated Chino Relaxed Trousers', 'pleated-chino-relaxed-trousers', 189000, 239000, 21, 'Celana chino wanita berlipit halus dengan pinggang rapi dan bahan katun twill lembut yang jatuh natural.', 'Organic Cotton Twill', 'chino-pants', 4.8, 185, 315, 0, 1),
  (20, 'cat-w-kemeja', 'Ivory Resort Oxford Shirt', 'ivory-resort-oxford-shirt', 169000, 219000, 23, 'Kemeja wanita potongan relaxed warna ivory lembut dengan bahan katun linen ringan untuk kerja maupun santai.', 'Organic Cotton Linen', 'oxford-shirt', 4.8, 192, 350, 0, 1),
  (21, 'cat-m-kaos', 'Essential Fine Ribbed Knitwear', 'essential-fine-ribbed-knitwear', 195000, 249000, 22, 'Atasan rajut pria fine-ribbed yang ringan, hangat, dan mudah dipadukan dengan chino maupun celana denim.', 'Combed Cotton Viscose Knit', 'knit-top', 4.7, 140, 245, 0, 1),
  (22, 'cat-w-atasan', 'CLOVE Heavyweight Crew Tee', 'clove-heavyweight-crew-tee', 95000, 129000, 26, 'Kaos wanita potongan boxy nyaman berbahan cotton combed 24s dengan kerah rib tebal yang tidak mudah melar.', '100% Cotton Combed 24s', 'oversize-tee', 4.9, 290, 480, 0, 1),
  (23, 'cat-acc-bags', 'Heritage Canvas Crossbody Bag', 'heritage-canvas-crossbody-bag', 219000, 289000, 24, 'Tas selempang kanvas olive tebal dengan aksen kulit nabati tan dan gesper kuningan tahan lama untuk harian.', 'Waxed Cotton Canvas & Vegetable-Tanned Leather', 'crossbody-bag', 4.9, 342, 510, 1, 1),
  (24, 'cat-acc-caps', 'Organic Twill Classic Cap', 'organic-twill-classic-cap', 89000, 119000, 25, 'Topi 6-panel berbahan organic brushed twill dengan tali pengatur belakang berbahan kuningan matte.', '100% Organic Brushed Cotton Twill', 'canvas-cap', 4.8, 215, 395, 0, 1),
  (25, 'cat-acc-belts', 'Full-Grain Brass Leather Belt', 'full-grain-brass-leather-belt', 149000, 199000, 25, 'Ikat pinggang kulit asli full-grain jahitan tangan dengan buckle kuningan solid yang cocok untuk chino maupun denim.', '100% Full-Grain Cowhide Leather & Solid Brass', 'leather-belt', 4.9, 176, 285, 0, 1),
  (26, 'cat-acc-bags', 'Daily Utility Messenger Pouch', 'daily-utility-messenger-pouch', 175000, 225000, 22, 'Tas selempang ringkas untuk gadget dan dompet dengan kantong depan cepat akses dan tali bahu adjustable.', 'Heavyweight Canvas & Brass Hardware', 'crossbody-bag', 4.8, 132, 220, 0, 1);

INSERT INTO product_variants (product_id, size, color_name, color_hex, stock) VALUES
  (1, 'S', 'Forest Green', '#344E41', 28),
  (1, 'M', 'Forest Green', '#344E41', 28),
  (1, 'L', 'Forest Green', '#344E41', 28),
  (1, 'XL', 'Forest Green', '#344E41', 25),
  (1, 'S', 'Charcoal', '#28332D', 26),
  (1, 'M', 'Charcoal', '#28332D', 26),
  (1, 'L', 'Charcoal', '#28332D', 26),
  (1, 'XL', 'Charcoal', '#28332D', 23),
  (1, 'S', 'Ivory Cream', '#FAF9F6', 24),
  (1, 'M', 'Ivory Cream', '#FAF9F6', 24),
  (1, 'L', 'Ivory Cream', '#FAF9F6', 24),
  (1, 'XL', 'Ivory Cream', '#FAF9F6', 21),
  (1, 'S', 'Sage Olive', '#A3B18A', 22),
  (1, 'M', 'Sage Olive', '#A3B18A', 22),
  (1, 'L', 'Sage Olive', '#A3B18A', 22),
  (1, 'XL', 'Sage Olive', '#A3B18A', 19),
  (2, 'S', 'Sage Olive', '#6B7755', 22),
  (2, 'M', 'Sage Olive', '#6B7755', 22),
  (2, 'L', 'Sage Olive', '#6B7755', 22),
  (2, 'XL', 'Sage Olive', '#6B7755', 19),
  (2, 'S', 'Forest Green', '#344E41', 20),
  (2, 'M', 'Forest Green', '#344E41', 20),
  (2, 'L', 'Forest Green', '#344E41', 20),
  (2, 'XL', 'Forest Green', '#344E41', 17),
  (2, 'S', 'Warm Khaki', '#C7B89B', 18),
  (2, 'M', 'Warm Khaki', '#C7B89B', 18),
  (2, 'L', 'Warm Khaki', '#C7B89B', 18),
  (2, 'XL', 'Warm Khaki', '#C7B89B', 15),
  (3, 'S', 'Sage Green', '#A3B18A', 18),
  (3, 'M', 'Sage Green', '#A3B18A', 18),
  (3, 'L', 'Sage Green', '#A3B18A', 18),
  (3, 'XL', 'Sage Green', '#A3B18A', 15),
  (3, 'S', 'Ivory', '#FAF9F6', 16),
  (3, 'M', 'Ivory', '#FAF9F6', 16),
  (3, 'L', 'Ivory', '#FAF9F6', 16),
  (3, 'XL', 'Ivory', '#FAF9F6', 13),
  (3, 'S', 'Forest Green', '#344E41', 14),
  (3, 'M', 'Forest Green', '#344E41', 14),
  (3, 'L', 'Forest Green', '#344E41', 14),
  (3, 'XL', 'Forest Green', '#344E41', 11),
  (4, 'S', 'Soft Beige', '#E9E5D9', 16),
  (4, 'M', 'Soft Beige', '#E9E5D9', 16),
  (4, 'L', 'Soft Beige', '#E9E5D9', 16),
  (4, 'XL', 'Soft Beige', '#E9E5D9', 13),
  (4, 'S', 'Ivory', '#FAF9F6', 14),
  (4, 'M', 'Ivory', '#FAF9F6', 14),
  (4, 'L', 'Ivory', '#FAF9F6', 14),
  (4, 'XL', 'Ivory', '#FAF9F6', 11),
  (4, 'S', 'Sage Green', '#A3B18A', 12),
  (4, 'M', 'Sage Green', '#A3B18A', 12),
  (4, 'L', 'Sage Green', '#A3B18A', 12),
  (4, 'XL', 'Sage Green', '#A3B18A', 9),
  (5, 'S', 'Forest Green', '#344E41', 12),
  (5, 'M', 'Forest Green', '#344E41', 12),
  (5, 'L', 'Forest Green', '#344E41', 12),
  (5, 'XL', 'Forest Green', '#344E41', 9),
  (5, 'S', 'Charcoal', '#28332D', 10),
  (5, 'M', 'Charcoal', '#28332D', 10),
  (5, 'L', 'Charcoal', '#28332D', 10),
  (5, 'XL', 'Charcoal', '#28332D', 7),
  (5, 'S', 'Champagne Sand', '#D6BD8A', 8),
  (5, 'M', 'Champagne Sand', '#D6BD8A', 8),
  (5, 'L', 'Champagne Sand', '#D6BD8A', 8),
  (5, 'XL', 'Champagne Sand', '#D6BD8A', 5),
  (6, 'S', 'Ivory', '#FAF9F6', 14),
  (6, 'M', 'Ivory', '#FAF9F6', 14),
  (6, 'L', 'Ivory', '#FAF9F6', 14),
  (6, 'XL', 'Ivory', '#FAF9F6', 11),
  (6, 'S', 'Soft Beige', '#E9E5D9', 12),
  (6, 'M', 'Soft Beige', '#E9E5D9', 12),
  (6, 'L', 'Soft Beige', '#E9E5D9', 12),
  (6, 'XL', 'Soft Beige', '#E9E5D9', 9),
  (6, 'S', 'Forest Green', '#344E41', 10),
  (6, 'M', 'Forest Green', '#344E41', 10),
  (6, 'L', 'Forest Green', '#344E41', 10),
  (6, 'XL', 'Forest Green', '#344E41', 7),
  (7, 'S', 'Sage Green', '#A3B18A', 11),
  (7, 'M', 'Sage Green', '#A3B18A', 11),
  (7, 'L', 'Sage Green', '#A3B18A', 11),
  (7, 'XL', 'Sage Green', '#A3B18A', 8),
  (7, 'S', 'Forest Green', '#344E41', 9),
  (7, 'M', 'Forest Green', '#344E41', 9),
  (7, 'L', 'Forest Green', '#344E41', 9),
  (7, 'XL', 'Forest Green', '#344E41', 6),
  (7, 'S', 'Champagne Gold', '#D6BD8A', 7),
  (7, 'M', 'Champagne Gold', '#D6BD8A', 7),
  (7, 'L', 'Champagne Gold', '#D6BD8A', 7),
  (7, 'XL', 'Champagne Gold', '#D6BD8A', 4),
  (8, 'S', 'Charcoal', '#28332D', 19),
  (8, 'M', 'Charcoal', '#28332D', 19),
  (8, 'L', 'Charcoal', '#28332D', 19),
  (8, 'XL', 'Charcoal', '#28332D', 16),
  (8, 'S', 'Ivory', '#FAF9F6', 17),
  (8, 'M', 'Ivory', '#FAF9F6', 17),
  (8, 'L', 'Ivory', '#FAF9F6', 17),
  (8, 'XL', 'Ivory', '#FAF9F6', 14),
  (8, 'S', 'Sage Green', '#A3B18A', 15),
  (8, 'M', 'Sage Green', '#A3B18A', 15),
  (8, 'L', 'Sage Green', '#A3B18A', 15),
  (8, 'XL', 'Sage Green', '#A3B18A', 12),
  (9, 'S', 'Soft Beige', '#E9E5D9', 15),
  (9, 'M', 'Soft Beige', '#E9E5D9', 15),
  (9, 'L', 'Soft Beige', '#E9E5D9', 15),
  (9, 'XL', 'Soft Beige', '#E9E5D9', 12),
  (9, 'S', 'Charcoal', '#28332D', 13),
  (9, 'M', 'Charcoal', '#28332D', 13),
  (9, 'L', 'Charcoal', '#28332D', 13),
  (9, 'XL', 'Charcoal', '#28332D', 10),
  (10, 'S', 'Ivory Cream', '#FAF9F6', 20),
  (10, 'M', 'Ivory Cream', '#FAF9F6', 20),
  (10, 'L', 'Ivory Cream', '#FAF9F6', 20),
  (10, 'XL', 'Ivory Cream', '#FAF9F6', 17),
  (10, 'S', 'Sage Green', '#A3B18A', 18),
  (10, 'M', 'Sage Green', '#A3B18A', 18),
  (10, 'L', 'Sage Green', '#A3B18A', 18),
  (10, 'XL', 'Sage Green', '#A3B18A', 15),
  (10, 'S', 'Forest Green', '#344E41', 16),
  (10, 'M', 'Forest Green', '#344E41', 16),
  (10, 'L', 'Forest Green', '#344E41', 16),
  (10, 'XL', 'Forest Green', '#344E41', 13),
  (11, 'S', 'Forest Green', '#344E41', 9),
  (11, 'M', 'Forest Green', '#344E41', 9),
  (11, 'L', 'Forest Green', '#344E41', 9),
  (11, 'XL', 'Forest Green', '#344E41', 6),
  (11, 'S', 'Charcoal', '#28332D', 7),
  (11, 'M', 'Charcoal', '#28332D', 7),
  (11, 'L', 'Charcoal', '#28332D', 7),
  (11, 'XL', 'Charcoal', '#28332D', 4),
  (12, 'S', 'Forest Green', '#344E41', 17),
  (12, 'M', 'Forest Green', '#344E41', 17),
  (12, 'L', 'Forest Green', '#344E41', 17),
  (12, 'XL', 'Forest Green', '#344E41', 14),
  (12, 'S', 'Charcoal', '#28332D', 15),
  (12, 'M', 'Charcoal', '#28332D', 15),
  (12, 'L', 'Charcoal', '#28332D', 15),
  (12, 'XL', 'Charcoal', '#28332D', 12),
  (12, 'S', 'Soft Beige', '#E9E5D9', 13),
  (12, 'M', 'Soft Beige', '#E9E5D9', 13),
  (12, 'L', 'Soft Beige', '#E9E5D9', 13),
  (12, 'XL', 'Soft Beige', '#E9E5D9', 10),
  (13, 'S', 'Warm Khaki', '#C7B89B', 7),
  (13, 'M', 'Warm Khaki', '#C7B89B', 7),
  (13, 'L', 'Warm Khaki', '#C7B89B', 7),
  (13, 'XL', 'Warm Khaki', '#C7B89B', 4),
  (13, 'S', 'Charcoal', '#28332D', 5),
  (13, 'M', 'Charcoal', '#28332D', 5),
  (13, 'L', 'Charcoal', '#28332D', 5),
  (13, 'XL', 'Charcoal', '#28332D', 2),
  (14, 'M', 'Charcoal', '#28332D', 18),
  (14, 'L', 'Charcoal', '#28332D', 14),
  (14, 'M', 'Soft Beige', '#E9E5D9', 15),
  (14, 'L', 'Forest Green', '#344E41', 4),
  (15, 'S', 'Forest Green', '#344E41', 18),
  (15, 'M', 'Forest Green', '#344E41', 18),
  (15, 'L', 'Forest Green', '#344E41', 18),
  (15, 'XL', 'Forest Green', '#344E41', 15),
  (15, 'S', 'Ivory Cream', '#FAF9F6', 16),
  (15, 'M', 'Ivory Cream', '#FAF9F6', 16),
  (15, 'L', 'Ivory Cream', '#FAF9F6', 16),
  (15, 'XL', 'Ivory Cream', '#FAF9F6', 13),
  (15, 'S', 'Charcoal', '#28332D', 14),
  (15, 'M', 'Charcoal', '#28332D', 14),
  (15, 'L', 'Charcoal', '#28332D', 14),
  (15, 'XL', 'Charcoal', '#28332D', 11),
  (16, 'S', 'Warm Khaki', '#C7B89B', 20),
  (16, 'M', 'Warm Khaki', '#C7B89B', 20),
  (16, 'L', 'Warm Khaki', '#C7B89B', 20),
  (16, 'XL', 'Warm Khaki', '#C7B89B', 17),
  (16, 'S', 'Forest Green', '#344E41', 18),
  (16, 'M', 'Forest Green', '#344E41', 18),
  (16, 'L', 'Forest Green', '#344E41', 18),
  (16, 'XL', 'Forest Green', '#344E41', 15),
  (16, 'S', 'Charcoal', '#28332D', 16),
  (16, 'M', 'Charcoal', '#28332D', 16),
  (16, 'L', 'Charcoal', '#28332D', 16),
  (16, 'XL', 'Charcoal', '#28332D', 13),
  (17, 'S', 'Vintage Indigo', '#2F4858', 16),
  (17, 'M', 'Vintage Indigo', '#2F4858', 16),
  (17, 'L', 'Vintage Indigo', '#2F4858', 16),
  (17, 'XL', 'Vintage Indigo', '#2F4858', 13),
  (17, 'S', 'Charcoal', '#28332D', 14),
  (17, 'M', 'Charcoal', '#28332D', 14),
  (17, 'L', 'Charcoal', '#28332D', 14),
  (17, 'XL', 'Charcoal', '#28332D', 11),
  (18, 'S', 'Vintage Indigo', '#2F4858', 15),
  (18, 'M', 'Vintage Indigo', '#2F4858', 15),
  (18, 'L', 'Vintage Indigo', '#2F4858', 15),
  (18, 'XL', 'Vintage Indigo', '#2F4858', 12),
  (18, 'S', 'Soft Beige', '#E9E5D9', 13),
  (18, 'M', 'Soft Beige', '#E9E5D9', 13),
  (18, 'L', 'Soft Beige', '#E9E5D9', 13),
  (18, 'XL', 'Soft Beige', '#E9E5D9', 10),
  (19, 'S', 'Warm Khaki', '#C7B89B', 17),
  (19, 'M', 'Warm Khaki', '#C7B89B', 17),
  (19, 'L', 'Warm Khaki', '#C7B89B', 17),
  (19, 'XL', 'Warm Khaki', '#C7B89B', 14),
  (19, 'S', 'Ivory', '#FAF9F6', 15),
  (19, 'M', 'Ivory', '#FAF9F6', 15),
  (19, 'L', 'Ivory', '#FAF9F6', 15),
  (19, 'XL', 'Ivory', '#FAF9F6', 12),
  (20, 'S', 'Ivory Cream', '#FAF9F6', 16),
  (20, 'M', 'Ivory Cream', '#FAF9F6', 16),
  (20, 'L', 'Ivory Cream', '#FAF9F6', 16),
  (20, 'XL', 'Ivory Cream', '#FAF9F6', 13),
  (20, 'S', 'Sage Green', '#A3B18A', 14),
  (20, 'M', 'Sage Green', '#A3B18A', 14),
  (20, 'L', 'Sage Green', '#A3B18A', 14),
  (20, 'XL', 'Sage Green', '#A3B18A', 11),
  (21, 'S', 'Charcoal', '#28332D', 14),
  (21, 'M', 'Charcoal', '#28332D', 14),
  (21, 'L', 'Charcoal', '#28332D', 14),
  (21, 'XL', 'Charcoal', '#28332D', 11),
  (21, 'S', 'Forest Green', '#344E41', 12),
  (21, 'M', 'Forest Green', '#344E41', 12),
  (21, 'L', 'Forest Green', '#344E41', 12),
  (21, 'XL', 'Forest Green', '#344E41', 9),
  (22, 'S', 'Forest Green', '#344E41', 22),
  (22, 'M', 'Forest Green', '#344E41', 22),
  (22, 'L', 'Forest Green', '#344E41', 22),
  (22, 'XL', 'Forest Green', '#344E41', 19),
  (22, 'S', 'Ivory Cream', '#FAF9F6', 20),
  (22, 'M', 'Ivory Cream', '#FAF9F6', 20),
  (22, 'L', 'Ivory Cream', '#FAF9F6', 20),
  (22, 'XL', 'Ivory Cream', '#FAF9F6', 17),
  (23, 'M', 'Sage Olive', '#4B5340', 16),
  (23, 'L', 'Sage Olive', '#4B5340', 12),
  (23, 'M', 'Charcoal', '#28332D', 10),
  (24, 'M', 'Forest Green', '#344E41', 24),
  (24, 'L', 'Soft Beige', '#E9E5D9', 18),
  (24, 'M', 'Charcoal', '#28332D', 14),
  (25, 'M', 'Saddle Brown', '#6B4226', 15),
  (25, 'L', 'Saddle Brown', '#6B4226', 18),
  (25, 'XL', 'Charcoal', '#28332D', 12),
  (26, 'M', 'Sage Olive', '#4B5340', 19),
  (26, 'M', 'Warm Khaki', '#C7B89B', 12);

INSERT INTO addresses (user_id, label, recipient_name, phone, street, city, province, postal_code, is_default) VALUES
  (1, 'Rumah Utama', 'Maulidina Nuraeni', '0812-8890-4311', 'Jl. Melati No. 12, Sukabumi', 'Kota Sukabumi', 'Jawa Barat', '43111', 1),
  (1, 'Kantor Studio', 'Maulidina Nuraeni', '0812-8890-4311', 'Jl. Dago Pakar Barat No. 48', 'Kota Bandung', 'Jawa Barat', '40135', 0);

INSERT INTO vouchers (code, title, description, discount_type, value, max_discount, min_spend, is_active) VALUES
  ('CLOVE20', 'Diskon 20% Koleksi Pilihan', 'Potongan 20% hingga Rp 50.000 untuk minimum belanja Rp 150.000.', 'percent', 20, 50000, 150000, 1),
  ('GRATISONGKIR', 'Gratis Ongkos Kirim', 'Potongan ongkir Rp 16.000 ke seluruh pulau Jawa.', 'shipping', 16000, 16000, 100000, 1),
  ('WELCOME15', 'Potongan Member Baru Rp 15.000', 'Berlaku untuk seluruh produk dengan minimal transaksi Rp 90.000.', 'fixed', 15000, 15000, 90000, 1);

INSERT INTO carts (id, user_id) VALUES (1, 1);
INSERT INTO cart_items (cart_id, product_id, size, color_name, quantity, selected) VALUES
  (1, 1, 'M', 'Forest Green', 1, 1),
  (1, 2, 'M', 'Sage Olive', 1, 1);

INSERT INTO wishlists (user_id, product_id) VALUES (1, 1), (1, 2), (1, 3);

INSERT INTO orders (id, order_number, user_id, address_snapshot, subtotal, shipping_fee, discount_amount, total_amount, note_to_seller, status) VALUES
  (1, '#CLV20261201', 1, 'Jl. Melati No. 12, Kota Sukabumi, Jawa Barat 43111', 228000, 16000, 0, 244000, 'Mohon dikemas rapi.', 'Dikirim'),
  (2, '#CLV20261128', 1, 'Jl. Melati No. 12, Kota Sukabumi, Jawa Barat 43111', 165000, 14000, 0, 179000, '', 'Selesai');

INSERT INTO order_items (order_id, product_id, product_name, size, color_name, unit_price, quantity) VALUES
  (1, 1, 'CLOVE Oversize T-Shirt', 'M', 'Forest Green', 99000, 1),
  (1, 2, 'Cargo Pants Utility', 'M', 'Sage Olive', 129000, 1),
  (2, 4, 'Linen Oversized Shirt', 'M', 'Soft Beige', 165000, 1);

INSERT INTO payments (order_id, method, status, payment_code) VALUES
  (1, 'Transfer Bank', 'Terverifikasi', '88081288904311'),
  (2, 'E-Wallet (OVO, DANA, GoPay)', 'Terverifikasi', 'GOPAY-992184');

INSERT INTO shipments (order_id, courier_name, tracking_number) VALUES
  (1, 'CLOVE Express · JNE Reguler', 'CLV-ID-88492014'),
  (2, 'SiCepat Best', 'SCP-00291847');

INSERT INTO reviews (product_id, user_id, rating, comment) VALUES
  (1, 1, 5, 'Bahannya adem banget, ketebalan 24s-nya pas dan warna Forest Green-nya elegan.'),
  (2, 3, 5, 'Kantong cargo banyak dan siluet tetap rapi untuk kerja maupun santai.');

INSERT INTO notifications (target_role, user_id, title, message, category, is_read) VALUES
  ('customer', 1, 'Pesanan #CLV20261201 Sedang Dikirim', 'Paket Anda sedang dalam perjalanan menuju Sukabumi.', 'order', 0),
  ('admin', NULL, 'Pesanan Baru #CLV20261201', 'Maulidina Nuraeni memesan senilai Rp 244.000.', 'order', 0),
  ('admin', NULL, 'Stok Menipis: Minimalist Canvas Tote', 'Varian Forest Green ukuran L tersisa 4 unit.', 'stock', 0);

INSERT INTO store_settings (id, store_name, tagline, contact_phone, contact_email, operational_hours, store_address, banner_title, banner_subtitle, about_intro, vision, missions_json) VALUES
  (1, 'CLOVE.', 'Your Style, Your Story', '+62 21 5550 8840', 'hello@clovefashion.id', 'Senin - Minggu · 09:00 - 21:00 WIB', 'Jl. Senopati No. 88, Kebayoran Baru, Jakarta Selatan 12190', 'Diskon Spesial Up to 70%', 'Koleksi Akhir Tahun Pilihan — Potongan Modern & Bahan Bernapas', 'CLOVE adalah platform fashion online yang hadir untuk memberikan pengalaman berbelanja pakaian yang mudah, nyaman, dan menyenangkan. Kami menyediakan berbagai pilihan fashion pria dan wanita dengan beragam model, ukuran, dan gaya yang dapat disesuaikan dengan kebutuhan serta karakter setiap pelanggan.', 'Menjadi platform fashion online yang modern, terpercaya, dan memberikan pengalaman berbelanja yang praktis bagi semua orang.', '["Menyediakan produk fashion yang beragam dan berkualitas.","Memberikan pengalaman belanja yang mudah dan nyaman.","Menghadirkan pelayanan pelanggan yang baik.","Mengembangkan platform belanja online yang modern dan inovatif."]');
