USE sales_mart;

-- Q1: How does monthly revenue trend, and how fast is it growing month over month?
WITH monthly AS (
  SELECT d.year, d.month,
         SUM(f.revenue) AS revenue,
         COUNT(DISTINCT f.order_id) AS orders
  FROM fact_sales f
  JOIN dim_date d ON d.date_key = f.date_key
  GROUP BY d.year, d.month
)
SELECT year, month, ROUND(revenue, 2) AS revenue, orders,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY year, month))
             / LAG(revenue) OVER (ORDER BY year, month), 1) AS mom_growth_pct
FROM monthly
ORDER BY year, month;

-- Q2: Which payment channel brings the most revenue, and what is its average order value?
SELECT ch.payment_type,
       ROUND(SUM(f.revenue), 2) AS revenue,
       COUNT(DISTINCT f.order_id) AS orders,
       ROUND(SUM(f.revenue) / COUNT(DISTINCT f.order_id), 2) AS avg_order_value,
       ROUND(100 * SUM(f.revenue) / SUM(SUM(f.revenue)) OVER (), 1) AS revenue_share_pct
FROM fact_sales f
JOIN dim_channel ch ON ch.channel_key = f.channel_key
GROUP BY ch.payment_type
ORDER BY revenue DESC;

-- Q3: Which 10 product categories generate the most revenue?
SELECT dp.category_en,
       ROUND(SUM(f.revenue), 2) AS revenue,
       COUNT(*) AS items_sold
FROM fact_sales f
JOIN dim_product dp ON dp.product_key = f.product_key
GROUP BY dp.category_en
ORDER BY revenue DESC
LIMIT 10;

-- Q4: Which categories have the highest freight cost relative to price? (pricing insight)
SELECT dp.category_en,
       ROUND(SUM(f.price), 2) AS item_sales,
       ROUND(SUM(f.freight_value), 2) AS freight,
       ROUND(100 * SUM(f.freight_value) / SUM(f.price), 1) AS freight_pct_of_price
FROM fact_sales f
JOIN dim_product dp ON dp.product_key = f.product_key
GROUP BY dp.category_en
HAVING COUNT(*) >= 100
ORDER BY freight_pct_of_price DESC
LIMIT 10;

-- Q5: Which states generate the most revenue?
SELECT dc.state,
       ROUND(SUM(f.revenue), 2) AS revenue,
       COUNT(DISTINCT dc.customer_key) AS customers
FROM fact_sales f
JOIN dim_customer dc ON dc.customer_key = f.customer_key
GROUP BY dc.state
ORDER BY revenue DESC
LIMIT 10;

-- Q6: RFM customer segments
-- Recency is measured from the last purchase date in the data.
WITH ref AS (
  SELECT MAX(d.full_date) AS ref_date
  FROM fact_sales f JOIN dim_date d ON d.date_key = f.date_key
),
rfm AS (
  SELECT f.customer_key,
         DATEDIFF((SELECT ref_date FROM ref), MAX(d.full_date)) AS recency_days,
         COUNT(DISTINCT f.order_id) AS frequency,
         SUM(f.revenue) AS monetary
  FROM fact_sales f
  JOIN dim_date d ON d.date_key = f.date_key
  GROUP BY f.customer_key
),
scored AS (
  SELECT *,
         NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,  -- 4 = most recent
         NTILE(4) OVER (ORDER BY monetary) AS m_score            -- 4 = highest spend
  FROM rfm
)
SELECT CASE
         WHEN frequency >= 2 AND r_score >= 3 THEN 'Loyal / repeat'
         WHEN frequency >= 2 THEN 'Repeat but lapsing'
         WHEN r_score >= 3 AND m_score >= 3 THEN 'New high-value'
         WHEN r_score >= 3 THEN 'New low-value'
         WHEN m_score >= 3 THEN 'Lost high-value'
         ELSE 'Lost low-value'
       END AS segment,
       COUNT(*) AS customers,
       ROUND(AVG(monetary), 2) AS avg_spend,
       ROUND(SUM(monetary), 2) AS total_revenue
FROM scored
GROUP BY segment
ORDER BY total_revenue DESC;