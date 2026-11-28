-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 04_views.sql (Task 6)
-- Reporting view: staff list for HR (joins 4 tables)
CREATE OR REPLACE VIEW vw_employee_directory AS
SELECT e.employee_id, e.name, e.job_title, d.dept_name, s.name AS supervisor, e.hire_date, p.performance_rating
FROM employees e JOIN departments d ON d.dept_code = e.dept_code
LEFT JOIN supervisors s ON s.supervisor_id = d.supervisor_id
LEFT JOIN productivity_records p ON p.employee_id = e.employee_id;

-- Summary view (GROUP BY): attendance per department
CREATE OR REPLACE VIEW vw_attendance_by_department AS
SELECT d.dept_name, COUNT(*) AS records,
       SUM(CASE WHEN a.status = 'Late' THEN 1 ELSE 0 END) AS late_days,
       SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END) AS absent_days,
       ROUND(AVG(CASE WHEN a.status <> 'Absent' THEN a.hours_worked END), 2) AS avg_hours
FROM attendance a JOIN employees e ON e.employee_id = a.employee_id
JOIN departments d ON d.dept_code = e.dept_code GROUP BY d.dept_name;

-- Summary view (GROUP BY): task progress per department
CREATE OR REPLACE VIEW vw_task_progress AS
SELECT d.dept_name, COUNT(*) AS total_tasks,
       SUM(CASE WHEN t.status = 'Completed' THEN 1 ELSE 0 END) AS completed,
       ROUND(100 * SUM(CASE WHEN t.status = 'Completed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS completion_pct
FROM tasks t JOIN employees e ON e.employee_id = t.employee_id
JOIN departments d ON d.dept_code = e.dept_code GROUP BY d.dept_name;

-- Protected view: WITH READ ONLY, hides contact e-mail; nobody can change data through it
CREATE OR REPLACE VIEW vw_staff_public AS
SELECT e.employee_id, e.name, e.job_title, d.dept_name
FROM employees e JOIN departments d ON d.dept_code = e.dept_code WITH READ ONLY;
