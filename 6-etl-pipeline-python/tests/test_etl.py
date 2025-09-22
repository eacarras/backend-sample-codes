import pandas as pd
from etl_job import transform
def test_transform_normalizes_and_filters():
    df = pd.DataFrame([
        {"order_id": "A1", "customer_email": "a@x.com", "amount": 19.99, "currency": "usd", "created_at": "2024-12-01"},
        {"order_id": "A1", "customer_email": "dup@x.com", "amount": 19.99, "currency": "usd", "created_at": "2024-12-01"},
        {"order_id": "B2", "customer_email": "b@x.com", "amount": 5.0,   "currency": None, "created_at": None},
    ])
    out = transform(df)
    assert len(out) == 2
    assert out.loc[out['order_id']=="A1", "amount_cents"].iloc[0] == 1999
    assert out.loc[out['order_id']=="B2", "currency"].iloc[0] == "USD"
