```sql
/*
    Case Study 17: Monthly Sales Moving Average

    Business Question:
    What are monthly sales, cumulative sales, and the six-month moving
    average of sales?

    Goal:
    Calculate monthly sales totals, then use window functions to calculate
    cumulative sales and a six-month moving average.

    SQL Concepts:
    - JOIN
    - CTE
    - EXTRACT()
    - TO_CHAR()
    - SUM()
    - AVG()
    - Window functions
    - Rolling window frame
*/

WITH transaction_sales AS (
    SELECT
        EXTRACT(MONTH FROM o.order_date) AS month_number,
        TO_CHAR(o.order_date, 'FMMonth') AS month_name,
        o.units * p.unit_price AS transaction_sales
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
),

monthly_sales AS (
    SELECT
        month_number,
        month_name,
        SUM(transaction_sales) AS monthly_sales
    FROM transaction_sales
    GROUP BY
        month_number,
        month_name
)

SELECT
    month_number,
    month_name,
    ROUND(monthly_sales, 2) AS monthly_sales,
    ROUND(
        SUM(monthly_sales) OVER (
            ORDER BY month_number
        ),
        2
    ) AS cumulative_sales,
    ROUND(
        AVG(monthly_sales) OVER (
            ORDER BY month_number
            ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS six_month_moving_average
FROM monthly_sales
ORDER BY
    month_number;
```
