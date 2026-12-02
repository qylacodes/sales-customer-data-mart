USE sales_mart;

-- Drop in reverse order so you can re-run this script safely
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_channel;

CREATE TABLE dim_date (
  date_key     INT PRIMARY KEY,        -- e.g. 20170915
  full_date    DATE NOT NULL,
  year         INT,
  quarter      INT,
  month        INT,
  month_name   VARCHAR(15),
  weekday_name VARCHAR(15)
);

CREATE TABLE dim_customer (
  customer_key       INT AUTO_INCREMENT PRIMARY KEY,
  customer_unique_id VARCHAR(50) NOT NULL,
  city               VARCHAR(100),
  state              CHAR(2)
);

CREATE TABLE dim_product (
  product_key INT AUTO_INCREMENT PRIMARY KEY,
  product_id  VARCHAR(50) NOT NULL,
  category_en VARCHAR(100)
);

CREATE TABLE dim_channel (
  channel_key  INT AUTO_INCREMENT PRIMARY KEY,
  payment_type VARCHAR(30) NOT NULL
);

CREATE TABLE fact_sales (
  sales_key     BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id      VARCHAR(50),
  order_item_id INT,
  date_key      INT,
  customer_key  INT,
  product_key   INT,
  channel_key   INT,
  price         DECIMAL(10,2),
  freight_value DECIMAL(10,2),
  revenue       DECIMAL(10,2),
  FOREIGN KEY (date_key)     REFERENCES dim_date(date_key),
  FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
  FOREIGN KEY (product_key)  REFERENCES dim_product(product_key),
  FOREIGN KEY (channel_key)  REFERENCES dim_channel(channel_key)
);