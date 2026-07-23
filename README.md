# Amazon Brazil — E-Commerce SQL Analysis

Data Analyst project answering 14 business questions on Amazon Brazil's internal
order database using SQL.

**Dataset period:** September 2016 – October 2018
**Database:** `amazon` (MySQL 8) — 11 tables, ~1.46 million rows
**Deliverable:** 14 SQL queries, executed results, and a written analysis report

---

## What's in this package

```
├── Amazon_Brazil_SQL_Analysis_Report.docx   Main report — read this first
├── Amazon_Brazil_SQL_Analysis_Report.pdf    Same report, PDF version
├── README.md                                This file
├── schema_notes.md                          Table structure, joins, data quality notes
├── all_queries.sql                          All 14 queries in one runnable file
├── queries/                                 One .sql file per question
│   ├── q01.sql ... q14.sql
├── results/                                 Actual output of every query (CSV)
│   ├── q01_orders_by_seller_state.csv
│   └── ...
└── charts/                                  Charts used in the report (PNG)
```

## How to run

```bash
# 1. Load the database
mysql -u root -p < amazon.sql

# 2. Run any query
mysql -u root -p amazon < queries/q01.sql

# or run everything at once
mysql -u root -p amazon < all_queries.sql
```

All queries are written in **MySQL 8** syntax. Q2, Q3 and Q9 use window functions,
which require MySQL 8.0 or later.

---

## The 14 questions

| # | Question | Result |
|---|---|---|
| 1 | Orders fulfilled by each seller state | 23 states; SP fulfils 71% of all orders |
| 2 | Cumulative revenue per category over time | 18,808 daily rows across 71 categories |
| 3 | Most-used payment method and AOV per type | Credit card — 73.9% of transactions, R$163.32 AOV |
| 4 | Highest-spending customer | R$13,664.08, Rio de Janeiro — from a single order |
| 5 | Average review score per category | 63 categories; books highest (4.45), office_furniture lowest (3.49) |
| 6 | Orders per customer, broken down by state | 96,136 rows; ~1.03 orders/customer in every state |
| 7 | Sellers who never fulfilled an order | 0 rows — see report for why this is the correct answer |
| 8 | Top 5 categories by revenue | health_beauty leads at R$1.26M |
| 9 | Median delivery time | 10 days (mean 12.09, max 209) |
| 10 | Products never ordered | 0 rows — see report for why |
| 11 | Sellers above the platform average | 590 of 3,095 sellers (19%) carry 82% of orders |
| 12 | States with highest average review score | SP highest (4.246); MA lowest (3.839) |
| 13 | Customers who never left a review | 757 customers — only 0.8% of the base |
| 14 | Month with the highest order volume | November 2017 — 7,544 orders (Black Friday) |

---

## Headline findings

1. **Fulfilment is extremely concentrated.** São Paulo handles 71% of orders and
   the top three states 86%. This one fact drives the delivery-time tail (Q9) and
   the regional satisfaction gap (Q12).

2. **The platform has almost no repeat purchasing.** 93,099 of 96,096 customers
   ordered exactly once, and order frequency is flat at ~1.03 across all 27 states.
   Retention — not regional targeting — is the growth constraint.

3. **Revenue leaders are high-value, not high-volume.** watches_gifts reaches #2
   on roughly half the units of bed_bath_table, and is one of the two
   fastest-accelerating categories.

4. **Satisfaction failures cluster in the North and Northeast** — with one
   exception. Rio de Janeiro scores 3.963 despite being a close, high-volume
   Southeast market, which points to a local last-mile problem worth investigating.

5. **Seller performance is severely skewed.** The mean of 32.31 orders sits above
   the 80th percentile; the median seller fulfils just 6 orders.

---

## Method notes

Three decisions materially affect the correctness of these results:

- **`COUNT(DISTINCT order_id)`, never `COUNT(*)`** on `order_items` — that table
  holds one row per *item*, so `COUNT(*)` counts items and inflates every figure
  (112,650 items vs 98,666 orders).

- **`customer_unique_id`, never `customer_id`** for customer-level analysis —
  the `customers` table issues a fresh `customer_id` for every order, so grouping
  by it makes every buyer look like a first-time buyer.

- **Revenue = `order_items.price`**, kept separate from `order_payments.payment_value`.
  The two describe the same money at different grains; summing them double-counts.

Full details in `schema_notes.md`.
