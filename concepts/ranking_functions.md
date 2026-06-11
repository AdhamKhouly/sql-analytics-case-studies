# Ranking Functions

## What Are Ranking Functions?

Ranking functions are window functions that assign a position, sequence, or group number to rows based on a defined order.

They are useful when the business wants to identify records such as:

* The first transaction for each customer
* The most popular product in each order
* The second most popular product in each order
* The highest grade for each student
* Duplicate records to keep or remove
* The top 1% of customers by spending

Ranking functions are especially powerful because they allow you to rank records within groups while still keeping row-level detail.

---

# Basic Structure

Ranking functions usually follow this structure:

```sql
RANKING_FUNCTION() OVER (
    PARTITION BY group_column
    ORDER BY sort_column
)
```

Example:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date, transaction_id
) AS transaction_number
```

This creates a transaction number for each customer.

The numbering restarts for every customer because of:

```sql
PARTITION BY customer_id
```

The numbering follows chronological order because of:

```sql
ORDER BY order_date, transaction_id
```

---

# Main Ranking Functions

This project uses or discusses:

* `ROW_NUMBER()`
* `RANK()`
* `DENSE_RANK()`
* `NTILE()`

Each function handles ordering and ties differently.

---

# `ROW_NUMBER()`

`ROW_NUMBER()` gives every row a unique number.

It does not allow ties. Even if two rows have the same value, each row still receives a different number.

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

This numbers each customer's transactions in chronological order.

## Example Result

| customer_id | order_date | transaction_id | transaction_number |
| ----------- | ---------- | -------------- | -----------------: |
| C001        | 2024-01-15 | T001           |                  1 |
| C001        | 2024-04-20 | T005           |                  2 |
| C002        | 2024-02-10 | T003           |                  1 |
| C002        | 2024-06-01 | T007           |                  2 |

Each customer's transaction number starts at `1`.

## When to Use `ROW_NUMBER()`

Use `ROW_NUMBER()` when:

* Every row should receive a unique number
* You need to identify the first row in each group
* You need to remove duplicate records
* Ties should not share the same rank
* You need deterministic row selection

## Project Examples

| Case Study                     | Purpose                                           |
| ------------------------------ | ------------------------------------------------- |
| 07 Customer Transaction Number | Number each customer's transactions               |
| 14 Student Duplicate Records   | Keep one student record and remove duplicate rows |

---

# `RANK()`

`RANK()` gives tied rows the same rank, but skips the next rank after a tie.

Example:

```sql
RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

## Example Result

| product_id | units | rank |
| ---------- | ----: | ---: |
| P001       |    10 |    1 |
| P002       |    10 |    1 |
| P003       |     8 |    3 |
| P004       |     5 |    4 |

Because two products are tied for rank `1`, the next product receives rank `3`.

Rank `2` is skipped.

## When to Use `RANK()`

Use `RANK()` when:

* Tied values should share the same rank
* The next rank should reflect skipped positions
* You want competition-style ranking

This is common in contest-style rankings, where two people tied for first means the next person is third.

---

# `DENSE_RANK()`

`DENSE_RANK()` gives tied rows the same rank, but it does not skip the next rank.

Example:

```sql
DENSE_RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

## Example Result

| product_id | units | dense_rank |
| ---------- | ----: | ---------: |
| P001       |    10 |          1 |
| P002       |    10 |          1 |
| P003       |     8 |          2 |
| P004       |     5 |          3 |

Because two products are tied for rank `1`, they both receive rank `1`.

The next product receives rank `2`.

No rank is skipped.

## When to Use `DENSE_RANK()`

Use `DENSE_RANK()` when:

* Tied values should share the same rank
* The next rank should not be skipped
* You want business-friendly ranking
* Multiple records can fairly qualify for the same position

For most business reporting in this project, `DENSE_RANK()` is a strong choice because it handles ties clearly.

## Project Examples

| Case Study                     | Purpose                             |
| ------------------------------ | ----------------------------------- |
| 08 Product Popularity Rank     | Rank products within each order     |
| 09 Second Most Popular Product | Return products ranked second       |
| 15 Student Highest Grade       | Return each student's highest grade |

---

# `NTILE()`

`NTILE(n)` divides ordered rows into `n` groups.

It is useful for creating percentile-style buckets.

Example:

```sql
NTILE(100) OVER (
    ORDER BY total_amount_spent DESC
) AS spending_percentile_group
```

This divides customers into 100 groups based on total spending.

Because the ordering is descending, the highest-spending customers are placed in group `1`.

## Example Use Case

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
WHERE spending_percentile_group = 1
ORDER BY
    total_amount_spent DESC;
```

This returns customers in the highest spending group.

## When to Use `NTILE()`

Use `NTILE()` when the business wants grouped ranking such as:

* Top 1%
* Quartiles
* Deciles
* Percentile-style segments
* Customer spending tiers

## Important Note About `NTILE()`

`NTILE(100)` works best when the dataset has enough rows.

If there are fewer than 100 customers, not every group will exist.

For example, if there are only 50 customers, SQL cannot create 100 full percentile groups.

That does not mean the query is wrong. It just means the dataset is too small for true 100-group segmentation.

---

# Choosing the Right Ranking Function

| Function       | Ties Share Rank? | Skips Rank After Tie? | Best Used For                                 |
| -------------- | ---------------- | --------------------- | --------------------------------------------- |
| `ROW_NUMBER()` | No               | No                    | Unique sequence numbers and duplicate removal |
| `RANK()`       | Yes              | Yes                   | Competition-style ranking                     |
| `DENSE_RANK()` | Yes              | No                    | Business-friendly ranking with ties           |
| `NTILE()`      | Not rank-based   | Not rank-based        | Bucketing rows into groups                    |

---

# Example 1: Customer Transaction Number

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

## Why `ROW_NUMBER()` Works Here

The goal is to give each transaction a unique sequence number.

Even if two transactions happen on the same date, each one should still receive a different number.

That makes `ROW_NUMBER()` the right function.

---

# Example 2: Product Popularity Rank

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
    popularity_rank,
    product_id;
```

## Why `DENSE_RANK()` Works Here

The goal is to rank products within each order based on units sold.

If two products have the same number of units, they should be treated as equally popular.

That makes `DENSE_RANK()` a better choice than `ROW_NUMBER()`.

---

# Example 3: Second Most Popular Product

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

## Why a CTE Is Used

The query first creates the rank in the CTE.

Then the outer query filters for `popularity_rank = 2`.

This is necessary because PostgreSQL usually does not allow filtering directly on a window function alias in the same query level.

---

# Example 4: Student Duplicate Records

```sql
WITH ranked_students AS (
    SELECT
        id,
        student_name,
        email,
        ROW_NUMBER() OVER (
            PARTITION BY student_name, email
            ORDER BY id
        ) AS duplicate_rank
    FROM students
)

SELECT
    id,
    student_name,
    email
FROM ranked_students
WHERE duplicate_rank = 1
ORDER BY
    student_name,
    email,
    id;
```

## Why `ROW_NUMBER()` Works Here

The goal is to keep one record per duplicate group.

`ROW_NUMBER()` assigns a unique number to each duplicate record.

The record with `duplicate_rank = 1` is kept.

Records with `duplicate_rank > 1` are excluded.

---

# Example 5: Student Highest Grade

```sql
WITH ranked_student_grades AS (
    SELECT
        sg.student_id,
        s.student_name,
        sg.department,
        sg.class_id,
        sg.final_grade,
        DENSE_RANK() OVER (
            PARTITION BY sg.student_id
            ORDER BY sg.final_grade DESC
        ) AS grade_rank
    FROM student_grades AS sg
    INNER JOIN students AS s
        ON sg.student_id = s.id
)

SELECT
    student_id,
    student_name,
    department,
    class_id,
    final_grade
FROM ranked_student_grades
WHERE grade_rank = 1
ORDER BY
    student_name,
    student_id,
    class_id;
```

## Why `DENSE_RANK()` Works Here

The goal is to return each student's highest grade.

If a student earned the same highest grade in more than one class, all tied classes should be returned.

`DENSE_RANK()` handles this correctly because tied grades receive the same rank.

---

# Example 6: Top 1 Percent Customers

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
    ROUND(total_amount_spent, 2) AS total_amount_spent,
    spending_percentile_group
FROM ranked_customers
WHERE spending_percentile_group = 1
ORDER BY
    total_amount_spent DESC,
    customer_id;
```

## Why `NTILE(100)` Works Here

The business asked for the top 1% of customers.

`NTILE(100)` divides customers into 100 spending groups.

The highest spending group is group `1`.

---

# Common Ranking Mistakes

## Mistake 1: Forgetting `ORDER BY`

Bad:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
) AS transaction_number
```

This creates numbers, but the numbers do not have a clear meaning.

Good:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date, transaction_id
) AS transaction_number
```

The `ORDER BY` gives the ranking a business meaning.

---

## Mistake 2: Forgetting `PARTITION BY`

Bad:

```sql
DENSE_RANK() OVER (
    ORDER BY units DESC
) AS popularity_rank
```

This ranks products across the entire table.

Good:

```sql
DENSE_RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

This ranks products separately within each order.

---

## Mistake 3: Using `ROW_NUMBER()` When Ties Matter

If two products have the same number of units, this will force one product to be rank `1` and the other to be rank `2`:

```sql
ROW_NUMBER() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

If ties should be treated equally, use `DENSE_RANK()` instead:

```sql
DENSE_RANK() OVER (
    PARTITION BY order_id
    ORDER BY units DESC
) AS popularity_rank
```

---

## Mistake 4: Filtering on a Window Function Alias Too Early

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

This does not work in PostgreSQL because `WHERE` is processed before the `SELECT` alias is available.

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

Create the ranking first, then filter in the outer query.

---

# Ranking Best Practices

## 1. Always Use a Meaningful `ORDER BY`

The `ORDER BY` controls what the rank means.

Examples:

```sql
ORDER BY order_date, transaction_id
```

for transaction sequence.

```sql
ORDER BY units DESC
```

for product popularity.

```sql
ORDER BY final_grade DESC
```

for highest grade.

```sql
ORDER BY total_amount_spent DESC
```

for top customers.

---

## 2. Use `PARTITION BY` When Ranking Within Groups

Examples:

```sql
PARTITION BY customer_id
```

for customer-level transaction numbering.

```sql
PARTITION BY order_id
```

for ranking products within each order.

```sql
PARTITION BY student_id
```

for ranking grades within each student.

---

## 3. Choose Tie Behavior Intentionally

Use `ROW_NUMBER()` when every row needs a unique number.

Use `DENSE_RANK()` when tied values should share the same rank.

Use `RANK()` when skipped rank positions are meaningful.

Use `NTILE()` when the goal is to divide rows into groups.

---

## 4. Use CTEs When Filtering Ranked Results

This makes the SQL cleaner and avoids processing-order problems.

Pattern:

```sql
WITH ranked_rows AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY group_column
            ORDER BY value_column DESC
        ) AS rank_value
    FROM table_name
)

SELECT
    *
FROM ranked_rows
WHERE rank_value = 1;
```

---

## 5. Add Secondary Sort Fields

When two rows have the same value, a secondary sort field makes the ranking more stable.

Example:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date, transaction_id
)
```

Here, `transaction_id` helps break ties when two transactions have the same date.

---

# Project Examples

Ranking functions are used in these case studies:

| Case Study                     | Function       | Purpose                                |
| ------------------------------ | -------------- | -------------------------------------- |
| 07 Customer Transaction Number | `ROW_NUMBER()` | Number each customer's transactions    |
| 08 Product Popularity Rank     | `DENSE_RANK()` | Rank products within each order        |
| 09 Second Most Popular Product | `DENSE_RANK()` | Return products ranked second          |
| 11 Top 1 Percent Customers     | `NTILE(100)`   | Segment customers into spending groups |
| 14 Student Duplicate Records   | `ROW_NUMBER()` | Remove duplicate student records       |
| 15 Student Highest Grade       | `DENSE_RANK()` | Return each student's highest grade    |

---

# Summary

Ranking functions help turn raw rows into ordered, meaningful business insights.

The main idea is:

```text
Use ranking functions when you need to assign position, sequence, or group membership to rows.
```

Choose the function based on the business need:

| Need                       | Best Function  |
| -------------------------- | -------------- |
| Unique sequence number     | `ROW_NUMBER()` |
| Business ranking with ties | `DENSE_RANK()` |
| Competition-style ranking  | `RANK()`       |
| Percentile-style grouping  | `NTILE()`      |

Ranking functions are essential for SQL analytics because they help answer questions about first, highest, second-best, duplicate, and top-percentile records.
