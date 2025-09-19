-- Top 5 highest selling products in each region
SELECT region, product_id, Revenue
FROM (
    SELECT region, 
           product_id, 
           SUM(sales_price) AS Revenue,
           ROW_NUMBER() OVER (PARTITION BY region ORDER BY SUM(sales_price) DESC) AS rn
    FROM orders
    GROUP BY region, product_id
) t
WHERE rn <= 5;

-- Month-over-month growth for 2022 vs 2023
SELECT MONTH(order_date) AS order_month,
       SUM(CASE WHEN YEAR(order_date) = 2022 THEN sale_price ELSE 0 END) AS sales_2022,
       SUM(CASE WHEN YEAR(order_date) = 2023 THEN sale_price ELSE 0 END) AS sales_2023
FROM df_orders
WHERE YEAR(order_date) IN (2022, 2023)
GROUP BY MONTH(order_date)
ORDER BY order_month;

-- Highest sales month for each category
SELECT category, order_month, sales
FROM (
    SELECT category,
           MONTH(order_date) AS order_month,
           SUM(sale_price) AS sales,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY SUM(sale_price) DESC) AS rn
    FROM df_orders
    GROUP BY category, MONTH(order_date)
) t
WHERE rn = 1;

-- Sub-category with highest profit growth (2023 vs 2022) - All subcategories ranked
SELECT sub_category,
       SUM(CASE WHEN YEAR(order_date) = 2022 THEN profit ELSE 0 END) AS profit_2022,
       SUM(CASE WHEN YEAR(order_date) = 2023 THEN profit ELSE 0 END) AS profit_2023,
       ROUND(
           ((SUM(CASE WHEN YEAR(order_date) = 2023 THEN profit ELSE 0 END) -
             SUM(CASE WHEN YEAR(order_date) = 2022 THEN profit ELSE 0 END))
           / NULLIF(SUM(CASE WHEN YEAR(order_date) = 2022 THEN profit ELSE 0 END),0)) * 100, 2
       ) AS growth_percent
FROM df_orders
WHERE YEAR(order_date) IN (2022, 2023)
GROUP BY sub_category
ORDER BY growth_percent DESC;

-- Sub-category with highest profit growth (2023 vs 2022) - Only the top one
SELECT sub_category,
       SUM(CASE WHEN YEAR(order_date) = 2022 THEN profit ELSE 0 END) AS profit_2022,
       SUM(CASE WHEN YEAR(order_date) = 2023 THEN profit ELSE 0 END) AS profit_2023,
       ROUND(
           ((SUM(CASE WHEN YEAR(order_date) = 2023 THEN profit ELSE 0 END) -
             SUM(CASE WHEN YEAR(order_date) = 2022 THEN profit ELSE 0 END))
           / NULLIF(SUM(CASE WHEN YEAR(order_date) = 2022 THEN profit ELSE 0 END),0)) * 100, 2
       ) AS growth_percent
FROM df_orders
WHERE YEAR(order_date) IN (2022, 2023)
GROUP BY sub_category
ORDER BY growth_percent DESC
LIMIT 1;
