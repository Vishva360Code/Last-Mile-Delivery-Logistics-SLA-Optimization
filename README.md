<div align="center">

# Last-Mile Delivery & Logistics SLA Optimization
### End-to-End Analytics Pipeline & Executive Power BI Control Tower

![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![SQL](https://img.shields.io/badge/SQL-Analytics-00758F?style=for-the-badge&logo=mysql&logoColor=white)
![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20NumPy-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Excel](https://img.shields.io/badge/Excel-Validation-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)

</div>

---

## Executive Dashboard Preview

![Last-Mile Delivery & Logistics Performance Dashboard](ASSETS/Last_Mile_delivery_and_Logistics_Performance_Dashboard.png)

---

## Project Summary
An end-to-end logistics analytics solution built to evaluate **last-mile delivery efficiency, SLA compliance, hub-level throughput, and delivery unit economics** across **98,600 orders** and **2,000+ hubs**. The workflow integrates **Python** for data cleaning and SLA feature engineering, **SQL** for operational aggregation, **Excel** for KPI reconciliation, and **Power BI** for interactive executive reporting.

---

## Key Performance Highlights

| Metric | Value | Operational Takeaway |
| :--- | :--- | :--- |
| **Total Orders** | **98,600** | Peak seasonal demand sustained from May to November (`13.6K–14.6K`/mo) |
| **Delivered Orders** | **95,268** | **96.62%** overall fulfillment rate (`3,332` undelivered orders) |
| **On-Time Delivery %** | **83.81%** | **80,000 (`80.98%`)** orders completed within the `0–15 Min` SLA window |
| **SLA Compliance %** | **83.81%** | **15,000 (`15.65%`)** orders experienced minor-to-moderate delays |
| **Average Delivery Time** | **29.27 Min** | Averaged **-13.16 Min** ahead of baseline SLA threshold |
| **Average Trip Distance** | **5.01 Km** | Dense urban last-mile delivery radius |
| **Total Delivery Cost** | **₹ 5.82M** | **₹ 5.07M (87.1%)** Rider Payout + **₹ 0.75M (12.9%)** Fuel Cost |

---

## Top Performing Hubs by Order Volume
- **`CHN-VLC-04`**: **3,116** orders (Rank #1 network hub)
- **`PUN-HDP-05`**: **2,853** orders (Rank #2 network hub)
- **`DEL-SKT-01`**: **2,835** orders (Rank #3 network hub)
- **`KOL-NWT-02`** & **`MUM-BND-02`**: **2,781** and **2,750** orders respectively

---

## Repository Structure

```text
Last-Mile-Delivery-SLA-Optimization/
├── assets/
│   └── dashboard_preview.png                         # High-resolution Power BI dashboard screenshot
├── data/
│   ├── orders_clean.csv                              # Cleaned order-level operational dataset
│   └── hub_rider_clean.csv                           # Cleaned hub & rider dimension dataset
├── excel/
│   └── Last_Mile_Logistics_Summary.xlsx              # Pivot validation & cost reconciliation workbook
├── sql/
│   └── logistics_sla_analysis.sql                    # SQL queries for KPIs, trends, hubs & delay buckets
├── python/
│   └── data_cleaning_and_eda.py                      # Python data cleaning & SLA variance engineering
├── powerbi/
│   └── Last_Mile_Delivery_and_SLA_Optimization.pbix  # Interactive Power BI Desktop report
├── docs/
│   └── PROJECT_DOCUMENTATION.md                      # Architecture, DAX formulas & business recommendations
└── README.md
```

---

## How to Run & Explore
1. **Power BI Report:** Open `POWERBI/Last_Mile_Delivery_and_SLA_Optimization.pbix` in **Power BI Desktop** and filter by `Order Month`, `Hub-ID` (search-enabled), or `Delivery Performance`.
2. **SQL Queries:** Run `sql/logistics_sla_analysis.sql` and `Last_Mile_Delivery_Analysis.sql` against the `orders_clean` and `hub_rider_clean` tables to reproduce all dashboard metrics.
3. **Python Pipeline:** Execute `Last_Mile_Delivery_Analysis.ipynb` to reproduce data standardization and delay bucket classification.
4. **Full Documentation:** Read `PROJECT_DOCUMENTATION.md` for complete DAX formulas, star-schema details, and strategic recommendations.
