# Joins

## What Are Joins?

Joins are used to combine rows from two or more tables based on related columns.

In this project, joins are mainly used to connect transaction data with reference data.

For example, the `orders` table contains `product_id`, but it does not contain product names or prices. To calculate sales, the query needs to join `orders` with `products`.

```sql
SELECT
    o.order_id,
    o.customer_id,
    p.product_name,
    p.unit_price,
    o.units,
    o.units * p.unit_price AS total_sales
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id;
```

---

# Main Join Types Used

## `INNER JOIN`

An `INNER JOIN` returns only rows where there is a match in both tables.

Example:

```sql
SELECT
    o.order_id,
    p.product_name,
    o.units,
    p.unit_price
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id;
```

This returns only orders that have a matching product record.

## When to Use

Use `INNER JOIN` when the analysis only needs records that exist in both tables.

Example use cases:

* Calculating sales from orders and products
* Adding product names to order records
* Joining students to their grade records

---

## `LEFT JOIN`

A `LEFT JOIN` returns all rows from the left table and matching rows from the right table.

If there is no match, the right-side columns return `NULL`.

Example:

```sql
SELECT
    p.product_id,
    p.product_name,
    o.order_id
FROM products AS p
LEFT JOIN orders AS o
    ON p.product_id = o.product_id;
```

This keeps all products, even products that have never been ordered.

## When to Use

Use `LEFT JOIN` when the analysis needs to keep all rows from the main table.

Example use cases:

* Finding products with no orders
* Keeping all students even if some do not have grades
* Checking for missing related records

---

## `FULL JOIN`

A `FULL JOIN` returns all rows from both tables.

If a row does not match, the missing side returns `NULL`.

Example:

```sql
SELECT DISTINCT
    p.product_id AS product_id_in_products,
    p.product_name,
    o.product_id AS product_id_in_orders
FROM products AS p
FULL JOIN orders AS o
    ON p.product_id = o.product_id
WHERE p.product_id IS NULL
   OR o.product_id IS NULL;
```

This is useful for finding mismatches between two related tables.

## When to Use

Use `FULL JOIN` when checking for records that exist in one table but not the other.

Example use cases:

* Data quality checks
* Table reconciliation
* Finding missing products between `orders` and `products`

---

## Self Join

A self join joins a table to itself.

This is useful when comparing rows within the same table.

Example:

```sql
SELECT
    p1.product_name AS product_1_name,
    p2.product_name AS product_2_name,
    p1.unit_price AS product_1_price,
    p2.unit_price AS product_2_price,
    ABS(p1.unit_price - p2.unit_price) AS price_difference
FROM products AS p1
INNER JOIN products AS p2
    ON p1.product_id < p2.product_id
WHERE ABS(p1.unit_price - p2.unit_price) <= 0.25;
```

This compares each product with every other product to find similar prices.

## Why Use `p1.product_id < p2.product_id`?

This condition prevents:

* A product from being compared with itself
* Duplicate reversed pairs

Without this condition, the result could include both:

```text
Chocolate Bar | Gummy Bears
Gummy Bears  | Chocolate Bar
```

The condition keeps only one version of each pair.

---

## `CROSS JOIN`

A `CROSS JOIN` creates every possible combination of rows from two tables.

Example:

```sql
SELECT
    p1.product_name AS product_1_name,
    p2.product_name AS product_2_name
FROM products AS p1
CROSS JOIN products AS p2;
```

This can create a large result set, so it should be used carefully.

## When to Use

Use `CROSS JOIN` when every row from one table needs to be paired with every row from another table.

Example use cases:

* Pairwise comparisons
* Attaching a single summary value to every row
* Creating combinations

---

# Join Best Practices

## 1. Always Use Aliases

Aliases make queries easier to read.

```sql
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id
```

## 2. Be Clear About the Join Key

The join key should represent the relationship between the tables.

Example:

```sql
orders.product_id = products.product_id
```

## 3. Use `LEFT JOIN` for Missing Data Checks

Example:

```sql
SELECT
    p.product_id,
    p.product_name
FROM products AS p
LEFT JOIN orders AS o
    ON p.product_id = o.product_id
WHERE o.product_id IS NULL;
```

## 4. Use `FULL JOIN` for Two-Way Reconciliation

Example:

```sql
SELECT
    p.product_id AS product_id_in_products,
    o.product_id AS product_id_in_orders
FROM products AS p
FULL JOIN orders AS o
    ON p.product_id = o.product_id
WHERE p.product_id IS NULL
   OR o.product_id IS NULL;
```

## 5. Watch Out for Duplicate Rows

If the joined table has multiple matching records, the output may contain repeated rows.

For example, if one product appears in many orders, joining `products` to `orders` can return that product multiple times.

Use aggregation or `DISTINCT` when needed.

---

# Common Join Mistakes

## Mistake 1: Forgetting the Join Condition

Bad:

```sql
SELECT
    *
FROM orders AS o
INNER JOIN products AS p;
```

This can create an incorrect result or fail depending on the SQL system.

Good:

```sql
SELECT
    *
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id;
```

---

## Mistake 2: Using `INNER JOIN` When You Need Missing Records

If you want to find products with no orders, this will not work:

```sql
SELECT
    p.product_id,
    p.product_name
FROM products AS p
INNER JOIN orders AS o
    ON p.product_id = o.product_id;
```

An `INNER JOIN` only returns matches.

Use a `LEFT JOIN` instead:

```sql
SELECT
    p.product_id,
    p.product_name
FROM products AS p
LEFT JOIN orders AS o
    ON p.product_id = o.product_id
WHERE o.product_id IS NULL;
```

---

## Mistake 3: Creating Duplicate Pair Comparisons

In self joins, avoid comparing a row to itself or returning reversed duplicates.

Bad:

```sql
SELECT
    p1.product_name,
    p2.product_name
FROM products AS p1
JOIN products AS p2
    ON p1.product_id <> p2.product_id;
```

Better:

```sql
SELECT
    p1.product_name,
    p2.product_name
FROM products AS p1
JOIN products AS p2
    ON p1.product_id < p2.product_id;
```

---

# Project Examples

Joins are used in these case studies:

| Case Study                       | Join Type    | Purpose                                                 |
| -------------------------------- | ------------ | ------------------------------------------------------- |
| 01 Data Quality Missing Products | `FULL JOIN`  | Find products that exist in one table but not the other |
| 02 Similar Product Prices        | Self join    | Compare products against other products                 |
| 06 Large Orders Over $200        | `INNER JOIN` | Calculate order value using product prices              |
| 11 Top 1 Percent Customers       | `INNER JOIN` | Calculate customer spending                             |
| 15 Student Highest Grade         | `INNER JOIN` | Add student names to grade records                      |
| 16 Department Grade Summary      | `LEFT JOIN`  | Keep students while summarizing grade data              |
| 17 Monthly Sales Moving Average  | `INNER JOIN` | Calculate monthly sales using prices                    |

---

# Summary

Joins are one of the most important SQL concepts in this project.

They allow separate tables to work together so business questions can be answered accurately.

The key is choosing the correct join type:

| Join Type    | Best Used For                                   |
| ------------ | ----------------------------------------------- |
| `INNER JOIN` | Matching records only                           |
| `LEFT JOIN`  | Keep all records from the left table            |
| `FULL JOIN`  | Find mismatches between two tables              |
| `SELF JOIN`  | Compare rows within the same table              |
| `CROSS JOIN` | Create combinations or attach one-row summaries |
