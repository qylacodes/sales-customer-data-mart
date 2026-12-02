USE sales_mart;

TRUNCATE TABLE fact_sales;

-- Step 1: one main payment type per order
DROP TABLE IF EXISTS tmp_main_pay;
CREATE TABLE tmp_main_pay AS
SELECT x.oid AS order_id, x.payment_type
FROM (
  SELECT CAST(p.order_id AS CHAR(32)) AS oid,
         p.payment_type,
         ROW_NUMBER() OVER (PARTITION BY p.order_id
                            ORDER BY p.payment_value DESC) AS rn
  FROM stg_payments p
) x
WHERE x.rn = 1;

CREATE INDEX idx_tmp_main_pay ON tmp_main_pay (order_id);

-- Step 2: load the fact table
INSERT INTO fact_sales (order_id, order_item_id, date_key, customer_key,
                        product_key, channel_key, price, freight_value, revenue)
SELECT i.order_id,
       i.order_item_id,
       DATE_FORMAT(o.order_purchase_timestamp, '%Y%m%d'),
       dc.customer_key,
       dp.product_key,
       ch.channel_key,
       i.price,
       i.freight_value,
       i.price + i.freight_value
FROM stg_order_items i
JOIN stg_orders o      ON o.order_id = i.order_id
JOIN stg_customers c   ON c.customer_id = o.customer_id
JOIN dim_customer dc   ON dc.customer_unique_id = c.customer_unique_id
JOIN dim_product dp    ON dp.product_id = i.product_id
JOIN tmp_main_pay mp   ON mp.order_id = i.order_id
JOIN dim_channel ch    ON ch.payment_type = mp.payment_type
WHERE o.order_status <> 'canceled';

DROP TABLE tmp_main_pay;