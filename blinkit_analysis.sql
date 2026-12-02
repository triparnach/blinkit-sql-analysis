-- Blinkit Grocery Sales Analysis
-- SQL dialect: SQLite
-- The prior analysis already used a table named `blinkit`, so no rename is
-- required when the imported table has that name. If it has another name,
-- replace the placeholder below with the actual name and run it once:
-- ALTER TABLE imported_table_name RENAME TO blinkit;
--
-- Actual imported columns:
-- Item_Identifier, Item_Weight, Item_Fat_Content, Item_Visibility,
-- Item_Type, Item_MRP, Outlet_Identifier, Outlet_Establishment_Year,
-- Outlet_Size, Outlet_Location_Type, Outlet_Type, Item_Outlet_Sales
-- Item_Rating is absent; no rating KPI or rating column is used.
-- Use Item_Outlet_Sales as the revenue measure.

-- Data cleaning: normalize inconsistent fat-content labels.
BEGIN TRANSACTION;

UPDATE blinkit
SET Item_Fat_Content = CASE
    WHEN LOWER(TRIM(Item_Fat_Content)) IN ('lf', 'low fat') THEN 'Low Fat'
    WHEN LOWER(TRIM(Item_Fat_Content)) IN ('reg', 'regular') THEN 'Regular'
    ELSE TRIM(Item_Fat_Content)
END
WHERE Item_Fat_Content IS NOT NULL;

COMMIT;

-- Data checks: record count and missing values. Outlet_Size NULLs are retained.
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN Item_Weight IS NULL THEN 1 ELSE 0 END) AS null_item_weight_rows,
    SUM(CASE WHEN Outlet_Size IS NULL THEN 1 ELSE 0 END) AS null_outlet_size_rows
FROM blinkit;

-- Core KPIs. The source has one item/outlet record per row and no quantity
-- column, so total_items and total_rows both count records.
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) AS total_items,
    ROUND(SUM(Item_Outlet_Sales), 2) AS total_revenue,
    ROUND(AVG(Item_Outlet_Sales), 2) AS average_sales_per_record
FROM blinkit;

-- Q1: Sales by item fat content.
SELECT
    Item_Fat_Content,
    COUNT(*) AS item_count,
    ROUND(SUM(Item_Outlet_Sales), 2) AS total_sales,
    ROUND(AVG(Item_Outlet_Sales), 2) AS avg_sales
FROM blinkit
GROUP BY Item_Fat_Content
ORDER BY total_sales DESC;

-- Q2: Sales by outlet size. NULL means missing source data; High is the
-- source label and is not changed to Large.
SELECT
    COALESCE(Outlet_Size, 'NULL') AS outlet_size,
    COUNT(*) AS item_count,
    ROUND(SUM(Item_Outlet_Sales), 2) AS total_sales,
    ROUND(AVG(Item_Outlet_Sales), 2) AS avg_sales
FROM blinkit
GROUP BY Outlet_Size
ORDER BY total_sales DESC;

-- Q3: Sales by product category (Item_Type).
SELECT
    Item_Type,
    COUNT(*) AS item_count,
    ROUND(SUM(Item_Outlet_Sales), 2) AS total_sales,
    ROUND(AVG(Item_Outlet_Sales), 2) AS avg_sales
FROM blinkit
GROUP BY Item_Type
ORDER BY total_sales DESC, Item_Type;

-- Q4: Sales by outlet location tier.
SELECT
    Outlet_Location_Type,
    ROUND(SUM(Item_Outlet_Sales), 2) AS total_sales,
    COUNT(*) AS item_count,
    ROUND(AVG(Item_Outlet_Sales), 2) AS avg_sales
FROM blinkit
GROUP BY Outlet_Location_Type
ORDER BY total_sales DESC;

-- Q5: Sales by outlet type.
SELECT
    Outlet_Type,
    COUNT(*) AS item_count,
    ROUND(SUM(Item_Outlet_Sales), 2) AS total_sales,
    ROUND(AVG(Item_Outlet_Sales), 2) AS avg_sales
FROM blinkit
GROUP BY Outlet_Type
ORDER BY total_sales DESC;

-- Q6: Sales by Item_MRP price range. CASE order assigns any exact shared
-- boundary value to the earlier band.
SELECT
    CASE
        WHEN Item_MRP < 50 THEN 'Budget (Under 50)'
        WHEN Item_MRP BETWEEN 50 AND 100 THEN 'Mid (50-100)'
        WHEN Item_MRP BETWEEN 100 AND 200 THEN 'Premium (100-200)'
        ELSE 'Luxury (200+)'
    END AS price_range,
    COUNT(*) AS item_count,
    ROUND(SUM(Item_Outlet_Sales), 2) AS total_sales,
    ROUND(AVG(Item_Outlet_Sales), 2) AS avg_sales
FROM blinkit
GROUP BY price_range
ORDER BY total_sales DESC;

-- Q7: Sales by outlet type and location tier. COUNT(*) is an item-record
-- count, not a count of distinct physical outlets.
SELECT
    Outlet_Type,
    Outlet_Location_Type,
    COUNT(*) AS item_count,
    ROUND(SUM(Item_Outlet_Sales), 2) AS total_sales,
    ROUND(AVG(Item_Outlet_Sales), 2) AS avg_sales
FROM blinkit
GROUP BY
    Outlet_Type,
    Outlet_Location_Type
ORDER BY total_sales DESC
LIMIT 10;
