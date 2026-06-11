# Second Most Popular Product

## Business Request

The sales team wants to identify the second most popular product within each order.

The goal is to find products ranked second within each order based on the number of units sold.

This analysis can help the sales team identify potential bundle opportunities by looking at products that are already performing well but are not the top product in the order.

## Stakeholder Message

Hello,

Could you specifically give me a list of the 2nd most popular product within each order?

The sales team is going to try to see if they can bundle them with some other products to increase units sold within each order.

Thanks!

Mandy

## Objective

Return the product or products ranked as the second most popular within each order.

Popularity is based on the number of units sold.

The output should include:

* Order ID
* Product ID
* Units sold
* Popularity rank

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

The output should include products where the popularity rank within the order equals `2`.

Suggested output columns:

| Column            | Description                              |
| ----------------- | ---------------------------------------- |
| `order_id`        | Order identifier                         |
| `product_id`      | Product ranked second within the order   |
| `units`           | Number of units sold                     |
| `popularity_rank` | Product popularity rank within the order |

## SQL Concepts Used

* Common Table Expression
* Window function
* `DENSE_RANK()`
* `PARTITION BY`
* `ORDER BY`
* Filtering ranked results

## Why This Matters

Finding the second most popular product within each order can help the sales team identify products with strong bundle potential.

This analysis can support:

* Product bundling strategy
* Cross-sell recommendations
* Basket analysis
* Sales campaign planning
* Product pairing decisions
* Order composition analysis
