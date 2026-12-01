-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 07_load_tables.sql (Task 9): parents first, children after. Attendance, tasks and public_holidays are GENERATED
-- (not in the Kaggle data) by database/dml/generate_attendance_tasks.py after this script.
CREATE TABLE stg_selected AS                                                          -- 300 rows: stratified sample of the clean employees
SELECT * FROM (SELECT c.*, ROW_NUMBER() OVER (PARTITION BY dept_name ORDER BY empid) AS rn FROM stg_employee_clean c)
WHERE rn <= CASE dept_name WHEN 'Production' THEN 82 WHEN 'IT/IS' THEN 70 WHEN 'Sales' THEN 60
                           WHEN 'Software Engineering' THEN 51 WHEN 'Admin Offices' THEN 32 ELSE 5 END;
INSERT INTO supervisors (supervisor_id, name)                                         -- 6 rows: one supervisor per department (simplification)
SELECT ROW_NUMBER() OVER (ORDER BY dept_name), supervisor FROM stg_selected WHERE rn = 1;
INSERT INTO departments (dept_code, dept_name, supervisor_id)                         -- 6 rows
SELECT CASE f.dept_name WHEN 'Production' THEN 'PROD' WHEN 'IT/IS' THEN 'ITIS' WHEN 'Sales' THEN 'SALES'
                        WHEN 'Software Engineering' THEN 'SWE' WHEN 'Admin Offices' THEN 'ADMIN' ELSE 'EXEC' END,
       f.dept_name, s.supervisor_id
FROM stg_selected f JOIN supervisors s ON s.name = f.supervisor WHERE f.rn = 1;
INSERT INTO employees (employee_id, name, job_title, dept_code, hire_date, contact)    -- 300 rows
SELECT e.empid, e.name, e.title, d.dept_code, e.hire_date, e.contact FROM stg_selected e JOIN departments d ON d.dept_name = e.dept_name;
INSERT INTO productivity_records (employee_id, productivity_score, performance_rating) -- 300 rows: 60% rating + 40% engagement, out of 100
SELECT empid, sc, CASE WHEN sc >= 85 THEN 'A' WHEN sc >= 70 THEN 'B' WHEN sc >= 55 THEN 'C' ELSE 'D' END
FROM (SELECT empid, ROUND((rating / 5 * 0.6 + engagement / 5 * 0.4) * 100, 2) AS sc FROM stg_selected);
COMMIT;
-- Spread: D 122, C 111, B 54, A 13.  Then run generate_attendance_tasks.py: public_holidays 8, attendance 5700, tasks 891.
