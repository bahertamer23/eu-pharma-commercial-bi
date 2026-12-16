# European Pharmaceutical Commercial & Gross-to-Net (GTN) Analytics

<img width="1301" height="730" alt="dashboard_preview" src="https://github.com/user-attachments/assets/75810730-3f96-44e8-8bbe-88d674cbd46f" />

## Project Overview
An end-to-end **MySQL** and **Power BI** commercial analytics solution modeling pharmaceutical sales, pricing, rebate leakage, and therapeutic seasonality across **8 European markets (2024–2025)**.

> **Data Note:** This project uses a **synthetic Star Schema dataset** (5,000 transactions across 20 products and 84 pharmacies) designed to simulate real-world European pharmaceutical Gross-to-Net (GTN) and IQVIA-style commercial reporting structures.

---

## Business Questions Answered
1. **Market & YoY Performance:** Which European markets are growing fastest YoY and hitting their annual revenue targets?
2. **Gross-to-Net (GTN) Rebate Leakage:** Which distribution channels (e.g., Hospital Pharmacy vs. Retail) erode gross margin through the highest rebate discounts?
3. **Pareto 80/20 (ABC Classification):** Which top products drive ~80% of total net sales and gross profit?
4. **Therapeutic Seasonality:** How do Rx vs. OTC and different therapeutic areas fluctuate across quarters and seasons?

---

## Key Results & Insights
- **Total Net Sales:** **€3.69M** (€1.65M in 2024 → €2.04M in 2025)
- **Total Gross Profit:** **€2.57M** (**69.74%** Gross Margin)
- **Overall Rebate Leakage:** **9.80%** of Gross Sales
- **Channel Leakage Alert:** **Hospital Pharmacy** recorded the highest rebate leakage at **15.06%**, highlighting a key margin optimization opportunity.

---

## Tech Stack & Architecture
- **Database & SQL (`MySQL 8.0`):**
  - Star Schema (`dim_countries`, `dim_products`, `dim_pharmacies`, `fact_sales`) with primary/foreign key constraints and indexes (`eu_pharmacy_mysql_setup.sql`).
  - Analytical SQL Views (`eu_pharmacy_analytics_views.sql`) using **CTEs**, **Window Functions** (`SUM() OVER()`, `LAG()`), and **CASE** logic:
    - `vw_country_yoy_performance`
    - `vw_product_pareto_abc`
    - `vw_channel_gtn_leakage`
    - `vw_seasonal_therapeutic_trends`
- **BI & Visualization (`Power BI Desktop`):**
  - Star Schema data model with custom DAX measures (`Total Net Sales`, `Total Gross Profit`, `Gross Margin %`, `Rebate Leakage %`) and interactive slicers (`dispensing_category`, `brand_vs_generic`).

---

## Repository Structure
- `eu_pharmacy_mysql_setup.sql` — Database & Star Schema DDL
- `eu_pharmacy_analytics_views.sql` — Analytical SQL Views (YoY, Pareto ABC, GTN, Seasonality)
- `Project1_EU_Pharma_Commercial_BI.pbix` — Interactive Power BI Desktop dashboard
- `dashboard_preview.png` — Dashboard screenshot
- `eu_dim_countries.csv`, `eu_dim_products.csv`, `eu_dim_pharmacies.csv`, `eu_fact_sales.csv` — Dataset tables

## How to Reproduce
1. Run `eu_pharmacy_mysql_setup.sql` in MySQL Workbench to create the `eu_pharmacy_bi` database and Star Schema tables.
2. Import the 4 CSV files (`dim_countries` → `dim_products` → `dim_pharmacies` → `fact_sales`) using the Table Data Import Wizard.
3. Run `eu_pharmacy_analytics_views.sql` to generate the 4 analytical views.
4. Open `Project1_EU_Pharma_Commercial_BI.pbix` in Power BI Desktop to explore the dashboard.
