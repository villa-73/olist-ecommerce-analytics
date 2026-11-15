-- ============================================================
-- Olist Brazilian E-Commerce: MySQL schema
-- Tables are created in dependency order (parents before children)
-- ============================================================

DROP DATABASE IF EXISTS olist;
CREATE DATABASE olist CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE olist;

-- ------------------------------------------------------------
-- Lookup / dimension tables
-- ------------------------------------------------------------

-- Note: customer_id is unique PER ORDER. customer_unique_id identifies
-- the actual person, so use it for repeat-purchase / retention analysis.
CREATE TABLE customers (
    customer_id              CHAR(32)     NOT NULL,
    customer_unique_id       CHAR(32)     NOT NULL,
    customer_zip_code_prefix CHAR(5),
    customer_city            VARCHAR(100),
    customer_state           CHAR(2),
    PRIMARY KEY (customer_id),
    INDEX idx_cust_unique (customer_unique_id),
    INDEX idx_cust_state (customer_state)
);

CREATE TABLE sellers (
    seller_id              CHAR(32) NOT NULL,
    seller_zip_code_prefix CHAR(5),
    seller_city            VARCHAR(100),
    seller_state           CHAR(2),
    PRIMARY KEY (seller_id),
    INDEX idx_seller_state (seller_state)
);

-- Column names keep the dataset's original "lenght" spelling so the CSV
-- loads cleanly. You can rename them in a cleaning step and document it.
CREATE TABLE products (
    product_id                 CHAR(32) NOT NULL,
    product_category_name      VARCHAR(100),
    product_name_lenght        INT,
    product_description_lenght INT,
    product_photos_qty         INT,
    product_weight_g           INT,
    product_length_cm          INT,
    product_height_cm          INT,
    product_width_cm           INT,
    PRIMARY KEY (product_id),
    INDEX idx_prod_category (product_category_name)
);

-- No foreign key from products: a couple of categories in products
-- are missing from this translation table.
CREATE TABLE category_translation (
    product_category_name         VARCHAR(100) NOT NULL,
    product_category_name_english VARCHAR(100),
    PRIMARY KEY (product_category_name)
);

-- Zip prefixes repeat many times in the raw file (multiple lat/lng rows
-- per prefix), so there is no natural key. Use a surrogate id and no FKs.
-- A later cleaning step can aggregate to one row per zip prefix.
CREATE TABLE geolocation (
    geo_id                      INT AUTO_INCREMENT PRIMARY KEY,
    geolocation_zip_code_prefix CHAR(5),
    geolocation_lat             DECIMAL(18,15),
    geolocation_lng             DECIMAL(18,15),
    geolocation_city            VARCHAR(100),
    geolocation_state           CHAR(2),
    INDEX idx_geo_zip (geolocation_zip_code_prefix)
);

-- ------------------------------------------------------------
-- Fact tables
-- ------------------------------------------------------------

CREATE TABLE orders (
    order_id                      CHAR(32)    NOT NULL,
    customer_id                   CHAR(32)    NOT NULL,
    order_status                  VARCHAR(20),
    order_purchase_timestamp      DATETIME,
    order_approved_at             DATETIME,
    order_delivered_carrier_date  DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id),
    INDEX idx_orders_status (order_status),
    INDEX idx_orders_purchase (order_purchase_timestamp)
);

-- An order can have multiple items, each possibly from a different seller.
CREATE TABLE order_items (
    order_id            CHAR(32)      NOT NULL,
    order_item_id       INT           NOT NULL,
    product_id          CHAR(32)      NOT NULL,
    seller_id           CHAR(32)      NOT NULL,
    shipping_limit_date DATETIME,
    price               DECIMAL(10,2),
    freight_value       DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id),
    CONSTRAINT fk_items_order   FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products (product_id),
    CONSTRAINT fk_items_seller  FOREIGN KEY (seller_id)  REFERENCES sellers (seller_id)
);

CREATE TABLE order_payments (
    order_id             CHAR(32)      NOT NULL,
    payment_sequential   INT           NOT NULL,
    payment_type         VARCHAR(20),
    payment_installments INT,
    payment_value        DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential),
    CONSTRAINT fk_pay_order FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

-- review_id is NOT unique on its own in the raw data (the same review_id
-- can appear on more than one order), so the key is composite.
CREATE TABLE order_reviews (
    review_id               CHAR(32) NOT NULL,
    order_id                CHAR(32) NOT NULL,
    review_score            TINYINT,
    review_comment_title    VARCHAR(255),
    review_comment_message  TEXT,
    review_creation_date    DATETIME,
    review_answer_timestamp DATETIME,
    PRIMARY KEY (review_id, order_id),
    CONSTRAINT fk_rev_order FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

-- ============================================================
-- LOADING THE DATA
-- Load order: customers, sellers, products, category_translation,
--             geolocation, orders, order_items, order_payments,
--             order_reviews
--
-- Empty strings in the CSVs must become NULL, especially in the date
-- columns, or MySQL will reject them. Pattern for orders (copy it for
-- the other tables, adjusting columns):
--
-- SET GLOBAL local_infile = 1;   -- run once as root
--
-- LOAD DATA LOCAL INFILE 'C:/path/to/olist_orders_dataset.csv'
-- INTO TABLE orders
-- FIELDS TERMINATED BY ',' ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 LINES
-- (order_id, customer_id, order_status,
--  @purchase, @approved, @carrier, @customer, @estimated)
-- SET
--   order_purchase_timestamp      = NULLIF(@purchase, ''),
--   order_approved_at             = NULLIF(@approved, ''),
--   order_delivered_carrier_date  = NULLIF(@carrier, ''),
--   order_delivered_customer_date = NULLIF(@customer, ''),
--   order_estimated_delivery_date = NULLIF(@estimated, '');
--
-- If the file has Windows line endings, use '\r\n' instead of '\n'.
-- If you see error 3948 or 2068, enable local_infile on the client side
-- too (Workbench: connection > Advanced > Others: OPT_LOCAL_INFILE=1).
-- ============================================================
