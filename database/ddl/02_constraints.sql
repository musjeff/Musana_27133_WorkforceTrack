-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 02_constraints.sql (Phase IV, Tasks 3 and 4) - every constraint named; all ENABLED and VALIDATED (no DISABLE/NOVALIDATE used).

-- PRIMARY KEYS
ALTER TABLE supervisors          ADD CONSTRAINT pk_supervisors          PRIMARY KEY (supervisor_id);
ALTER TABLE departments          ADD CONSTRAINT pk_departments          PRIMARY KEY (dept_code);
ALTER TABLE employees            ADD CONSTRAINT pk_employees            PRIMARY KEY (employee_id);
ALTER TABLE attendance           ADD CONSTRAINT pk_attendance           PRIMARY KEY (attendance_id);
ALTER TABLE tasks                ADD CONSTRAINT pk_tasks                PRIMARY KEY (task_id);
ALTER TABLE productivity_records ADD CONSTRAINT pk_productivity_records PRIMARY KEY (record_id);
ALTER TABLE public_holidays      ADD CONSTRAINT pk_public_holidays      PRIMARY KEY (holiday_date);
ALTER TABLE audit_log            ADD CONSTRAINT pk_audit_log            PRIMARY KEY (audit_id);

-- UNIQUE
ALTER TABLE departments ADD CONSTRAINT uq_departments_dept_name     UNIQUE (dept_name);
ALTER TABLE departments ADD CONSTRAINT uq_departments_supervisor_id UNIQUE (supervisor_id);   -- one supervisor manages one department
ALTER TABLE employees   ADD CONSTRAINT uq_employees_contact         UNIQUE (contact);
ALTER TABLE attendance  ADD CONSTRAINT uq_attendance_emp_date       UNIQUE (employee_id, attendance_date); -- one record per employee per day

-- CHECK
ALTER TABLE attendance ADD CONSTRAINT ck_attendance_status    CHECK (status IN ('Present','Late','Absent'));
ALTER TABLE attendance ADD CONSTRAINT ck_attendance_hours     CHECK (hours_worked BETWEEN 0 AND 24);
ALTER TABLE attendance ADD CONSTRAINT ck_attendance_times     CHECK (check_out IS NULL OR check_in IS NULL OR check_out >= check_in);
ALTER TABLE tasks      ADD CONSTRAINT ck_tasks_status         CHECK (status IN ('Pending','In Progress','Completed'));
ALTER TABLE tasks      ADD CONSTRAINT ck_tasks_due_date       CHECK (due_date IS NULL OR due_date >= assigned_date);
ALTER TABLE tasks      ADD CONSTRAINT ck_tasks_completed_date CHECK (completed_date IS NULL OR completed_date >= assigned_date);
ALTER TABLE productivity_records ADD CONSTRAINT ck_productivity_score  CHECK (productivity_score BETWEEN 0 AND 100);
ALTER TABLE productivity_records ADD CONSTRAINT ck_productivity_rating CHECK (performance_rating IN ('A','B','C','D'));

-- FOREIGN KEYS with delete rules (Oracle has no ON UPDATE CASCADE)
ALTER TABLE departments ADD CONSTRAINT fk_departments_supervisors
    FOREIGN KEY (supervisor_id) REFERENCES supervisors (supervisor_id) ON DELETE SET NULL;
ALTER TABLE employees ADD CONSTRAINT fk_employees_departments
    FOREIGN KEY (dept_code) REFERENCES departments (dept_code);                        -- NO ACTION (default)
ALTER TABLE attendance ADD CONSTRAINT fk_attendance_employees
    FOREIGN KEY (employee_id) REFERENCES employees (employee_id) ON DELETE CASCADE;
ALTER TABLE tasks ADD CONSTRAINT fk_tasks_employees
    FOREIGN KEY (employee_id) REFERENCES employees (employee_id) ON DELETE CASCADE;
ALTER TABLE productivity_records ADD CONSTRAINT fk_productivity_records_employees
    FOREIGN KEY (employee_id) REFERENCES employees (employee_id);                      -- NO ACTION (default)

-- Oracle names the implicit NOT NULL constraints of identity columns SYS_C...; rename them to follow the naming convention.
BEGIN
  FOR r IN (SELECT c.constraint_name, c.table_name, cc.column_name
            FROM user_constraints c JOIN user_cons_columns cc ON cc.constraint_name = c.constraint_name
            WHERE c.constraint_type = 'C' AND c.constraint_name LIKE 'SYS%') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || r.table_name || ' RENAME CONSTRAINT ' || r.constraint_name ||
                      ' TO nn_' || LOWER(r.table_name) || '_' || LOWER(r.column_name);
  END LOOP;
END;
/
