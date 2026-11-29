-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- Business question: who are the top 3 employees by productivity score in each department?
-- Decision: the supervisor knows whom to reward and which departments have weak performers.
SELECT dept_name, name, productivity_score, dept_rank
FROM (
    SELECT d.dept_name, e.name, p.productivity_score,
           RANK() OVER (PARTITION BY d.dept_name ORDER BY p.productivity_score DESC) AS dept_rank
    FROM employees e
    JOIN departments d ON d.dept_code = e.dept_code
    JOIN productivity_records p ON p.employee_id = e.employee_id
)
WHERE dept_rank <= 3
ORDER BY dept_name, dept_rank, name;
-- What I saw (write 1-2 lines in your own words):
