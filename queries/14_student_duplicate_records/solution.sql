```sql
/*
    Case Study 14: Student Duplicate Records

    Business Question:
    How can we remove duplicate student records from a student report?

    Goal:
    Return one record per unique student based on student_name and email,
    keeping the earliest student record ID.

    SQL Concepts:
    - CTE
    - ROW_NUMBER()
    - Window function
    - PARTITION BY
    - ORDER BY
    - Duplicate detection
*/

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
    email
FROM ranked_students
WHERE duplicate_rank = 1
ORDER BY
    student_name,
    email,
    id;
```
