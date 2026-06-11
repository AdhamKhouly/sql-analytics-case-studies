# Portfolio Summary

## Project Title

SQL Analytics Case Studies

## Project Overview

This project is a collection of PostgreSQL case studies based on realistic business and reporting requests.

The goal of the project is to demonstrate how SQL can be used to translate stakeholder questions into clear, accurate, and business-ready analytical outputs.

Each case study includes:

* A business problem
* A SQL solution
* A step-by-step explanation
* The SQL concepts used
* Notes on why the analysis matters

The project is structured to show not only the final SQL queries, but also the reasoning behind each solution.

---

# Main Skills Demonstrated

This project demonstrates practical SQL skills used in data analyst, business analyst, and business intelligence roles.

## SQL Querying

* Selecting and filtering data
* Sorting results
* Creating calculated fields
* Using aliases for readable output
* Writing clean and organized SQL

## Joins

* `INNER JOIN`
* `LEFT JOIN`
* `FULL JOIN`
* Self joins
* `CROSS JOIN`

Joins are used to connect transaction data with reference data, identify mismatched records, compare products, and calculate business metrics.

## Aggregation

* `SUM()`
* `COUNT()`
* `AVG()`
* `MIN()`
* `MAX()`
* `GROUP BY`

Aggregation is used to calculate order totals, customer spending, factory product counts, grade averages, and monthly sales.

## Common Table Expressions

* Breaking complex queries into readable steps
* Creating intermediate result sets
* Ranking records before filtering
* Aggregating data before further analysis

CTEs are used throughout the project to make complex logic easier to understand and explain.

## Window Functions

* `ROW_NUMBER()`
* `DENSE_RANK()`
* `NTILE()`
* `LAG()`
* `SUM() OVER`
* `AVG() OVER`
* `COUNT() OVER`

Window functions are used for ranking, customer transaction numbering, duplicate removal, previous-order comparison, cumulative sales, and moving averages.

## Date Functions

* Date filtering
* Date arithmetic
* `INTERVAL`
* `EXTRACT()`
* `TO_CHAR()`
* Monthly reporting

Date logic is used to filter Q2 2024 orders, calculate ship dates, and create monthly sales reports.

## Recursive CTEs

* Dynamic range generation
* Spending bracket creation
* Customer segmentation

Recursive CTEs are used to generate flexible `$10` customer spending brackets based on the data.

---

# Case Studies Included

| #  | Case Study                            | Main Concepts                                           |
| -- | ------------------------------------- | ------------------------------------------------------- |
| 01 | Data Quality Check: Missing Products  | `FULL JOIN`, `NULL` filtering, data reconciliation      |
| 02 | Similar Product Prices                | Self join, `ABS()`, pairwise comparison                 |
| 03 | Price Deviation From Average          | `AVG() OVER`, calculated columns                        |
| 04 | Products by Factory                   | `COUNT() OVER`, `PARTITION BY`                          |
| 05 | Products Cheaper Than Wicked Choccy's | CTE, `MIN()`, comparison filtering                      |
| 06 | Large Orders Over $200                | Joins, aggregation, CTEs, `COUNT() OVER`                |
| 07 | Customer Transaction Number           | `ROW_NUMBER()`, customer-level sequencing               |
| 08 | Product Popularity Rank               | `DENSE_RANK()`, ranking within orders                   |
| 09 | Second Most Popular Product           | CTE, ranking, filtering ranked results                  |
| 10 | Customer Order Change Over Time       | `LAG()`, order-level aggregation                        |
| 11 | Top 1 Percent Customers               | `NTILE(100)`, customer segmentation                     |
| 12 | Customer Spending Brackets            | Recursive CTE, range bucketing                          |
| 13 | Q2 2024 Orders With Ship Date         | Date filtering, `INTERVAL`                              |
| 14 | Student Duplicate Records             | `ROW_NUMBER()`, duplicate removal                       |
| 15 | Student Highest Grade                 | `DENSE_RANK()`, top record per group                    |
| 16 | Department Grade Summary              | `CASE`, conditional aggregation, pivot-style summary    |
| 17 | Monthly Sales Moving Average          | Time-series aggregation, cumulative sum, moving average |

---

# Business Problems Solved

This project covers several common analytics scenarios.

## Data Quality

The project includes queries that identify missing or duplicate records.

Examples:

* Products that exist in one table but not another
* Duplicate student records

These queries demonstrate how SQL can be used to improve data reliability before reporting.

## Sales Analysis

The project includes sales-focused queries that calculate order values, customer spending, and sales trends.

Examples:

* Orders over `$200`
* Top 1% of customers by spending
* Monthly sales and moving averages
* Customer spending brackets

These queries show how SQL can support sales reporting, customer segmentation, and revenue analysis.

## Product Analysis

The project includes product-focused queries that help evaluate pricing, popularity, and factory production.

Examples:

* Products with similar prices
* Products above or below average price
* Products produced by each factory
* Product popularity within each order

These queries show how SQL can support product strategy, pricing reviews, and inventory planning.

## Customer Behavior

The project includes customer-focused queries that track purchase patterns over time.

Examples:

* Customer transaction numbers
* Change in order units from one order to the next
* Customer spending segmentation

These queries demonstrate how SQL can help analyze customer journeys and repeat purchase behavior.

## Academic Reporting

The project also includes school reporting examples.

Examples:

* Removing duplicate student records
* Finding each student's highest grade
* Summarizing average grades by department and grade level

These queries show how SQL patterns can be applied beyond sales and business data.

---

# Tools Used

* PostgreSQL
* pgAdmin 4
* SQL
* GitHub

---

# Repository Structure

```text
sql-analytics-case-studies/
│
├── README.md
├── portfolio_summary.md
│
├── data/
│   ├── README.md
│   ├── data_dictionary.md
│   └── sample_data_note.md
│
├── schema/
│   ├── README.md
│   ├── create_tables.sql
│   └── entity_relationship_notes.md
│
├── queries/
│   ├── 01_data_quality_missing_products/
│   ├── 02_similar_product_prices/
│   ├── 03_price_deviation_from_average/
│   ├── 04_products_by_factory/
│   ├── 05_products_cheaper_than_wicked_choccy/
│   ├── 06_large_orders_over_200/
│   ├── 07_customer_transaction_number/
│   ├── 08_product_popularity_rank/
│   ├── 09_second_most_popular_product/
│   ├── 10_customer_order_change_over_time/
│   ├── 11_top_1_percent_customers/
│   ├── 12_customer_spending_brackets/
│   ├── 13_q2_2024_orders_with_ship_date/
│   ├── 14_student_duplicate_records/
│   ├── 15_student_highest_grade/
│   ├── 16_department_grade_summary/
│   └── 17_monthly_sales_moving_average/
│
└── concepts/
    ├── joins.md
    ├── ctes.md
    ├── window_functions.md
    ├── recursive_ctes.md
    ├── date_functions.md
    └── ranking_functions.md
```

---

# Why This Project Matters

SQL is not only about writing queries.

In real analytics work, SQL is used to understand business questions, identify the right data, apply the correct logic, and produce outputs that stakeholders can use.

This project demonstrates that full process.

Each case study starts with a business request and turns it into a structured SQL solution.

That makes the project relevant for roles such as:

* Data Analyst
* Business Analyst
* Business Intelligence Analyst
* Analytics Engineer
* Reporting Analyst
* Data Science student or intern

---

# Key Strengths of the Project

## 1. Business-First Structure

Each query is based on a stakeholder-style request.

This shows the ability to understand business needs, not just write technical SQL.

## 2. Clean Query Organization

Each case study is separated into its own folder with:

* `problem.md`
* `solution.sql`
* `explanation.md`

This makes the repository easy to navigate and professional.

## 3. Strong SQL Coverage

The project covers beginner, intermediate, and advanced SQL concepts.

It includes joins, aggregations, CTEs, window functions, recursive CTEs, ranking functions, and date logic.

## 4. Clear Explanations

Each solution includes a step-by-step explanation.

This shows that the logic is understood and can be communicated clearly.

## 5. Portfolio-Friendly Presentation

The repository is structured as a professional SQL analytics portfolio, not just a folder of practice answers.

---

# Important Data Note

The original learning exercises were completed using a PostgreSQL database in pgAdmin 4.

The original schema and dataset may come from a course-provided learning environment.

To respect data ownership, this repository focuses on:

* Original SQL solutions
* Query explanations
* Business logic
* Documentation
* A simplified mock schema for practice

The project should not redistribute proprietary course data unless permission is explicitly granted by the course provider.

---

# Future Improvements

Possible future improvements include:

* Creating a fully original mock dataset
* Adding sample query outputs
* Adding screenshots from pgAdmin
* Adding an entity relationship diagram
* Adding performance notes for selected queries
* Creating a dashboard based on selected outputs
* Adding a second version of some queries optimized for multi-year datasets
* Adding tests or validation queries for the mock schema

---

# Summary

This project demonstrates practical SQL analytics skills through 17 business-style case studies.

It shows the ability to:

* Translate stakeholder requests into SQL
* Join and clean data
* Calculate business metrics
* Rank and segment records
* Analyze customer behavior
* Build time-series sales reports
* Explain technical logic clearly

Overall, this repository is designed to serve as a polished SQL portfolio project for analytics, business intelligence, and data-related roles.
