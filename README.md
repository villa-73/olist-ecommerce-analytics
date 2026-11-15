# Olist E-Commerce: Sales & Delivery Analysis

**Tools:** MySQL, Excel, Power BI
**Dataset:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), ~100K orders, 2016 to 2018

## Project Goal

Answer business questions about sales performance, delivery performance and seller performance for a Brazilian online marketplace, using SQL for the analysis, Excel for the summary workbook, and Power BI for an interactive dashboard.

## Progress

*Last updated: November 14, 2026*

- [x] **Phase 1: Database.** 9 tables designed with keys and indexes, loaded (about 1.55M rows) and validated against the source CSVs
- [x] **Phase 2: Data exploration and quality checks.** Order status breakdown, missing-date checks, one import bug found and fixed
- [x] **Phase 3: SQL analysis.** All 5 questions complete (Questions 1, 2, 5, 6 and 10)
- [x] **Phase 4: Excel workbook** (`olist_analysis.xlsx`). Six tabs: Summary plus one per question (Q1 Monthly, Q2 Categories, Q5 On-Time, Q6 States, Q10 Sellers). Data loaded with Power Query from the SQL exports; includes formatted tables, formulas (revenue per order, sample-size flag, on-time counts), conditional formatting and five charts. Summary metrics are formula-linked to the data tabs
- [x] **Phase 5: Power BI dashboard.** 3 pages: Sales, Delivery, Sellers
  - [x] Connected to MySQL (read-only user), loaded 6 tables, verified the star-style model (5 relationships)
  - [x] Core measures built and checked against the SQL results (revenue, orders, late %, average delivery days)
  - [x] Custom dark navy theme and background
  - [x] **Sales page** (Questions 1 and 2): KPI cards, monthly revenue line chart, top 10 categories bar chart, year slicer, key findings
  - [x] **Delivery page** (Questions 5 and 6): late %, average delivery days, delivery days by state, top 10 states by late rate, key findings
  - [x] **Sellers page** (Question 10): top 10 seller table with late-ship highlighting, late-ship rate chart, key findings
  - [x] Screenshots of all three pages and the data model
- [x] **Phase 6: Publish.** Recommendations and limitations written, screenshots added, project published to GitHub

## Business Questions

| # | Question | Status |
|---|---|---|
| 1 | How much revenue and how many orders per month, and how fast is it growing? | Done |
| 2 | Which product categories earn the most revenue? | Done |
| 5 | What percent of delivered orders arrive after the promised date? | Done |
| 6 | What is the average delivery time, and which states are slowest? | Done |
| 10 | Who are the top sellers, and which ship late most often? | Done |

## Database

Nine tables loaded into a MySQL database named `olist` (keys, foreign keys and indexes defined in `01_olist_schema.sql`):

| Table | Rows |
|---|---|
| customers | 99,441 |
| sellers | 3,095 |
| products | 32,951 |
| category_translation | 71 |
| geolocation | 1,000,163 |
| orders | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |

Total: about 1.55M rows. Every table's row count was checked against its source CSV.

## Data Quality Notes

- **Order status:** 96,478 of 99,441 orders (97%) are `delivered`. The rest are shipped, canceled, unavailable, invoiced, processing, created or approved.
- **Missing delivery dates:** 8 delivered orders have no delivery date, so they are excluded from delivery-time metrics. 6 canceled orders do have a delivery date, but canceled orders are excluded from delivery analysis anyway.
- **Review import bug:** one review ends with a backslash, which MySQL's default escape handling read as an escaped quote, merging two reviews into one row (99,223 rows instead of 99,224). Fixed by reloading with `ESCAPED BY ''`.
- **Geolocation precision:** some coordinates have up to 20 decimal places and are stored at 15 (a rounding warning at load). The difference is far below any visible map precision.
- **Customer identity:** `customer_id` is unique per order. `customer_unique_id` identifies the actual person and should be used for repeat-customer questions.

## Definitions

- **Revenue:** sum of item `price`, excluding freight, for `delivered` orders only.
- **Order count:** `COUNT(DISTINCT order_id)`, because an order with several items appears on several rows after joining to `order_items`.

## Dashboard Preview

**Sales** (Questions 1 and 2)

![Sales page](screenshots/01_sales.png)

**Delivery** (Questions 5 and 6)

![Delivery page](screenshots/02_delivery.png)

**Sellers** (Question 10)

![Sellers page](screenshots/03_seller.png)

**Data model** (one-to-many relationships from orders, products and sellers into order_items)

![Data model](screenshots/04_model_view.png)

Every number on the dashboard was checked against the matching SQL result.

## Findings

### Question 1: Monthly revenue, orders and growth

*Scripts: `03_q1_monthly_revenue.sql`, `04_q1_growth.sql`. Techniques: JOIN, COUNT DISTINCT, SUM, GROUP BY, CTE, LAG window function.*

1. **Strong growth through 2017.** Monthly revenue rose from $112K in January 2017 to $974K in April 2018, about 8.7x in 15 months. Monthly orders went from 750 to 6,798.
2. **November 2017 was the peak month:** $987.8K revenue and 7,289 orders, up 52.4% over October (consistent with Black Friday).
3. **December 2017 fell 26.5%** ($987.8K to $726.0K) after the November spike.
4. **Growth plateaued in 2018.** From April to August 2018, monthly revenue stayed between $839K and $978K, with month-over-month changes between -12.4% and +2.1%.
5. Months before February 2017 have very small bases (for example, 1 order in December 2016), so their growth percentages are not meaningful and are excluded from the dashboard growth chart.

### Question 2: Top product categories by revenue

*Script: `05_q2_categories.sql`. Techniques: multi-table JOIN (orders, items, products, translation), LEFT JOIN, COALESCE, ORDER BY with LIMIT.*

| Rank | Category | Orders | Revenue | Revenue per order* |
|---|---|---|---|---|
| 1 | health_beauty | 8,647 | $1,233,132 | $143 |
| 2 | watches_gifts | 5,495 | $1,166,177 | $212 |
| 3 | bed_bath_table | 9,272 | $1,023,435 | $110 |
| 4 | sports_leisure | 7,530 | $954,853 | $127 |
| 5 | computers_accessories | 6,530 | $888,725 | $136 |
| 6 | furniture_decor | 6,307 | $711,928 | $113 |
| 7 | housewares | 5,743 | $615,629 | $107 |
| 8 | cool_stuff | 3,559 | $610,204 | $171 |
| 9 | auto | 3,810 | $578,967 | $152 |
| 10 | toys | 3,804 | $471,286 | $124 |

*Category revenue divided by the number of orders containing that category.

1. **health_beauty is the top category** at $1.23M, followed by watches_gifts ($1.17M) and bed_bath_table ($1.02M). The top 3 account for about 26% of total delivered revenue ($13.2M, the sum of the monthly figures from Question 1).
2. **Revenue is concentrated.** The top 10 categories generate $8.25M, about 62% of all revenue, out of more than 70 categories.
3. **Order volume and revenue rank differently.** bed_bath_table has the most orders (9,272) but ranks third in revenue, at about $110 per order. watches_gifts ranks second in revenue on only 5,495 orders, at about $212 per order, which points to higher-priced items.
4. **High-value, lower-volume categories:** cool_stuff (about $171 per order) and auto (about $152) earn more per order than most of the top 10 but with far fewer orders.


### Question 5: On-time delivery rate

*Script: `06_q5_late_delivery.sql`. Techniques: `CASE WHEN ... THEN 1 ELSE 0 END` flag summed with `SUM`, `DATE()` to compare calendar days, `IS NOT NULL` filtering.*

| Delivered orders checked | Late orders | Late % |
|---|---|---|
| 96,470 | 6,534 | 6.8% |

1. **93.2% of delivered orders arrived on or before the promised date;** 6.8% (6,534 of 96,470) arrived after it.
2. **Definition of late:** the delivery date is after the estimated delivery date, compared by calendar day (`DATE()`), so a delivery on the promised day at any time counts as on time. The 8 delivered orders with no delivery date are excluded with `IS NOT NULL`, since they cannot be judged late or on time. Including them (as on-time by default) would not change the rounded result (6.8% either way), but the filter keeps the metric based only on orders where the outcome is known.
3. The overall rate hides regional and seller differences, which Questions 6 and 10 break down.

### Question 6: Delivery time and late rate by state

*Script: `07_q6_delivery_by_state.sql`. Techniques: JOIN to `customers`, `DATEDIFF`, `AVG`, per-state `CASE` late rate, `GROUP BY`, `ORDER BY`.*

Delivery time is days from purchase to delivery, for delivered orders with a delivery date (96,470 orders, 27 states), sorted slowest first.

| State | Delivered orders | Avg delivery days | Late % |
|---|---|---|---|
| RR | 41 | 29.3 | 12.2% |
| AP | 67 | 27.2 | 3.0% |
| AM | 145 | 26.4 | 2.8% |
| AL | 397 | 24.5 | 21.4% |
| PA | 946 | 23.7 | 11.2% |
| MA | 717 | 21.5 | 17.4% |
| SE | 335 | 21.5 | 15.2% |
| CE | 1,279 | 21.2 | 13.8% |
| AC | 80 | 21.0 | 3.8% |
| PB | 517 | 20.4 | 10.4% |
| PI | 476 | 19.4 | 13.9% |
| BA | 3,256 | 19.3 | 12.2% |
| RO | 243 | 19.3 | 2.9% |
| RN | 474 | 19.2 | 9.3% |
| PE | 1,593 | 18.4 | 9.6% |
| MT | 886 | 18.0 | 6.0% |
| TO | 274 | 17.6 | 9.9% |
| ES | 1,995 | 15.7 | 10.7% |
| GO | 1,957 | 15.5 | 6.5% |
| MS | 701 | 15.5 | 9.7% |
| RJ | 12,350 | 15.2 | 12.1% |
| RS | 5,344 | 15.2 | 6.1% |
| SC | 3,546 | 14.9 | 8.2% |
| DF | 2,080 | 12.9 | 5.7% |
| MG | 11,354 | 11.9 | 4.6% |
| PR | 4,923 | 11.9 | 4.0% |
| SP | 40,494 | 8.7 | 4.5% |

1. **Sao Paulo (SP) is the fastest state** at 8.7 days on average and by far the largest market, with 40,494 delivered orders (about 42% of the total).
2. **The slowest states are in the north and northeast.** RR (29.3 days), AP (27.2) and AM (26.4) are slowest overall, but have only 41, 67 and 145 orders, so their averages are less reliable. Among states with 300 or more orders, the slowest are AL (24.5 days), PA (23.7), MA and SE (21.5) and CE (21.2). AL takes about 2.8x as long as SP.
3. **Slow does not mean late.** AP, AM, AC and RO average 19 to 27 days but are late only 2.8% to 3.8% of the time, which suggests promised dates for remote states already allow for long transit (interpretation). AL (21.4%), MA (17.4%) and SE (15.2%) have the highest late rates among states with reliable sample sizes.
4. **Rio de Janeiro (RJ) is the standout problem market:** second largest (12,350 orders) with a 12.1% late rate, almost 3x SP's 4.5%. That is roughly 1,500 late orders versus roughly 1,800 in SP on under a third of the volume.
5. Caution: states with under 100 orders (RR, AP, AC) are small samples.

### Question 10: Top sellers and on-time shipping

*Script: `08_q10_top_sellers.sql`. Techniques: three-table JOIN (orders, items, sellers), seller-level `CASE` rate comparing `shipping_limit_date` to `order_delivered_carrier_date`, multi-column `GROUP BY`, `ORDER BY ... LIMIT`.*

Top 10 sellers by item revenue (delivered orders with a carrier handoff date). Late ship % is the share of a seller's items handed to the carrier on a later day than the seller's shipping deadline. Seller IDs are anonymized and shown shortened.

| Rank | Seller | State | Orders | Revenue | Late ship % |
|---|---|---|---|---|---|
| 1 | 4869f7a5... | SP | 1,124 | $226,988 | 3.5% |
| 2 | 53243585... | BA | 348 | $217,940 | 3.8% |
| 3 | 4a3ca931... | SP | 1,772 | $196,882 | 3.6% |
| 4 | fa1c13f2... | SP | 578 | $190,917 | 3.5% |
| 5 | 7c67e144... | SP | 973 | $186,570 | 20.4% |
| 6 | 7e93a43e... | SP | 319 | $165,981 | 7.5% |
| 7 | da8622b1... | SP | 1,311 | $159,817 | 2.8% |
| 8 | 7a67c85e... | SP | 1,145 | $139,659 | 1.9% |
| 9 | 1025f0e2... | SP | 910 | $138,209 | 12.5% |
| 10 | 955fee92... | SP | 1,261 | $131,837 | 0.1% |

1. **Revenue is concentrated in a few sellers.** The top 10 sellers earn $1.75M, about 13% of all delivered revenue ($13.2M), out of about 3,000 sellers.
2. **Nine of the top ten are in Sao Paulo (SP).** The exception is the #2 seller, in Bahia (BA).
3. **Shipping reliability varies enormously among the biggest sellers.** Late ship rates range from 0.1% (#10) to 20.4% (#5). Seven of the ten are at or below 3.8%, but #5 misses its deadline on about 1 in 5 items despite $187K in revenue, and #9 on 12.5%.
4. **A top seller is not necessarily a reliable one.** Sellers #5 and #9 combine high revenue with high late-shipping rates, which makes them clear candidates for a supplier-performance review.
5. **Order value differs widely.** Sellers #2 (BA) and #6 earn about $626 and $520 per order, versus about $110 to $200 for most of the others, which points to higher-priced products.
6. **Platform-wide comparison** (`09_platform_late_ship.sql`): across all 110,195 delivered items with a carrier handoff date, 6,570 (6.0%) were handed over after the seller's shipping deadline. The top 10 sellers as a group come to about 6.1% (total row of the dashboard table), so they ship about as reliably as the platform overall. The difference is the spread between individual sellers, not the group average.
7. Caveat: late shipping is measured per item against the seller's own deadline, not per order.

## SQL Techniques Used So Far

- Relational schema design with primary keys, foreign keys and indexes
- Bulk loading with `LOAD DATA`, including NULL handling and debugging an escape-character import issue
- Multi-table `JOIN` and `LEFT JOIN`
- Aggregation: `COUNT(DISTINCT ...)`, `SUM`, `ROUND`, `GROUP BY`
- Common table expressions (`WITH ... AS`)
- Window functions: `LAG() OVER (ORDER BY ...)` for month-over-month growth
- `COALESCE` for fallback labels, `ORDER BY ... DESC` with `LIMIT`
- `CASE WHEN` conditional flags summed into a rate, `DATE()` for day-level date comparison, `IS NOT NULL` filtering
- `DATEDIFF` and `AVG` for delivery time, joined to `customers` to group results by state
- Seller-level on-time shipping by comparing two date columns from different tables, with multi-column `GROUP BY`

## Power BI Techniques Used So Far

- Import-mode connection to MySQL with a dedicated read-only user; table relationships checked against the schema (one-to-many from orders, products and sellers into order_items; customers to orders one-to-one; category_translation to products)
- DAX measures: `CALCULATE` with a filter for delivered orders, `SUM`, `DISTINCTCOUNT`, `COUNTROWS`, `DIVIDE`, `AVERAGE`
- DAX calculated columns: `IF` flags and `DATEDIFF` (the Power BI equivalent of the SQL `CASE WHEN` and `DATEDIFF`), plus `FORMAT` and `YEAR` for month and year fields
- Every measure was verified against the matching SQL result before being used in a visual (for example 6,534 late orders, 96,470 delivered orders with a date, 12.5 average delivery days)
- Visuals: KPI cards, line chart, bar chart with a Top N filter, tile slicer; custom JSON theme and page background

## Next Steps

Possible extensions:

1. Revenue by state (a small separate query), to pair with the delivery-by-state results
2. Repeat-purchase and retention analysis using `customer_unique_id`
3. Review scores against delivery performance, using the `order_reviews` table that is already loaded
4. Publish the dashboard to the Power BI service for a live link

## Recommendations
These come directly from the findings above. They are suggestions for further investigation, not proven fixes, because the data shows what happened but not why.

1. **Prioritize Rio de Janeiro for delivery improvement.** RJ is the second-largest market (12,350 orders) with a 12.1% late rate, almost 3x SP's 4.5%. It has the largest absolute number of late orders outside Sao Paulo, so improving it would remove the most late deliveries.
2. **Review carrier coverage in Alagoas, Maranhao and Sergipe (AL, MA, SE).** They have the highest late rates among states with reliable sample sizes (21.4%, 17.4% and 15.2%), and AL takes about 2.8x as long as SP (24.5 vs 8.7 days).
3. **Keep the delivery estimates used for the most remote states (AM, AP, AC, RO) and check whether other states can adopt the same approach.** Those states take 19 to 27 days but are late under 4% of the time, which suggests the promised dates already allow for long transit (interpretation). For example, BA and RO both average 19.3 days, but BA is late 12.2% of the time and RO only 2.9%, which suggests BA's promised dates may be too optimistic.
4. **Run a supplier-performance review for the high-revenue sellers with high late-ship rates.** Seller 7c67e144... (20.4%, $187K revenue) and 1025f0e2... (12.5%, $138K revenue) are in the top 10 by revenue. A simple rule, such as flagging any top seller above a 10% late-ship rate, would catch both.
5. **Plan capacity ahead of the November peak.** November 2017 revenue was up 52% on October (consistent with Black Friday) and was followed by a 26% drop in December. Staffing, inventory and carrier capacity should be planned for the spike, and delivery performance monitored closely during it.
6. **Focus merchandising on the top categories and their different economics.** The top 10 categories earn 62% of revenue. watches_gifts earns about $212 per order on 5,495 orders, while bed_bath_table earns about $110 per order on 9,272 orders, so one is a candidate for higher-value promotions and the other for volume and bundling.
7. **Look for growth beyond Sao Paulo.** SP is 42% of orders and the fastest state. Monthly revenue plateaued between $840K and $980K from April to August 2018, so growth probably depends on serving other regions, which in turn depends on improving delivery there (recommendations 1 and 2).

### Limitations

- The dataset covers September 2016 to August 2018 only, and 2016 has very few orders, so early-period figures are unreliable.
- Revenue is item price for delivered orders only; it excludes freight, cancelled orders and refunds, and there is no cost or margin data.
- Late delivery compares the delivery date to the estimated date, and late shipping compares the carrier handoff date to the seller's own deadline. Neither shows why an order was late.
- States with under 100 orders (RR, AP, AC) are small samples.
- All findings are descriptive. They show where problems are, not what caused them.

## Repository Structure

```
olist_project/
  01_olist_schema.sql
  02_olist_load.sql
  03_q1_monthly_revenue.sql
  04_q1_growth.sql
  05_q2_categories.sql
  06_q5_late_delivery.sql
  07_q6_delivery_by_state.sql
  08_q10_top_sellers.sql
  09_platform_late_ship.sql
  README.md
  olist_analysis.xlsx
  olist_dashboard.pbix     (in progress)
  olist_theme_dark.json    (Power BI theme)
  olist_background.png     (Power BI page background)
  screenshots/             (dashboard pages and data model)
  exports/                 (CSV results of each query, used by the Excel workbook)
```
