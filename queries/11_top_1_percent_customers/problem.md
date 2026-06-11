# Top 1 Percent Customers

## Business Request

The customer engagement team wants to create a rewards program for the company's highest-value customers.

The goal is to identify the top 1% of customers based on total spending.

This type of analysis helps the business recognize its most valuable customers and target them with loyalty rewards, retention campaigns, or premium offers.

## Stakeholder Message

Hello,

The customer engagement team would like to create a rewards program for our top 1% of customers.

Could you pull a list of the top 1% of customers in terms of how much they've spent with us?

Thanks!

Mandy

## Objective

Return customers who fall into the top 1% based on total amount spent.

The output should include:

* Customer ID
* Total amount spent
* Customer percentile group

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

The output should include customers assigned to the highest spending percentile.

Suggested output columns:

| Column                      | Description                             |
| --------------------------- | --------------------------------------- |
| `customer_id`               | Customer identifier                     |
| `total_amount_spent`        | Total amount spent by the customer      |
| `spending_percentile_group` | Percentile group based on spending rank |

## SQL Concepts Used

* Common Table Expressions
* `JOIN`
* Aggregation
* `SUM()`
* `GROUP BY`
* Window function
* `NTILE()`
* Customer segmentation
* Percentile-style ranking

## Why This Matters

Identifying the highest-value customers helps the business focus rewards and retention efforts on the customers who contribute the most revenue.

This analysis can support:

* Loyalty program targeting
* VIP customer identification
* Revenue concentration analysis
* Customer segmentation
* Retention campaign planning
* Personalized marketing
