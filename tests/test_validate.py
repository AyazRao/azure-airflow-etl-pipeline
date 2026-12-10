import sys
from pathlib import Path

import pandas as pd
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))

from validate import add_total, require_columns, require_rows


def sample():
    return pd.DataFrame(
        {
            "Order ID": ["A-1"],
            "Order Date": ["2024-01-02"],
            "Product Name": ["Desk"],
            "Sales": [10.0],
            "Quantity": [3],
        }
    )


def test_add_total_multiplies_sales_by_quantity():
    out = add_total(sample())
    assert out.loc[0, "Total"] == 30.0


def test_require_columns_rejects_a_missing_field():
    df = add_total(sample()).drop(columns=["Product Name"])
    with pytest.raises(ValueError, match="Product Name"):
        require_columns(df)


def test_require_rows_rejects_an_empty_frame():
    with pytest.raises(ValueError, match="at least 1"):
        require_rows(sample().iloc[0:0])


def test_require_rows_accepts_the_input_count():
    df = add_total(sample())
    assert require_rows(df, len(df)) == 1
