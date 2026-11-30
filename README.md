# Olist E-commerce Analysis: Growth, Delivery and Retention

**SQL (MySQL) · Power BI · Brazilian e-commerce data, ~100k orders (2017–2018)**

Olist grew 2.4× year on year, then stalled at ~6.5k orders a month. This project looks for the reasons and finds two separate problems: **late deliveries concentrated in Rio de Janeiro and the north-east**, and **retention that is low for every customer (3% ever buy again)**. It ends with three recommendations, each with an estimated impact.

📄 **[Read the 1-page insights memo](memo.md)**

---

## Key findings

*Window: Jan 2017 – Aug 2018, delivered orders only.*

| # | Finding | Number |
|---|---|---|
| 1 | **Growth has stalled.** Orders grew 2.4× year on year (Jan–Aug), but have been flat since Jan 2018. | 22.0k → 52.8k orders; ~6–7k/month through 2018 |
| 2 | **1 in 12 orders arrives late**, and late orders arrive more than a week after the promised date. | 8.1% late; 8.9 days late on average |
| 3 | **Lateness is regional.** The north-east is late 2–3× as often as São Paulo. Rio, the 2nd-biggest market, accounts for ~21% of all late orders. | MA 19.6%, CE 15.4%, BA 14.0%, RJ 13.5% vs SP 5.9% |
| 4 | **Almost nobody comes back.** | 3.0% repeat rate (2,789 of 93,104 customers) |
| 5 | **A late first order lowers the chance of a repeat purchase, but only a little.** The gap is statistically significant (z ≈ 2.6, p < 0.01) but small in volume. | 2.50% (late) vs 3.04% (on time) |

**So:** delivery and retention are **two separate problems**. Even customers whose first order arrived on time almost never return, so fixing delivery alone won't restart growth.

### Other context
- ~R$15.4M revenue across 96.2k orders; average order value ~R$160.
- Black Friday (Nov 2017): orders +63% vs October.
- No category dominates: the top 10 make up ~62% of revenue, and the biggest (health & beauty) is 9.2%.

---

## Recommendations

| Recommendation | Estimated impact | Assumption |
|---|---|---|
| **1. Fix Rio delivery** (carrier review / regional fulfilment) | ~935 fewer late orders; overall late rate **8.1% → ~7.2%** | RJ late rate falls to SP's level (13.5% → 5.9%): 12,310 × 0.076 |
| **2. Recalibrate delivery estimates for the north-east** (MA, CE, BA) | ~370 fewer late orders; with #1, late rate **→ ~6.8%** | Late rates in these states fall to the national 8.1% |
| **3. Second-purchase programme** (e.g. a voucher sent after the first delivery) | ~1,860 more returning customers, about **+R$0.3M (~2% of revenue)** | Repeat rate 3% → 5%, one extra order each at R$160 |

**Next step:** A/B test the second-purchase voucher before rolling it out (design in the [memo](memo.md)).

---

## Dashboard

Power BI, 3 pages: **Overview → Delivery → Retention.**

Full dashboard: [`dashboard/olist_dashboard.pdf`](dashboard/olist_dashboard.pdf) · Power BI file: [`dashboard/olist_dashboard.pbix`](dashboard/olist_dashboard.pbix)

---

## Approach

1. **Load:** imported the Olist CSVs into MySQL 8 and checked row counts against the source files.
2. **Data-quality checks:** row counts, nulls in key date fields, duplicate keys, date range ([`sql/00_data_quality.sql`](sql/00_data_quality.sql)).
3. **Analysis:** 6 SQL queries, one per business question (see below).
4. **Dashboard:** exported query results to CSV and built a 3-page Power BI report.
5. **Recommendations:** sized each one with stated assumptions so the arithmetic can be checked.

### Queries

| File | Question | SQL used |
|---|---|---|
| [`01_monthly_orders_revenue.sql`](sql/01_monthly_orders_revenue.sql) | How have orders and revenue changed over time? | JOIN, GROUP BY, DATE_FORMAT, COUNT(DISTINCT) |
| [`02_top_categories.sql`](sql/02_top_categories.sql) | Which categories drive revenue? | LEFT JOIN, COALESCE, window function for % of total |
| [`03_late_delivery_rate.sql`](sql/03_late_delivery_rate.sql) | How many orders arrive late, and by how much? | Boolean aggregation, CASE, DATEDIFF |
| [`04_delivery_by_state.sql`](sql/04_delivery_by_state.sql) | Where are deliveries late? | GROUP BY + HAVING |
| [`05_repeat_rate.sql`](sql/05_repeat_rate.sql) | How many customers buy again? | Subquery in FROM |
| [`06_repeat_by_first_order.sql`](sql/06_repeat_by_first_order.sql) | Does a late first order reduce repeat purchases? | CTE, ROW_NUMBER(), COUNT() OVER (PARTITION BY) |

---

## Definitions and decisions

- **Customer** = `customer_unique_id`. In Olist, `customer_id` is created fresh for every order, so using it would make every customer look new.
- **Late** = `order_delivered_customer_date > order_estimated_delivery_date`, i.e. delivered after the date promised to the customer.
- **Revenue** = `price + freight_value` from `order_items`. The payments table has several rows per order (instalments, vouchers), and joining it would double-count.
- **Date window:** Jan 2017 – Aug 2018. The first and last months of the dataset are nearly empty and would distort trends.
- **Orders:** delivered orders only (`order_status = 'delivered'`).
- **States:** only states with 500+ delivered orders are compared, so small samples don't top the list.

## Limitations

- **Correlation, not causation.** The late-first-order gap could be partly regional: late orders cluster in far states, where customers may return less anyway. Next check: rerun Q6 within São Paulo only.
- **Review scores not analysed.** The reviews file didn't import cleanly (comments contain line breaks), so the project makes no claims about satisfaction.
- **611 products (blank category) were skipped on import.** Their sales still count in revenue (via LEFT JOIN) and show as `unknown`.
- **Impact estimates are sizing, not forecasts.** Each one states its assumption.

---

## How to run

1. Download the [Olist dataset from Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. In MySQL 8+, create a database `olist_dataset` and import these CSVs, keeping the original file names as table names:
   `olist_orders_dataset`, `olist_order_items_dataset`, `olist_customers_dataset`, `olist_products_dataset`.
3. Run `sql/00_data_quality.sql`, then queries `01`–`06` in order.
4. To rebuild the dashboard: export each query result to CSV and load them into Power BI Desktop, or open `dashboard/olist_dashboard.pbix`.

## Repo structure

```
├── README.md
├── memo.md                    # 1-page insights memo
├── sql/
│   ├── 00_data_quality.sql
│   ├── 01_monthly_orders_revenue.sql
│   ├── 02_top_categories.sql
│   ├── 03_late_delivery_rate.sql
│   ├── 04_delivery_by_state.sql
│   ├── 05_repeat_rate.sql
│   └── 06_repeat_by_first_order.sql
└── dashboard/
    ├── olist_dashboard.pbix
    ├── olist_dashboard.pdf
    ├── 01_overview.png
    ├── 02_delivery.png
    └── 03_retention.png
```

## Tools
MySQL 8 (Workbench) · Power BI Desktop · Data: [Olist Brazilian E-commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (CC BY-NC-SA 4.0)
