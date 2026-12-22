# Sales Analytics with SQL

A **data analyst** project that answers business questions about a two-year e-commerce business with **SQL** (DuckDB), then turns the results into charts and a short insights report for decision-makers.

**Skills shown:** joins, CTEs, aggregations, window functions (`LAG`, `DENSE_RANK`, `NTILE`, running totals), cohort analysis, RFM segmentation, pivoting with `FILTER`, Python (pandas, matplotlib) and data storytelling.

## Business questions and queries

| # | Question | SQL techniques | File |
|---|---|---|---|
| 1 | How is revenue trending month by month? | aggregation, `LAG` for MoM growth, running YTD total | [`sql/01_monthly_revenue.sql`](sql/01_monthly_revenue.sql) |
| 2 | What are the top products in each category? | `DENSE_RANK`, share of category with window `SUM` | [`sql/02_top_products_by_category.sql`](sql/02_top_products_by_category.sql) |
| 3 | Do customers come back after their first order? | cohort analysis, `DATEDIFF` | [`sql/03_cohort_retention.sql`](sql/03_cohort_retention.sql) |
| 4 | Who are our best customers, and who is at risk? | RFM scoring with `NTILE`, `CASE` segmentation | [`sql/04_rfm_segments.sql`](sql/04_rfm_segments.sql) |
| 5 | Which acquisition channels bring the most valuable customers? | `LEFT JOIN`, revenue per customer, repeat rate | [`sql/05_channel_performance.sql`](sql/05_channel_performance.sql) |
| 6 | How does revenue split by category and region? | pivot with `FILTER`, share of total | [`sql/06_category_region_mix.sql`](sql/06_category_region_mix.sql) |

## Key insights

The full report is in [`results/INSIGHTS.md`](results/INSIGHTS.md). Every number in it is computed by the code, not typed in by hand.

- Revenue grew **51%** year on year. Q4 brings about a **third** of yearly revenue, and December is the peak month.
- **Email** customers are worth about 20% more than **Social** customers and are twice as likely to buy again.
- **"Champions"** (10% of buyers) bring about 18% of revenue.
- Only about **7%** of new customers order again the next month. Retention is the biggest growth lever.

![Monthly revenue](results/monthly_revenue.png)
![Cohort retention](results/cohort_retention.png)
![Channel performance](results/channel_performance.png)

## Run it

```bash
pip install -r requirements.txt
python analysis/run_analysis.py   # generates data, runs all SQL, writes results/ (CSV, charts, INSIGHTS.md)
pytest -q                         # consistency checks on the results
```

## Data

The dataset is **synthetic**, created by [`analysis/generate_data.py`](analysis/generate_data.py) with realistic patterns: about 7,000 customers, 9,500 orders, 72 products in 6 categories, 5 acquisition channels and 4 regions over 2025–2026, with growth, Q4 seasonality, returns and channel-dependent repeat buying. The tables are `customers`, `products`, `orders` and `order_lines`, and returned orders are excluded from revenue.
