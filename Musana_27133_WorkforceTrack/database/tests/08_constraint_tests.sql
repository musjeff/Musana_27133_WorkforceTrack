-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 08_constraint_tests.sql (Task 3): each statement after the 3 valid inserts must be rejected. Ends with ROLLBACK.
INSERT INTO supervisors VALUES (1, 'Test Supervisor');
INSERT INTO departments VALUES ('TST', 'Test Dept', 1);
INSERT INTO employees VALUES (9001, 'Test Employee', 'Tester', 'TST', DATE '2025-01-01', 'test@x.com');
INSERT INTO supervisors VALUES (1, 'Duplicate');                              -- ORA-00001 PK_SUPERVISORS
INSERT INTO supervisors VALUES (2, NULL);                                     -- ORA-01400 NOT NULL
INSERT INTO employees VALUES (9002, 'Other', 'Tester', 'TST', DATE '2025-01-01', 'test@x.com'); -- ORA-00001 UQ_EMPLOYEES_CONTACT
INSERT INTO tasks (employee_id, task_title, status) VALUES (9001, 'x', 'Done'); -- ORA-02290 CK_TASKS_STATUS
INSERT INTO attendance (employee_id, attendance_date, status) VALUES (8888, DATE '2025-05-04', 'Present'); -- ORA-02291 FK_ATTENDANCE_EMPLOYEES
INSERT INTO tasks (employee_id, task_title) VALUES (9001, 'Default test');    -- DEFAULT: status Pending, assigned_date today
SELECT task_title, status, assigned_date FROM tasks WHERE task_title = 'Default test';
ROLLBACK;
SELECT constraint_name, constraint_type, table_name, status, validated FROM user_constraints ORDER BY table_name, constraint_type;
