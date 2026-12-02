USE sales_mart;

CREATE INDEX idx_orders_order_id      ON stg_orders (order_id(32));
CREATE INDEX idx_orders_customer_id   ON stg_orders (customer_id(32));
CREATE INDEX idx_items_order_id       ON stg_order_items (order_id(32));
CREATE INDEX idx_items_product_id     ON stg_order_items (product_id(32));
CREATE INDEX idx_pay_order_id         ON stg_payments (order_id(32));
CREATE INDEX idx_cust_customer_id     ON stg_customers (customer_id(32));
CREATE INDEX idx_cust_unique_id       ON stg_customers (customer_unique_id(32));

CREATE INDEX idx_dimcust_unique_id    ON dim_customer (customer_unique_id);
CREATE INDEX idx_dimprod_product_id   ON dim_product (product_id);
CREATE INDEX idx_dimchan_payment_type ON dim_channel (payment_type);