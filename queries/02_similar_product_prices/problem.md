# Similar Product Prices

## Business Request

The marketing team wants to identify products that are similar in price.

The goal is to compare products against each other and return product pairs where the unit price difference is within $0.25.

This type of analysis can help the business understand price clusters, compare similar products, and support pricing or bundling decisions.

## Stakeholder Message

Hi again,

Thanks for your help earlier!

Our marketing team wants to do some analysis to identify which of our products are similar in terms of price.

Could you write a query to determine which products are within 25 cents of each other in terms of unit price and return a list of all the candy pairs?

Thanks!

Mandy

## Objective

Return a list of product pairs where the difference between their unit prices is less than or equal to $0.25.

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

The output should include one row for each product pair that meets the price similarity condition.

Suggested output columns:

| Column             | Description                                        |
| ------------------ | -------------------------------------------------- |
| `product_1_name`   | Name of the first product                          |
| `product_2_name`   | Name of the second product                         |
| `product_1_price`  | Unit price of the first product                    |
| `product_2_price`  | Unit price of the second product                   |
| `price_difference` | Absolute difference between the two product prices |

## SQL Concepts Used

* Self join
* Table aliases
* `ABS()` function
* Pairwise comparison
* Duplicate-pair prevention

## Why This Matters

Products with similar prices may compete with each other or belong to the same pricing tier.

This analysis can help the marketing and product teams:

* Identify pricing clusters
* Compare similar products
* Support bundling decisions
* Review product positioning
* Find products that may need pricing adjustments
