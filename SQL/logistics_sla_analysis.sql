-- ============================================================================
-- Project: Last-Mile Delivery & Logistics SLA Optimization
-- Database: MySQL / SQL Server Compatible Analytical Queries
-- Tables: orders_clean, hub_rider_clean
-- ============================================================================

-- 1. Executive KPI Summary (Total Orders, Delivered, On-Time %, SLA Compliance %)
SELECT 
    COUNT(order_id) AS total_orders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    ROUND(
        100.0 * SUM(CASE WHEN delivery_performance = 'On-Time' THEN 1 ELSE 0 END) 
        / NULLIF(SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END), 0), 
    2) AS on_time_delivery_pct,
    ROUND(
        100.0 * SUM(CASE WHEN sla_met_flag = 1 THEN 1 ELSE 0 END) 
        / NULLIF(SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END), 0), 
    2) AS sla_compliance_pct,
    ROUND(AVG(delivery_time_min), 2) AS avg_delivery_time_min,
    ROUND(AVG(delay_variance_min), 2) AS avg_delay_variance_min,
    ROUND(AVG(distance_km), 2) AS avg_distance_km
FROM orders_clean;

-- 2. Cost & Unit Economics Breakdown
SELECT 
    ROUND(SUM(delivery_cost) / 1000000.0, 2) AS total_delivery_cost_millions,
    ROUND(SUM(fuel_cost) / 1000000.0, 2) AS total_fuel_cost_millions,
    ROUND(SUM(rider_payout) / 1000000.0, 2) AS total_rider_payout_millions,
    ROUND(SUM(delivery_cost) / NULLIF(COUNT(order_id), 0), 2) AS cost_per_order
FROM orders_clean;

-- 3. Monthly Delivery Trend
SELECT 
    MONTH(order_date) AS month_num,
    MONTHNAME(order_date) AS order_month,
    COUNT(order_id) AS total_orders,
    SUM(CASE WHEN delivery_performance = 'On-Time' THEN 1 ELSE 0 END) AS on_time_orders
FROM orders_clean
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY month_num;

-- 4. Top 10 Hubs by Order Volume & SLA Performance
SELECT 
    o.hub_id,
    h.city,
    h.region,
    COUNT(o.order_id) AS total_orders,
    ROUND(100.0 * SUM(CASE WHEN o.delivery_performance = 'On-Time' THEN 1 ELSE 0 END) / COUNT(o.order_id), 2) AS hub_on_time_pct,
    ROUND(AVG(o.delivery_time_min), 2) AS avg_hub_delivery_min
FROM orders_clean o
LEFT JOIN hub_rider_clean h 
    ON o.hub_id = h.hub_id
GROUP BY o.hub_id, h.city, h.region
ORDER BY total_orders DESC
LIMIT 10;

-- 5. Delivery Delay Bucket Distribution
SELECT 
    delay_bucket,
    COUNT(order_id) AS order_count,
    ROUND(100.0 * COUNT(order_id) / SUM(COUNT(order_id)) OVER (), 2) AS share_pct
FROM orders_clean
GROUP BY delay_bucket
ORDER BY order_count DESC;
