```sql id="m048de"
/*
    Case Study 11: Top 1 Percent Customers

    Business Question:
    Which customers are in the top 1% based on total spending?

    Goal:
    Calculate total spending per customer, divide customers into
    100 spending groups, and return the highest-spending group.

    SQL Concepts:
    - JOIN
    - CTE
    - SUM()
    - GROUP BY
    - NTILE()
    - Window function
    - Customer segmentation
*/

WITH customer_spending AS (
    SELECT
        o.customer_id,
        SUM(o.units * p.unit_price) AS total_amount_spent
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        o.customer_id
),

ranked_customers AS (
    SELECT
        customer_id,
        total_amount_spent,
        NTILE(100) OVER (
            ORDER BY total_amount_spent DESC
        ) AS spending_percentile_group
    FROM customer_spending
)

SELECT
    customer_id,
    ROUND(total_amount_spent, 2) AS total_amount_spent,
    spending_percentile_group
FROM ranked_customers
WHERE spending_percentile_group = 1
ORDER BY
    total_amount_spent DESC,
    customer_id;
```
