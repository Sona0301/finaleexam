-- 原始六欄版本只執行一次。已有這六個新增欄位請跳過。
USE shopping;
ALTER TABLE products
 ADD COLUMN category VARCHAR(50),
 ADD COLUMN scent VARCHAR(50),
 ADD COLUMN concentration VARCHAR(30),
 ADD COLUMN capacity INT,
 ADD COLUMN product_group VARCHAR(50),
 ADD COLUMN is_active TINYINT(1) NOT NULL DEFAULT 1;
DESCRIBE products;
