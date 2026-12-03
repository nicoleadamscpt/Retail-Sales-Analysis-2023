SELECT * 
FROM retail_sales_3;


-- How do holiday periods influence revenue, sales volume and customer purchasing behaviour compared to surrounding weeks?
-- find revenue generated in the prior , week of and week after a certain holiday and find the percentage difference

WITH HolidayTrends AS (

    SELECT holiday_comparison
        , SUM(`total amount`) AS `Total Sales`

        , CASE
            WHEN holiday_comparison LIKE '%Christmas%'     THEN 'Christmas'
            WHEN holiday_comparison LIKE '%Valentines%'   THEN 'Valentines'
            WHEN holiday_comparison LIKE '%Easter%'       THEN 'Easter'
            WHEN holiday_comparison LIKE '%Mothers Day%'  THEN 'Mothers Day'
            WHEN holiday_comparison LIKE '%Fathers Day%'  THEN 'Fathers Day'
            WHEN holiday_comparison LIKE '%Womens Day%'   THEN 'Womens Day'
            WHEN holiday_comparison LIKE '%Black Friday%' THEN 'Black Friday'
          END AS Holiday_Name

        , CASE
            WHEN holiday_comparison LIKE 'Prior%'      THEN 1
            WHEN holiday_comparison LIKE 'Week after%' THEN 3
            ELSE 2
          END AS Week_Position

    FROM retail_sales_3

    WHERE holiday_comparison IS NOT NULL

    GROUP BY holiday_comparison

),

HolidayComparison AS (

    SELECT Holiday_Name

        , SUM(
            CASE 
                WHEN Week_Position = 1 THEN `Total Sales`
            END
          ) AS Prior_Week_Sales

        , SUM(
            CASE 
                WHEN Week_Position = 2 THEN `Total Sales`
            END
          ) AS Holiday_Week_Sales

        , SUM(
            CASE 
                WHEN Week_Position = 3 THEN `Total Sales`
            END
          ) AS After_Week_Sales

    FROM HolidayTrends

    GROUP BY Holiday_Name

)

SELECT Holiday_Name
    , CONCAT('$', FORMAT(Prior_Week_Sales, 2)) AS `Prior Week Sales`
    , CONCAT('$', FORMAT(Holiday_Week_Sales, 2)) AS `Holiday Week Sales`

    , CONCAT(
        ROUND(
            (
                (Holiday_Week_Sales - Prior_Week_Sales) 
                / NULLIF(Prior_Week_Sales, 0)
            ) * 100,
            2
        ), '%'
      ) AS `Percentage Change first two weeks`

    , CONCAT('$', FORMAT(After_Week_Sales, 2)) AS `Week After Sales`

    , CONCAT(
        ROUND(
            (
                (After_Week_Sales - Holiday_Week_Sales) 
                / NULLIF(Holiday_Week_Sales, 0)
            ) * 100,
            2
        ), '%'
      ) AS `Percentage change Week After`

FROM HolidayComparison

ORDER BY 
    CASE 
        WHEN Holiday_Name = 'Christmas'    THEN 1
        WHEN Holiday_Name = 'Valentines'   THEN 2
        WHEN Holiday_Name = 'Easter'       THEN 3
        WHEN Holiday_Name = 'Mothers Day'  THEN 4
        WHEN Holiday_Name = 'Fathers Day'  THEN 5
        WHEN Holiday_Name = 'Womens Day'    THEN 6
        WHEN Holiday_Name = 'Black Friday' THEN 7
    END;


-- Which products and categories experience the greatest increases or decreases in sales during specific holiday periods?
-- check which categories have an increase in sales generally
-- check which increase generates the most revenue

WITH HolidayProductTrends AS (

    SELECT holiday_comparison AS HolidayCompare
        , `Product Category` AS ProductCategory
        , SUM(`Total Amount`) AS Total

        , CASE
            WHEN holiday_comparison LIKE '%Christmas%'     THEN 'Christmas'
            WHEN holiday_comparison LIKE '%Valentines%'   THEN 'Valentines'
            WHEN holiday_comparison LIKE '%Easter%'       THEN 'Easter'
            WHEN holiday_comparison LIKE '%Mothers Day%'  THEN 'Mothers Day'
            WHEN holiday_comparison LIKE '%Fathers Day%'  THEN 'Fathers Day'
            WHEN holiday_comparison LIKE '%Womens Day%'   THEN 'Womens Day'
            WHEN holiday_comparison LIKE '%Black Friday%' THEN 'Black Friday'
          END AS HolidayName

        , CASE
            WHEN holiday_comparison LIKE 'Prior%'      THEN 1
            WHEN holiday_comparison LIKE 'Week after%' THEN 3
            ELSE 2
          END AS WeekPosition

    FROM retail_sales_3

    WHERE holiday_comparison IS NOT NULL 

    GROUP BY `Product Category`, holiday_comparison

),

ProductTrends AS (

    SELECT HolidayName
        , ProductCategory

        , SUM(
            CASE 
                WHEN WeekPosition = 1 THEN Total
            END
          ) AS Prior_Week_Sales

        , SUM(
            CASE 
                WHEN WeekPosition = 2 THEN Total
            END
          ) AS Holiday_Week_Sales

        , SUM(
            CASE 
                WHEN WeekPosition = 3 THEN Total
            END
          ) AS After_Week_Sales

    FROM HolidayProductTrends

    GROUP BY HolidayName, ProductCategory

)

SELECT HolidayName
    , ProductCategory
    , CONCAT('$', FORMAT(Prior_Week_Sales, 2)) AS `Prior Week Sales`
    , CONCAT('$', FORMAT(Holiday_Week_Sales, 2)) AS `Holiday Week Sales`
    , CONCAT('$', FORMAT(After_Week_Sales, 2)) AS `After Week Sales`

FROM ProductTrends 

ORDER BY 
    CASE 
        WHEN HolidayName = 'Christmas'    THEN 1
        WHEN HolidayName = 'Valentines'   THEN 2
        WHEN HolidayName = 'Easter'       THEN 3
        WHEN HolidayName = 'Mothers Day'  THEN 4
        WHEN HolidayName = 'Fathers Day'  THEN 5
        WHEN HolidayName = 'Womens Day'    THEN 6
        WHEN HolidayName = 'Black Friday' THEN 7
    END,
    ProductCategory;


-- Quantities sold per product around each holiday

WITH HolidayProductTrends AS (

    SELECT holiday_comparison AS HolidayCompare
        , `Product Category` AS ProductCategory
        , SUM(`Quantity`) AS Quantity

        , CASE
            WHEN holiday_comparison LIKE '%Christmas%'     THEN 'Christmas'
            WHEN holiday_comparison LIKE '%Valentines%'   THEN 'Valentines'
            WHEN holiday_comparison LIKE '%Easter%'       THEN 'Easter'
            WHEN holiday_comparison LIKE '%Mothers Day%'  THEN 'Mothers Day'
            WHEN holiday_comparison LIKE '%Fathers Day%'  THEN 'Fathers Day'
            WHEN holiday_comparison LIKE '%Womens Day%'   THEN 'Womens Day'
            WHEN holiday_comparison LIKE '%Black Friday%' THEN 'Black Friday'
          END AS HolidayName

        , CASE
            WHEN holiday_comparison LIKE 'Prior%'      THEN 1
            WHEN holiday_comparison LIKE 'Week after%' THEN 3
            ELSE 2
          END AS WeekPosition

    FROM retail_sales_3

    WHERE holiday_comparison IS NOT NULL 

    GROUP BY `Product Category`, holiday_comparison

),

ProductTrends AS (

    SELECT HolidayName
        , ProductCategory

        , SUM(
            CASE 
                WHEN WeekPosition = 1 THEN Quantity
            END
          ) AS Prior_Week_Amount_Sold

        , SUM(
            CASE 
                WHEN WeekPosition = 2 THEN Quantity
            END
          ) AS Holiday_Week_Amount_Sold

        , SUM(
            CASE 
                WHEN WeekPosition = 3 THEN Quantity
            END
          ) AS After_Week_Amount_Sold

    FROM HolidayProductTrends

    GROUP BY HolidayName, ProductCategory

)

SELECT HolidayName
    , ProductCategory
    , Prior_Week_Amount_Sold AS `Prior Week Quantity`
    , Holiday_Week_Amount_Sold AS `Holiday Week Quantity`
    , After_Week_Amount_Sold AS `After Week Quantity`

FROM ProductTrends 

ORDER BY 
    CASE 
        WHEN HolidayName = 'Christmas'    THEN 1
        WHEN HolidayName = 'Valentines'   THEN 2
        WHEN HolidayName = 'Easter'       THEN 3
        WHEN HolidayName = 'Mothers Day'  THEN 4
        WHEN HolidayName = 'Fathers Day'  THEN 5
        WHEN HolidayName = 'Womens Day'    THEN 6
        WHEN HolidayName = 'Black Friday' THEN 7
    END,
    ProductCategory;