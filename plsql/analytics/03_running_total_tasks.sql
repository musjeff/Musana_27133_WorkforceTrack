-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- Business question: how many tasks has each department completed so far (running total by day)?
-- Decision: the manager sees whether a department is on track during the month or falling behind.
SELECT dept_name, completed_date, tasks_that_day,
       SUM(tasks_that_day) OVER (PARTITION BY dept_name ORDER BY completed_date) AS running_total
FROM (
    SELECT d.dept_name, t.completed_date, COUNT(*) AS tasks_that_day
    FROM tasks t
    JOIN employees e ON e.employee_id = t.employee_id
    JOIN departments d ON d.dept_code = e.dept_code
    WHERE t.status = 'Completed' AND t.completed_date IS NOT NULL
    GROUP BY d.dept_name, t.completed_date
)
ORDER BY dept_name, completed_date
FETCH FIRST 20 ROWS ONLY;
-- Result: for each department the number of tasks completed per day and the running total, which only goes up; the last row of a department is its total so far.
