```sql
/*
    Case Study 15: Student Highest Grade

    Business Question:
    What is each student's highest grade for the semester,
    and which class was it earned in?

    Goal:
    Rank each student's grade records from highest to lowest,
    then return only the top-ranked grade record.

    SQL Concepts:
    - JOIN
    - CTE
    - DENSE_RANK()
    - Window function
    - PARTITION BY
    - ORDER BY
    - Filtering ranked results
*/

WITH ranked_student_grades AS (
    SELECT
        sg.student_id,
        s.student_name,
        sg.department,
        sg.class_id,
        sg.final_grade,
        DENSE_RANK() OVER (
            PARTITION BY sg.student_id
            ORDER BY sg.final_grade DESC
        ) AS grade_rank
    FROM student_grades AS sg
    INNER JOIN students AS s
        ON sg.student_id = s.id
)

SELECT
    student_id,
    student_name,
    department,
    class_id,
    final_grade
FROM ranked_student_grades
WHERE grade_rank = 1
ORDER BY
    student_name,
    student_id,
    final_grade DESC,
    class_id;
```
