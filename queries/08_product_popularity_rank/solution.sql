```sql id="k477ek"
/*
    Case Study 08: Product Popularity Rank

    Business Question:
    Which products are most popular within each order?

    Goal:
    Rank products within each order based on units sold.
    The product with the highest number of units in an order receives rank 1.

    SQL Concepts:
    - DENSE_RANK()
    - Window function
    - PARTITION BY
    - ORDER BY
    - Ranking within groups
*/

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
ORDER BY
    order_id,
    popularity_rank,
    product_id;
```
