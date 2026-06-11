# Price Deviation From Average

## Business Request

The product team wants to review product prices and understand how each product compares to the overall average unit price.

The goal is to return a list of products from most expensive to least expensive, along with a calculated field showing how far each product's unit price is from the average unit price.

This type of analysis helps the business identify high-priced products, low-priced products, and products that may need pricing adjustments.

## Stakeholder Message

Hello,

Our product team plans on evaluating our product prices later this week to see if any adjustments need to be made for next year.

Can you give me a list of our products from most to least expensive, along with how much each product differs from the average unit price?

Thanks!

Mandy

## Objective

Return all products with:

* Product ID
* Product name
* Unit price
* Average unit price across all products
* Difference between the product's unit price and the average unit price

The results should be sorted from most expensive to least expensive.

## Tables Used

### `products`

Contains product-level information.

Relevant columns:

| Column         | Description                                   |
| -------------- | --------------------------------------------- |
| `product_id`   | Unique product identifier                     |
| `product_name` | Name of the product                           |
| `unit_price`   | Selling price per unit                        |
| `factory`      | Factory responsible for producing the product |

## Expected Output

The output should include one row per product.

Suggested output columns:

| Column                         | Description                                   |
| ------------------------------ | --------------------------------------------- |
| `product_id`                   | Unique product identifier                     |
| `product_name`                 | Name of the product                           |
| `unit_price`                   | Product's unit price                          |
| `average_unit_price`           | Average unit price across all products        |
| `price_deviation_from_average` | Product price minus the average product price |

## SQL Concepts Used

* Aggregate function
* `AVG()`
* Window function
* Price comparison
* Sorting
* Derived columns

## Why This Matters

Comparing each product's price to the overall average helps the product team understand pricing distribution.

This analysis can help identify:

* Products priced far above average
* Products priced far below average
* Potential candidates for price increases
* Potential candidates for discounts or repositioning
* Whether the product catalog has a balanced pricing structure
