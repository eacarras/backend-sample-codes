import os, io, logging
from typing import Optional
import pandas as pd
import boto3
from sqlalchemy import create_engine, text
from dotenv import load_dotenv
load_dotenv()
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("etl")
S3_BUCKET = os.getenv("S3_BUCKET", "demo-bucket")
S3_KEY    = os.getenv("S3_KEY", "orders.csv")
DB_URL    = os.getenv("DATABASE_URL", "postgresql://app:password@localhost:5432/appdb")
def extract_from_s3(bucket: str, key: str) -> pd.DataFrame:
    s3 = boto3.client("s3"); obj = s3.get_object(Bucket=bucket, Key=key)
    return pd.read_csv(io.BytesIO(obj["Body"].read()))
def transform(df: pd.DataFrame) -> pd.DataFrame:
    df = df.drop_duplicates(subset=["order_id"])
    df["amount_cents"] = (df["amount"] * 100).astype(int)
    df["currency"] = df["currency"].fillna("USD").str.upper()
    df["created_at"] = pd.to_datetime(df["created_at"], errors="coerce").fillna(pd.Timestamp.utcnow())
    return df[["order_id", "customer_email", "amount_cents", "currency", "created_at"]]
def load_to_pg(df: pd.DataFrame, db_url: str):
    engine = create_engine(db_url)
    with engine.begin() as conn:
        conn.execute(text("""
            CREATE TABLE IF NOT EXISTS etl_orders (
              order_id text PRIMARY KEY,
              customer_email text,
              amount_cents integer,
              currency text,
              created_at timestamptz
            );
        """))
        for _, row in df.iterrows():
            conn.execute(text("""
              INSERT INTO etl_orders (order_id, customer_email, amount_cents, currency, created_at)
              VALUES (:order_id, :customer_email, :amount_cents, :currency, :created_at)
              ON CONFLICT (order_id) DO UPDATE SET
                customer_email = EXCLUDED.customer_email,
                amount_cents   = EXCLUDED.amount_cents,
                currency       = EXCLUDED.currency,
                created_at     = EXCLUDED.created_at;
            """), row.to_dict())
def main():
    log.info("Starting ETL job")
    df_raw = extract_from_s3(S3_BUCKET, S3_KEY)
    df = transform(df_raw)
    load_to_pg(df, DB_URL)
    log.info("ETL completed: %s rows", len(df))
if __name__ == "__main__":
    main()
