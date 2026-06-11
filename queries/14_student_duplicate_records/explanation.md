# Explanation

## Query Purpose

This query removes duplicate student records from a student report.

The stakeholder wants a clean list of students and emails, excluding duplicate records.

The solution keeps one record for each unique combination of `student_name` and `email`.

---

# Step-by-Step Logic

## 1. Create a CTE for ranked student records

```sql
WITH ranked_students AS (
    SELECT
        id,
        student_name,
        email,
        ROW_NUMBER() OVER (
            PARTITION BY student_name, email
            ORDER BY id
        ) AS duplicate_rank
    FROM students
)
```

The CTE creates a temporary result set called `ranked_students`.

This result includes each student record and assigns a rank to records that share the same student name and email.

---

## 2. Identify duplicate groups

```sql
PARTITION BY student_name, email
```

This tells SQL to group records by matching `student_name` and `email`.

If two records have the same student name and email, they belong to the same duplicate group.

For example:

| id | student_name | email                                       | duplicate_rank |
| -: | ------------ | ------------------------------------------- | -------------: |
|  1 | Alex Carter  | [alex@example.com](mailto:alex@example.com) |              1 |
|  7 | Alex Carter  | [alex@example.com](mailto:alex@example.com) |              2 |

Both rows represent the same student based on name and email.

---

## 3. Choose which record to keep

```sql
ORDER BY id
```

Inside each duplicate group, the records are ordered by `id`.

The lowest `id` receives rank `1`.

This means the query keeps the earliest student record and excludes later duplicate records.

---

## 4. Assign a row number to each record

```sql
ROW_NUMBER() OVER (
    PARTITION BY student_name, email
    ORDER BY id
) AS duplicate_rank
```

`ROW_NUMBER()` assigns a unique number to each row inside the duplicate group.

The first record gets `1`.

Any duplicate records get `2`, `3`, and so on.

---

## 5. Keep only the first record

```sql
WHERE duplicate_rank = 1
```

The outer query filters the ranked records.

Only records with `duplicate_rank = 1` are returned.

This removes duplicate records from the final report.

---

## 6. Sort the clean report

```sql
ORDER BY
    student_name,
    email,
    id;
```

The output is sorted by student name, email, and ID.

This makes the report easier to read and review.

---

# Final Output

The query returns:

| Column         | Meaning                                    |
| -------------- | ------------------------------------------ |
| `id`           | Student record ID kept in the clean report |
| `student_name` | Student's full name                        |
| `email`        | Student's email address                    |

---

# Why This Is a Good Data Cleaning Query

This query is useful because it solves a common data quality problem: duplicate records.

In real analytics work, duplicate records can affect:

* Counts
* Reports
* Emails
* Dashboards
* Joins
* Student or customer profiles

Using `ROW_NUMBER()` is a clean and reliable way to keep one record while excluding duplicate rows.

---

# Why Use `ROW_NUMBER()`?

`ROW_NUMBER()` is useful because it gives each duplicate record a clear position.

For each duplicate group:

```text
1 = record to keep
2 or higher = duplicate records to exclude
```

This makes the logic easy to understand and easy to modify later.

For example, if the business wanted to keep the most recent record instead of the earliest, the query could change from:

```sql
ORDER BY id
```

to:

```sql
ORDER BY id DESC
```

---

# Alternative: Show Only the Duplicate Records

If the business wanted to review the duplicate records instead of removing them, the filter could be changed to:

```sql
WHERE duplicate_rank > 1
```

Example:

```sql
WITH ranked_students AS (
    SELECT
        id,
        student_name,
        email,
        ROW_NUMBER() OVER (
            PARTITION BY student_name, email
            ORDER BY id
        ) AS duplicate_rank
    FROM students
)

SELECT
    id,
    student_name,
    email,
    duplicate_rank
FROM ranked_students
WHERE duplicate_rank > 1
ORDER BY
    student_name,
    email,
    duplicate_rank;
```

This would return only the extra duplicate records that need to be reviewed or removed.

---

# Alternative: Count Duplicate Groups

If the business wanted to know which students have more than one record, the query could be written as:

```sql
SELECT
    student_name,
    email,
    COUNT(*) AS number_of_records
FROM students
GROUP BY
    student_name,
    email
HAVING COUNT(*) > 1
ORDER BY
    number_of_records DESC,
    student_name;
```

This version summarizes duplicate groups but does not return the cleaned student list.

The main solution is better for the stakeholder request because they asked for a report that excludes duplicate records.
