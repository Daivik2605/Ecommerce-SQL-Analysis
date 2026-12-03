# 📊 E-commerce Sales Analysis (SQL Project)

Data preparation and business analysis of the **Brazilian E-commerce Public Dataset by Olist** using **PostgreSQL**.
The dataset covers 99,441 orders placed on Brazilian marketplaces between September 2016 and October 2018.
The project answers **18 business questions** about revenue, customers, products, sellers and delivery, starting with basic aggregations and moving on to CTEs, window functions and subqueries.

> **All money values are in Brazilian reais (R$), not US dollars.**

[![SQL Project](https://img.shields.io/badge/SQL-PostgreSQL-336791)](#)
[![Dataset](https://img.shields.io/badge/Dataset-99K%20orders-success)](#)
[![Status](https://img.shields.io/badge/Status-Revised%20Nov%202026-brightgreen)](#corrections-november-2026)

---

## 📂 Project Structure

```
queries/
├── Data Preparation/   00_run_all.sql builds the database: schema with primary/foreign keys,
│                       CSV load, category translation and NULL handling, indexes, row-count checks
├── Data Exploration/   row counts, data quality checks (fan-out, customer keys), revenue definitions
└── Data Analysis/
    ├── Q1  – Q9        core business questions
    └── Q10 – Q18       advanced questions (CTEs, window functions, subqueries)
scripts/
└── run_all_queries.sh  runs every query and saves the output (quick regression check)
```

## ▶️ How to Reproduce (PostgreSQL)

1. Install PostgreSQL. On macOS:
   ```bash
   brew install postgresql@17 && brew services start postgresql@17
   echo 'export PATH="$(brew --prefix postgresql@17)/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
   ```
   (Or install [Postgres.app](https://postgresapp.com).)
2. Download the CSVs from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) into a `data/` folder in the project root.
3. From the project root:
   ```bash
   createdb olist
   psql -d olist -f "queries/Data Preparation/00_run_all.sql"
   ./scripts/run_all_queries.sh        # optional: runs every query and saves the output to query_results.txt
   ```
4. Run any file with `psql -d olist -f "<file>.sql"`, or open the files in pgAdmin, DBeaver or VS Code.

The schema stores money as `NUMERIC(10,2)` and timestamps as `TIMESTAMP`, and uses primary and foreign keys throughout. `order_reviews` has no primary key because some orders have more than one review (see Corrections).

---

## 🔍 Key Findings

### Revenue and orders
- **R$15.42M** paid on **96,470** delivered orders. (Average order value uses 96,469, because one delivered order has no payment record.)
- Quarterly revenue peaked in **Q2 2018 (R$3.27M)**. The best single month was **November 2017 (Black Friday)**: 7,289 orders and R$1.15M, +54% on October.
- 2018 months were **+52% to +746% year over year** compared with 2017 (Q10).
- **Average order value: R$159.86.** Freight is 14.3% of what customers pay, and the average order has 1.14 items.

### Customers: almost nobody comes back
- Only **2,801 of 93,357 customers (3.0%)** placed more than one delivered order. Together they account for **5.6% of revenue**.
- **30%** of those "repeat" customers placed their second order **on the same day** as the first, which is a split basket rather than loyalty. Counting only purchases on different days, the repeat rate is **2.2%** (Q11b).
- Monthly cohorts show that only **1–4%** of new customers ever return (Q11). Later cohorts look lower partly because they had less time to come back.
- RFM segmentation (Q12) shows **40% of revenue** came from big spenders who haven't bought in about 11 months. They are the natural target for a win-back campaign.

### Delivery is what drives bad reviews
- **6.8%** of orders arrived after the estimated date. Average delivery took 12.6 days.
- Reviews fall sharply once an order is late. Orders delivered on time or early average **4.17–4.31 stars**. Orders 8+ days late average **1.7 stars**, and **77%** of their reviews are 1–2 stars (Q13).
- Northeastern states wait longest. Alagoas averages 24.5 days with a 21% late rate, against a national average of 12.6 days (Q13b). Northern and northeastern customers also pay the most freight relative to order value: up to 22% in Roraima against 14% nationally (Q16).

### Products and sellers
- Top categories by revenue: **health & beauty (R$1.41M)**, **watches & gifts (R$1.26M)**, **bed, bath & table**. Bed, bath & table sells the most units.
- Housewares, baby and auto moved up the ranking in 2018. Toys and cool stuff dropped (Q15).
- Revenue is concentrated: **the top 20% of sellers (551 of 2,970) generate 80%** of revenue, and the top 1% generate 25% (Q14).
- Sellers rated 4.0–4.5 bring in **63% of revenue**. Sellers averaging 4.5+ are mostly small: 28 orders each on average, against 84 for the 4.0–4.5 group. Ratings alone don't predict volume (Q6).
- Several high-volume sellers are rated below the platform average (4.09). The largest has 967 orders and a 3.50 average (Q17).

### Payments
- Credit card accounts for 78.5% of revenue, boleto for 18%.
- Installments grow with order size. **69%** of card orders over R$500 are split into 6 or more installments, against none under R$50 (Q18).
- The order **cancellation rate is 0.63%** (625 of 99,441 orders). Among sellers with 20+ orders, the highest cancellation rate is 20%.

---

## 📈 Business Questions

| # | Question | SQL techniques |
|---|----------|----------------|
| Q1 | What is total revenue and how has it changed by quarter? | joins, filtering, `EXTRACT(QUARTER)` |
| Q2 | How many orders were placed, and what are the top categories and products? | aggregation, `COUNT(DISTINCT)` |
| Q3 | Which product categories lead by sales and by volume? | multi-table joins |
| Q4 | What is the average order value overall, by payment type and by category? | **aggregate-before-join CTEs** |
| Q5 | How many sellers are active each quarter, and how many are new? | CTE, `TO_CHAR`, `MIN`, `LAG()` |
| Q6 | How are seller ratings distributed, and how do they relate to sales? | `ROW_NUMBER()` dedupe, CTE, windowed share |
| Q7 | How many customers buy again, and what share of revenue do they drive? | `customer_unique_id`, CTEs |
| Q8 | What is the average rating, and how does it relate to sales? | `ROW_NUMBER()`, `SUM() OVER ()` |
| Q9 | What is the cancellation rate, overall and by seller? | conditional `COUNT(DISTINCT)`, `HAVING` |
| Q10 | How fast is revenue growing month over month and year over year? | `LAG()`, running total, moving average, self-join |
| Q11 | Do new customers come back, and how long do they take? | cohort CTEs, `DATE_TRUNC`, `LEAD()` |
| Q12 | Which customer segments matter most (RFM)? | `NTILE()`, scalar subquery, CASE segmentation |
| Q13 | How do late deliveries affect reviews, and which states suffer most? | date/interval arithmetic, `RANK()`, benchmark subquery |
| Q14 | How concentrated is revenue among sellers (Pareto)? | cumulative `SUM() OVER`, `UNION ALL` |
| Q15 | Which categories rose or fell in the ranking between 2017 and 2018? | `DENSE_RANK()` with `PARTITION BY`, self-join |
| Q16 | Where does freight take the largest share of the order? | per-order CTE, benchmark subquery |
| Q17 | Which big sellers are rated below the platform average? | subquery in `HAVING` |
| Q18 | Do bigger orders use more installments? | CASE bands, conditional aggregation |

---

## 🛠️ Corrections (November 2026)

The project was first built in SQLite (DB Browser) and has been migrated to PostgreSQL.

I re-audited this project after first publishing it and found several errors in my own queries. I've left them documented here because the fixes say more about the analysis than the original numbers did.

| What I reported | What was wrong | Corrected |
|---|---|---|
| **9,635 repeat customers, ~15% of revenue** | Grouped by `customer_id`, which Olist assigns **new for every order**. Every "customer" had exactly one order, so `HAVING COUNT(order_id) > 1` was counting item rows. 9,635 is the number of orders with 2+ items. | Group by `customer_unique_id` and count distinct orders: **2,801 repeat customers (3.0%), 5.6% of revenue** |
| **AOV ~$205** | **Join fan-out.** Payments and items were joined on `order_id` in one query, so an order with 3 items and 2 payment rows became 6 rows and `SUM(payment_value)` was inflated. The join produced 115,027 rows for 96,469 orders. | Aggregate each table to one row per order first: **AOV R$159.86** |
| **"CPO" ~$167, profit ~$86** | Price + freight is what the customer pays, not a cost. The profit formula `payment − (price − freight)` also had a sign error. **Olist publishes no cost data**, so profit can't be calculated from this dataset. | Removed. Replaced with item value, freight and freight share. |
| **$15.4 Million USD** | Wrong currency. | **R$15.4M** |
| Higher-rated sellers had more orders (Q6) | Grouped by each **order's** review score, not by seller rating. 547 orders have several reviews, which caused more fan-out. | Rated each seller (one review per order), then grouped sellers into rating bands |
| Active sellers query (Q5) | Selected `seller_id` and `shipping_limit_date` without aggregating them. SQLite (the original engine) returned an arbitrary row's value for those. PostgreSQL rejects the query outright. | Removed those columns and added new sellers per quarter |
| Cancellation rate "0.63" | Missing unit. The seller-level query also counted item rows. | **0.63%**, counting distinct orders |
| "Top 10 best-selling products" | The query listed product **categories**. | Renamed, and added a real top-10 products query |
| Review revenue (Q8) | Joining reviews directly to items double-counted the 547 orders with several reviews. | Keep the latest review per order with `ROW_NUMBER()` |

`queries/Data Exploration/Data quality checks - join fan-out and customer keys.sql` runs both key checks (customer IDs and fan-out) before any analysis.

---

## 📊 Dataset
- Source: [Brazilian E-commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- Period: September 2016 – October 2018. 2016 and September–October 2018 are partial, so monthly comparisons use January 2017 to August 2018.
- 8 relational tables plus a category translation table: orders, items, payments, reviews, customers, sellers, products, geolocation.
- Revenue definitions (see `Data Exploration/total_revenue.sql`): payments on delivered orders = R$15.42M (headline figure). Item price + freight on delivered orders = R$15.42M. Item price only, all statuses = R$13.59M.

## 📚 Acknowledgements
The structure of the first nine questions was inspired by [E-commerce Data Analysis SQL Project by Ming S Lu](https://medium.com/@ming.s.lu1617/e-commerce-data-analysis-sql-project-dc673b4348a2).

---

> Built by **Daivik Pelathur**
