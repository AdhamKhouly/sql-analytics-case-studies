# Q2 2024 Orders With Ship Date

## Business Request

The market research team wants to review order data from Q2 2024.

The goal is to return all orders placed during the second quarter of 2024 and add a calculated `ship_date` column that is two days after the `order_date`.

This type of request is common in reporting work because stakeholders often need filtered time-period data with additional calculated fields.

## Stakeholder Message

Hello,

The market research team wants to do a deep dive on the Q2 2024 orders data we currently have.

Can you pull that data for them?

In addition, they also requested that we include a `ship_date` column for them that's 2 days after the `order_date`.

Thanks for your help!

Mandy

## Objective

Return all order records from Q2 2024.

Add a new column called `ship_date`, calculated as two days after the `order_date`.

## Tables Used

### `orders`

Contains transaction-level order data.

Relevant columns:

| Column           | Description                   |
| ---------------- | ----------------------------- |
| `order_id`       | Order identifier              |
| `transaction_id` | Unique transaction identifier |
| `customer_id`    | Customer identifier           |
| `product_id`     | Product purchased             |
| `order_date`     | Date the order was placed     |
| `units`          | Number of units purchased     |

## Date Range

Q2 2024 includes:

| Quarter | Start Date | End Date   |
| ------- | ---------- | ---------- |
| Q2 2024 | 2024-04-01 | 2024-06-30 |

The query should return orders where:

```text
order_date >= 2024-04-01
order_date < 2024-07-01
```

Using an exclusive upper bound is usually safer than extracting quarter and year because it works well with both `DATE` and `TIMESTAMP` values.

## Expected Output

The output should include all columns from the `orders` table, plus a calculated `ship_date`.

Suggested output columns:

| Column           | Description                                 |
| ---------------- | ------------------------------------------- |
| `order_id`       | Order identifier                            |
| `transaction_id` | Transaction identifier                      |
| `customer_id`    | Customer identifier                         |
| `product_id`     | Product purchased                           |
| `order_date`     | Date the order was placed                   |
| `units`          | Number of units purchased                   |
| `ship_date`      | Calculated date two days after `order_date` |

## SQL Concepts Used

* Date filtering
* Date arithmetic
* `INTERVAL`
* Calculated columns
* Time-period reporting
* Exclusive upper-bound filtering

## Why This Matters

This query helps the market research team isolate a specific reporting period and add a useful operational date.

It can support:

* Quarterly analysis
* Shipping timeline review
* Market research reporting
* Order fulfillment analysis
* Time-period filtering
* Transaction-level reporting
