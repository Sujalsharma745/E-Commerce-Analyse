-- ============================================================
-- E-Commerce Sales Analysis | Business Questions
-- ============================================================

-- Q1. Headline KPIs
SELECT ROUND(SUM(revenue),0)                          AS total_revenue,
       ROUND(SUM(profit),0)                           AS total_profit,
       ROUND(100.0*SUM(profit)/SUM(revenue),1)        AS profit_margin_pct,
       COUNT(DISTINCT order_id)                       AS orders,
       COUNT(DISTINCT customer_id)                    AS active_customers,
       ROUND(SUM(revenue)/COUNT(DISTINCT order_id),0) AS avg_order_value
FROM v_sales;

-- Q2. Monthly revenue with month-over-month growth  [CTE + LAG]
WITH monthly AS (
  SELECT order_month, SUM(revenue) AS revenue FROM v_sales GROUP BY order_month
)
SELECT order_month, ROUND(revenue,0) AS revenue,
       ROUND(100.0*(revenue - LAG(revenue) OVER (ORDER BY order_month))
             / LAG(revenue) OVER (ORDER BY order_month),1) AS mom_growth_pct
FROM monthly ORDER BY order_month;

-- Q3. Category performance: revenue, profit, margin, revenue share  [window SUM]
SELECT category, ROUND(SUM(revenue),0) AS revenue, ROUND(SUM(profit),0) AS profit,
       ROUND(100.0*SUM(profit)/SUM(revenue),1)             AS margin_pct,
       ROUND(100.0*SUM(revenue)/SUM(SUM(revenue)) OVER (),1) AS revenue_share_pct
FROM v_sales GROUP BY category ORDER BY revenue DESC;

-- Q4. Top 3 products in every category  [RANK + PARTITION BY]
SELECT * FROM (
  SELECT category, product_name, ROUND(SUM(revenue),0) AS revenue,
         RANK() OVER (PARTITION BY category ORDER BY SUM(revenue) DESC) AS rnk
  FROM v_sales GROUP BY category, product_name
) t WHERE rnk <= 3 ORDER BY category, rnk;

-- Q5. Revenue by city with cumulative contribution (Pareto view)
WITH city_rev AS (SELECT city, SUM(revenue) AS revenue FROM v_sales GROUP BY city)
SELECT city, ROUND(revenue,0) AS revenue,
       ROUND(100.0*revenue/SUM(revenue) OVER (),1) AS share_pct,
       ROUND(100.0*SUM(revenue) OVER (ORDER BY revenue DESC)/SUM(revenue) OVER (),1) AS cumulative_pct
FROM city_rev ORDER BY revenue DESC;

-- Q6. Cancellation & return rate by payment method  [conditional aggregation]
SELECT payment_method, COUNT(*) AS orders,
       ROUND(100.0*SUM(CASE WHEN status='Cancelled' THEN 1 ELSE 0 END)/COUNT(*),1) AS cancel_pct,
       ROUND(100.0*SUM(CASE WHEN status='Returned'  THEN 1 ELSE 0 END)/COUNT(*),1) AS return_pct
FROM orders GROUP BY payment_method ORDER BY cancel_pct DESC;

-- Q7. Repeat-purchase rate
WITH cust_orders AS (
  SELECT customer_id, COUNT(*) AS n FROM orders WHERE status='Delivered' GROUP BY customer_id
)
SELECT COUNT(*) AS buyers,
       SUM(CASE WHEN n>1 THEN 1 ELSE 0 END) AS repeat_buyers,
       ROUND(100.0*SUM(CASE WHEN n>1 THEN 1 ELSE 0 END)/COUNT(*),1) AS repeat_rate_pct
FROM cust_orders;

-- Q8. RFM customer segmentation  [NTILE, multi-CTE]
WITH base AS (
  SELECT customer_id,
         MAX(order_month) AS last_month,
         COUNT(DISTINCT order_id) AS frequency,
         SUM(revenue) AS monetary
  FROM v_sales GROUP BY customer_id
), scored AS (
  SELECT *,
         NTILE(4) OVER (ORDER BY last_month)  AS r,   -- 4 = most recent
         NTILE(4) OVER (ORDER BY frequency)   AS f,
         NTILE(4) OVER (ORDER BY monetary)    AS m
  FROM base
)
SELECT CASE WHEN r>=3 AND f>=3 AND m>=3 THEN 'Champions'
            WHEN r>=3 AND f>=2             THEN 'Loyal'
            WHEN r<=2 AND f>=3             THEN 'At Risk'
            WHEN r=1                       THEN 'Lost'
            ELSE 'Potential' END AS segment,
       COUNT(*) AS customers, ROUND(SUM(monetary),0) AS revenue,
       ROUND(100.0*SUM(monetary)/SUM(SUM(monetary)) OVER (),1) AS revenue_share_pct
FROM scored GROUP BY 1 ORDER BY revenue DESC;

-- Q9. Cohort retention: % of each signup-month cohort that orders N months later
WITH first_order AS (
  SELECT customer_id, MIN(order_month) AS cohort FROM orders WHERE status='Delivered' GROUP BY customer_id
), activity AS (
  SELECT DISTINCT f.cohort, o.customer_id,
    (CAST(SUBSTR(o.order_month,1,4) AS INT)*12 + CAST(SUBSTR(o.order_month,6,2) AS INT))
  - (CAST(SUBSTR(f.cohort,1,4) AS INT)*12 + CAST(SUBSTR(f.cohort,6,2) AS INT)) AS month_n
  FROM orders o JOIN first_order f ON f.customer_id=o.customer_id WHERE o.status='Delivered'
)
SELECT cohort, COUNT(DISTINCT CASE WHEN month_n=0 THEN customer_id END) AS cohort_size,
  ROUND(100.0*COUNT(DISTINCT CASE WHEN month_n=1 THEN customer_id END)/COUNT(DISTINCT CASE WHEN month_n=0 THEN customer_id END),1) AS m1_pct,
  ROUND(100.0*COUNT(DISTINCT CASE WHEN month_n=3 THEN customer_id END)/COUNT(DISTINCT CASE WHEN month_n=0 THEN customer_id END),1) AS m3_pct,
  ROUND(100.0*COUNT(DISTINCT CASE WHEN month_n=6 THEN customer_id END)/COUNT(DISTINCT CASE WHEN month_n=0 THEN customer_id END),1) AS m6_pct
FROM activity GROUP BY cohort ORDER BY cohort;

-- Q10. Discount impact: do deeper discounts lift volume or just kill margin?
SELECT oi.discount_pct, COUNT(*) AS line_items, ROUND(AVG(oi.quantity),2) AS avg_qty,
       ROUND(100.0*SUM(oi.quantity*p.price*(1-oi.discount_pct/100.0) - oi.quantity*p.cost)
             /SUM(oi.quantity*p.price*(1-oi.discount_pct/100.0)),1) AS margin_pct
FROM order_items oi JOIN products p ON p.product_id=oi.product_id
JOIN orders o ON o.order_id=oi.order_id AND o.status='Delivered'
GROUP BY oi.discount_pct ORDER BY oi.discount_pct;

-- Q11. Customers who ordered once and never came back (win-back list)  [HAVING]
SELECT c.customer_id, c.customer_name, c.city, MAX(o.order_date) AS last_order
FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.status='Delivered'
GROUP BY c.customer_id, c.customer_name, c.city
HAVING COUNT(*)=1 ORDER BY last_order DESC LIMIT 20;
