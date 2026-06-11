# Common Table Expressions

## What Is a CTE?

A Common Table Expression, or CTE, is a temporary named result set that exists only while a query is running.

CTEs make complex SQL easier to read because they allow you to break a query into smaller logical steps.

A CTE starts with the `WITH` keyword.

Example:

```sql
WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(units) AS total_units
    FROM orders
    GROUP BY
        customer_id
)

SELECT
    customer_id,
    total_units
FROM customer_spending;
```

In this example, `customer_spending` is the CTE.

It calculates total units by customer first, then the final query selects from that result.

---

# Why Use CTEs?

CTEs are useful when a query has multiple steps.

They help make SQL:

* Easier to read
* Easier to debug
* Easier to explain
* Easier to reuse
* More professional in a portfolio project

Instead of writing one long complicated query, a CTE lets you write the logic step by step.

---

# Basic CTE Structure

```sql
WITH cte_name AS (
    SELECT
        column_1,
        column_2
    FROM table_name
)

SELECT
    *
FROM cte_name;
```

The first query inside the CTE creates an intermediate result.

The final query uses that intermediate result.

---

# Example: Total Spending Per Customer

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
)

SELECT
    customer_id,
    total_amount_spent
FROM customer_spending
ORDER BY
    total_amount_spent DESC;
```

## What This Does

The CTE first calculates each customer's total spending.

Then the final query returns the result and sorts customers from highest spending to lowest spending.

This is easier to read than putting everything into one nested query.

---

# Multiple CTEs

A query can use more than one CTE.

This is helpful when the logic has several stages.

Example:

```sql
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
    total_order_value
FROM large_orders
ORDER BY
    total_order_value DESC;
```

## What This Does

The first CTE, `order_totals`, calculates the total value of each order.

The second CTE, `large_orders`, filters for orders over $200.

The final query returns the large orders.

This structure makes the business logic very clear:

```text
Calculate order totals → filter large orders → return report
```

---

# Why CTEs Are Better Than One Long Query

Without CTEs, complex queries can become hard to understand.

For example, if a query needs to:

1. Calculate customer spending
2. Rank customers
3. Filter for the top group
4. Return the final report

A CTE lets each step have its own name.

Example:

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

This reads like a process:

```text
Calculate spending → rank customers → return top 1%
```

That is much easier to explain in a portfolio project.

---

# CTEs With Window Functions

CTEs are especially useful when filtering results created by window functions.

Example:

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

## Why This Needs a CTE

In PostgreSQL, you usually cannot filter directly on a window function alias in the same query level.

This would not work:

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

The CTE solves this problem by creating the rank first, then filtering in the outer query.

---

# CTEs vs. Subqueries

A subquery can often do the same thing as a CTE.

## Subquery Version

```sql
SELECT
    order_id,
    total_order_value
FROM (
    SELECT
        o.order_id,
        SUM(o.units * p.unit_price) AS total_order_value
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        o.order_id
) AS order_totals
WHERE total_order_value > 200;
```

## CTE Version

```sql
WITH order_totals AS (
    SELECT
        o.order_id,
        SUM(o.units * p.unit_price) AS total_order_value
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        o.order_id
)

SELECT
    order_id,
    total_order_value
FROM order_totals
WHERE total_order_value > 200;
```

Both versions work.

The CTE version is usually easier to read, especially when the query becomes longer.

---

# When to Use CTEs

Use CTEs when:

* The query has multiple steps
* You need to calculate something before filtering
* You need to rank rows before selecting a specific rank
* You need to aggregate data before using it again
* You want your SQL to be easier to explain
* You want the query to look cleaner in a portfolio

---

# When Not to Use CTEs

Do not use CTEs just to make a simple query longer.

This query does not need a CTE:

```sql
SELECT
    product_id,
    product_name,
    unit_price
FROM products
ORDER BY
    unit_price DESC;
```

A CTE should make the query clearer, not more complicated.

---

# CTE Best Practices

## 1. Use Clear CTE Names

Good CTE names explain what the step does.

Good:

```text
customer_spending
order_totals
ranked_products
monthly_sales
```

Less clear:

```text
cte1
temp
x
data
```

A strong CTE name makes the query easier to understand before reading the details.

---

## 2. Keep Each CTE Focused

Each CTE should do one main thing.

Good structure:

```text
CTE 1: calculate totals
CTE 2: rank records
Final query: filter and display results
```

This makes the query easier to debug and explain.

---

## 3. Use CTEs to Show Business Logic

Good SQL should show the logic behind the analysis.

Example:

```sql
WITH customer_spending AS (...),
ranked_customers AS (...)
```

This makes it clear that the query first calculates spending, then ranks customers.

---

## 4. Avoid Unnecessary CTEs

If the query is already simple, do not force a CTE.

A CTE is useful when it improves readability.

---

## 5. Use CTEs Before Filtering Window Functions

This is one of the most useful CTE patterns.

Example:

```sql
WITH ranked_rows AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY group_column
            ORDER BY date_column DESC
        ) AS row_rank
    FROM table_name
)

SELECT
    *
FROM ranked_rows
WHERE row_rank = 1;
```

This pattern can be used to find:

* The first transaction
* The latest record
* The highest grade
* The second most popular product
* Duplicate records to remove

---

# Project Examples

CTEs are used in these case studies:

| Case Study                               | Purpose of CTE                                    |
| ---------------------------------------- | ------------------------------------------------- |
| 05 Products Cheaper Than Wicked Choccy's | Create a Wicked Choccy's price threshold          |
| 06 Large Orders Over $200                | Calculate and filter order totals                 |
| 09 Second Most Popular Product           | Rank products before filtering                    |
| 10 Customer Order Change Over Time       | Aggregate order units before using `LAG()`        |
| 11 Top 1 Percent Customers               | Calculate spending and rank customers             |
| 12 Customer Spending Brackets            | Calculate customer spending and generate brackets |
| 15 Student Highest Grade                 | Rank grades before filtering                      |
| 16 Department Grade Summary              | Create a standing-grade dataset                   |
| 17 Monthly Sales Moving Average          | Calculate transaction sales and monthly totals    |

---

# Summary

CTEs are one of the best ways to make SQL readable and professional.

They are especially useful when a business question requires multiple steps.

In this project, CTEs help turn complex stakeholder requests into clear, organized SQL logic.

The main idea is:

```text
Break the problem into steps, name each step, then return the final result.
```
