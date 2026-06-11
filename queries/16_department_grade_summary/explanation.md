# Explanation

## Query Purpose

This query creates a summary table showing the average final grade by student standing and department.

The stakeholder wants to compare average grades across departments and grade levels.

The final output is a pivot-style report where:

* Each row is a student standing
* Each department is shown as a separate column
* Each value is the average grade for that standing and department

---

# Step-by-Step Logic

## 1. Join students to their grades

```sql
FROM students AS s
LEFT JOIN student_grades AS sg
    ON s.id = sg.student_id
```

The `students` table contains student information, including grade level.

The `student_grades` table contains class grades and departments.

The query joins these tables so that each grade can be connected to the student's grade level.

A `LEFT JOIN` is used so students can still appear even if they do not have a matching grade record.

---

## 2. Convert numeric grade levels into standings

```sql
CASE
    WHEN s.grade_level = 9 THEN 'Freshman'
    WHEN s.grade_level = 10 THEN 'Sophomore'
    WHEN s.grade_level = 11 THEN 'Junior'
    WHEN s.grade_level = 12 THEN 'Senior'
    ELSE 'Unknown'
END AS standing
```

This `CASE` statement converts numeric grade levels into readable labels.

For example:

| grade_level | standing  |
| ----------: | --------- |
|           9 | Freshman  |
|          10 | Sophomore |
|          11 | Junior    |
|          12 | Senior    |

This makes the output easier for stakeholders to understand.

---

## 3. Store the cleaned data in a CTE

```sql
WITH standing_grades AS (
    SELECT
        CASE
            WHEN s.grade_level = 9 THEN 'Freshman'
            WHEN s.grade_level = 10 THEN 'Sophomore'
            WHEN s.grade_level = 11 THEN 'Junior'
            WHEN s.grade_level = 12 THEN 'Senior'
            ELSE 'Unknown'
        END AS standing,
        s.grade_level,
        sg.department,
        sg.final_grade
    FROM students AS s
    LEFT JOIN student_grades AS sg
        ON s.id = sg.student_id
)
```

The CTE creates a cleaner intermediate table.

It contains:

* Student standing
* Numeric grade level
* Department
* Final grade

This makes the final aggregation easier to read.

---

## 4. Calculate the General department average

```sql
AVG(CASE WHEN department = 'General' THEN final_grade END) AS general
```

This is conditional aggregation.

The `CASE` expression returns `final_grade` only when the department is `General`.

For all other departments, it returns `NULL`.

Then `AVG()` calculates the average only for the matching department.

---

## 5. Repeat the same logic for each department

```sql
AVG(CASE WHEN department = 'Math' THEN final_grade END) AS math
AVG(CASE WHEN department = 'Humanities' THEN final_grade END) AS humanities
AVG(CASE WHEN department = 'Science' THEN final_grade END) AS science
```

Each department gets its own conditional average.

This creates a pivot-style table without needing a special pivot function.

---

## 6. Round the averages

```sql
ROUND(AVG(CASE WHEN department = 'Math' THEN final_grade END), 2)
```

`ROUND(..., 2)` rounds each department average to two decimal places.

This makes the report cleaner and easier to read.

---

## 7. Replace missing averages with zero

```sql
COALESCE(
    ROUND(AVG(CASE WHEN department = 'Science' THEN final_grade END), 2),
    0
) AS science
```

If a standing has no grades for a department, the average would normally return `NULL`.

`COALESCE()` replaces that `NULL` with `0`.

This keeps the report visually complete.

Important note: In some real reporting situations, leaving the value as `NULL` may be more accurate than showing `0`, because `0` could be interpreted as an actual average grade.

For this project, `0` is used to create a complete summary table.

---

## 8. Group by standing and grade level

```sql
GROUP BY
    standing,
    grade_level
```

The query groups the results by student standing.

The numeric `grade_level` is also included so the final output can be sorted in the correct school order.

---

## 9. Sort the report by grade level

```sql
ORDER BY
    grade_level;
```

Sorting by `grade_level` keeps the output in the natural order:

```text
Freshman
Sophomore
Junior
Senior
```

This is better than alphabetical sorting, which would not match the school progression.

---

# Final Output

The query returns:

| Column       | Meaning                                   |
| ------------ | ----------------------------------------- |
| `standing`   | Student standing based on grade level     |
| `general`    | Average final grade in General classes    |
| `math`       | Average final grade in Math classes       |
| `humanities` | Average final grade in Humanities classes |
| `science`    | Average final grade in Science classes    |

---

# How to Interpret the Results

Example:

| standing  | general |  math | humanities | science |
| --------- | ------: | ----: | ---------: | ------: |
| Freshman  |   85.50 | 91.25 |      88.00 |   90.75 |
| Sophomore |   87.00 | 89.50 |      92.25 |   86.40 |

This means Freshman students had an average Math grade of `91.25`, while Sophomore students had an average Math grade of `89.50`.

---

# Why This Is a Good Analytics Query

This query is useful because it transforms row-level grade records into a clean summary report.

In real analytics work, stakeholders often want reports that compare groups across categories.

This query demonstrates how to:

* Join student and grade data
* Create readable category labels
* Aggregate by group
* Build a pivot-style output
* Handle missing values
* Sort results in a business-friendly order

This pattern can be reused for many reporting tasks, such as:

* Average sales by region and product category
* Revenue by month and department
* Customer counts by segment and channel
* Performance scores by team and period

---

# Why Conditional Aggregation Is Used

The original data is stored in a long format.

Example:

| standing  | department | final_grade |
| --------- | ---------- | ----------: |
| Freshman  | Math       |          92 |
| Freshman  | Science    |          88 |
| Sophomore | Math       |          89 |

The stakeholder wants a wide summary table.

Example:

| standing  | math | science |
| --------- | ---: | ------: |
| Freshman  |   92 |      88 |
| Sophomore |   89 |    NULL |

Conditional aggregation is used to transform the long data into this wide format.

---

# Alternative Version Without Replacing `NULL`

In some cases, it is better to leave missing department averages as `NULL` instead of replacing them with `0`.

```sql
WITH standing_grades AS (
    SELECT
        CASE
            WHEN s.grade_level = 9 THEN 'Freshman'
            WHEN s.grade_level = 10 THEN 'Sophomore'
            WHEN s.grade_level = 11 THEN 'Junior'
            WHEN s.grade_level = 12 THEN 'Senior'
            ELSE 'Unknown'
        END AS standing,
        s.grade_level,
        sg.department,
        sg.final_grade
    FROM students AS s
    LEFT JOIN student_grades AS sg
        ON s.id = sg.student_id
)

SELECT
    standing,
    ROUND(AVG(CASE WHEN department = 'General' THEN final_grade END), 2) AS general,
    ROUND(AVG(CASE WHEN department = 'Math' THEN final_grade END), 2) AS math,
    ROUND(AVG(CASE WHEN department = 'Humanities' THEN final_grade END), 2) AS humanities,
    ROUND(AVG(CASE WHEN department = 'Science' THEN final_grade END), 2) AS science
FROM standing_grades
GROUP BY
    standing,
    grade_level
ORDER BY
    grade_level;
```

This version may be better when a missing value should mean “no grades available” rather than `0`.

The main solution uses `COALESCE()` because it matches a clean dashboard-style summary table.
