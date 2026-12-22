"""Sanity checks that the SQL results are internally consistent."""
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "analysis"))
import run_analysis  # noqa: E402


@pytest.fixture(scope="module")
def frames():
    con = run_analysis.connect()
    return run_analysis.run_all(con), con


def test_monthly_revenue_adds_up_to_total(frames):
    f, con = frames
    total = con.execute("select round(sum(net_revenue), 2) from sales").fetchone()[0]
    assert abs(f["01_monthly_revenue"]["revenue"].sum() - total) < 1


def test_month_zero_retention_is_100(frames):
    f, _ = frames
    c = f["03_cohort_retention"]
    assert (c[c["month_number"] == 0]["retention_pct"] == 100).all()


def test_rfm_segments_cover_every_customer(frames):
    f, con = frames
    buyers = con.execute("select count(distinct customer_id) from sales").fetchone()[0]
    assert f["04_rfm_segments"]["customers"].sum() == buyers


def test_top_products_at_most_three_per_category(frames):
    f, _ = frames
    assert f["02_top_products_by_category"].groupby("category").size().max() <= 3
