-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 09_cascade_tests.sql (Task 4): demonstrates SET NULL, NO ACTION and CASCADE. Ends with ROLLBACK.
INSERT INTO supervisors VALUES (1, 'Test Supervisor');
INSERT INTO departments VALUES ('TST', 'Test Dept', 1);
INSERT INTO employees VALUES (9001, 'Test Employee', 'Tester', 'TST', DATE '2025-01-01', 'test@x.com');
INSERT INTO attendance (employee_id, attendance_date, status) VALUES (9001, DATE '2025-05-04', 'Present');
INSERT INTO tasks (employee_id, task_title) VALUES (9001, 'Test task');
INSERT INTO productivity_records (employee_id, productivity_score, performance_rating) VALUES (9001, 80, 'B');
-- A. SET NULL
DELETE FROM supervisors WHERE supervisor_id = 1;
SELECT dept_code, supervisor_id FROM departments WHERE dept_code = 'TST';       -- supervisor_id is NULL
-- B. NO ACTION: ORA-02292 FK_EMPLOYEES_DEPARTMENTS
DELETE FROM departments WHERE dept_code = 'TST';
-- C. NO ACTION: ORA-02292 FK_PRODUCTIVITY_RECORDS_EMPLOYEES
DELETE FROM employees WHERE employee_id = 9001;
-- D. CASCADE: attendance and tasks of the employee disappear (1,1 -> 0,0)
DELETE FROM productivity_records WHERE employee_id = 9001;
SELECT (SELECT COUNT(*) FROM attendance WHERE employee_id = 9001) AS att, (SELECT COUNT(*) FROM tasks WHERE employee_id = 9001) AS tsk FROM dual;
DELETE FROM employees WHERE employee_id = 9001;
SELECT (SELECT COUNT(*) FROM attendance WHERE employee_id = 9001) AS att, (SELECT COUNT(*) FROM tasks WHERE employee_id = 9001) AS tsk FROM dual;
ROLLBACK;
