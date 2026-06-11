```sql
/*
    Case Study 09: Second Most Popular Product

    Business Question:
    Which product is the second most popular within each order?

    Goal:
    Rank products within each order by units sold, then return only
    products with a popularity rank of 2.

    SQL Concepts:
    - CTE
    - DENSE_RANK()
    - Window function
    - PARTITION BY
    - ORDER BY
    - Filtering ranked results
*/

WITH ranked_products AS (
    SELECT
        order_id,
        product_id,
        transaction_id,
        units,
        DENSE_RANK() OVER (
            PARTITION BY order_id
            ORDER BY units DESC
        ) AS popularity_rank
    FROM orders
)

SELECT
    order_id,
    product_id,
    transaction_id,
    units,
    popularity_rank
FROM ranked_products
WHERE popularity_rank = 2
ORDER BY
    order_id,
    units DESC,
    product_id;
```
