# Customer Transaction Number

## Business Request

The business currently has an orders report containing customer IDs, order IDs, transaction IDs, and order dates.

The goal is to add a transaction number for each customer so that every customer's transactions are numbered in sequence.

This type of report helps the business understand customer purchase history and track the order of transactions over time.

## Stakeholder Message

Hello,

We currently have an orders report with customer, order and transaction IDs, and we would like to add an additional column that contains the transaction number for each customer as well.

Could you help us do this using window functions?

Thanks!

Mandy

## Objective

Return each transaction with a sequential transaction number for each customer.

The transaction number should restart for every customer.

For example:

| customer_id | order_date | transaction_number |
| ----------- | ---------- | -----------------: |
| C001        | 2024-01-15 |                  1 |
| C001        | 2024-04-20 |                  2 |
| C002        | 2024-02-10 |                  1 |
| C002        | 2024-06-01 |                  2 |

## Tables Used

### `orders`

Contains transaction-level order data.

Relevant columns:

| Column           | Description                   |
| ---------------- | ----------------------------- |
| `customer_id`    | Unique customer identifier    |
| `order_id`       | Order identifier              |
| `order_date`     | Date the order was placed     |
| `transaction_id` | Unique transaction identifier |
| `product_id`     | Product purchased             |
| `units`          | Number of units purchased     |

## Expected Output

The output should include one row per transaction.

Suggested output columns:

| Column               | Description                                     |
| -------------------- | ----------------------------------------------- |
| `customer_id`        | Customer identifier                             |
| `order_id`           | Order identifier                                |
| `order_date`         | Date of the order                               |
| `transaction_id`     | Transaction identifier                          |
| `transaction_number` | Sequential transaction number for that customer |

## SQL Concepts Used

* Window function
* `ROW_NUMBER()`
* `PARTITION BY`
* `ORDER BY`
* Customer-level sequencing
* Transaction history analysis

## Why This Matters

Numbering transactions by customer helps the business understand purchase sequence.

This can support:

* Customer journey analysis
* Repeat purchase analysis
* First purchase identification
* Customer retention reporting
* Transaction history review
* Cohort analysis preparation
