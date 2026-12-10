-- ============================================================
-- E-Commerce Sales Analysis | Schema (MySQL / PostgreSQL / SQLite)
-- ============================================================
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id   INT PRIMARY KEY,
  customer_name VARCHAR(100) NOT NULL,
  city          VARCHAR(50),
  signup_date   DATE
);
CREATE TABLE products (
  product_id   INT PRIMARY KEY,
  product_name VARCHAR(100) NOT NULL,
  category     VARCHAR(50),
  price        DECIMAL(10,2),
  cost         DECIMAL(10,2)
);
CREATE TABLE orders (
  order_id       INT PRIMARY KEY,
  customer_id    INT REFERENCES customers(customer_id),
  order_date     DATE,
  order_month    CHAR(7),            -- 'YYYY-MM', derived from order_date
  status         VARCHAR(20),        -- Delivered / Cancelled / Returned
  payment_method VARCHAR(30)
);
CREATE TABLE order_items (
  order_item_id INT PRIMARY KEY,
  order_id      INT REFERENCES orders(order_id),
  product_id    INT REFERENCES products(product_id),
  quantity      INT,
  discount_pct  INT
);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_items_order     ON order_items(order_id);

-- Reusable view: one row per delivered line item with revenue & profit
CREATE VIEW v_sales AS
SELECT o.order_id, o.customer_id, o.order_date, o.order_month, o.payment_method,
       p.product_id, p.product_name, p.category, c.city,
       oi.quantity,
       oi.quantity * p.price * (1 - oi.discount_pct/100.0)         AS revenue,
       oi.quantity * p.price * (1 - oi.discount_pct/100.0)
         - oi.quantity * p.cost                                    AS profit
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
JOIN customers c    ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered';
