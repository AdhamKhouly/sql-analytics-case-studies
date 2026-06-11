```sql id="qqy8ha"
/*
    Case Study 06: Large Orders Over $200

    Business Question:
    Which orders have a total value greater than $200, and how many
    orders meet that condition?

    Goal:
    Calculate the total value of each order, filter for orders over $200,
    and include the total count of qualifying orders in the same result.

    SQL Concepts:
    - JOIN
    - CTE
    - SUM()
    - GROUP BY
    - COUNT() OVER ()
    - Aggregation filtering
*/

WITH order_totals AS (
    SELECT
        o.order_id,
        SUM(o.units * p.unit_price) AS total_order_value
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        o.order_id
),

large_orders AS (
    SELECT
        order_id,
        total_order_value
    FROM order_totals
    WHERE total_order_value > 200
)

SELECT
    order_id,
    ROUND(total_order_value, 2) AS total_order_value,
    COUNT(*) OVER () AS number_of_orders_over_200
FROM large_orders
ORDER BY
    total_order_value DESC,
    order_id;
```
