# Explanation

## Query Purpose

This query ranks products within each order based on the number of units sold.

The product team wants to know which products are most popular inside each order.

A product with the highest number of units in an order receives a popularity rank of `1`.

---

# Step-by-Step Logic

## 1. Select the order transaction details

```sql id="d5q374"
SELECT
    order_id,
    product_id,
    transaction_id,
    units
```

The query starts by selecting the fields needed for the report.

Each row represents a product transaction within an order.

---

## 2. Use `DENSE_RANK()` to rank products

```sql id="kq0f44"
DENSE_RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

This is the main part of the query.

`DENSE_RANK()` assigns a rank to each row based on the sort order.

The product with the highest number of units gets rank `1`.

The product with the next highest number of units gets rank `2`.

---

## 3. Rank products separately within each order

```sql id="nc8b87"
PARTITION BY order_id
```

`PARTITION BY order_id` tells SQL to restart the ranking for each order.

This means every order has its own popularity ranking.

For example:

```text id="pvnym1"
Order 1001:
Rank 1
Rank 2
Rank 3

Order 1002:
Rank 1
Rank 2
```

Without `PARTITION BY order_id`, SQL would rank products across the entire orders table instead of ranking products within each order.

---

## 4. Rank highest units first

```sql id="yl8fhr"
ORDER BY units DESC
```

This tells SQL how to determine popularity.

The products are ranked from highest number of units to lowest number of units.

Because higher units mean higher popularity, the sort order is descending.

---

## 5. Sort the final output

```sql id="c8hz9e"
ORDER BY
    order_id,
    popularity_rank,
    product_id;
```

The final output is sorted by order, then by popularity rank.

This makes it easy to read each order's ranking from most popular to least popular.

The `product_id` is included as a final sort field to make the output stable when two products have the same rank.

---

# Final Output

The query returns:

| Column            | Meaning                                            |
| ----------------- | -------------------------------------------------- |
| `order_id`        | Order identifier                                   |
| `product_id`      | Product purchased                                  |
| `transaction_id`  | Transaction identifier                             |
| `units`           | Number of units purchased                          |
| `popularity_rank` | Product rank within that order based on units sold |

---

# How Ties Are Handled

This solution uses `DENSE_RANK()`.

That means if two products have the same number of units, they receive the same rank.

Example:

| Product   | Units | Popularity Rank |
| --------- | ----: | --------------: |
| Product A |    10 |               1 |
| Product B |    10 |               1 |
| Product C |     8 |               2 |

There is no skipped rank after a tie.

This is usually good for business reporting because products with the same number of units are treated as equally popular.

---

# Why This Is a Good Analytics Query

This query is useful because it uses SQL to create ranking logic inside each order.

In real analytics work, this pattern can support:

* Product popularity reports
* Basket analysis
* Bundle recommendations
* Cross-sell opportunities
* Product performance tracking
* Order-level product ranking

It is also a strong example of using a window function to add analytical meaning without collapsing the data.

---

# Alternative Ranking Functions

## Using `RANK()`

```sql id="6xvyt9"
RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

`RANK()` also gives tied products the same rank, but it skips the next rank after a tie.

Example:

| Product   | Units | Rank |
| --------- | ----: | ---: |
| Product A |    10 |    1 |
| Product B |    10 |    1 |
| Product C |     8 |    3 |

## Using `ROW_NUMBER()`

```sql id="dawq01"
ROW_NUMBER() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

`ROW_NUMBER()` gives every row a unique number, even when products have the same number of units.

Example:

| Product   | Units | Row Number |
| --------- | ----: | ---------: |
| Product A |    10 |          1 |
| Product B |    10 |          2 |
| Product C |     8 |          3 |

For this case, `DENSE_RANK()` is the best choice because it treats products with equal units as equally popular while keeping the ranking sequence clean.
