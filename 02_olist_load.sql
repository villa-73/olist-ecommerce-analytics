-- ============================================================
-- Olist: load all 9 CSVs into MySQL
-- BEFORE RUNNING:
--   1. Put all 9 CSVs in C:/olist_data/  (or find-and-replace that path
--      below with your own folder; use forward slashes)
--   2. Run olist_schema.sql first
--   3. Run ONE block at a time and check the count after each
-- ============================================================

USE olist;

-- ---------- 1. customers (expect 99441) ----------
LOAD DATA LOCAL INFILE 'C:/olist_data/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state);

SELECT COUNT(*) AS customers_rows FROM customers;


-- ---------- 2. sellers (expect 3095) ----------
LOAD DATA LOCAL INFILE 'C:/olist_data/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(seller_id, seller_zip_code_prefix, seller_city, seller_state);

SELECT COUNT(*) AS sellers_rows FROM sellers;


-- ---------- 3. products (expect 32951) ----------
-- Blank numeric fields are converted to NULL
LOAD DATA LOCAL INFILE 'C:/olist_data/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @cat, @name_len, @desc_len, @photos, @weight, @length, @height, @width)
SET
  product_category_name      = NULLIF(@cat, ''),
  product_name_lenght        = NULLIF(@name_len, ''),
  product_description_lenght = NULLIF(@desc_len, ''),
  product_photos_qty         = NULLIF(@photos, ''),
  product_weight_g           = NULLIF(@weight, ''),
  product_length_cm          = NULLIF(@length, ''),
  product_height_cm          = NULLIF(@height, ''),
  product_width_cm           = NULLIF(@width, '');

SELECT COUNT(*) AS products_rows FROM products;


-- ---------- 4. category_translation (expect 71) ----------
-- This file uses Windows line endings (\r\n), so the block uses '\r\n'
LOAD DATA LOCAL INFILE 'C:/olist_data/product_category_name_translation.csv'
INTO TABLE category_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(product_category_name, product_category_name_english);

SELECT COUNT(*) AS translation_rows FROM category_translation;


-- ---------- 5. geolocation (expect about 1,000,163; takes a minute) ----------
LOAD DATA LOCAL INFILE 'C:/olist_data/olist_geolocation_dataset.csv'
INTO TABLE geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,
 geolocation_city, geolocation_state);

SELECT COUNT(*) AS geolocation_rows FROM geolocation;


-- ---------- 6. orders (expect 99441) ----------
-- Blank dates (undelivered orders) are converted to NULL
LOAD DATA LOCAL INFILE 'C:/olist_data/olist_orders_dataset.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status,
 @purchase, @approved, @carrier, @customer, @estimated)
SET
  order_purchase_timestamp      = NULLIF(@purchase, ''),
  order_approved_at             = NULLIF(@approved, ''),
  order_delivered_carrier_date  = NULLIF(@carrier, ''),
  order_delivered_customer_date = NULLIF(@customer, ''),
  order_estimated_delivery_date = NULLIF(@estimated, '');

SELECT COUNT(*) AS orders_rows FROM orders;


-- ---------- 7. order_items (expect 112650) ----------
LOAD DATA LOCAL INFILE 'C:/olist_data/olist_order_items_dataset.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, order_item_id, product_id, seller_id,
 shipping_limit_date, price, freight_value);

SELECT COUNT(*) AS order_items_rows FROM order_items;


-- ---------- 8. order_payments (expect 103886) ----------
LOAD DATA LOCAL INFILE 'C:/olist_data/olist_order_payments_dataset.csv'
INTO TABLE order_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, payment_sequential, payment_type, payment_installments, payment_value);

SELECT COUNT(*) AS order_payments_rows FROM order_payments;
TRUNCATE TABLE order_reviews;

-- ---------- 9. order_reviews (expect 99224) ----------
-- Review comments can contain line breaks inside quotes; this is handled
-- by the quote settings. This file uses Windows line endings (\r\n), so
-- the block below uses '\r\n'. Verified: 99224 rows, no duplicate keys.
LOAD DATA LOCAL INFILE 'C:/olist_data/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @title, @message,
 review_creation_date, review_answer_timestamp)
SET
  review_comment_title   = NULLIF(@title, ''),
  review_comment_message = NULLIF(@message, '');

SELECT COUNT(*) AS order_reviews_rows FROM order_reviews;


-- ---------- Final check: all tables at once ----------
SELECT 'customers' AS tbl, COUNT(*) AS n FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;
