# Window Functions

## What Are Window Functions?

Window functions perform calculations across a set of related rows while still keeping row-level detail.

Unlike `GROUP BY`, window functions do not collapse rows into one summary row.

This makes them very useful when a report needs both detailed records and group-level calculations.

Example:

```sql
SELECT
    factory,
    product_id,
    product_name,
    COUNT(*) OVER (
        PARTITION BY factory
    ) AS number_of_products_by_factory
FROM products;
```

This query keeps one row per product, but also shows the number of products produced by that product's factory.

---

# Why Window Functions Matter

Window functions are useful when you need to:

* Rank rows within groups
* Add sequence numbers
* Compare a row with a previous row
* Calculate running totals
* Calculate moving averages
* Show group-level totals beside detailed rows
* Analyze trends without losing row-level detail

In this project, window functions are used for customer transaction numbering, product ranking, customer order changes, top customer segmentation, duplicate removal, and monthly sales trends.

---

# Basic Structure

```sql
function_name() OVER (
    PARTITION BY column_name
    ORDER BY column_name
)
```

The `OVER()` clause defines the window.

The window tells SQL which rows should be included in the calculation.

---

# `PARTITION BY`

`PARTITION BY` divides the data into groups.

Example:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date
)
```

This creates a separate row-number sequence for each customer.

Without `PARTITION BY`, the function would run across the entire result set.

## Example Without `PARTITION BY`

```sql
ROW_NUMBER() OVER (
    ORDER BY order_date
) AS transaction_number
```

This creates one global transaction sequence across all customers.

## Example With `PARTITION BY`

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date
) AS transaction_number
```

This restarts the transaction sequence for every customer.

---

# `ORDER BY`

`ORDER BY` controls the sequence of rows inside each window.

Example:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date, transaction_id
)
```

This numbers customer transactions chronologically.

Without `ORDER BY`, the row numbers would not have a clear business meaning.

For ranking, sequencing, and previous-row comparisons, `ORDER BY` is very important.

---

# `ROW_NUMBER()`

`ROW_NUMBER()` assigns a unique number to each row.

Example:

```sql
SELECT
    customer_id,
    order_id,
    order_date,
    transaction_id,
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY order_date, transaction_id
    ) AS transaction_number
FROM orders
ORDER BY
    customer_id,
    transaction_number;
```

This gives every customer transaction a sequence number.

The numbering restarts for each customer because of:

```sql
PARTITION BY customer_id
```

The numbering follows chronological order because of:

```sql
ORDER BY order_date, transaction_id
```

## When to Use `ROW_NUMBER()`

Use `ROW_NUMBER()` when:

* Every row needs a unique sequence number
* You need to identify the first row in each group
* You need to remove duplicates
* Ties should not receive the same number

## Project Examples

`ROW_NUMBER()` is used in:

| Case Study                     | Purpose                                       |
| ------------------------------ | --------------------------------------------- |
| 07 Customer Transaction Number | Number each customer's transactions           |
| 14 Student Duplicate Records   | Keep one student record and remove duplicates |

---

# `DENSE_RANK()`

`DENSE_RANK()` assigns ranks to rows based on a sort order.

Rows with the same value receive the same rank.

Unlike `RANK()`, `DENSE_RANK()` does not skip the next rank after a tie.

Example:

```sql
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
    popularity_rank;
```

This ranks products within each order by units sold.

The product with the highest units gets rank `1`.

## Example Tie Behavior

| Product   | Units | Dense Rank |
| --------- | ----: | ---------: |
| Product A |    10 |          1 |
| Product B |    10 |          1 |
| Product C |     8 |          2 |

Both Product A and Product B receive rank `1` because they are tied.

Product C receives rank `2`.

## When to Use `DENSE_RANK()`

Use `DENSE_RANK()` when:

* Tied values should share the same rank
* The next rank should not be skipped
* You want business-friendly ranking

## Project Examples

`DENSE_RANK()` is used in:

| Case Study                     | Purpose                             |
| ------------------------------ | ----------------------------------- |
| 08 Product Popularity Rank     | Rank products within each order     |
| 09 Second Most Popular Product | Filter products ranked second       |
| 15 Student Highest Grade       | Return each student's highest grade |

---

# `RANK()`

`RANK()` also assigns the same rank to tied rows, but it skips rank numbers after ties.

Example:

```sql
RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

## Example Tie Behavior

| Product   | Units | Rank |
| --------- | ----: | ---: |
| Product A |    10 |    1 |
| Product B |    10 |    1 |
| Product C |     8 |    3 |

Product C receives rank `3` because two products were tied for rank `1`.

## When to Use `RANK()`

Use `RANK()` when the rank should reflect skipped positions after ties.

This is common in competition-style ranking.

For most business reporting in this project, `DENSE_RANK()` is easier to interpret.

---

# `LAG()`

`LAG()` returns a value from a previous row.

Example:

```sql
LAG(order_units) OVER (
    PARTITION BY customer_id
    ORDER BY order_date, order_id
) AS previous_order_units
```

This retrieves the previous order's unit total for the same customer.

It is useful when comparing current values to previous values.

## Project Example

```sql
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
FROM customer_order_history;
```

This query compares each customer's current order with their previous order.

## When to Use `LAG()`

Use `LAG()` when you need to answer questions like:

* How did this order compare to the previous order?
* Did sales increase or decrease from the previous month?
* What changed since the previous transaction?
* What was the previous value for this customer, product, or group?

---

# `NTILE()`

`NTILE(n)` divides ordered rows into `n` groups.

Example:

```sql
NTILE(100) OVER (
    ORDER BY total_amount_spent DESC
) AS spending_percentile_group
```

This divides customers into 100 spending groups.

Because the ordering is descending, the highest-spending customers are placed in group `1`.

## Project Example

```sql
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
    total_amount_spent,
    spending_percentile_group
FROM ranked_customers
WHERE spending_percentile_group = 1;
```

This returns the highest-spending customer group.

## When to Use `NTILE()`

Use `NTILE()` when the business wants bucketed groups such as:

* Top 1%
* Quartiles
* Deciles
* Percentile-style groups
* Customer spending tiers

---

# Window Aggregate Functions

Aggregate functions can also be used as window functions.

These include:

* `COUNT()`
* `SUM()`
* `AVG()`
* `MIN()`
* `MAX()`

The difference is that the window version keeps row-level detail.

---

## `COUNT() OVER`

Example:

```sql
SELECT
    factory,
    product_id,
    product_name,
    COUNT(*) OVER (
        PARTITION BY factory
    ) AS number_of_products_by_factory
FROM products;
```

This counts how many products each factory produces while keeping one row per product.

Project example:

| Case Study             | Purpose                                            |
| ---------------------- | -------------------------------------------------- |
| 04 Products by Factory | Show product-level detail with factory-level count |

---

## `AVG() OVER`

Example:

```sql
SELECT
    product_id,
    product_name,
    unit_price,
    AVG(unit_price) OVER () AS average_unit_price,
    unit_price - AVG(unit_price) OVER () AS price_deviation_from_average
FROM products;
```

This compares each product's price to the overall average price.

Project example:

| Case Study                      | Purpose                               |
| ------------------------------- | ------------------------------------- |
| 03 Price Deviation From Average | Compare product prices to the average |

---

## `SUM() OVER`

Example:

```sql
SUM(monthly_sales) OVER (
    ORDER BY month_number
) AS cumulative_sales
```

This creates a running total.

Project example:

| Case Study                      | Purpose                    |
| ------------------------------- | -------------------------- |
| 17 Monthly Sales Moving Average | Calculate cumulative sales |

---

## `AVG() OVER` With a Moving Window

Example:

```sql
AVG(monthly_sales) OVER (
    ORDER BY month_number
    ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
) AS six_month_moving_average
```

This calculates a six-month moving average.

The window includes:

* The current month
* The previous five months

---

# Window Frames

A window frame controls exactly which rows are included in a window calculation.

Example:

```sql
ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
```

This means:

* Include the current row
* Include the previous five rows

This creates a six-row rolling window.

Window frames are commonly used for:

* Moving averages
* Rolling sums
* Trend analysis
* Time-series reporting

---

# Window Functions vs. `GROUP BY`

## `GROUP BY` Collapses Rows

Example:

```sql
SELECT
    factory,
    COUNT(*) AS number_of_products
FROM products
GROUP BY
    factory;
```

This returns one row per factory.

## Window Functions Keep Row Detail

Example:

```sql
SELECT
    factory,
    product_id,
    product_name,
    COUNT(*) OVER (
        PARTITION BY factory
    ) AS number_of_products_by_factory
FROM products;
```

This returns one row per product and also shows the factory count.

## Main Difference

| Feature                                        | `GROUP BY` | Window Function |
| ---------------------------------------------- | ---------- | --------------- |
| Keeps row-level detail                         | No         | Yes             |
| Returns one row per group                      | Yes        | Not necessarily |
| Good for summary tables                        | Yes        | Sometimes       |
| Good for adding group metrics to detailed rows | No         | Yes             |

---

# Common Window Function Mistakes

## Mistake 1: Forgetting `ORDER BY`

Bad:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
) AS transaction_number
```

This creates numbers, but they do not have a reliable order.

Good:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date, transaction_id
) AS transaction_number
```

This creates a meaningful chronological transaction number.

---

## Mistake 2: Forgetting `PARTITION BY`

Bad:

```sql
DENSE_RANK() OVER (
    ORDER BY units DESC
) AS popularity_rank
```

This ranks products across all orders.

Good:

```sql
DENSE_RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

This ranks products within each order.

---

## Mistake 3: Filtering on a Window Function Alias Too Early

Bad:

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

This does not work in PostgreSQL because `WHERE` is processed before the alias is created.

Good:

```sql
WITH ranked_products AS (
    SELECT
        order_id,
        product_id,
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
    units
FROM ranked_products
WHERE popularity_rank = 2;
```

Use a CTE to create the window function result first, then filter it.

---

# Best Practices

## 1. Use Clear Aliases

Good:

```sql
AS transaction_number
AS popularity_rank
AS previous_order_units
AS cumulative_sales
```

Clear aliases make the output easier to understand.

---

## 2. Choose the Right Ranking Function

| Function       | Tie Behavior                                  | Best Used For                    |
| -------------- | --------------------------------------------- | -------------------------------- |
| `ROW_NUMBER()` | No ties; every row gets a unique number       | Sequencing and duplicate removal |
| `RANK()`       | Ties share rank and skip the next rank        | Competition-style ranking        |
| `DENSE_RANK()` | Ties share rank and do not skip the next rank | Business-friendly ranking        |
| `NTILE()`      | Divides rows into groups                      | Percentile-style buckets         |

---

## 3. Use CTEs for Readability

Window function queries are often easier to understand when split into steps.

Example:

```text
Step 1: Calculate totals
Step 2: Add window function
Step 3: Filter or display results
```

---

## 4. Add Secondary Sort Fields

When two rows have the same date or value, a secondary sort field makes the output stable.

Example:

```sql
ORDER BY order_date, transaction_id
```

or:

```sql
ORDER BY order_date, order_id
```

This prevents unclear ordering when values are tied.

---

# Project Examples

Window functions are used in these case studies:

| Case Study                         | Window Function                       | Purpose                                           |
| ---------------------------------- | ------------------------------------- | ------------------------------------------------- |
| 03 Price Deviation From Average    | `AVG() OVER ()`                       | Compare each product price to the overall average |
| 04 Products by Factory             | `COUNT() OVER (PARTITION BY factory)` | Show factory product count beside each product    |
| 07 Customer Transaction Number     | `ROW_NUMBER()`                        | Number each customer's transactions               |
| 08 Product Popularity Rank         | `DENSE_RANK()`                        | Rank products within each order                   |
| 09 Second Most Popular Product     | `DENSE_RANK()`                        | Return products ranked second                     |
| 10 Customer Order Change Over Time | `LAG()`                               | Compare each order to the previous order          |
| 11 Top 1 Percent Customers         | `NTILE(100)`                          | Segment customers into spending groups            |
| 14 Student Duplicate Records       | `ROW_NUMBER()`                        | Remove duplicate student records                  |
| 15 Student Highest Grade           | `DENSE_RANK()`                        | Return each student's highest grade               |
| 17 Monthly Sales Moving Average    | `SUM() OVER`, `AVG() OVER`            | Calculate cumulative sales and moving average     |

---

# Summary

Window functions are one of the most powerful SQL tools for analytics.

They allow you to calculate rankings, running totals, moving averages, previous values, group counts, and sequence numbers while keeping the original row-level detail.

The main idea is:

```text
Use window functions when you need group-level insight without losing row-level records.
```
