# Technical & Business Documentation: Last-Mile Delivery & SLA Optimization

## 1. Business Problem & Objective
Last-mile logistics networks operating across **2,000+ micro-hubs** face tight Service Level Agreement (SLA) windows, high fuel and rider payout costs, and uneven hub volume distribution. Operations managers needed a centralized executive control tower to:
- Track real-time fulfillment and SLA compliance across **98,600 orders**.
- Identify high-volume hubs driving network throughput.
- Pinpoint delay severity buckets (`0–15 Min`, `15–30 Min`, `30–60 Min`) and undelivered orders.
- Monitor unit delivery costs across fuel and rider payouts.

## 2. Data Architecture & Star Schema
The Power BI semantic model follows a clean star-schema structure:
- **`orders_clean` (Fact Table):** Granular order-level records containing `order_id`, `hub_id`, `order_date`, `delivery_performance`, `delivery_time_min`, `delay_variance_min`, `distance_km`, `fuel_cost`, `rider_payout`, and `total_delivery_cost`.
- **`hub_rider_clean` (Dimension Table):** Hub and fleet metadata mapped via a `1-to-Many` relationship on `hub_id`.
- **`Dax_Measures` (Calculation Table):** Dedicated measure table housing all KPI formulas for maintainability.

## 3. Core DAX Measures Reference
```dax
Total Orders = COUNT(orders_clean[order_id])

Delivered Orders = 
CALCULATE(
    [Total Orders],
    orders_clean[delivery_performance] IN {"On-Time", "Late"}
)

On-Time Orders = 
CALCULATE(
    [Total Orders],
    orders_clean[delivery_performance] = "On-Time"
)

On-Time Delivery % = 
DIVIDE([On-Time Orders], [Delivered Orders], 0)

SLA Compliance % = 
DIVIDE(
    CALCULATE([Total Orders], orders_clean[sla_met_flag] = 1),
    [Delivered Orders],
    0
)

Average Delivery Time = AVERAGE(orders_clean[delivery_time_min])

Average Delay Time = AVERAGE(orders_clean[delay_variance_min])

Average Distance = AVERAGE(orders_clean[distance_km])

Total Delivery Cost = SUM(orders_clean[total_delivery_cost])

Total Fuel Cost = SUM(orders_clean[fuel_cost])

Total Rider Payout = SUM(orders_clean[rider_payout])
```

## 4. UI/UX & High-Cardinality Design Decisions
- **Dark Control-Tower Theme:** Designed with a `#0B1320` midnight slate canvas and `#132238` card surfaces (`#243B55` borders) to eliminate eye strain and emphasize semantic status colors (`#22C55E` On-Time, `#EF4444` Late, `#F59E0B` Not Delivered, `#38BDF8` Trend/Volume).
- **High-Cardinality Hub Handling:** Because the network spans **2,000+ hubs**, the hub bar chart applies a **Top-N (`Top 10`)** filter by order volume while the header `Hub-ID` slicer enables instant search-based lookup.

## 5. Key Actionable Recommendations
1. **Protect Peak-Season Capacity (May–November):** Order volumes jump from negligible Q1 levels to `13.6K–14.6K` orders/month between May and November; pre-allocating rider capacity before May prevents SLA dips.
2. **Prioritize Top-10 Hub Infrastructure:** Hubs like `CHN-VLC-04` (`3,116` orders), `PUN-HDP-05` (`2,853`), and `DEL-SKT-01` (`2,835`) handle disproportionate volume and should receive priority dispatch automation.
3. **Target the 15.65% Late & 3.38% Undelivered Cohorts:** Addressing address-verification failures and peak-hour bottlenecks in the `15–60 Min` delay buckets can lift overall SLA compliance above **90%**.
