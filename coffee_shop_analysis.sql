SELECT * FROM coffee_shop_sales_db.`coffee shop sales`;
DESCRIBE coffee_shop_sales_db.`coffee shop sales`;

SET SQL_SAFE_UPDATES = 0;
UPDATE `coffee_shop_sales_db`.`coffee shop sales` 
SET transaction_date = STR_TO_DATE(transaction_date, '%d-%m-%Y');

ALTER TABLE `coffee_shop_sales_db`.`coffee shop sales`
MODIFY COLUMN transaction_date DATE;

UPDATE `coffee_shop_sales_db`.`coffee shop sales` 
SET transaction_time = STR_TO_DATE(transaction_time, 'H%:%i:%s');

ALTER TABLE `coffee_shop_sales_db`.`coffee shop sales`
MODIFY COLUMN transaction_time TIME;

ALTER TABLE `coffee_shop_sales_db`.`coffee shop sales`
CHANGE COLUMN transaction_id transaction_id INT;

--  calculate the total sales for each respective month
SELECT CONCAT(ROUND(SUM(unit_price * transaction_qty)/1000,2), "K")
 AS Total_Sales FROM `coffee_shop_sales_db`.`coffee shop sales` 
 WHERE MONTH(transaction_date) = 3 ;


-- Determine the month-on-month increase or decrease in sales.
 SELECT MONTH(transaction_date) AS month,     -- Number of Month 
 ROUND(SUM(unit_price * transaction_qty))AS total_sales,   -- Total sales Column
 (SUM(unit_price * transaction_qty) - LAG(SUM(unit_price * transaction_qty),1)   -- Month Sales Difference 
 OVER(ORDER BY MONTH(transaction_date))) / LAG(SUM(unit_price * transaction_qty),1)   -- Dividen by PM Sales
 OVER(ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage     -- Percentage
 FROM 
     `coffee_shop_sales_db`.`coffee shop sales` 
 WHERE
	 MONTH(transaction_date)IN (4,5)   --   for months of April(PM)and May(CM)
GROUP BY
     MONTH(transaction_date)
ORDER BY
     MONTH(transaction_date);
     
     
-- calculate Total number of orders for each respective month.
SELECT COUNT(transaction_id)AS Total_Orders
FROM `coffee_shop_sales_db`.`coffee shop sales`
WHERE
MONTH(transaction_date) = 5;        --  May Month


-- Determine the month-to-month increase or decrease in the number of orders.
SELECT 
     MONTH(transaction_date) AS month,    
     ROUND(COUNT(unit_price * transaction_id))AS total_sales,  
     (COUNT(transaction_id) - LAG(COUNT(transaction_id),1)   
     OVER(ORDER BY MONTH(transaction_date))) / LAG(COUNT(transaction_id),1)   
     OVER(ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage    
 FROM 
     `coffee_shop_sales_db`.`coffee shop sales` 
 WHERE
	 MONTH(transaction_date)IN (4,5)   --   for months of April and May
GROUP BY
     MONTH(transaction_date)
ORDER BY
     MONTH(transaction_date);
     
     
-- calculate the total quantity sold for each respective month.
SELECT SUM(transaction_qty)AS Total_Quantity_Sold
FROM `coffee_shop_sales_db`.`coffee shop sales` 
WHERE
MONTH(transaction_date) = 6;    -- June month


SELECT
CONCAT(ROUND(SUM(unit_price * transaction_qty)/1000,1),'K') AS Total_sales,
CONCAT(ROUND(SUM(transaction_qty)/1000,1),'K')AS Total_Qty_Sold,
CONCAT(ROUND(COUNT(transaction_id)/1000,1),'K')AS Total_Orders
FROM `coffee_shop_sales_db`.`coffee shop sales` 
WHERE 
    transaction_date = '2023-05-18';
    
-- Sales analysis on weekdays and weekends
-- Sun=1
-- Mun=2
-- .
-- .
-- Sat=7

SELECT
   CASE WHEN DAYOFWEEK(transaction_date) IN (1,7) THEN 'Weekends'
   ELSE 'Weekdays'
   END AS day_type,
   CONCAT(ROUND(SUM(unit_price * transaction_qty)/1000,1),'K') AS Total_sales
FROM `coffee_shop_sales_db`.`coffee shop sales` 
WHERE MONTH(transaction_date) = 2      --  May Month
GROUP BY
    CASE WHEN DAYOFWEEK(transaction_date) IN (1,7) THEN 'Weekends'
   ELSE 'Weekdays'
   END ;
   
-- Sales analysis by store location
SELECT
    store_location,
   CONCAT(ROUND(SUM(unit_price * transaction_qty)/1000,2),'K') AS total_sales
FROM  `coffee_shop_sales_db`.`coffee shop sales`
WHERE MONTH(transaction_date) = 5    --   May
GROUP BY store_location  
ORDER BY SUM(unit_price * transaction_qty) DESC ;   


-- Average Sales
SELECT
     CONCAT(ROUND(AVG(total_sales)/1000,1),'K') AS Avg_Sales
FROM
    (
    SELECT SUM(transaction_qty * unit_price) AS total_sales
    FROM  `coffee_shop_sales_db`.`coffee shop sales` 
    WHERE MONTH(transaction_date) = 5
    GROUP BY transaction_date
    ) AS Internal_query;
 
--  Daily Sales for month selected

SELECT
    DAY(transaction_date)AS day_of_month,
    SUM(unit_price * transaction_qty) AS total_sales
FROM  `coffee_shop_sales_db`.`coffee shop sales` 
WHERE MONTH(transaction_date) = 5
GROUP BY DAY(transaction_date)
ORDER BY DAY(transaction_date);


-- Comparing Daily Sales with Average sales - if greater than "above average" and lesser than "below average"
SELECT
  day_of_month,
  CASE
      WHEN total_sales > avg_sales THEN 'Above Average'
      WHEN total_sales < avg_sales THEN 'Below Average'
      ELSE 'Average'
  END AS sales_status,
  total_sales
FROM(
   SELECT
      DAY(transaction_date)AS day_of_month,
      SUM(unit_price * transaction_qty)AS total_sales,
      AVG(SUM(unit_price * transaction_qty))OVER() AS avg_sales
  FROM
      `coffee_shop_sales_db`.`coffee shop sales` 
  WHERE
     MONTH(transaction_date) = 5  -- filter for may
  GROUP BY
     DAY(transaction_date)
) AS sales_data
ORDER BY
  day_of_month;

-- Sales Analysis by product category 
SELECT
    product_category,
    SUM(unit_price * transaction_qty)AS total_sales
FROM  `coffee_shop_sales_db`.`coffee shop sales` 
WHERE MONTH(transaction_date) = 5
GROUP BY product_category
ORDER BY SUM(unit_price * transaction_qty)DESC;
    
-- Top 10 Products by sales
SELECT
    product_type,
    SUM(unit_price * transaction_qty)AS total_sales
FROM  `coffee_shop_sales_db`.`coffee shop sales` 
WHERE MONTH(transaction_date) = 5 AND product_category = 'Coffee'
GROUP BY product_TYPE
ORDER BY SUM(unit_price * transaction_qty)DESC
LIMIT 10;

-- Sales Analysis by days and hours
SELECT
      SUM(unit_price * transaction_qty)AS total_sales,
      SUM(transaction_qty)as Total_qty_sold,
      COUNT(*) AS Total_orders
FROM  `coffee_shop_sales_db`.`coffee shop sales` 
WHERE MONTH(transaction_date) = 5     --   month
AND DAYOFWEEK(transaction_date) = 1    --  monday
AND HOUR(transaction_time) = 8;   --   Hour No 8

-- Sales by Hours
SELECT
   HOUR(transaction_time),
   SUM(unit_price * transaction_qtY) AS total_sales
FROM `coffee_shop_sales_db`.`coffee shop sales`
WHERE MONTH(transaction_date) = 5
GROUP BY HOUR(transaction_time)
ORDER BY HOUR(transaction_time); 


-- Sales by days
SELECT 
    CASE
        WHEN DAYOFWEEK(transaction_date) = 2 THEN 'Monday'
		WHEN DAYOFWEEK(transaction_date) = 3 THEN 'Tuesday'
		WHEN DAYOFWEEK(transaction_date) = 4 THEN 'Wednesday'
		WHEN DAYOFWEEK(transaction_date) = 5 THEN 'Thursday'
        WHEN DAYOFWEEK(transaction_date) = 6 THEN 'Friday'
		WHEN DAYOFWEEK(transaction_date) = 7 THEN 'Saturday'
        ELSE 'Sunday'
	END AS Day_of_Week,
    ROUND(SUM(unit_price * transaction_qty))AS Total_Sales
FROM `coffee_shop_sales_db`.`coffee shop sales`
WHERE
    MONTH(transaction_date) = 5      -- Filter for May(month number 5) 
GROUP BY
    CASE
      WHEN DAYOFWEEK(transaction_date) = 2 THEN 'Monday'
      WHEN DAYOFWEEK(transaction_date) = 3 THEN 'Tuesday'
      WHEN DAYOFWEEK(transaction_date) = 4 THEN 'Wednesday'
      WHEN DAYOFWEEK(transaction_date) = 5 THEN 'Thursday'
      WHEN DAYOFWEEK(transaction_date) = 6 THEN 'Friday'
      WHEN DAYOFWEEK(transaction_date) = 7 THEN 'Saturday'
      ELSE 'Sunday'
	END;