USE olist;

SELECT
    COUNT(*) AS items_shipped,
    SUM(CASE WHEN DATE(o.order_delivered_carrier_date) > DATE(oi.shipping_limit_date)
             THEN 1 ELSE 0 END) AS late_items,
    ROUND(100 * SUM(CASE WHEN DATE(o.order_delivered_carrier_date) > DATE(oi.shipping_limit_date)
                         THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_ship_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_carrier_date IS NOT NULL;