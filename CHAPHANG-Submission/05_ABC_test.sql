-- CHAPHANG | A + B + C 本機測試。於 MySQL Workbench 整份執行。
-- 沿用 chaphang_ab_test，保留已有的帳號、訂單及庫存。空商品表才加入示範商品。
SET NAMES utf8mb4;
SET SESSION default_storage_engine=InnoDB;

-- CREATE DATABASE
CREATE DATABASE IF NOT EXISTS chaphang_ab_test
DEFAULT CHARACTER SET utf8mb4;

USE chaphang_ab_test;

-- 商品table
CREATE TABLE IF NOT EXISTS products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    image VARCHAR(255),
    stock INT NOT NULL DEFAULT 0
);

-- 會員table
CREATE TABLE IF NOT EXISTS members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- orders table
CREATE TABLE IF NOT EXISTS orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(30) DEFAULT '未處理',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

-- order_details table
CREATE TABLE IF NOT EXISTS order_details (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- messages table
CREATE TABLE IF NOT EXISTS messages (
    message_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);




CREATE TABLE IF NOT EXISTS counter (
    id INT PRIMARY KEY,
    views BIGINT NOT NULL DEFAULT 0
);

INSERT IGNORE INTO counter (id, views)
VALUES (1, 0);



CREATE TABLE IF NOT EXISTS subscriptions (
    subscription_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    product_id INT NOT NULL,
    rating INT NOT NULL,
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    UNIQUE (member_id, product_id)
);
CREATE TABLE IF NOT EXISTS contacts (
    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    inquiry TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS cart (
    member_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY(member_id,product_id),
    FOREIGN KEY(member_id) REFERENCES members(member_id),
    FOREIGN KEY(product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

-- 依現有欄位補齊，避免重複新增。
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='members' AND column_name='role'),
  'ALTER TABLE chaphang_ab_test.members ADD COLUMN `role` ENUM(''member'',''admin'') NOT NULL DEFAULT ''member''','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='members' AND column_name='full_name'),
  'ALTER TABLE chaphang_ab_test.members ADD COLUMN `full_name` VARCHAR(100)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='members' AND column_name='phone'),
  'ALTER TABLE chaphang_ab_test.members ADD COLUMN `phone` VARCHAR(30)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='members' AND column_name='address'),
  'ALTER TABLE chaphang_ab_test.members ADD COLUMN `address` VARCHAR(255)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='products' AND column_name='category'),
  'ALTER TABLE chaphang_ab_test.products ADD COLUMN `category` VARCHAR(50)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='products' AND column_name='scent'),
  'ALTER TABLE chaphang_ab_test.products ADD COLUMN `scent` VARCHAR(50)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='products' AND column_name='concentration'),
  'ALTER TABLE chaphang_ab_test.products ADD COLUMN `concentration` VARCHAR(30)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='products' AND column_name='capacity'),
  'ALTER TABLE chaphang_ab_test.products ADD COLUMN `capacity` INT','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='products' AND column_name='product_group'),
  'ALTER TABLE chaphang_ab_test.products ADD COLUMN `product_group` VARCHAR(50)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='products' AND column_name='is_active'),
  'ALTER TABLE chaphang_ab_test.products ADD COLUMN `is_active` TINYINT(1) NOT NULL DEFAULT 1','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='orders' AND column_name='recipient_name'),
  'ALTER TABLE chaphang_ab_test.orders ADD COLUMN `recipient_name` VARCHAR(100)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='orders' AND column_name='phone_number'),
  'ALTER TABLE chaphang_ab_test.orders ADD COLUMN `phone_number` VARCHAR(30)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='orders' AND column_name='address'),
  'ALTER TABLE chaphang_ab_test.orders ADD COLUMN `address` TEXT','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='orders' AND column_name='payment_method'),
  'ALTER TABLE chaphang_ab_test.orders ADD COLUMN `payment_method` VARCHAR(50)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='orders' AND column_name='delivery_method'),
  'ALTER TABLE chaphang_ab_test.orders ADD COLUMN `delivery_method` VARCHAR(50)','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='orders' AND column_name='shipping_fee'),
  'ALTER TABLE chaphang_ab_test.orders ADD COLUMN `shipping_fee` DECIMAL(10,2) DEFAULT 60','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='orders' AND column_name='service_fee'),
  'ALTER TABLE chaphang_ab_test.orders ADD COLUMN `service_fee` DECIMAL(10,2) DEFAULT 10','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;
SET @ddl=IF(EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='chaphang_ab_test' AND table_name='order_details' AND column_name='product_name' AND character_maximum_length < 150),
  'ALTER TABLE chaphang_ab_test.order_details MODIFY COLUMN `product_name` VARCHAR(150) NOT NULL','SET @abc_skip=1');
PREPARE abc_stmt FROM @ddl;
EXECUTE abc_stmt;
DEALLOCATE PREPARE abc_stmt;

-- 新資料庫才填入商品
SET @empty_catalog=(SELECT COUNT(*)=0 FROM products);
DROP TEMPORARY TABLE IF EXISTS tmp_chaphang_seed;
CREATE TEMPORARY TABLE tmp_chaphang_seed LIKE products;
INSERT INTO tmp_chaphang_seed
(product_group, product_name, capacity, price, category, scent, image, description, stock)
VALUES
('CH-F01','Slow Moment',30,400,'Fragrance','Soft & Romantic','fragrance.png','白茶、牡丹、香草與白麝香',10),
('CH-F01','Slow Moment',50,600,'Fragrance','Soft & Romantic','fragrance.png','白茶、牡丹、香草與白麝香',10),
('CH-F02','Morning Dew',30,350,'Fragrance','Fresh & Casual','fragrance.png','白茶、佛手柑、雪松與柑橘',10),
('CH-F02','Morning Dew',50,550,'Fragrance','Fresh & Casual','fragrance.png','白茶、佛手柑、雪松與柑橘',10),
('CH-F03','Quiet Woods',30,450,'Fragrance','Grounded & Intellectual','fragrance.png','紅茶、檀香、雪松與佛手柑',10),
('CH-F03','Quiet Woods',50,650,'Fragrance','Grounded & Intellectual','fragrance.png','紅茶、檀香、雪松與佛手柑',10),
('CH-C01','Morning Citrus & Hinoki',NULL,520,'Candles','Fresh & Casual','image/c1.jpg','柚子、佛手柑與檜木',10),
('CH-C02','Fresh Linen & White Tea',NULL,600,'Candles','Fresh & Casual','image/c2.jpg','棉花、白茶與橙花',10),
('CH-C03','Velvet Rose & Lychee',NULL,650,'Candles','Soft & Romantic','image/c1.jpg','玫瑰、荔枝與柔和麝香',10),
('CH-C04','Peony & Warm Vanilla',NULL,750,'Candles','Soft & Romantic','image/c2.jpg','牡丹、無花果與香草',10),
('CH-C05','Sandalwood & Vetiver',NULL,680,'Candles','Grounded & Intellectual','image/c3.jpg','檀香、岩蘭草與雪松',10),
('CH-C06','Oolong & Amber',NULL,850,'Candles','Elegance','image/c1.jpg','焙香烏龍、琥珀與鳶尾花',10),
('CH-H01','White Tea & Cedar Reed Diffuser',NULL,880,'Home Fragrance',NULL,'image/5.png','白茶與雪松擴香',10),
('CH-H02','Morning Mist Room Spray',NULL,520,'Home Fragrance',NULL,'image/5.png','晨霧空間噴霧',10),
('CH-H03','Sandalwood Incense Sticks',NULL,450,'Home Fragrance',NULL,'image/5.png','檀香線香',10),
('CH-H04','Hinoki & Cypress Linen Spray',NULL,550,'Home Fragrance',NULL,'image/5.png','檜木與柏木織品噴霧',10),
('CH-H05','Bergamot & Sage Fragrance Oil',NULL,380,'Home Fragrance',NULL,'image/5.png','佛手柑與鼠尾草香氛油',10),
('CH-H06','Cedarwood Scented Sachet',NULL,280,'Home Fragrance',NULL,'image/5.png','雪松香包',10),
('CH-E01','Personal Aroma Kit',NULL,1280,'Experience',NULL,'experience.png','七瓶各 5ml 香氛油、手工擴香石與調香指南',10);

-- 依分組及容量判斷是否已存在。<=> 可比較兩個 NULL。
INSERT INTO products
(product_group, product_name, capacity, price, category, scent, image, description, stock)
SELECT s.product_group,s.product_name,s.capacity,s.price,s.category,s.scent,s.image,s.description,s.stock
FROM tmp_chaphang_seed s
WHERE @empty_catalog=1 ORDER BY s.product_id;
DROP TEMPORARY TABLE tmp_chaphang_seed;
-- CHAPHANG / chaphang_ab_test / only fill missing values. Expect 6 rows in the final result.
UPDATE chaphang_ab_test.products
SET concentration = CASE product_group
  WHEN 'CH-F01' THEN 'Eau de Parfum (15-20%)'
  WHEN 'CH-F02' THEN 'Body Mist (1-3%)'
  WHEN 'CH-F03' THEN 'Parfum (20-30%)'
  ELSE concentration END
WHERE product_id > 0 AND category = 'Fragrance'
  AND capacity IN (30, 50)
  AND (concentration IS NULL OR TRIM(concentration) = '')
  AND ((product_group = 'CH-F01' AND product_name = 'Slow Moment')
    OR (product_group = 'CH-F02' AND product_name = 'Morning Dew')
    OR (product_group = 'CH-F03' AND product_name = 'Quiet Woods'));

SELECT product_id, product_group, product_name, capacity, concentration
FROM chaphang_ab_test.products
WHERE product_group IN ('CH-F01','CH-F02','CH-F03')
ORDER BY product_group, capacity;

SELECT DATABASE() AS test_database,COUNT(*) AS variants, COUNT(DISTINCT product_group) AS styles,
  SUM(category='Fragrance' AND COALESCE(concentration,'')<>'') AS fragrance_variants,
  (SELECT COUNT(*) FROM members) AS members_total,
  (SELECT COUNT(*) FROM cart) AS cart_rows,
  (SELECT COUNT(*) FROM orders) AS orders_total
FROM products;
