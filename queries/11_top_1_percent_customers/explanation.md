# Explanation

## Query Purpose

This query identifies the top 1% of customers based on total spending.

The customer engagement team wants to create a rewards program for the company's highest-value customers.

To answer this, the query calculates total customer spending, ranks customers by spending, and returns the highest spending percentile group.

---

# Step-by-Step Logic

## 1. Join orders to products

```sql id="irxc00"
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id
```

The `orders` table contains the number of units purchased.

The `products` table contains the unit price.

To calculate how much each customer spent, the query needs both tables.

The join connects each order transaction to its product price using `product_id`.

---

## 2. Calculate total spending per customer

```sql id="6jxgaw"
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
```

This CTE calculates the total amount spent by each customer.

The calculation for each transaction line is:

```sql id="s0qbrh"
o.units * p.unit_price
```

Then `SUM()` adds all transaction values for each customer.

The `GROUP BY o.customer_id` clause returns one row per customer.

---

## 3. Divide customers into 100 spending groups

```sql id="ejp4em"
NTILE(100) OVER (
    ORDER BY total_amount_spent DESC
) AS spending_percentile_group
```

`NTILE(100)` divides the ranked customer list into 100 groups.

Because the ordering is descending, customers with the highest total spending are placed into group `1`.

This allows the query to approximate the top 1% of customers.

---

## 4. Store ranked customers in a second CTE

```sql id="orl60u"
ranked_customers AS (
    SELECT
        customer_id,
        total_amount_spent,
        NTILE(100) OVER (
            ORDER BY total_amount_spent DESC
        ) AS spending_percentile_group
    FROM customer_spending
)
```

The second CTE adds the percentile group to each customer.

This makes it easy to filter for the top group in the final query.

---

## 5. Return only the top 1% group

```sql id="oufw5f"
WHERE spending_percentile_group = 1
```

This filters the result to customers in the highest-spending group.

Since `NTILE(100)` ranked customers from highest to lowest spending, group `1` represents the top spending group.

---

## 6. Round the spending value

```sql id="glsjd9"
ROUND(total_amount_spent, 2) AS total_amount_spent
```

The total amount spent is rounded to two decimal places.

This makes the output cleaner for reporting.

---

## 7. Sort the final output

```sql id="g1mqtr"
ORDER BY
    total_amount_spent DESC,
    customer_id;
```

The final results are sorted from highest spender to lowest spender.

The `customer_id` is included as a secondary sort field to make the output stable when customers have the same total spending.

---

# Final Output

The query returns:

| Column                      | Meaning                                 |
| --------------------------- | --------------------------------------- |
| `customer_id`               | Customer identifier                     |
| `total_amount_spent`        | Total amount spent by the customer      |
| `spending_percentile_group` | Spending group assigned by `NTILE(100)` |

---

# How to Interpret the Results

A customer with `spending_percentile_group = 1` belongs to the highest spending group.

These customers are the strongest candidates for a rewards program, VIP outreach, or customer retention campaign.

Example:

| customer_id | total_amount_spent | spending_percentile_group |
| ----------- | -----------------: | ------------------------: |
| C042        |           1,250.00 |                         1 |
| C015        |           1,190.50 |                         1 |

Both customers are in the top spending group.

---

# Why This Is a Good Analytics Query

This query is useful because it turns transaction-level data into a customer segmentation report.

It helps the business identify customers who contribute the most revenue.

This pattern is common in analytics work and can support:

* Loyalty program design
* VIP customer lists
* Personalized marketing
* Retention campaigns
* Revenue concentration analysis
* Customer lifetime value analysis

---

# Important Note About `NTILE(100)`

`NTILE(100)` divides rows into 100 groups as evenly as possible.

This is a good approximation of percentile grouping, but it has some practical limitations.

If the dataset has fewer than 100 customers, not every percentile group will exist.

For example, if there are only 50 customers, `NTILE(100)` cannot create 100 full groups. It will assign available rows across the first groups.

That means the phrase "top 1%" works best when the customer table is large enough.

---

# Alternative Approach Using `PERCENT_RANK()`

Another way to identify top customers is to use `PERCENT_RANK()`.

```sql id="8hf6pc"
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
        PERCENT_RANK() OVER (
            ORDER BY total_amount_spent DESC
        ) AS spending_percent_rank
    FROM customer_spending
)

SELECT
    customer_id,
    ROUND(total_amount_spent, 2) AS total_amount_spent,
    spending_percent_rank
FROM ranked_customers
WHERE spending_percent_rank <= 0.01
ORDER BY
    total_amount_spent DESC,
    customer_id;
```

This version uses a percentage-style rank rather than dividing customers into 100 buckets.

However, the main solution uses `NTILE(100)` because it clearly matches the stakeholder phrase "top 1%."

---

# Alternative Approach Using `CUME_DIST()`

`CUME_DIST()` can also be used for percentile-style analysis.

```sql id="6w74ez"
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
        CUME_DIST() OVER (
            ORDER BY total_amount_spent DESC
        ) AS spending_cume_dist
    FROM customer_spending
)

SELECT
    customer_id,
    ROUND(total_amount_spent, 2) AS total_amount_spent,
    spending_cume_dist
FROM ranked_customers
WHERE spending_cume_dist <= 0.01
ORDER BY
    total_amount_spent DESC,
    customer_id;
```

This version returns customers whose cumulative distribution falls within the top 1%.

It can be useful for larger datasets, but `NTILE(100)` is easier to explain in a beginner-to-intermediate SQL portfolio project.
