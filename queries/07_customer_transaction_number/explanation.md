# Explanation

## Query Purpose

This query adds a transaction number for each customer.

The goal is to number each customer's transactions in chronological order.

This helps the business see whether a transaction was a customer's first transaction, second transaction, third transaction, and so on.

---

# Step-by-Step Logic

## 1. Select the transaction details

```sql
SELECT
    customer_id,
    order_id,
    order_date,
    transaction_id
```

The query starts by selecting the key fields needed for the report.

These fields identify the customer, the order, the transaction, and the date of the transaction.

---

## 2. Use `ROW_NUMBER()` to create a sequence

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date, transaction_id
) AS transaction_number
```

This is the main part of the query.

`ROW_NUMBER()` assigns a unique number to each row.

The `OVER (...)` clause controls how the numbering works.

---

## 3. Restart numbering for each customer

```sql
PARTITION BY customer_id
```

`PARTITION BY customer_id` tells SQL to create a separate numbering sequence for each customer.

That means the transaction number starts again from 1 for every customer.

For example:

```text
Customer C001: 1, 2, 3
Customer C002: 1, 2
Customer C003: 1, 2, 3, 4
```

This is useful because the business wants each customer's transaction count, not one global transaction number across the whole table.

---

## 4. Order transactions chronologically

```sql
ORDER BY order_date, transaction_id
```

This tells SQL which transaction should be counted first, second, third, and so on.

The transactions are ordered by `order_date`.

The `transaction_id` is added as a secondary sort field to make the ordering more stable when a customer has multiple transactions on the same date.

Without an `ORDER BY`, the transaction numbers would not have a reliable meaning.

---

## 5. Sort the final output

```sql
ORDER BY
    customer_id,
    transaction_number;
```

The final result is sorted by customer and transaction number.

This makes each customer's transaction history easy to read.

---

# Final Output

The query returns:

| Column               | Meaning                                                |
| -------------------- | ------------------------------------------------------ |
| `customer_id`        | Customer identifier                                    |
| `order_id`           | Order identifier                                       |
| `order_date`         | Date of the order                                      |
| `transaction_id`     | Transaction identifier                                 |
| `transaction_number` | Sequential number of the transaction for that customer |

---

# Why This Is a Good Analytics Query

This query is useful because it creates customer-level sequence information.

In real analytics work, this pattern is very common.

It can help answer questions such as:

* What was each customer's first transaction?
* How many transactions has each customer made?
* Which transactions happened after a customer's first purchase?
* How long does it take customers to make a repeat purchase?
* What does the customer journey look like over time?

---

# Important Improvement

A common mistake is writing:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
) AS transaction_number
```

This technically creates row numbers, but the numbering has no business meaning because there is no `ORDER BY`.

The better version is:

```sql
ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_date, transaction_id
) AS transaction_number
```

This makes the transaction number based on time.

---

# Alternative: Order-Level Purchase Number

If the business wanted to number each customer order instead of each transaction line, the query would need to first reduce the data to one row per order.

Example:

```sql
WITH customer_orders AS (
    SELECT DISTINCT
        customer_id,
        order_id,
        order_date
    FROM orders
)

SELECT
    customer_id,
    order_id,
    order_date,
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
    ) AS order_number
FROM customer_orders
ORDER BY
    customer_id,
    order_number;
```

This version numbers customer orders rather than individual transaction lines.

The main solution numbers transactions because the stakeholder specifically asked for transaction numbers.
