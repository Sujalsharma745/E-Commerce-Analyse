E-Commerce Sales & Customer Analysis (SQL)

Goal: Answer the questions a business team actually asks: where does revenue come from, which customers matter, and where are we losing money?

Tech: SQL (MySQL / PostgreSQL / SQLite compatible), Python (data generation only)

Data: Synthetic Indian e-commerce dataset, 600 customers, 42 products, ~1,900 orders, ~3,400 line items (Jan 2025 - Jun 2026). Reproducible via generate_data.py (seeded).

Schema
customers 1--* orders 1--* order_items *--1 products, plus a v_sales view (delivered items with revenue and profit).

SQL concepts demonstrated
Joins (4 tables) | CTEs (multi-step) | Window functions (LAG, RANK, NTILE, running totals, SUM OVER) | Conditional aggregation (CASE) | Views | Indexes | HAVING / subqueries | Cohort and RFM analysis

Key findings (from the queries)
Electronics = 56% of revenue but only ~16% margin, while Beauty earns ~46%. Revenue ranking and profit ranking tell different stories.
Discounts don't lift volume: avg quantity stays ~2.0 at every discount level, but margin falls from 29% (no discount) to 11% (20% off). Recommendation: cut deep discounts.
Top 3 cities (Delhi, Hyderabad, Bengaluru) generate ~50% of revenue.
RFM: "Champions" (129 customers) drive ~59% of revenue; 73 "At Risk" high-frequency customers hold ~23%, so they are the priority for win-back campaigns.
UPI orders have the highest cancellation rate (9.4%), a payment-flow issue worth investigating.
How to run
python generate_data.py -> creates CSVs in data/
Run 01_schema.sql, then import the 4 CSVs (MySQL Workbench Table Import Wizard / pgAdmin Import / .import in SQLite)
Run queries from 02_analysis.sql
Resume entry (copy-paste)
E-Commerce Sales & Customer Analysis | SQL, MySQL/PostgreSQL

Designed a 4-table relational schema and analyzed 3,400+ order line items to uncover revenue, margin and retention drivers using CTEs, window functions (LAG, RANK, NTILE) and views.
Built RFM segmentation and monthly cohort retention queries; found top 20% "Champion" customers contribute ~59% of revenue and flagged 73 high-value at-risk customers for win-back.
Showed 20% discounts cut margin from 29% to 11% with no gain in order quantity, and that Electronics drives 56% of revenue at only 16% margin.
Wrote 11 business-question queries and documented insights and recommendations in a GitHub README.
Interview talking points
Why filter status='Delivered' for revenue (cancelled/returned orders aren't real revenue)
Why a view (v_sales) instead of repeating joins
RANK vs ROW_NUMBER vs DENSE_RANK
How you'd extend this: Power BI/Tableau dashboard on top of these queries
