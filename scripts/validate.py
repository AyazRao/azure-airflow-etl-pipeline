"""Checks used by the transform step. No Azure calls."""

REQUIRED_COLUMNS = [
    "Order ID",
    "Order Date",
    "Product Name",
    "Sales",
    "Quantity",
    "Total",
]


def add_total(df):
    out = df.copy()
    out["Total"] = out["Sales"] * out["Quantity"]
    return out


def require_columns(df, columns=None):
    expected = columns or REQUIRED_COLUMNS
    missing = [name for name in expected if name not in df.columns]
    if missing:
        raise ValueError("Missing columns: " + ", ".join(missing))
    return df


def require_rows(df, minimum=1):
    count = len(df)
    if count < minimum:
        raise ValueError(f"Expected at least {minimum} rows, found {count}")
    return count
