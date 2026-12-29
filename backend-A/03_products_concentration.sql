-- CHAPHANG / shopping / only fill missing values. Expect 6 rows in the final result.
UPDATE shopping.products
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
FROM shopping.products
WHERE product_group IN ('CH-F01','CH-F02','CH-F03')
ORDER BY product_group, capacity;
