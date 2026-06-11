# Explanation

## Query Purpose

This query returns the second most popular product within each order.

Popularity is measured by the number of units sold.

The query first ranks products inside each order, then filters the result to keep only products with a popularity rank of `2`.

---

# Step-by-Step Logic

## 1. Create a CTE for ranked products

```sql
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
```

The CTE creates a temporary result set called `ranked_products`.

This makes the query easier to read because the ranking logic is separated from the filtering logic.

The CTE returns each product transaction with a popularity rank inside its order.

---

## 2. Rank products within each order

```sql
DENSE_RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

This window function ranks products by units sold.

`PARTITION BY order_id` restarts the ranking for every order.

`ORDER BY units DESC` gives the highest-unit product rank `1`.

The next highest-unit product receives rank `2`.

---

## 3. Filter for the second most popular product

```sql
WHERE popularity_rank = 2
```

After the ranking is created, the outer query keeps only rows where the product rank is `2`.

This returns the second most popular product or products in each order.

---

## 4. Sort the final output

```sql
ORDER BY
    order_id,
    units DESC,
    product_id;
```

The final result is sorted by order.

Within each order, results are sorted by units and product ID to keep the output clean and consistent.

---

# Final Output

The query returns:

| Column            | Meaning                                  |
| ----------------- | ---------------------------------------- |
| `order_id`        | Order identifier                         |
| `product_id`      | Product ranked second within the order   |
| `transaction_id`  | Transaction identifier                   |
| `units`           | Number of units sold                     |
| `popularity_rank` | Product popularity rank within the order |

---

# How Ties Are Handled

This query uses `DENSE_RANK()`.

That means ties receive the same rank.

Example:

| Product   | Units | Popularity Rank |
| --------- | ----: | --------------: |
| Product A |    10 |               1 |
| Product B |     8 |               2 |
| Product C |     8 |               2 |
| Product D |     5 |               3 |

In this case, both Product B and Product C are returned because they are both tied for second most popular.

This is usually the best choice for business reporting because it does not arbitrarily choose one product over another when the units are equal.

---

# Why This Is a Good Analytics Query

This query is useful because it turns a ranking problem into a targeted business report.

The sales team does not need the full ranking list. They only need the products ranked second so they can evaluate bundle opportunities.

This type of query can support:

* Product bundling analysis
* Cross-sell planning
* Basket analysis
* Product pairing strategy
* Sales campaign development

---

# Why Use a CTE?

SQL does not usually allow filtering directly on a window function alias in the same query level.

For example, this would not work in PostgreSQL:

```sql
SELECT
    order_id,
    product_id,
    units,
    DENSE_RANK() OVER (
        PARTITION BY order_id
        ORDER BY units DESC
    ) AS popularity_rank
FROM orders
WHERE popularity_rank = 2;
```

The reason is that the `WHERE` clause is processed before the `SELECT` alias is available.

Using a CTE solves this problem by first creating the rank, then filtering on it in the outer query.

---

# Alternative Approach Using a Subquery

The same logic can be written using a subquery instead of a CTE:

```sql
SELECT
    order_id,
    product_id,
    transaction_id,
    units,
    popularity_rank
FROM (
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
) AS ranked_products
WHERE popularity_rank = 2
ORDER BY
    order_id,
    units DESC,
    product_id;
```

This version works, but the CTE version is easier to read and better for a portfolio project.
