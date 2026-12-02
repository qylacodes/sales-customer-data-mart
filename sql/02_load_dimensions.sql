USE sales_mart;

-- Customers: one row per real person (customer_unique_id)
INSERT INTO dim_customer (customer_unique_id, city, state)
SELECT customer_unique_id,
       MIN(LOWER(customer_city)),
       MIN(customer_state)
FROM stg_customers
GROUP BY customer_unique_id;

-- Products: with English category names
INSERT INTO dim_product (product_id, category_en)
SELECT p.product_id,
       COALESCE(t.product_category_name_english, 'unknown')
FROM stg_products p
LEFT JOIN stg_category_translation t
       ON p.product_category_name = t.product_category_name;

-- Channel: one row per payment type
INSERT INTO dim_channel (payment_type)
SELECT DISTINCT payment_type
FROM stg_payments;

-- Date: every day from 2016-09-01 to 2018-12-31
INSERT INTO dim_date (date_key, full_date, year, quarter, month, month_name, weekday_name)
WITH RECURSIVE d AS (
  SELECT DATE('2016-09-01') AS dt
  UNION ALL
  SELECT dt + INTERVAL 1 DAY FROM d WHERE dt < '2018-12-31'
)
SELECT YEAR(dt)*10000 + MONTH(dt)*100 + DAY(dt),
       dt, YEAR(dt), QUARTER(dt), MONTH(dt), MONTHNAME(dt), DAYNAME(dt)
FROM d;