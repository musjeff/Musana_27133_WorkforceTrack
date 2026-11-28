-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- test_queries.sql: join, GROUP BY, subquery and views (results shown in screenshots 17 and 21)
SELECT d.dept_code, d.dept_name, s.name AS supervisor, COUNT(e.employee_id) AS employees
FROM departments d JOIN supervisors s ON s.supervisor_id = d.supervisor_id
LEFT JOIN employees e ON e.dept_code = d.dept_code GROUP BY d.dept_code, d.dept_name, s.name ORDER BY d.dept_code;
SELECT d.dept_name, ROUND(AVG(CASE WHEN a.status <> 'Absent' THEN a.hours_worked END), 2) AS avg_hours,
       SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END) AS absences
FROM attendance a JOIN employees e ON e.employee_id = a.employee_id JOIN departments d ON d.dept_code = e.dept_code
GROUP BY d.dept_name ORDER BY d.dept_name;
SELECT e.employee_id, e.name FROM employees e
WHERE (SELECT AVG(a.hours_worked) FROM attendance a WHERE a.employee_id = e.employee_id AND a.status <> 'Absent')
    > (SELECT AVG(hours_worked) FROM attendance WHERE status <> 'Absent') FETCH FIRST 5 ROWS ONLY;
SELECT * FROM vw_employee_directory FETCH FIRST 5 ROWS ONLY;
SELECT * FROM vw_attendance_by_department;
SELECT * FROM vw_task_progress;
SELECT * FROM vw_staff_public FETCH FIRST 5 ROWS ONLY;
UPDATE vw_staff_public SET job_title = 'Changed' WHERE employee_id = 1001;   -- ORA-42399 (read-only view)
