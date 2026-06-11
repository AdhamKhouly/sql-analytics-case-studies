# Explanation

## Query Purpose

This query returns each student's highest grade for the semester and shows which class the grade was earned in.

The stakeholder wants both the grade and the class information, so the query cannot simply return the maximum grade per student. It also needs to preserve the class and department connected to that grade.

---

# Step-by-Step Logic

## 1. Join student grades to student details

```sql
FROM student_grades AS sg
INNER JOIN students AS s
    ON sg.student_id = s.id
```

The `student_grades` table contains grade records.

The `students` table contains student names.

The query joins these tables so each grade record can be shown with the student's name.

The join condition is:

```sql
sg.student_id = s.id
```

---

## 2. Create a CTE for ranked grades

```sql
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
```

The CTE creates a temporary result set where every grade record receives a rank for that student.

This makes it easy to filter for the highest grade in the final query.

---

## 3. Rank grades separately for each student

```sql
PARTITION BY sg.student_id
```

`PARTITION BY sg.student_id` tells SQL to restart the ranking for every student.

That means each student has their own grade ranking.

For example:

```text
Student 1:
Rank 1
Rank 2
Rank 3

Student 2:
Rank 1
Rank 2
```

Without this partition, SQL would rank grades across all students instead of ranking each student's grades separately.

---

## 4. Rank highest grades first

```sql
ORDER BY sg.final_grade DESC
```

This sorts each student's grades from highest to lowest.

The highest grade receives `grade_rank = 1`.

---

## 5. Use `DENSE_RANK()` to handle ties

```sql
DENSE_RANK() OVER (
    PARTITION BY sg.student_id
    ORDER BY sg.final_grade DESC
) AS grade_rank
```

`DENSE_RANK()` assigns the same rank to tied grades.

This matters because a student may earn the same highest grade in more than one class.

Example:

| student_id | class_id | final_grade | grade_rank |
| ---------: | -------- | ----------: | ---------: |
|          1 | MATH101  |          95 |          1 |
|          1 | SCI101   |          95 |          1 |
|          1 | HUM101   |          90 |          2 |

Both `MATH101` and `SCI101` are returned because they are tied for the student's highest grade.

---

## 6. Keep only the highest-grade rows

```sql
WHERE grade_rank = 1
```

The outer query filters the ranked records and keeps only rows where the grade rank equals `1`.

That returns each student's highest grade record.

If there is a tie, all tied highest-grade records are returned.

---

## 7. Sort the final report

```sql
ORDER BY
    student_name,
    student_id,
    final_grade DESC,
    class_id;
```

The output is sorted by student name and student ID.

The class ID is included as a final sort field to keep the output stable and easy to read.

---

# Final Output

The query returns:

| Column         | Meaning                                       |
| -------------- | --------------------------------------------- |
| `student_id`   | Unique student identifier                     |
| `student_name` | Student's full name                           |
| `department`   | Department where the highest grade was earned |
| `class_id`     | Class where the highest grade was earned      |
| `final_grade`  | Student's highest final grade                 |

---

# Why This Is a Good Analytics Query

This query is useful because it solves a common reporting problem: finding the top record within each group.

In this case, the group is each student, and the top record is the highest grade.

This pattern can be reused for many analytics tasks, such as:

* Highest grade by student
* Largest order by customer
* Most recent purchase by customer
* Best-performing product by category
* Highest sales month by region

---

# Why Not Just Use `MAX()`?

A simple query like this can find each student's highest grade:

```sql
SELECT
    student_id,
    MAX(final_grade) AS highest_grade
FROM student_grades
GROUP BY student_id;
```

However, this does not show which class the grade was earned in.

The stakeholder specifically asked for the highest grade and the class it was in.

That is why the solution uses a window function instead of only using `MAX()`.

---

# Alternative Approach Using `MAX()` and a Join

The result can also be created by calculating each student's maximum grade first, then joining back to the grade records.

```sql
WITH highest_grades AS (
    SELECT
        student_id,
        MAX(final_grade) AS highest_grade
    FROM student_grades
    GROUP BY
        student_id
)

SELECT
    sg.student_id,
    s.student_name,
    sg.department,
    sg.class_id,
    sg.final_grade
FROM student_grades AS sg
INNER JOIN highest_grades AS hg
    ON sg.student_id = hg.student_id
   AND sg.final_grade = hg.highest_grade
INNER JOIN students AS s
    ON sg.student_id = s.id
ORDER BY
    s.student_name,
    sg.student_id,
    sg.class_id;
```

This version also handles ties because it returns all grade records equal to the student's maximum grade.

However, the `DENSE_RANK()` solution is cleaner for a portfolio project because it clearly demonstrates ranking logic.
