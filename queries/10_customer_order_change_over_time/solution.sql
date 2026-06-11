```sql id="m2oxfd"
/*
    Case Study 10: Customer Order Change Over Time

    Business Question:
    How have customer order quantities changed from one order to the next?

    Goal:
    Summarize units at the order level, then compare each customer's
    current order units with their previous order units.

    SQL Concepts:
    - CTE
    - SUM()
    - GROUP BY
    - LAG()
    - Window function
    - PARTITION BY
    - ORDER BY
*/

WITH order_units AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        SUM(units) AS order_units
    FROM orders
    GROUP BY
        customer_id,
        order_id,
        order_date
),

customer_order_history AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        order_units,
        LAG(order_units) OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
        ) AS previous_order_units
    FROM order_units
)

SELECT
    customer_id,
    order_id,
    order_date,
    order_units,
    previous_order_units,
    order_units - previous_order_units AS change_in_units
FROM customer_order_history
ORDER BY
    customer_id,
    order_date,
    order_id;
```
