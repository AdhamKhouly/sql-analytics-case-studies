# Recursive CTEs

## What Is a Recursive CTE?

A recursive CTE is a Common Table Expression that refers to itself.

It is useful when a query needs to repeatedly generate rows until a stopping condition is reached.

In this project, a recursive CTE is used to generate customer spending brackets such as:

```text
$0 - $10
$10 - $20
$20 - $30
$30 - $40
```

Instead of manually writing every bracket, the query generates the ranges automatically.

---

# Why Recursive CTEs Matter

Recursive CTEs are useful when the number of rows needed is not known ahead of time.

They can be used for:

* Generating number sequences
* Creating spending brackets
* Building calendar tables
* Working with hierarchical data
* Traversing parent-child relationships
* Creating repeated ranges dynamically

In this project, the recursive CTE creates dynamic `$10` spending ranges based on the highest customer spending amount.

---

# Basic Structure

```sql
WITH RECURSIVE cte_name AS (
    -- Anchor query
    SELECT initial_value

    UNION ALL

    -- Recursive query
    SELECT next_value
    FROM cte_name
    WHERE stop_condition
)

SELECT *
FROM cte_name;
```

A recursive CTE has three main parts:

1. Anchor query
2. Recursive query
3. Stopping condition

---

# Part 1: Anchor Query

The anchor query creates the first row.

Example:

```sql
SELECT
    0::numeric AS range_start,
    10::numeric AS range_end
```

This creates the first spending bracket:

```text
$0 - $10
```

The anchor query is the starting point of the recursion.

---

# Part 2: Recursive Query

The recursive query creates the next row using the previous row.

Example:

```sql
SELECT
    range_end AS range_start,
    range_end + 10 AS range_end
FROM spending_brackets
```

This takes the previous bracket and creates the next one.

Example:

| Previous range_start | Previous range_end | New range_start | New range_end |
| -------------------: | -----------------: | --------------: | ------------: |
|                    0 |                 10 |              10 |            20 |
|                   10 |                 20 |              20 |            30 |
|                   20 |                 30 |              30 |            40 |

The previous `range_end` becomes the next `range_start`.

Then `10` is added to create the next `range_end`.

---

# Part 3: Stopping Condition

A recursive CTE needs a stopping condition.

Without a stopping condition, the query could keep generating rows forever.

Example:

```sql
WHERE range_end < (
    SELECT CEIL(MAX(total_amount_spent) / 10) * 10
    FROM customer_spending
)
```

This tells SQL to keep generating brackets until the ranges reach the maximum customer spending amount rounded up to the nearest `$10`.

---

# Project Example: Customer Spending Brackets

```sql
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

---

# Step-by-Step Explanation

## 1. Calculate Total Spending Per Customer

```sql
WITH RECURSIVE customer_spending AS (
    SELECT
        o.customer_id,
        SUM(o.units * p.unit_price) AS total_amount_spent
    FROM orders AS o
    INNER JOIN products AS p
        ON o.product_id = p.product_id
    GROUP BY
        o.customer_id
)
```

The first CTE calculates how much each customer spent.

The transaction value is calculated as:

```sql
o.units * p.unit_price
```

Then `SUM()` adds all transaction values for each customer.

The result is one row per customer.

---

## 2. Start the First Spending Bracket

```sql
spending_brackets AS (
    SELECT
        0::numeric AS range_start,
        10::numeric AS range_end
```

This creates the first range:

```text
$0 - $10
```

This is the anchor query.

It gives the recursive CTE its starting point.

---

## 3. Generate the Next Brackets

```sql
UNION ALL

SELECT
    range_end AS range_start,
    range_end + 10 AS range_end
FROM spending_brackets
```

This is the recursive part.

It uses the previous row to create the next row.

For example:

```text
0 - 10 becomes 10 - 20
10 - 20 becomes 20 - 30
20 - 30 becomes 30 - 40
```

The process repeats until the stopping condition is reached.

---

## 4. Stop at the Maximum Spending Amount

```sql
WHERE range_end < (
    SELECT CEIL(MAX(total_amount_spent) / 10) * 10
    FROM customer_spending
)
```

This condition checks the highest amount spent by any customer.

Then it rounds that amount up to the nearest `$10` boundary.

For example:

| Maximum Customer Spending | Final Boundary |
| ------------------------: | -------------: |
|                     37.25 |             40 |
|                     82.10 |             90 |
|                    124.00 |            130 |

This makes the bracket generation dynamic.

If customer spending increases in the future, the query automatically generates more brackets.

---

## 5. Match Customers to Spending Brackets

```sql
LEFT JOIN customer_spending AS cs
    ON cs.total_amount_spent >= sb.range_start
   AND cs.total_amount_spent < sb.range_end
```

This joins each customer to the correct spending range.

The lower bound is inclusive:

```sql
cs.total_amount_spent >= sb.range_start
```

The upper bound is exclusive:

```sql
cs.total_amount_spent < sb.range_end
```

This prevents customers from being counted in two brackets.

For example, a customer who spent exactly `$10` belongs in the `$10 - $20` bracket, not the `$0 - $10` bracket.

---

## 6. Count Customers in Each Bracket

```sql
COUNT(cs.customer_id) AS customer_count
```

This counts how many customers fall into each spending range.

Because the query uses a `LEFT JOIN`, brackets with zero customers still appear in the result.

This creates a complete distribution report.

---

# Why Use `LEFT JOIN`?

The query uses `LEFT JOIN` so that all spending brackets appear, even if no customers fall into a bracket.

Example:

| spending_range | customer_count |
| -------------- | -------------: |
| $0 - $10       |              3 |
| $10 - $20      |              0 |
| $20 - $30      |              4 |

Without a `LEFT JOIN`, the `$10 - $20` bracket might disappear if no customers belong to it.

For reporting, keeping empty brackets is usually better because it shows the full distribution.

---

# Range Boundary Logic

The query uses this condition:

```sql
cs.total_amount_spent >= sb.range_start
AND cs.total_amount_spent < sb.range_end
```

This means:

| Bracket     | Includes                                            |
| ----------- | --------------------------------------------------- |
| `$0 - $10`  | Values greater than or equal to 0 and less than 10  |
| `$10 - $20` | Values greater than or equal to 10 and less than 20 |
| `$20 - $30` | Values greater than or equal to 20 and less than 30 |

This is a clean way to avoid overlap.

A value of exactly `$10` is counted in `$10 - $20`.

A value of exactly `$20` is counted in `$20 - $30`.

---

# Why This Is Better Than Manual Brackets

A manual bracket approach might look like this:

```sql
WITH fixed_brackets AS (
    SELECT 0 AS range_start, 10 AS range_end
    UNION ALL
    SELECT 10, 20
    UNION ALL
    SELECT 20, 30
    UNION ALL
    SELECT 30, 40
)
```

This works, but it is not flexible.

If customer spending reaches `$200`, someone would need to manually add more rows.

A recursive CTE avoids that problem by generating ranges automatically.

---

# Simple Number Sequence Example

Recursive CTEs can also generate simple number sequences.

Example:

```sql
WITH RECURSIVE numbers AS (
    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM numbers
    WHERE n < 10
)

SELECT *
FROM numbers;
```

Output:

|  n |
| -: |
|  1 |
|  2 |
|  3 |
|  4 |
|  5 |
|  6 |
|  7 |
|  8 |
|  9 |
| 10 |

This example shows the basic idea of recursion clearly:

```text
Start at 1 → add 1 repeatedly → stop at 10
```

---

# Common Mistakes

## Mistake 1: No Stopping Condition

Bad:

```sql
WITH RECURSIVE numbers AS (
    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM numbers
)

SELECT *
FROM numbers;
```

This has no stopping condition.

The query does not know when to stop.

Good:

```sql
WITH RECURSIVE numbers AS (
    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM numbers
    WHERE n < 10
)

SELECT *
FROM numbers;
```

The condition `WHERE n < 10` tells SQL when to stop.

---

## Mistake 2: Using Unclear Column Names

Less clear:

```sql
SELECT
    0 AS a,
    10 AS b
```

Better:

```sql
SELECT
    0 AS range_start,
    10 AS range_end
```

Clear names make the query easier to understand.

---

## Mistake 3: Hard-Coding Too Much

If the query manually writes every bracket, it becomes harder to maintain.

Bad for a dynamic report:

```sql
SELECT 0, 10
UNION ALL
SELECT 10, 20
UNION ALL
SELECT 20, 30
UNION ALL
SELECT 30, 40;
```

Better:

```sql
SELECT
    range_end AS range_start,
    range_end + 10 AS range_end
FROM spending_brackets
WHERE range_end < max_boundary;
```

This lets SQL generate the repeated pattern.

---

# Recursive CTE Best Practices

## 1. Always Include a Stopping Condition

Every recursive CTE should have a condition that stops the recursion.

Example:

```sql
WHERE n < 10
```

or:

```sql
WHERE range_end < max_boundary
```

---

## 2. Keep the Recursive Step Simple

The recursive part should clearly show how the next row is generated.

Example:

```sql
SELECT
    range_end AS range_start,
    range_end + 10 AS range_end
FROM spending_brackets
```

This is easy to understand because it shows how each bracket leads to the next bracket.

---

## 3. Use Clear Column Names

Good:

```text
range_start
range_end
customer_count
```

Less clear:

```text
a
b
cnt
```

Clear names make the query more readable and portfolio-friendly.

---

## 4. Use Recursive CTEs Only When Needed

Recursive CTEs are powerful, but they are not needed for every problem.

Use them when you need to generate a sequence, hierarchy, or repeated pattern.

Good use cases:

* Spending brackets
* Number sequences
* Date ranges
* Calendar tables
* Employee hierarchy trees
* Category trees

---

## 5. Keep the Final Output Business-Friendly

The final query should include readable labels.

Example:

```sql
CONCAT('$', range_start, ' - $', range_end) AS spending_range
```

This is better for stakeholders than only showing numeric bounds.

---

# Project Example

Recursive CTEs are used in this case study:

| Case Study                    | Purpose                                |
| ----------------------------- | -------------------------------------- |
| 12 Customer Spending Brackets | Generate dynamic `$10` spending ranges |

---

# Summary

Recursive CTEs allow SQL to generate repeated rows dynamically.

In this project, recursion is used to build customer spending brackets without manually writing every range.

The main idea is:

```text
Start with one row, repeatedly create the next row, and stop when the condition is met.
```

Recursive CTEs are especially useful when the number of needed rows depends on the data.
