
USE chaphang_ab_test;

INSERT INTO products
(product_group, product_name, capacity, price, category,
 scent, image, description, stock, is_active)

SELECT s.product_group, s.product_name, NULL, s.price,
       'Home Fragrance', s.scent, s.image,
       s.description, 10, 1
FROM (
    SELECT
        'CH-H07' AS product_group,
        'Osmanthus & Green Tea Reed Diffuser' AS product_name,
        960 AS price,
        'Elegance' AS scent,
        'image/p9.png' AS image,
        '桂花、綠茶與白麝香，規格：200ml。' AS description

    UNION ALL

    SELECT
        'CH-H08',
        'Roasted Oolong Incense Cones',
        490,
        'Elegance',
        'image/p9.png',
        '焙火烏龍、琥珀與沉香，規格：30顆。'

    UNION ALL

    SELECT
        'CH-H09',
        'Rose & White Tea Fragrance Oil',
        420,
        'Soft & Romantic',
        'image/p7.png',
        '玫瑰、白茶與牡丹，規格：30ml。'

    UNION ALL

    SELECT
        'CH-H10',
        'Peach Blossom & Vanilla Sachet',
        320,
        'Soft & Romantic',
        'image/p7.png',
        '桃花、香草與蜂蜜，規格：2包。'
) AS s

WHERE NOT EXISTS (
    SELECT 1
    FROM products p
    WHERE p.product_group = s.product_group
       OR p.product_name = s.product_name
);

SELECT product_group, product_name, price, stock
FROM products
WHERE category = 'Home Fragrance'
ORDER BY product_group;
