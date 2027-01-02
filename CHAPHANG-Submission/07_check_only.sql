-- 可選，僅查詢本機測試庫，不會修改內容。結帳前後各跑一次，比較購物車及庫存。
SELECT product_id, product_name, capacity, price, stock, concentration
FROM chaphang_ab_test.products WHERE product_group = 'CH-F01' ORDER BY capacity;

SELECT c.member_id, p.product_id, p.product_name, p.capacity, c.quantity
FROM chaphang_ab_test.cart c JOIN chaphang_ab_test.products p ON p.product_id=c.product_id
ORDER BY c.member_id, c.product_id;

SELECT o.order_id, o.member_id, o.status, o.total_amount, d.product_id, d.product_name,
       d.unit_price, d.quantity, o.shipping_fee, o.service_fee
FROM chaphang_ab_test.orders o JOIN chaphang_ab_test.order_details d ON d.order_id=o.order_id
ORDER BY o.order_id DESC, d.detail_id LIMIT 20;

SELECT table_name, engine FROM information_schema.tables
WHERE table_schema='chaphang_ab_test' AND table_name IN ('products','orders','order_details','cart');
