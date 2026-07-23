# Schema Notes & Data Quality

Database: `amazon` · 11 tables · Sept 2016 – Oct 2018

---

## 1. Tables

| Table | Rows | Grain | Key columns |
|---|---|---|---|
| `orders` | 99,441 | one row per order | `order_id`, `customer_id`, `order_status`, 5 timestamps |
| `customers` | 99,441 | one row per order (not per person) | `customer_id`, `customer_unique_id`, state/city/zip |
| `order_items` | 112,650 | one row per item within an order | `order_id`, `order_item_id`, `product_id`, `seller_id`, `price`, `freight_value` |
| `order_payments` | 103,886 | one row per payment instrument used | `order_id`, `payment_sequential`, `payment_type`, `payment_value` |
| `order_reviews` | 99,224 | one row per review | `review_id`, `order_id`, `review_score` (1–5), comment fields |
| `products` | 32,951 | one row per product | `product_id`, `product_category_name`, dimensions |
| `sellers` | 3,095 | one row per seller | `seller_id`, city/state/zip |
| `geolocation` | 1,000,163 | many rows per zip prefix | `geolocation_zip_code_prefix`, lat, lng |
| `leads_qualified` | 8,000 | one row per marketing lead | `mql_id`, `first_contact_date`, `origin` |
| `leads_closed` | 842 | one row per converted lead | `mql_id`, `seller_id`, `won_date`, segment fields |
| `product_category_name_translation` | 71 | one row per category | PT → EN category names |

**No primary keys or foreign keys are defined in the dump** — every column is a
plain field. All relationships must be joined manually.

---

## 2. Join map

```
customers ──customer_id──> orders ──order_id──> order_items ──product_id──> products
                             │                        │                          │
                             │                        └──seller_id──> sellers    │
                             ├──order_id──> order_payments                       │
                             └──order_id──> order_reviews                        │
                                                                                 │
              product_category_name_translation <──product_category_name─────────┘

sellers <──seller_id── leads_closed ──mql_id──> leads_qualified
geolocation ──zip_code_prefix──> customers / sellers   (many-to-one, needs dedup)
```

---

## 3. Grain traps — the three that matter most

### 3.1 `order_items` is item-level, not order-level

112,650 item rows map to only 98,666 distinct orders. Using `COUNT(*)` where an
order count is intended inflates the answer by roughly 14%.

```sql
COUNT(*)                    -- 112,650  ← items
COUNT(DISTINCT order_id)    --  98,666  ← orders  ✔
```

Revenue aggregation is unaffected (`SUM(price)` is correct at item grain), but
any *count* must be de-duplicated.

### 3.2 `customer_id` is per-order, `customer_unique_id` is per-person

| Column | Distinct values |
|---|---|
| `customer_id` | 99,441 |
| `customer_unique_id` | 96,096 |

Grouping by `customer_id` guarantees every customer shows exactly one order,
which silently destroys any repeat-purchase or lifetime-value analysis. Always
group by `customer_unique_id`.

### 3.3 Two different revenue figures exist

| Source | Total | What it measures |
|---|---|---|
| `SUM(order_items.price)` | R$13,591,643.70 | merchandise value |
| `SUM(order_items.freight_value)` | R$2,251,909.54 | shipping charged |
| `SUM(order_payments.payment_value)` | R$16,008,872.12 | total collected (merchandise + freight) |

Payments ≈ items + freight. Summing payment value together with item price
double-counts the same money. Pick one grain and stay in it.

---

## 4. Data quality issues

| Issue | Scale | Handling |
|---|---|---|
| Orders with no delivery date | 2,965 | Filter `order_status = 'delivered'` for fulfilment metrics |
| Orders with no approval timestamp | 160 | Ignore unless analysing approval lag |
| Orders with no carrier handover date | 1,783 | Same |
| Products with NULL category | 610 | `COALESCE(..., 'unknown')` — do not let the join drop them |
| Orders with no review | 768 | Expected; `NOT EXISTS` rather than `NOT IN` |
| Reviews with no written comment | 58,247 of 99,224 | Star-only ratings; relevant to Q13 |
| `payment_type = 'not_defined'` | 3 rows, R$0.00 | Exclude from headline figures |
| Duplicate zip rows in `geolocation` | 1,000,163 rows for ~19k zips | `GROUP BY zip, AVG(lat), AVG(lng)` before joining |
| Category name typos in source | e.g. `fashio_female_clothing`, `costruction_tools_tools` | Present in the source data; left as-is for traceability |

### Date coverage

Timestamps are stored as `TEXT` in `YYYY-MM-DD HH:MM:SS` format.

| Period | Orders | Usable? |
|---|---|---|
| Sept 2016 | 4 | No — partial extract |
| Oct 2016 | 324 | Marginal |
| Dec 2016 | 1 | No |
| **Jan 2017 – Aug 2018** | **~97,000** | **Yes — use this window** |
| Sept 2018 | 16 | No — partial extract |
| Oct 2018 | 4 | No |

Charting the full range unfiltered produces a graph that appears to show the
business collapsing at both ends. It is a data artifact, not a trend.

---

## 5. Empty results that are correct

Q7 (sellers who never sold) and Q10 (products never ordered) both return **0 rows**.

| Check | Result |
|---|---|
| Distinct `seller_id` in `sellers` | 3,095 |
| Distinct `seller_id` in `order_items` | 3,095 |
| Distinct `product_id` in `products` | 32,951 |
| Distinct `product_id` in `order_items` | 32,951 |

Both dimension tables were derived from transaction records, so an entity that
never transacted was never written into them. The queries are correct; the data
simply cannot contain the rows being looked for. A production database with a
registration/listing date column would return rows for both.

---

## 6. Dialect notes

Queries are written for **MySQL 8**. Features used:

- Window functions (`SUM() OVER (PARTITION BY ... ORDER BY ...)`, `ROW_NUMBER()`,
  `COUNT() OVER ()`) — Q2, Q3, Q9. Requires MySQL 8.0+.
- `DATEDIFF()` for delivery-day calculation — Q9.
- No native `MEDIAN()` function exists in MySQL, so Q9 uses the portable
  row-number + count pattern, which also handles the even-row-count case.
