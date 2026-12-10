-- Run AFTER 01_schema.sql. Replace the path with the folder where your CSVs are (use forward slashes).
-- Requires: SET GLOBAL local_infile = 1;  and connecting with --local-infile=1 (see README)
LOAD DATA LOCAL INFILE 'C:/sql_ecommerce_project/data/customers.csv'
  INTO TABLE customers FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'C:/sql_ecommerce_project/data/products.csv'
  INTO TABLE products FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'C:/sql_ecommerce_project/data/orders.csv'
  INTO TABLE orders FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'C:/sql_ecommerce_project/data/order_items.csv'
  INTO TABLE order_items FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- Sanity check (expect 600 / 42 / ~1935 / ~3429)
SELECT (SELECT COUNT(*) FROM customers) c, (SELECT COUNT(*) FROM products) p,
       (SELECT COUNT(*) FROM orders) o, (SELECT COUNT(*) FROM order_items) oi;
