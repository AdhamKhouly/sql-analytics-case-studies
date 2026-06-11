# Sample Data Note

This repository is designed to showcase SQL analytics skills through realistic business case studies.

The original work was completed using a PostgreSQL database in pgAdmin 4. The exercises included business-style scenarios involving product sales, customer orders, factories, pricing, student records, and academic grades.

## Why the Full Dataset Is Not Included

The original dataset and table creation scripts may come from a course-provided environment.

To respect data ownership and avoid redistributing course materials, this repository does not include the full raw dataset unless permission is explicitly granted by the course provider.

The focus of this repository is on:

* SQL query logic
* Business problem-solving
* Analytical thinking
* Query explanations
* Reusable SQL patterns

## How Someone Can Recreate Similar Data

To run the queries, create PostgreSQL tables with similar columns to the ones documented in `data_dictionary.md`.

At minimum, the candy business case studies require:

* `products`
* `orders`

The student records case studies require:

* `students`
* `student_grades`

## Recommended Practice Dataset Format

A small mock dataset can be created with the following structure.

### `products`

| product_id | product_name  | unit_price | factory   |
| ---------- | ------------- | ---------: | --------- |
| 1          | Chocolate Bar |       1.25 | Factory A |
| 2          | Gummy Bears   |       0.95 | Factory B |
| 3          | Caramel Bites |       1.10 | Factory A |

### `orders`

| order_id | customer_id | product_id | transaction_id | order_date | units |
| -------- | ----------- | ---------- | -------------- | ---------- | ----: |
| 1001     | C001        | 1          | T001           | 2024-01-15 |     5 |
| 1001     | C001        | 2          | T002           | 2024-01-15 |     3 |
| 1002     | C002        | 3          | T003           | 2024-02-10 |     7 |

### `students`

| id | student_name | email                                       | grade_level |
| -- | ------------ | ------------------------------------------- | ----------: |
| 1  | Alex Carter  | [alex@example.com](mailto:alex@example.com) |           9 |
| 2  | Maya Lee     | [maya@example.com](mailto:maya@example.com) |          10 |
| 3  | Omar Hassan  | [omar@example.com](mailto:omar@example.com) |          11 |

### `student_grades`

| student_id | department | class_id | final_grade |
| ---------- | ---------- | -------- | ----------: |
| 1          | Math       | MATH101  |          92 |
| 1          | Science    | SCI101   |          88 |
| 2          | Humanities | HUM101   |          95 |

## Suggested Future Improvement

A future version of this repository could include a fully original mock dataset created from scratch.

That would make the repository fully reproducible while avoiding any issues with course-provided data.
