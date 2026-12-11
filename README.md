# Olist E-Commerce: Sales and Delivery Analysis

I built this project to practice SQL, Excel and Power BI on a realistic dataset. It uses the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from Kaggle, which covers about 100K orders from a Brazilian online marketplace between 2016 and 2018.

I focused on five business questions: monthly revenue and growth, top product categories, on-time delivery rate, delivery time by state, and top sellers and how reliably they ship.


## What I built

- **MySQL database** with 9 related tables (about 1.5M rows). I wrote the schema, loaded the CSVs and checked every row count against the source files.
- **5 SQL analyses** on sales, delivery and seller performance, using joins, CTEs, window functions and CASE logic.
- **Excel workbook** with a summary tab and one tab per question, loaded with Power Query from my SQL exports.
- **3-page Power BI dashboard** (Sales, Delivery, Sellers) connected to MySQL. Every number on it matches my SQL results.

## Dashboard

![Sales page](screenshots/01_sales.png)
![Delivery page](screenshots/02_delivery.png)
![Sellers page](screenshots/03_seller.png)

The data model is one-to-many from orders, products and sellers into order items:

![Data model](screenshots/04_model_view.png)

## Key findings

**Sales growth.** Monthly revenue grew from $112K in January 2017 to $974K in April 2018, about 8.7x. November 2017 was the peak at $987.8K (up 52% from October, likely Black Friday), then December dropped 26%. Growth flattened in 2018, staying between $839K and $978K a month. Total delivered revenue was $13.2M.

**Categories.** The top 10 categories bring in about 62% of revenue. health_beauty is first at $1.23M. bed_bath_table has the most orders (9,272) but only about $110 per order, while watches_gifts is second in revenue on far fewer orders (5,495) at about $212 per order.

**On-time delivery.** Of 96,470 delivered orders, 6,534 (6.8%) arrived after the promised date.

**Delivery by state.** Sao Paulo is the fastest state at 8.7 days and accounts for about 42% of orders. Alagoas takes 24.5 days and is late 21.4% of the time. Rio de Janeiro stood out to me: it is the second-largest market (12,350 orders) with a 12.1% late rate, close to three times Sao Paulo's 4.5%. Some remote states (AM, AP, AC, RO) take 19 to 27 days but are late under 4% of the time, so slow does not always mean late. A few states (RR, AP, AC) have under 100 orders, so I treat their numbers with caution.

**Sellers.** The top 10 sellers earn about $1.75M, roughly 13% of revenue, and nine of them are in Sao Paulo. Their late-shipping rates range from 0.1% to 20.4%. Two of them, 7c67e144... (20.4%) and 1025f0e2... (12.5%), miss shipping deadlines far more often than the platform average of 6.0%. Being a top seller does not mean being a reliable one.

## Definitions

- **Revenue** is the sum of item price, excluding freight, for delivered orders only.
- **Late delivery** means the delivery date is after the estimated date, compared by calendar day. Eight delivered orders have no delivery date, so I left them out.
- **Late shipping** means the seller handed the item to the carrier after their own shipping deadline, measured per item.
- Order counts use `COUNT(DISTINCT order_id)` because one order can have several item rows.

## Data issues I ran into

- About 97% of orders (96,478 of 99,441) are delivered. I filtered to delivered orders for the revenue and delivery metrics.
- One review ended with a backslash, and MySQL read it as an escape character, which merged two reviews into one row. I caught it because my row count was one short, then reloaded with `ESCAPED BY ''`.
- `customer_id` is unique per order, so repeat-customer questions would need `customer_unique_id`.

## What I would look at next

Based on these results, I would first look at delivery in Rio de Janeiro and in Alagoas, Maranhao and Sergipe, since those states have the highest late rates among states with enough orders. I would also review the high-revenue sellers with high late-shipping rates, and plan carrier capacity ahead of the November peak.

The data only shows what happened, not why. Revenue also excludes freight, refunds and costs, and 2016 has too few orders to read much into. If I keep building on this, I would add revenue by state, repeat-purchase analysis, and review scores against delivery time.

## Files

```
01_olist_schema.sql          table definitions, keys, indexes
02_olist_load.sql            loads the CSVs
03_q1_monthly_revenue.sql    monthly revenue and orders
04_q1_growth.sql             month-over-month growth (CTE, LAG)
05_q2_categories.sql         top categories by revenue
06_q5_late_delivery.sql      on-time delivery rate
07_q6_delivery_by_state.sql  delivery time and late rate by state
08_q10_top_sellers.sql       top sellers and late shipping
09_platform_late_ship.sql    platform-wide late shipping rate
olist_analysis.xlsx          Excel workbook
olist_dashboard.pbix         Power BI dashboard
olist_theme_dark.json        Power BI theme
olist_background.png         Power BI page background
screenshots/                 dashboard pages and data model
exports/                     CSV results used by the Excel workbook
```
