```sql id="wbd2ku"
/*
    Case Study 12: Customer Spending Brackets

    Business Question:
    How many customers fall into each $10 spending range?

    Goal:
    Calculate total spending per customer, generate dynamic $10 brackets,
    and count the number of customers in each bracket.

    SQL Concepts:
    - Recursive CTE
    - JOIN
    - SUM()
    - COUNT()
    - GROUP BY
    - Range bucketing
    - Customer segmentation
*/

WITH RECURSIVE customer_spending AS (
    SELECT
        o.customer_id,
        SUM(o.units * p.unit_price) AS total_amount_spent
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        o.customer_id
),

spending_brackets AS (
    SELECT
        0::numeric AS range_start,
        10::numeric AS range_end

    UNION ALL

    SELECT
        range_end AS range_start,
        range_end + 10 AS range_end
    FROM spending_brackets
    WHERE range_end < (
        SELECT CEIL(MAX(total_amount_spent) / 10) * 10
        FROM customer_spending
    )
)

SELECT
    CONCAT('$', range_start, ' - $', range_end) AS spending_range,
    range_start,
    range_end,
    COUNT(cs.customer_id) AS customer_count
FROM spending_brackets AS sb
LEFT JOIN customer_spending AS cs
    ON cs.total_amount_spent >= sb.range_start
   AND cs.total_amount_spent < sb.range_end
GROUP BY
    sb.range_start,
    sb.range_end
ORDER BY
    sb.range_start;
```
