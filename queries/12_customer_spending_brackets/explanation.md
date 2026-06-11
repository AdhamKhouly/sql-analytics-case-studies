# Explanation

## Query Purpose

This query groups customers into $10 spending brackets.

The market research team wants to know how many customers spent between `$0 - $10`, `$10 - $20`, `$20 - $30`, and so on.

The final result counts customers in each spending range based on their total amount spent.

---

# Step-by-Step Logic

## 1. Calculate total spending per customer

```sql id="c0cst7"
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

The first CTE calculates how much each customer has spent.

The `orders` table contains units purchased.

The `products` table contains unit price.

The transaction value is calculated as:

```sql id="frccfk"
o.units * p.unit_price
```

Then `SUM()` adds all transaction values for each customer.

The result is one row per customer.

---

## 2. Generate the first spending bracket

```sql id="5e65rn"
spending_brackets AS (
    SELECT
        0::numeric AS range_start,
        10::numeric AS range_end
```

The recursive CTE starts with the first spending bracket:

```text id="5d03hk"
$0 - $10
```

The lower bound is `0`.

The upper bound is `10`.

The values are cast as numeric to match the spending values.

---

## 3. Recursively generate additional brackets

```sql id="98hp33"
UNION ALL

SELECT
    range_end AS range_start,
    range_end + 10 AS range_end
FROM spending_brackets
```

This part creates the next bracket from the previous one.

For example:

| Previous Bracket | Next Bracket |
| ---------------- | ------------ |
| 0 - 10           | 10 - 20      |
| 10 - 20          | 20 - 30      |
| 20 - 30          | 30 - 40      |

The previous `range_end` becomes the next `range_start`.

Then `10` is added to create the next `range_end`.

---

## 4. Stop at the maximum customer spending amount

```sql id="0b3xqd"
WHERE range_end < (
    SELECT CEIL(MAX(total_amount_spent) / 10) * 10
    FROM customer_spending
)
```

This condition tells the recursive CTE when to stop generating brackets.

It looks at the highest customer spending amount and rounds it up to the nearest $10 boundary.

For example:

| Maximum Spending | Final Boundary |
| ---------------: | -------------: |
|            37.25 |             40 |
|            82.10 |             90 |
|           100.00 |            100 |

This keeps the bracket list dynamic.

If customer spending increases in the future, the query automatically creates more brackets.

---

## 5. Match customers to brackets

```sql id="xxblnc"
LEFT JOIN customer_spending AS cs
    ON cs.total_amount_spent >= sb.range_start
   AND cs.total_amount_spent < sb.range_end
```

This joins each customer to the correct spending bracket.

The lower bound is inclusive:

```sql id="ridcai"
cs.total_amount_spent >= sb.range_start
```

The upper bound is exclusive:

```sql id="o5s9xc"
cs.total_amount_spent < sb.range_end
```

This prevents customers from being counted in two brackets.

For example, a customer who spent exactly `$10` belongs in `$10 - $20`, not `$0 - $10`.

---

## 6. Count customers in each bracket

```sql id="bcuu2q"
COUNT(cs.customer_id) AS customer_count
```

This counts how many customers matched each spending range.

Because the query uses a `LEFT JOIN`, brackets with zero customers will still appear in the output.

That makes the report complete and easier to interpret.

---

## 7. Group by each bracket

```sql id="0orjyt"
GROUP BY
    sb.range_start,
    sb.range_end
```

The query groups the results by bracket boundaries.

This creates one row per spending range.

---

## 8. Sort the brackets in order

```sql id="9lz4s6"
ORDER BY
    sb.range_start;
```

The output is sorted from the lowest spending bracket to the highest.

This makes the result easy to read.

---

# Final Output

The query returns:

| Column           | Meaning                             |
| ---------------- | ----------------------------------- |
| `spending_range` | Label for the spending bracket      |
| `range_start`    | Lower bound of the spending bracket |
| `range_end`      | Upper bound of the spending bracket |
| `customer_count` | Number of customers in that bracket |

---

# How to Interpret the Results

Example:

| spending_range | customer_count |
| -------------- | -------------: |
| $0 - $10       |              3 |
| $10 - $20      |              7 |
| $20 - $30      |              4 |

This means:

* 3 customers spent at least $0 but less than $10
* 7 customers spent at least $10 but less than $20
* 4 customers spent at least $20 but less than $30

---

# Why This Is a Good Analytics Query

This query is useful because it turns transaction-level sales data into customer spending segments.

It can help the business understand the shape of its customer base.

For example, the business can see whether most customers are low spenders, mid spenders, or high spenders.

This pattern can support:

* Market research
* Customer segmentation
* Loyalty program planning
* Promotion targeting
* Revenue distribution analysis
* Customer value analysis

---

# Why Use a Recursive CTE?

A recursive CTE is useful because the number of spending brackets is not hard-coded.

Instead of manually writing ranges like:

```text id="1rk5wh"
$0 - $10
$10 - $20
$20 - $30
$30 - $40
```

the query generates the ranges automatically.

This makes the solution flexible and scalable.

If the highest customer spending value changes, the query still works.

---

# Important Boundary Note

The query uses inclusive lower bounds and exclusive upper bounds.

That means:

```text id="1g87b6"
$0 - $10 includes values >= 0 and < 10
$10 - $20 includes values >= 10 and < 20
```

So a customer who spent exactly `$10` is counted in the `$10 - $20` bracket.

This is a common and clean approach for range bucketing.

---

# Alternative Approach Using Fixed Brackets

If the business only wanted fixed brackets up to a known maximum, the brackets could be manually created.

Example:

```sql id="c1y9cw"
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

fixed_brackets AS (
    SELECT 0 AS range_start, 10 AS range_end
    UNION ALL
    SELECT 10, 20
    UNION ALL
    SELECT 20, 30
    UNION ALL
    SELECT 30, 40
)

SELECT
    CONCAT('$', range_start, ' - $', range_end) AS spending_range,
    COUNT(cs.customer_id) AS customer_count
FROM fixed_brackets AS fb
LEFT JOIN customer_spending AS cs
    ON cs.total_amount_spent >= fb.range_start
   AND cs.total_amount_spent < fb.range_end
GROUP BY
    fb.range_start,
    fb.range_end
ORDER BY
    fb.range_start;
```

This works for small examples, but it is less flexible because the bracket list must be manually updated.

The recursive CTE solution is better for a portfolio project because it shows stronger SQL logic.
