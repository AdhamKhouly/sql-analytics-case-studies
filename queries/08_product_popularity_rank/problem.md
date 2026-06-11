# Product Popularity Rank

## Business Request

The product team wants to understand which products are most popular within each order.

The goal is to create a ranking field that assigns a popularity rank to products inside the same order based on the number of units sold.

The most popular product in each order should receive a rank of `1`, the second most popular should receive a rank of `2`, and so on.

## Stakeholder Message

Hello,

Our product team would like to know which products are most popular within each order.

Could you create a product rank field that returns a 1 for the most popular product in an order, 2 for second most, and so on?

Mandy

## Objective

Return each product transaction with a popularity rank within its order.

The ranking should be based on the number of units sold.

The product with the highest units in each order should receive rank `1`.

## Tables Used

### `orders`

Contains transaction-level order data.

Relevant columns:

| Column           | Description                   |
| ---------------- | ----------------------------- |
| `order_id`       | Order identifier              |
| `product_id`     | Product purchased             |
| `transaction_id` | Unique transaction identifier |
| `units`          | Number of units purchased     |
| `customer_id`    | Customer identifier           |
| `order_date`     | Date of the order             |

## Expected Output

The output should include one row per product transaction.

Suggested output columns:

| Column            | Description                              |
| ----------------- | ---------------------------------------- |
| `order_id`        | Order identifier                         |
| `product_id`      | Product purchased                        |
| `transaction_id`  | Transaction identifier                   |
| `units`           | Number of units purchased                |
| `popularity_rank` | Product popularity rank within the order |

## SQL Concepts Used

* Window function
* `DENSE_RANK()`
* `PARTITION BY`
* `ORDER BY`
* Ranking within groups
* Product popularity analysis

## Why This Matters

Ranking products within each order helps the product team understand which items drive order volume.

This can support:

* Product popularity analysis
* Bundle recommendations
* Cross-sell strategy
* Order composition analysis
* Sales team recommendations
* Product performance reporting
