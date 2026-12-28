-- MySQL，適用已擴充為 12 欄的 shopping.products。整份執行。
-- 庫存 10 為測試值，未公布的濃度與香氣風格留空。容量單位 ml。
-- 圖片路徑依各系列頁面，需另備前端圖檔。CH- 開頭為本次自訂分組。
USE shopping;
SET NAMES utf8mb4;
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
LEFT JOIN products p ON p.product_group=s.product_group AND p.capacity <=> s.capacity
WHERE p.product_id IS NULL
ORDER BY s.product_id;

-- 只修正前一版的圖檔路徑，保留已修改的庫存、價格及自訂圖片。
UPDATE products
SET image = CONCAT('image/', image)
WHERE (product_group IN ('CH-C01','CH-C02','CH-C03','CH-C04','CH-C05','CH-C06')
       AND image IN ('c1.jpg','c2.jpg','c3.jpg'))
   OR (product_group IN ('CH-H01','CH-H02','CH-H03','CH-H04','CH-H05','CH-H06')
       AND image = '5.png');

DROP TEMPORARY TABLE tmp_chaphang_seed;
SELECT category, COUNT(DISTINCT product_group) AS styles, COUNT(*) AS variants
FROM products WHERE product_group LIKE 'CH-%' GROUP BY category;
SELECT product_id,product_name,capacity,price,stock,category,product_group
FROM products WHERE product_group LIKE 'CH-%' ORDER BY product_group,capacity;
SELECT COUNT(DISTINCT product_group) AS total_styles, COUNT(*) AS total_variants
FROM products WHERE product_group LIKE 'CH-%';
