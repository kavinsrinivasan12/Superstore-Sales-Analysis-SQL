# 🛒 Superstore SQL Analysis Project

## 📌 Project Overview

This project demonstrates intermediate to advanced SQL querying skills using the **Superstore Orders dataset** — a popular retail dataset covering orders, customers, products, and sales across regions and categories.

The goal was to answer 10 real-world business questions through SQL, progressing from basic filtering and string functions all the way to multi-CTE pipelines, window functions, and rolling aggregations.

> All 10 questions are based entirely on the Superstore dataset — no external tables used.

---

## 🗃️ Dataset

**File:** `Superstore_orders.csv`

| Column | Description |
|---|---|
| Order_ID | Unique identifier for each order |
| Order_Date | Date the order was placed |
| Ship_Mode | Shipping method (First Class, Second Class, etc.) |
| Customer_ID | Unique customer identifier |
| Category | Product category (Furniture, Technology, Office Supplies) |
| Sub_Category | Sub-category of the product |
| Product_ID / Product_Name | Product identifiers |
| Region | Geographic region |
| Sales | Total sales amount |
| Profit | Profit earned |
| Discount | Discount applied |

---

## ❓ Questions & Techniques Used

| # | Question | Key Technique |
|---|---|---|
| Q1 | Filter Furniture & Technology orders for year 2020 | `WHERE`, `IN`, `BETWEEN` |
| Q2 | Rename "Office Supplies" → "School Supplies" for Second Class shipments | `CASE`, `REPLACE()` |
| Q3 | Count spaces in each product name | `LENGTH()`, `REPLACE()` |
| Q4 | Sub-categories where avg profit > 1/10th of max profit | `HAVING`, Aggregations |
| Q5 | Highest-selling product per category by total sales | Nested Subqueries, `MAX()`, `JOIN` |
| Q6 | Premium customers — those with more orders than the average orders per customer | CTE, Scalar Subquery |
| Q7 | Top 3 and Bottom 3 products by sales in each region | CTE, Dual `DENSE_RANK()` |
| Q8 | Sub-category with highest Month-over-Month growth in Jan 2020 | CTE, `LAG()`, MoM Growth |
| Q9 | Top 3 products per category by YoY sales growth in 2020 | CTE, `LAG()`, YoY Growth, `DENSE_RANK()` |
| Q10 | Top 3 products per category by rolling 3-month total sales for Jan 2020 | CTE, `SUM() OVER (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)` |

---

## 🔍 Query Highlights

### Q6 — Premium Customer Identification
Uses a CTE to compute order count per customer, then filters using a scalar subquery on `AVG()` of the CTE itself — a clean self-referencing pattern.

```sql
WITH cte AS (
    SELECT customer_id,
        COUNT(DISTINCT order_id) AS Cnt
    FROM superstore
    GROUP BY customer_id
)
SELECT * FROM cte
WHERE Cnt > (SELECT AVG(Cnt) FROM cte);
```

### Q7 — Top 3 & Bottom 3 Products Per Region
Applies dual `DENSE_RANK()` in a single CTE pass — one descending for top 3, one ascending for bottom 3 — then filters both in one `WHERE` clause using `OR`.

```sql
WITH cte AS (
    SELECT region, product_id, SUM(sales) AS totalsales
    FROM superstore
    GROUP BY region, product_id
),
cte2 AS (
    SELECT *,
        DENSE_RANK() OVER(PARTITION BY region ORDER BY totalsales DESC) AS Desc_sales,
        DENSE_RANK() OVER(PARTITION BY region ORDER BY totalsales) AS Asc_sales
    FROM cte
)
SELECT * FROM cte2
WHERE Asc_sales <= 3 OR Desc_sales <= 3;
```

### Q8 — Highest MoM Growth Sub-Category (Jan 2020)
Uses `LAG()` partitioned by sub-category to pull the previous month's sales, computes percentage growth, filters to Jan 2020, and returns the top result.

### Q9 — Top 3 Products by YoY Growth (2020)
Chains four CTEs — aggregate by year → compute LAG → calculate growth → rank within category. Filters to 2020 and returns top 3 per category.

### Q10 — Rolling 3-Month Sales Window
Uses `SUM() OVER (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)` to compute a trailing 3-month total per product-category pair, snapshotted at Jan 2020.

---

## 🛠️ Tools & Skills

- **Database:** MySQL
- **Concepts:** Filtering, String Functions, Aggregations, Nested Subqueries, CTEs, Date Functions, Window Functions (DENSE_RANK, LAG, Rolling SUM), Customer Segmentation
- **Dataset:** Superstore Orders (~10,000 rows)

---

## 📁 File Structure

```
├── Superstore_orders.csv      # Dataset
├── superstore_queries.sql     # All 10 SQL queries with comments
└── README.md                  # Project documentation
```

---

## 🚀 How to Run

1. Import `Superstore_orders.csv` into a MySQL database as a table named `superstore`.
2. Open `superstore_queries.sql` in MySQL Workbench or any SQL client.
3. Run each query individually to explore results.

---

## 👤 Author

**Kavin**  
Aspiring Data Analyst | SQL · Excel · Python  
📍 Bengaluru, India
