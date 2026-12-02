# Sales & Customer Data Mart

A MySQL star-schema data mart built from the Olist Brazilian E-Commerce dataset, with SQL analysis and a Power BI dashboard covering revenue, pricing (freight) and payment-channel performance.

## Project goal

Combine several raw e-commerce tables into one analysis-ready repository, then answer business questions about revenue trends, payment channels, product categories, regions and customer segments.

## Tech stack

- **MySQL 8** for the database and SQL analysis (window functions, CTEs)
- **Python (pandas, SQLAlchemy, PyMySQL)** to load raw CSVs into staging tables
- **Power BI Desktop** for the dashboard
- **Git / GitHub** for version control

## Data

- Source: [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle
- Raw files are **not** included in this repo. Download them from Kaggle and place them in `data/raw/`. Please respect the dataset's license.
- Period covered: about Sep 2016 to Sep 2018

### Source tables used

| Table | Used for |
|---|---|
| customers | customer city and state |
| orders | order dates and status |
| order_items | price and freight |
| payments | payment type (used as "channel") |
| products + category translation | English category names |
| sellers | loaded into staging (not used in the star schema yet) |

## Star schema

**Fact table:** `fact_sales` (one row per order line): order_id, order_item_id, date_key, customer_key, product_key, channel_key, price, freight_value, revenue

**Dimension tables:** `dim_date`, `dim_customer`, `dim_product`, `dim_channel`

![Star schema](docs/images/schema.png)

### Modelling decisions

- **Channel = payment type.** Olist has no sales-channel column, so the payment method is used as the channel. When an order has several payment types, the one with the highest payment value is kept.
- **Revenue = item price + freight.**
- **Customers** are identified by `customer_unique_id` (one row per real person), not `customer_id`, which changes per order.
- **Canceled orders are excluded** from the fact table.

## Dashboard

Three Power BI pages: **Overview** (revenue, orders, average order value, monthly trend), **Pricing & Channel** (revenue and average order value by payment type, freight share by category) and **Customers** (customer count, revenue by state, top categories).

Trend charts cover Jan 2017 to Aug 2018. Months outside that range have too few orders to be meaningful.

![Overview](docs/images/overview.png)
![Pricing & Channel](docs/images/pricing_channel.png)
![Customers](docs/images/customers.png)

RFM customer segmentation was done in SQL (`sql/05_analysis.sql`) and is summarised in [docs/insights.md](docs/insights.md).

## Data limitations

- No cost, margin or discount columns, so profitability is not analysed.
- Sep 2016, Dec 2016 and Sep 2018 have only 1 order each, and Nov 2016 has none. These months are excluded from trend conclusions.
- The dataset is a sample of Olist's business.

## Data quality checks

Results from `sql/04_quality_checks.sql`:

- Loaded **112,105** fact rows from **112,650** source rows
- Excluded **542** items from canceled orders and **3** items with no payment record
- 0 rows with missing keys, 0 duplicate order lines
- Total revenue reconciles between staging and the fact table (15,737,524.06)

## Key insights

Full detail with evidence and recommendations: [docs/insights.md](docs/insights.md)

1. Growth levelled off in 2018 after a strong 2017.
2. Credit cards bring 78.5% of revenue, and boleto and voucher orders have a lower average order value.
3. Revenue is concentrated: the top 10 categories make up about 62%, and SP, RJ and MG about 62%.
4. Freight is about 24% to 29% of item price in bulky categories like electronics and furniture.
5. Only about 3% of customers ordered more than once, and "Lost high-value" customers represent about 37% of revenue.

## How to reproduce

1. Install Python 3, MySQL Server and MySQL Workbench.
2. Download the Olist CSVs from Kaggle into `data/raw/`.
3. Create the environment and install packages:
   ```
   python -m venv venv
   venv\Scripts\activate
   python -m pip install -r requirements.txt
   ```
4. In MySQL Workbench, run `CREATE DATABASE sales_mart;`
5. Load the raw CSVs into staging tables (PowerShell):
   ```
   $env:DB_PASSWORD="your_mysql_password"
   python scripts/load_staging.py
   ```
6. In Workbench, run the SQL scripts in this order:
   `01_create_schema.sql`, `02_load_dimensions.sql`, `02b_create_indexes.sql`, `03_load_fact.sql`, `04_quality_checks.sql`, `05_analysis.sql`
7. Open `powerbi/dashboard.pbix` and point it at your local MySQL database. Power BI's MySQL connector needs MySQL Connector/NET 8.0.x (64-bit) installed. Newer versions may not be detected.

## Project structure

```
sales-customer-data-mart/
├── README.md
├── requirements.txt
├── scripts/
│   └── load_staging.py
├── sql/
│   ├── 01_create_schema.sql
│   ├── 02_load_dimensions.sql
│   ├── 02b_create_indexes.sql
│   ├── 03_load_fact.sql
│   ├── 04_quality_checks.sql
│   └── 05_analysis.sql
├── powerbi/
│   └── dashboard.pbix
└── docs/
    ├── insights.md
    ├── schema.png
    ├── dashboard.pdf
    └── images/
```

## What I would do next

- Add seller performance as a fifth dimension
- Add customer reviews to link satisfaction with repeat purchases
- Automate the full load with a single script
- Add cost data (if available) to analyse margin