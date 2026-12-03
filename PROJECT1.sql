-- Q: sale increase per category during the upooming week of a holiday , what demographics spend the most on, 
-- what products generate the most revenue, what items are most sold during what times

-- dataset was cleaned prior analysis
-- original dataset
SELECT * 
FROM retail_sales_dataset;


-- safe duplicate
CREATE TABLE retail_sales_d2 LIKE retail_sales_dataset;

INSERT INTO retail_sales_d2 
SELECT * 
FROM retail_sales_dataset;


-- Workable view 
CREATE VIEW retail_sales_3 AS 

SELECT *
    , CASE 
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age BETWEEN 55 AND 64 THEN '56-64'
        ELSE '65+'
      END AS `Age Group`

    , CASE
        -- Christmas 2023
        WHEN `Date` BETWEEN '2023-12-18' AND '2023-12-25' 
            THEN 'Christmas 2023'

        WHEN `Date` BETWEEN DATE_SUB('2023-12-18', INTERVAL 7 DAY)
                        AND DATE_SUB('2023-12-25', INTERVAL 7 DAY)
            THEN 'Prior week Christmas 2023'

        WHEN `Date` BETWEEN DATE_ADD('2023-12-18', INTERVAL 8 DAY)
                        AND DATE_ADD('2023-12-25', INTERVAL 7 DAY)
            THEN 'Week After Christmas 2023'


        -- Valentines 2023
        WHEN `Date` BETWEEN '2023-01-28' AND '2023-02-04'
            THEN 'Valentines 2023'

        WHEN `Date` BETWEEN DATE_SUB('2023-01-28', INTERVAL 7 DAY)
                        AND DATE_SUB('2023-02-04', INTERVAL 7 DAY)
            THEN 'Prior week Valentines 2023'

        WHEN `Date` BETWEEN DATE_ADD('2023-01-28', INTERVAL 8 DAY)
                        AND DATE_ADD('2023-02-04', INTERVAL 7 DAY)
            THEN 'Week After Valentines 2023'


        -- Easter 2023
        WHEN `Date` BETWEEN '2023-04-02' AND '2023-04-09'
            THEN 'Easter 2023'

        WHEN `Date` BETWEEN DATE_SUB('2023-04-02', INTERVAL 7 DAY)
                        AND DATE_SUB('2023-04-09', INTERVAL 7 DAY)
            THEN 'Prior week Easter 2023'

        WHEN `Date` BETWEEN DATE_ADD('2023-04-02', INTERVAL 8 DAY)
                        AND DATE_ADD('2023-04-09', INTERVAL 7 DAY)
            THEN 'Week After Easter 2023'


        -- Black Friday 2023
        WHEN `Date` BETWEEN '2023-11-17' AND '2023-11-24'
            THEN 'Black Friday 2023'

        WHEN `Date` BETWEEN DATE_SUB('2023-11-17', INTERVAL 7 DAY)
                        AND DATE_SUB('2023-11-24', INTERVAL 7 DAY)
            THEN 'Prior week Black Friday 2023'

        WHEN `Date` BETWEEN DATE_ADD('2023-11-17', INTERVAL 8 DAY)
                        AND DATE_ADD('2023-11-24', INTERVAL 7 DAY)
            THEN 'Week After Black Friday 2023'


        -- Mothers Day 2023
        WHEN `Date` BETWEEN '2023-05-07' AND '2023-05-14'
            THEN 'Mothers Day 2023'

        WHEN `Date` BETWEEN DATE_SUB('2023-05-07', INTERVAL 7 DAY)
                        AND DATE_SUB('2023-05-14', INTERVAL 7 DAY)
            THEN 'Prior week Mothers Day 2023'

        WHEN `Date` BETWEEN DATE_ADD('2023-05-07', INTERVAL 8 DAY)
                        AND DATE_ADD('2023-05-14', INTERVAL 7 DAY)
            THEN 'Week After Mothers Day 2023'


        -- Fathers Day 2023
        WHEN `Date` BETWEEN '2023-06-11' AND '2023-06-18'
            THEN 'Fathers Day 2023'

        WHEN `Date` BETWEEN DATE_SUB('2023-06-11', INTERVAL 7 DAY)
                        AND DATE_SUB('2023-06-18', INTERVAL 7 DAY)
            THEN 'Prior week Fathers Day 2023'

        WHEN `Date` BETWEEN DATE_ADD('2023-06-11', INTERVAL 8 DAY)
                        AND DATE_ADD('2023-06-18', INTERVAL 7 DAY)
            THEN 'Week After Fathers Day 2023'


        -- Womens Day 2023
        WHEN `Date` BETWEEN '2023-08-02' AND '2023-08-09'
            THEN 'Womens Day 2023'

        WHEN `Date` BETWEEN DATE_SUB('2023-08-02', INTERVAL 7 DAY)
                        AND DATE_SUB('2023-08-09', INTERVAL 7 DAY)
            THEN 'Prior week Womens Day 2023'

        WHEN `Date` BETWEEN DATE_ADD('2023-08-02', INTERVAL 8 DAY)
                        AND DATE_ADD('2023-08-09', INTERVAL 7 DAY)
            THEN 'Week After Womens Day 2023'

      END AS holiday_comparison

FROM retail_sales_d2;


-- use if edit view
DROP VIEW IF EXISTS retail_sales_3;


-- Check if view is validated
SELECT * 
FROM retail_sales_3;


-- Insights 
-- sales between each demographic
-- Which product categories are most popular among different customer demographics?

WITH PopularProductsDemo AS (

    SELECT `Age Group`
        , Gender
        , `Product Category`
        , SUM(`Quantity`) AS `Amount of Product Bought`

    FROM retail_sales_3

    GROUP BY `Age Group`, gender, `Product Category`

    ORDER BY `Gender`, `Age Group`, `Amount of Product Bought` DESC

)

SELECT *
    , CONCAT(
        ROUND(
            `Amount Of Product Bought` * 100 / (
                SUM(`Amount Of Product Bought`) OVER (
                    PARTITION BY `Age Group`, Gender
                )
            ), 2
        ), ' ', '%'
      ) AS `Percentage Of Products Bought`

    , DENSE_RANK() OVER (
        PARTITION BY `Age Group`, Gender
        ORDER BY `Amount of Product Bought` DESC
      ) AS `Product Category Ranking`

FROM PopularProductsDemo;


-- Which customer demographics generate the highest revenue, and how does spending behaviour differ between them?

WITH RevenueGenerated AS (

    SELECT `Age Group`
        , Gender
        , `Product Category`
        , SUM(`Total Amount`) AS Revenue

    FROM retail_sales_3

    GROUP BY `Age Group`, gender, `Product Category`

    ORDER BY `Gender`, `Age Group`, Revenue DESC

)

SELECT `Age Group`
    , Gender
    , `Product Category`
    , CONCAT('$', FORMAT(Revenue, 2)) AS Sales

    , CONCAT(
        ROUND(
            Revenue * 100 / SUM(Revenue) OVER (
                PARTITION BY `Age Group`, Gender
            ), 2
        ), '%'
      ) AS `Percentage Revenue`

    , CONCAT(
        '$', FORMAT(
            SUM(Revenue) OVER (
                PARTITION BY `Age Group`, Gender
            ), 2
        )
      ) AS `Total Revenue Per demographic`

FROM RevenueGenerated

ORDER BY SUM(Revenue) OVER (
        PARTITION BY `Age Group`, Gender
    ) DESC,
    Gender,
    `Age Group`,
    Revenue DESC;