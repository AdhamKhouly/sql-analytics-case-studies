# Customer Spending Brackets

## Business Request

The market research team wants to understand how customers are distributed across spending ranges.

The goal is to count how many customers fall into each $10 spending bracket, such as `$0 - $10`, `$10 - $20`, `$20 - $30`, and so on.

This type of analysis helps the business understand customer spending behavior and segment customers by total purchase value.

## Stakeholder Message

Hello,

Our market research team is interested in seeing how many customers have spent $0-$10 on our products, $10-$20, and so on for every $10 range.

Could you generate this table for them?

Thanks!

Mandy

## Objective

Return a table showing customer counts by $10 spending range.

The output should include:

* Spending range
* Lower bound of the range
* Upper bound of the range
* Number of customers in that range

## Tables Used

### `orders`

Contains transaction-level order data.

Relevant columns:

| Column           | Description                   |
| ---------------- | ----------------------------- |
| `customer_id`    | Unique customer identifier    |
| `order_id`       | Order identifier              |
| `transaction_id` | Unique transaction identifier |
| `product_id`     | Product purchased             |
| `order_date`     | Date of the order             |
| `units`          | Number of units purchased     |

### `products`

Contains product-level reference data.

Relevant columns:

| Column         | Description                                   |
| -------------- | --------------------------------------------- |
| `product_id`   | Unique product identifier                     |
| `product_name` | Product name                                  |
| `unit_price`   | Selling price per unit                        |
| `factory`      | Factory responsible for producing the product |

## Expected Output

The output should include one row per spending range.

Suggested output columns:

| Column           | Description                                                  |
| ---------------- | ------------------------------------------------------------ |
| `spending_range` | Text label for the spending range                            |
| `range_start`    | Lower bound of the spending range                            |
| `range_end`      | Upper bound of the spending range                            |
| `customer_count` | Number of customers whose total spending falls in that range |

## SQL Concepts Used

* Common Table Expressions
* Recursive CTE
* `JOIN`
* Aggregation
* `SUM()`
* `COUNT()`
* `GROUP BY`
* Range bucketing
* Customer segmentation

## Why This Matters

Spending brackets help the business understand how customer value is distributed.

This analysis can support:

* Customer segmentation
* Market research
* Loyalty program planning
* Revenue distribution analysis
* Customer value analysis
* Campaign targeting
