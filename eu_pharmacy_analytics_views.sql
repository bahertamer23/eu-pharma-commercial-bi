select * from dim_countries;
select
 MIN(sale_date) as oldest_date
 , MAX(sale_date) as newest_date, SUM(net_sales_eur) as total_sales from fact_sales;
 SELECT units_sold, net_sales_eur 
FROM fact_sales 
WHERE units_sold <= 0 OR net_sales_eur <= 0;
select * from dim_countries;

CREATE OR REPLACE VIEW vw_country_yoy_performance AS
SELECT 
    c.country_name,
    SUM(CASE WHEN YEAR(f.sale_date) = 2024 THEN f.net_sales_eur ELSE 0 END) AS sales_2024,
    SUM(CASE WHEN YEAR(f.sale_date) = 2025 THEN f.net_sales_eur ELSE 0 END) AS sales_2025,
    c.annual_market_target_eur AS target_2025,
    ROUND(
        SUM(CASE WHEN YEAR(f.sale_date) = 2025 THEN f.net_sales_eur ELSE 0 END) 
        / c.annual_market_target_eur * 100, 2
    ) AS target_achievement_pct
FROM dim_countries c
JOIN fact_sales f ON c.country_code = f.country_code
GROUP BY c.country_name, c.annual_market_target_eur
ORDER BY sales_2025 DESC;

SELECT * FROM vw_country_yoy_performance;
CREATE OR REPLACE VIEW vw_product_pareto_abc AS
WITH product_totals AS (
    
    SELECT 
        p.product_name, 
        p.therapeutic_area,
        p.brand_vs_generic,
        SUM(f.units_sold) AS total_units,
        SUM(f.net_sales_eur) AS total_net_sales
    FROM dim_products p
    JOIN fact_sales f ON p.product_id = f.product_id
    GROUP BY p.product_name, p.therapeutic_area, p.brand_vs_generic
)
SELECT 
    product_name,
    therapeutic_area,
    brand_vs_generic,
    total_units,
    total_net_sales,
    
    ROUND(total_net_sales / SUM(total_net_sales) OVER () * 100, 2) AS share_pct,
    
    ROUND(SUM(total_net_sales) OVER (ORDER BY total_net_sales DESC) / SUM(total_net_sales) OVER () * 100, 2) AS cumulative_pct
FROM product_totals
ORDER BY total_net_sales DESC;

SELECT * FROM vw_product_pareto_abc;
CREATE OR REPLACE VIEW vw_channel_gtn_leakage AS
SELECT
    ph.channel_type,
    SUM(f.gross_sales_eur) AS total_gross_sales,
    SUM(f.rebate_amount_eur) AS total_rebates,
    SUM(f.net_sales_eur) AS total_net_sales,
    ROUND(SUM(f.rebate_amount_eur) / SUM(f.gross_sales_eur) * 100, 2) AS effective_rebate_pct
FROM dim_pharmacies ph
JOIN fact_sales f ON ph.pharmacy_id = f.pharmacy_id
GROUP BY ph.channel_type
ORDER BY total_net_sales DESC;

SELECT * FROM vw_channel_gtn_leakage;
CREATE OR REPLACE VIEW vw_seasonal_therapeutic_trends AS
SELECT
    YEAR(f.sale_date) AS sale_year,
    MONTH(f.sale_date) AS sale_month,
    CASE 
        WHEN MONTH(f.sale_date) IN (12, 1, 2) THEN 'Winter'
        WHEN MONTH(f.sale_date) IN (3, 4, 5) THEN 'Spring'
        WHEN MONTH(f.sale_date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Autumn'
    END AS clinical_season,
    p.therapeutic_area,
    SUM(f.units_sold) AS total_units,
    SUM(f.net_sales_eur) AS total_net_sales
FROM dim_products p
JOIN fact_sales f ON p.product_id = f.product_id
GROUP BY 
    YEAR(f.sale_date), 
    MONTH(f.sale_date), 
    clinical_season, 
    p.therapeutic_area
ORDER BY total_units DESC;

SELECT * FROM vw_seasonal_therapeutic_trends;
-- 1. Country YoY Performance & 2025 Target Attainment
SELECT
    country_name,
    sales_2024,
    sales_2025,
    ROUND(((sales_2025 - sales_2024) / sales_2024) * 100, 2) AS yoy_growth_pct,
    target_2025,
    target_achievement_pct
FROM vw_country_yoy_performance
ORDER BY yoy_growth_pct DESC;

-- 2. Pareto 80/20 (ABC Classification) Product Counts
SELECT
    CASE
        WHEN cumulative_pct <= 80 THEN 'A'
        WHEN cumulative_pct <= 95 THEN 'B'
        ELSE 'C'
    END AS abc_class,
    COUNT(*) AS products_count,
    ROUND(SUM(total_net_sales), 2) AS class_net_sales
FROM vw_product_pareto_abc
GROUP BY abc_class
ORDER BY abc_class;

-- 3. Seasonal Unit Demand & Net Sales
SELECT
    clinical_season,
    SUM(total_units) AS season_units,
    ROUND(SUM(total_net_sales), 2) AS season_net_sales,
    ROUND(SUM(total_units) * 100.0 / SUM(SUM(total_units)) OVER (), 2) AS unit_share_pct
FROM vw_seasonal_therapeutic_trends
GROUP BY clinical_season
ORDER BY season_units DESC;

-- 4. Hospital Pharmacy GTN Rebate Leakage & Recovery Potential (vs. Portfolio Avg)
SELECT
    channel_type,
    total_gross_sales,
    total_rebates,
    effective_rebate_pct,
    ROUND(
        total_gross_sales * (
            (effective_rebate_pct - (SUM(total_rebates) OVER () / SUM(total_gross_sales) OVER () * 100)) / 100
        ),
        2
    ) AS recovery_to_avg_eur
FROM vw_channel_gtn_leakage
ORDER BY effective_rebate_pct DESC;