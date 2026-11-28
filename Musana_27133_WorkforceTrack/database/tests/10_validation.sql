-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 10_validation.sql (Task 10)
SELECT 'stg_employee_raw' AS tbl, COUNT(*) AS n FROM stg_employee_raw UNION ALL SELECT 'stg_employee_clean', COUNT(*) FROM stg_employee_clean UNION ALL
SELECT 'stg_selected', COUNT(*) FROM stg_selected UNION ALL SELECT 'employees', COUNT(*) FROM employees UNION ALL
SELECT 'departments', COUNT(*) FROM departments UNION ALL SELECT 'productivity_records', COUNT(*) FROM productivity_records;
-- expected 2998, 1466, 300, 300, 6, 300 (2 duplicates removed; only Active without exit date; 300 selected)
SELECT (SELECT COUNT(*) FROM employees e WHERE NOT EXISTS (SELECT 1 FROM departments d WHERE d.dept_code = e.dept_code)) AS emp_orphans,
       (SELECT COUNT(*) FROM attendance a WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.employee_id = a.employee_id)) AS att_orphans,
       (SELECT COUNT(*) FROM tasks t WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.employee_id = t.employee_id)) AS task_orphans,
       (SELECT COUNT(*) FROM productivity_records p WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.employee_id = p.employee_id)) AS prod_orphans FROM dual;  -- all 0
SELECT COUNT(*) FROM user_constraints WHERE status <> 'ENABLED' OR validated <> 'VALIDATED';                                                            -- 0
SELECT COUNT(*) AS system_named FROM user_constraints WHERE constraint_name LIKE 'SYS%';                                                                -- 0
