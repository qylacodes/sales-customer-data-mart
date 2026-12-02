import os
import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

url = URL.create(
    "mysql+pymysql",
    username="root",
    password=os.getenv("DB_PASSWORD"),
    host="localhost",
    database="sales_mart",
)
engine = create_engine(url)

files = {
    "stg_customers": "olist_customers_dataset.csv",
    "stg_orders": "olist_orders_dataset.csv",
    "stg_order_items": "olist_order_items_dataset.csv",
    "stg_payments": "olist_order_payments_dataset.csv",
    "stg_products": "olist_products_dataset.csv",
    "stg_category_translation": "product_category_name_translation.csv",
    "stg_sellers": "olist_sellers_dataset.csv",
}

for table, filename in files.items():
    df = pd.read_csv(f"data/raw/{filename}")
    df.to_sql(table, engine, if_exists="replace", index=False, chunksize=5000)
    print(f"Loaded {table}: {len(df)} rows")