-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 03_indexes.sql (Task 5). All indexes are stored in the Phase III index tablespace wftrack_idx.
-- Already indexed by unique constraints: attendance.employee_id (uq_attendance_emp_date), departments.supervisor_id (uq_departments_supervisor_id).
CREATE INDEX idx_employees_dept_code       ON employees (dept_code)              TABLESPACE wftrack_idx;  -- FK; joins employee-department
CREATE INDEX idx_tasks_employee_id         ON tasks (employee_id)                TABLESPACE wftrack_idx;  -- FK; joins and cascade delete
CREATE INDEX idx_productivity_employee_id  ON productivity_records (employee_id) TABLESPACE wftrack_idx;  -- FK
CREATE INDEX idx_attendance_date_status    ON attendance (attendance_date, status) TABLESPACE wftrack_idx; -- composite; daily absence/late reports
CREATE INDEX idx_tasks_status_due_date     ON tasks (status, due_date)           TABLESPACE wftrack_idx;  -- composite; overdue open tasks
CREATE INDEX idx_employees_upper_name      ON employees (UPPER(name))            TABLESPACE wftrack_idx;  -- function-based; case-insensitive search
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

-- Execution plan comparison (run BEFORE creating idx_attendance_date_status, then again after):
EXPLAIN PLAN FOR SELECT COUNT(*) FROM attendance WHERE attendance_date = DATE '2025-04-15' AND status = 'Absent';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
-- before: TABLE ACCESS FULL | ATTENDANCE      after: INDEX RANGE SCAN | IDX_ATTENDANCE_DATE_STATUS (cost 1)
