-- ============================================================================
-- Project: Last-Mile Delivery Performance & Cost Optimization System
-- Stage: MySQL Business Analysis (Beginner-Friendly & Interview-Ready)
-- Database: last_mile_delivery
-- Tables: orders_clean, hub_rider_clean
-- ============================================================================


-- ============================================================================
-- 1. DATABASE & TABLE OVERVIEW
-- ============================================================================

-- Q1. Which database and tables are used for this analysis?
-- Selects the project database and lists available tables.
USE last_mile_delivery;
SHOW TABLES;

-- Q2. How many records are in the cleaned orders and rider/hub tables?
-- Counts total rows in orders_clean and hub_rider_clean.
SELECT
    COUNT(*) AS Total_Orders
FROM orders_clean;

SELECT
    COUNT(*) AS Total_Riders
FROM hub_rider_clean;


-- ============================================================================
-- 2. DATA QUALITY CHECKS
-- ============================================================================

-- Q3. Are Order_ID and Rider_ID unique with no duplicate records?
-- Checks total rows versus distinct primary key counts.
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT Order_ID) AS Unique_Orders
FROM orders_clean;

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT Rider_ID) AS Unique_Riders
FROM hub_rider_clean;

-- Q4. How are orders split by delivery status and delivered flag?
-- Summarizes Delivered and Cancelled order counts and share.
SELECT
    Delivery_Status,
    COUNT(*) AS Order_Count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders_clean), 2) AS Order_Share_Pct
FROM orders_clean
GROUP BY Delivery_Status
ORDER BY Order_Count DESC;


-- ============================================================================
-- 3. BASIC BUSINESS ANALYSIS
-- ============================================================================

-- Q5. How do orders and order value vary by order type?
-- Compares order volume, average order value, and total order value by category.
SELECT
    Order_Type,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Order_Value), 2) AS Avg_Order_Value,
    ROUND(SUM(Order_Value), 2) AS Total_Order_Value
FROM orders_clean
GROUP BY Order_Type
ORDER BY Total_Orders DESC;

-- Q6. Which hours of the day have the highest order volume?
-- Groups orders by Order_Hour to identify peak demand hours.
SELECT
    Order_Hour,
    COUNT(*) AS Total_Orders
FROM orders_clean
GROUP BY Order_Hour
ORDER BY Order_Hour;

-- Q7. How do orders distribute across distance slabs?
-- Summarizes order count and average distance for each Distance_Slab.
SELECT
    Distance_Slab,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Distance_KM), 2) AS Avg_Distance_KM
FROM orders_clean
GROUP BY Distance_Slab
ORDER BY Total_Orders DESC;


-- ============================================================================
-- 4. DELIVERY PERFORMANCE ANALYSIS
-- ============================================================================

-- Q8. What is the overall average time for each delivery stage on delivered orders?
-- Calculates average prep, rider wait, transit, and total delivery times in minutes.
SELECT
    ROUND(AVG(Prep_Time_Min), 2) AS Avg_Prep_Min,
    ROUND(AVG(Rider_Wait_Time_Min), 2) AS Avg_Rider_Wait_Min,
    ROUND(AVG(Transit_Time_Min), 2) AS Avg_Transit_Min,
    ROUND(AVG(Total_Delivery_Time_Min), 2) AS Avg_Total_Delivery_Min
FROM orders_clean
WHERE Delivery_Status = 'Delivered';

-- Q9. How do traffic levels affect average transit and total delivery time?
-- Compares delivery speed across Traffic_Level for delivered orders.
SELECT
    Traffic_Level,
    COUNT(*) AS Delivered_Orders,
    ROUND(AVG(Transit_Time_Min), 2) AS Avg_Transit_Min,
    ROUND(AVG(Total_Delivery_Time_Min), 2) AS Avg_Total_Delivery_Min
FROM orders_clean
WHERE Delivery_Status = 'Delivered'
GROUP BY Traffic_Level
ORDER BY Avg_Total_Delivery_Min DESC;

-- Q10. How do weather conditions affect average delivery time?
-- Compares transit and total delivery time across Weather_Condition.
SELECT
    Weather_Condition,
    COUNT(*) AS Delivered_Orders,
    ROUND(AVG(Transit_Time_Min), 2) AS Avg_Transit_Min,
    ROUND(AVG(Total_Delivery_Time_Min), 2) AS Avg_Total_Delivery_Min
FROM orders_clean
WHERE Delivery_Status = 'Delivered'
GROUP BY Weather_Condition
ORDER BY Avg_Total_Delivery_Min DESC;


-- ============================================================================
-- 5. SLA BREACH ANALYSIS
-- ============================================================================

-- Q11. What are the overall on-time and SLA breach (late) rates?
-- Calculates late vs. on-time counts, SLA breach %, and average delay for delivered orders.
SELECT
    COUNT(*) AS Evaluated_Delivered_Orders,
    SUM(CASE WHEN Is_Late = 1 THEN 1 ELSE 0 END) AS Late_Orders,
    SUM(CASE WHEN Is_Late = 0 THEN 1 ELSE 0 END) AS On_Time_Orders,
    ROUND(AVG(Is_Late) * 100, 2) AS SLA_Breach_Pct,
    ROUND(AVG(Delivery_Delay_Min), 2) AS Avg_Delay_Min
FROM orders_clean
WHERE Delivery_Status = 'Delivered'
  AND Is_Late IS NOT NULL;

-- Q12. Which order types have the highest SLA breach rate?
-- Ranks order categories by late delivery percentage.
SELECT
    Order_Type,
    COUNT(*) AS Evaluated_Orders,
    SUM(CASE WHEN Is_Late = 1 THEN 1 ELSE 0 END) AS Late_Orders,
    ROUND(AVG(Is_Late) * 100, 2) AS SLA_Breach_Pct
FROM orders_clean
WHERE Delivery_Status = 'Delivered'
  AND Is_Late IS NOT NULL
GROUP BY Order_Type
ORDER BY SLA_Breach_Pct DESC;

-- Q13. How does SLA breach rate change across distance slabs?
-- Evaluates late delivery percentage by Distance_Slab.
SELECT
    Distance_Slab,
    COUNT(*) AS Evaluated_Orders,
    SUM(CASE WHEN Is_Late = 1 THEN 1 ELSE 0 END) AS Late_Orders,
    ROUND(AVG(Is_Late) * 100, 2) AS SLA_Breach_Pct
FROM orders_clean
WHERE Delivery_Status = 'Delivered'
  AND Is_Late IS NOT NULL
GROUP BY Distance_Slab
ORDER BY SLA_Breach_Pct DESC;


-- ============================================================================
-- 6. DELAY & FAILURE ANALYSIS
-- ============================================================================

-- Q14. What are the main reasons for cancelled orders?
-- Counts cancelled orders and refund amounts by Cancellation_Reason.
SELECT
    Cancellation_Reason,
    COUNT(*) AS Cancelled_Orders,
    ROUND(SUM(Refund_Amount), 2) AS Total_Refund_Amount
FROM orders_clean
WHERE Delivery_Status = 'Cancelled'
GROUP BY Cancellation_Reason
ORDER BY Cancelled_Orders DESC;

-- Q15. How do delivery costs and refunds compare between late and on-time orders?
-- Compares average Rider_Payout, Fuel_Cost, Delivery_Cost, and Refund_Amount by Is_Late.
SELECT
    CASE WHEN Is_Late = 1 THEN 'Late' ELSE 'On Time' END AS Delivery_Timeliness,
    COUNT(*) AS Order_Count,
    ROUND(AVG(Rider_Payout), 2) AS Avg_Rider_Payout,
    ROUND(AVG(Fuel_Cost), 2) AS Avg_Fuel_Cost,
    ROUND(AVG(Delivery_Cost), 2) AS Avg_Delivery_Cost,
    ROUND(AVG(Refund_Amount), 2) AS Avg_Refund_Amount
FROM orders_clean
WHERE Delivery_Status = 'Delivered'
  AND Is_Late IS NOT NULL
GROUP BY CASE WHEN Is_Late = 1 THEN 'Late' ELSE 'On Time' END;

-- Q16. Which delivery hubs have the highest total order cost?
-- Ranks hubs by Total_Order_Cost and total orders.
SELECT
    Hub_ID,
    COUNT(*) AS Total_Orders,
    ROUND(SUM(Delivery_Cost), 2) AS Total_Delivery_Cost,
    ROUND(SUM(Refund_Amount), 2) AS Total_Refund_Amount,
    ROUND(SUM(Total_Order_Cost), 2) AS Total_Order_Cost
FROM orders_clean
GROUP BY Hub_ID
ORDER BY Total_Order_Cost DESC
LIMIT 10;


-- ============================================================================
-- 7. REGION-WISE PERFORMANCE
-- ============================================================================

-- Q17. How do cities compare on order volume, SLA breach rate, and order cost?
-- Summarizes orders, SLA breach %, average delivery time, and total cost by City.
SELECT
    City,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(CASE WHEN Delivery_Status = 'Delivered' THEN Is_Late END) * 100, 2) AS SLA_Breach_Pct,
    ROUND(AVG(CASE WHEN Delivery_Status = 'Delivered' THEN Total_Delivery_Time_Min END), 2) AS Avg_Delivery_Min,
    ROUND(SUM(Total_Order_Cost), 2) AS Total_Order_Cost
FROM orders_clean
GROUP BY City
ORDER BY Total_Orders DESC;

-- Q18. Which zones experience the longest average delivery times?
-- Ranks top 10 zones by average total delivery time on delivered orders.
SELECT
    City,
    Zone,
    COUNT(*) AS Delivered_Orders,
    ROUND(AVG(Total_Delivery_Time_Min), 2) AS Avg_Delivery_Min,
    ROUND(AVG(Is_Late) * 100, 2) AS SLA_Breach_Pct
FROM orders_clean
WHERE Delivery_Status = 'Delivered'
GROUP BY City, Zone
HAVING COUNT(*) >= 100
ORDER BY Avg_Delivery_Min DESC
LIMIT 10;

-- Q19. How does rider performance compare across vehicle types?
-- Joins orders_clean with hub_rider_clean to compare delivery time and SLA breach by Vehicle_Type.
SELECT
    r.Vehicle_Type,
    COUNT(*) AS Delivered_Orders,
    ROUND(AVG(o.Total_Delivery_Time_Min), 2) AS Avg_Delivery_Min,
    ROUND(AVG(o.Is_Late) * 100, 2) AS SLA_Breach_Pct
FROM orders_clean o
LEFT JOIN hub_rider_clean r
    ON o.Rider_ID = r.Rider_ID
WHERE o.Delivery_Status = 'Delivered'
GROUP BY r.Vehicle_Type
ORDER BY Avg_Delivery_Min DESC;


-- ============================================================================
-- 8. BUSINESS INSIGHTS
-- ============================================================================

-- Q20. Which hubs have the highest SLA breach rate among high-volume hubs?
-- Uses a CTE to filter hubs with at least 500 delivered orders and ranks breach rate.
WITH Hub_Performance AS (
    SELECT
        Hub_ID,
        City,
        COUNT(*) AS Delivered_Orders,
        ROUND(AVG(Is_Late) * 100, 2) AS SLA_Breach_Pct,
        ROUND(AVG(Total_Order_Cost), 2) AS Avg_Order_Cost
    FROM orders_clean
    WHERE Delivery_Status = 'Delivered'
      AND Is_Late IS NOT NULL
    GROUP BY Hub_ID, City
    HAVING COUNT(*) >= 500
)
SELECT
    Hub_ID,
    City,
    Delivered_Orders,
    SLA_Breach_Pct,
    Avg_Order_Cost
FROM Hub_Performance
ORDER BY SLA_Breach_Pct DESC
LIMIT 10;
