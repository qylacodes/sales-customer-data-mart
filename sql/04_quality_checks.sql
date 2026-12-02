USE sales_mart;

-- Check 1: row counts (source vs fact)
SELECT 'stg_order_items' AS tbl, COUNT(*) AS n FROM stg_order_items
UNION ALL
SELECT 'fact_sales', COUNT(*) FROM fact_sales;

-- Check 2: rows with missing keys (expect 0)
SELECT COUNT(*) AS rows_with_null_keys
FROM fact_sales
WHERE date_key IS NULL OR customer_key IS NULL
   OR product_key IS NULL OR channel_key IS NULL;

-- Check 3: zero or negative prices (expect 0)
SELECT COUNT(*) AS bad_prices
FROM fact_sales
WHERE price <= 0;

-- Check 4: duplicate order lines (expect no rows returned)
SELECT order_id, order_item_id, COUNT(*) AS n
FROM fact_sales
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- Check 5: why some source rows are not in the fact table
-- 5a: items from canceled orders
SELECT COUNT(*) AS items_in_canceled_orders
FROM stg_order_items i
JOIN stg_orders o ON o.order_id = i.order_id
WHERE o.order_status = 'canceled';

-- 5b: items from non-canceled orders that have no payment record
SELECT COUNT(*) AS items_without_payment
FROM stg_order_items i
JOIN stg_orders o ON o.order_id = i.order_id
WHERE o.order_status <> 'canceled'
  AND NOT EXISTS (SELECT 1 FROM stg_payments p WHERE p.order_id = i.order_id);

-- Check 6: revenue total (price + freight) in fact vs staging
SELECT
  (SELECT SUM(revenue) FROM fact_sales) AS fact_revenue,
  (SELECT SUM(i.price + i.freight_value)
   FROM stg_order_items i
   JOIN stg_orders o ON o.order_id = i.order_id
   WHERE o.order_status <> 'canceled'
     AND EXISTS (SELECT 1 FROM stg_payments p WHERE p.order_id = i.order_id)
  ) AS staging_revenue;