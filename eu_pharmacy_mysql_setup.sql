DROP DATABASE IF EXISTS eu_pharmacy_bi;

CREATE DATABASE eu_pharmacy_bi
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE eu_pharmacy_bi;

CREATE TABLE dim_countries (
    country_code CHAR(2) NOT NULL,
    country_name VARCHAR(60) NOT NULL,
    eu_region VARCHAR(50) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'EUR',
    pharma_vat_pct DECIMAL(5, 2) NOT NULL,
    reimbursement_system VARCHAR(100) NOT NULL,
    annual_market_target_eur DECIMAL(14, 2) NOT NULL,
    PRIMARY KEY (country_code)
);

CREATE TABLE dim_products (
    product_id VARCHAR(15) NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    active_ingredient VARCHAR(100) NOT NULL,
    therapeutic_area VARCHAR(60) NOT NULL,
    dispensing_category VARCHAR(40) NOT NULL,
    brand_vs_generic VARCHAR(25) NOT NULL,
    pack_size VARCHAR(40) NOT NULL,
    manufacturing_cost_eur DECIMAL(10, 2) NOT NULL,
    ex_factory_price_eur DECIMAL(10, 2) NOT NULL,
    launch_year INT NOT NULL,
    PRIMARY KEY (product_id),
    INDEX idx_therapeutic_area (therapeutic_area),
    INDEX idx_dispensing_cat (dispensing_category)
);

CREATE TABLE dim_pharmacies (
    pharmacy_id VARCHAR(15) NOT NULL,
    pharmacy_name VARCHAR(120) NOT NULL,
    channel_type VARCHAR(60) NOT NULL,
    country_code CHAR(2) NOT NULL,
    city VARCHAR(60) NOT NULL,
    pharmacy_size_tier VARCHAR(20) NOT NULL,
    PRIMARY KEY (pharmacy_id),
    INDEX idx_channel_type (channel_type),
    CONSTRAINT fk_pharmacy_country
        FOREIGN KEY (country_code) REFERENCES dim_countries(country_code)
        ON UPDATE CASCADE
);

CREATE TABLE fact_sales (
    transaction_id VARCHAR(25) NOT NULL,
    sale_date DATE NOT NULL,
    product_id VARCHAR(15) NOT NULL,
    pharmacy_id VARCHAR(15) NOT NULL,
    country_code CHAR(2) NOT NULL,
    units_sold INT NOT NULL,
    rebate_discount_pct DECIMAL(5, 2) NOT NULL DEFAULT 0.00,
    gross_sales_eur DECIMAL(12, 2) NOT NULL,
    rebate_amount_eur DECIMAL(12, 2) NOT NULL,
    net_sales_eur DECIMAL(12, 2) NOT NULL,
    cogs_eur DECIMAL(12, 2) NOT NULL,
    gross_profit_eur DECIMAL(12, 2) NOT NULL,
    PRIMARY KEY (transaction_id),
    INDEX idx_sale_date (sale_date),
    INDEX idx_product_id (product_id),
    INDEX idx_pharmacy_id (pharmacy_id),
    INDEX idx_country_code (country_code),
    CONSTRAINT fk_sales_product
        FOREIGN KEY (product_id) REFERENCES dim_products(product_id) ON UPDATE CASCADE,
    CONSTRAINT fk_sales_pharmacy
        FOREIGN KEY (pharmacy_id) REFERENCES dim_pharmacies(pharmacy_id) ON UPDATE CASCADE,
    CONSTRAINT fk_sales_country
        FOREIGN KEY (country_code) REFERENCES dim_countries(country_code) ON UPDATE CASCADE
);
SELECT 'dim_countries' AS table_name, COUNT(*) AS total_rows FROM dim_countries

UNION ALL

SELECT 'dim_products', COUNT(*) FROM dim_products

UNION ALL

SELECT 'dim_pharmacies', COUNT(*) FROM dim_pharmacies

UNION ALL

SELECT 'fact_sales', COUNT(*) FROM fact_sales;