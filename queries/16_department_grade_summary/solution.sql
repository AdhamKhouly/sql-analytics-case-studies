```sql
/*
    Case Study 16: Department Grade Summary

    Business Question:
    What is the average final grade for each department and grade level?

    Goal:
    Create a pivot-style summary table where each row represents a
    student standing and each department appears as a separate column.

    SQL Concepts:
    - CTE
    - JOIN
    - CASE
    - Conditional aggregation
    - AVG()
    - ROUND()
    - COALESCE()
    - GROUP BY
*/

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
    COALESCE(
        ROUND(AVG(CASE WHEN department = 'General' THEN final_grade END), 2),
        0
    ) AS general,
    COALESCE(
        ROUND(AVG(CASE WHEN department = 'Math' THEN final_grade END), 2),
        0
    ) AS math,
    COALESCE(
        ROUND(AVG(CASE WHEN department = 'Humanities' THEN final_grade END), 2),
        0
    ) AS humanities,
    COALESCE(
        ROUND(AVG(CASE WHEN department = 'Science' THEN final_grade END), 2),
        0
    ) AS science
FROM standing_grades
GROUP BY
    standing,
    grade_level
ORDER BY
    grade_level;
```
