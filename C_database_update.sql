USE shopping;

-- =====================================
-- 1. 商品評論資料表
-- =====================================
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

-- =====================================
-- 2. 聯絡我們資料表
-- =====================================
CREATE TABLE IF NOT EXISTS contacts (
    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    inquiry TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================
-- 3. 訂單資料表新增欄位
-- =====================================
-- 以下 ALTER TABLE 已經在原本的資料庫執行過。
-- 若欄位已存在，請勿重複執行。

ALTER TABLE orders
ADD COLUMN recipient_name VARCHAR(100),
ADD COLUMN phone_number VARCHAR(30),
ADD COLUMN address TEXT,
ADD COLUMN payment_method VARCHAR(50),
ADD COLUMN delivery_method VARCHAR(50);

ALTER TABLE orders
ADD COLUMN shipping_fee DECIMAL(10,2) DEFAULT 60,
ADD COLUMN service_fee DECIMAL(10,2) DEFAULT 10;

-- =====================================
-- 4. 外部鍵設定（已建立，不需重複執行）
-- =====================================
-- cart.product_id -> products.product_id
-- order_details.product_id -> products.product_id

-- =====================================
-- 完成
-- =====================================
