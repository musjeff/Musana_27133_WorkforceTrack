# Data dictionary – WorkforceTrack (Phase IV, Oracle physical design)
Musana Jean Bosco · 27133 · Group C · PDB `c_27133_musana_wftrack_db` · schema `MUSANA_ADMIN` · tables in `wftrack_data`, indexes in `wftrack_idx`.
The ERD is `erd.png` (source `erd.dot`). Naming: `pk_`, `fk_`, `uq_`, `ck_`, `nn_` (not null), `idx_`, `vw_`.

## 1. Tables: purpose, normalisation, keys

### SUPERVISORS
- **Purpose:** the people who manage a department (one row per supervisor).
- **3NF:** every column depends only on `supervisor_id`. Supervisor data was moved out of EMPLOYEES because the supervisor depends on the department, not on the employee (transitive dependency removed in Phase II).
- **Keys:** surrogate PK `supervisor_id` (the raw data has only names, and names are not unique or stable).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| supervisor_id | NUMBER(10) | No | PK `pk_supervisors` | Identifier of the supervisor; numbers are short and never change. |
| name | VARCHAR2(100) | No | NN `nn_supervisors_name` | A supervisor without a name cannot be shown in reports. |

### DEPARTMENTS
- **Purpose:** the six departments of the organisation.
- **3NF:** `dept_name` and `supervisor_id` depend only on `dept_code`. This table exists to remove the transitive dependency `employee → department → supervisor`.
- **Keys:** natural PK `dept_code` (short stable code such as PROD, ITIS); UNIQUE on `dept_name` and on `supervisor_id` (one supervisor manages one department, a design simplification because the raw data has almost a different supervisor name for every employee).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| dept_code | VARCHAR2(10) | No | PK `pk_departments` | Short readable key (PROD, ITIS, SALES, SWE, ADMIN, EXEC). |
| dept_name | VARCHAR2(50) | No | NN, UQ `uq_departments_dept_name` | The same department must not exist twice. |
| supervisor_id | NUMBER(10) | Yes | FK `fk_departments_supervisors`, UQ `uq_departments_supervisor_id` | Optional so a department stays on record when its supervisor leaves (ON DELETE SET NULL). |

### EMPLOYEES
- **Purpose:** every employee being monitored (300 loaded rows, from the Kaggle dataset).
- **3NF:** all columns depend only on `employee_id`; department name and supervisor are reached through DEPARTMENTS.
- **Keys:** PK `employee_id` is the dataset's own EmpID (natural, stable, used by the source system); UNIQUE `contact` so one work e-mail belongs to one person.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| employee_id | NUMBER(10) | No | PK `pk_employees` | Employee number from the dataset (EmpID). |
| name | VARCHAR2(100) | No | NN `nn_employees_name` | First and last name joined; needed on every report. |
| job_title | VARCHAR2(60) | Yes | – | Position; optional because it does not affect the rules. |
| dept_code | VARCHAR2(10) | No | NN, FK `fk_employees_departments` | Every employee belongs to exactly one department. |
| hire_date | DATE | Yes | – | Converted from text (`DD-Mon-YY`) during cleaning. |
| contact | VARCHAR2(100) | Yes | UQ `uq_employees_contact` | Work e-mail; unique so two people cannot share it. |

### ATTENDANCE
- **Purpose:** one row per employee per working day: check-in, check-out, hours and status (generated data; the dataset has none).
- **3NF:** all columns depend on `attendance_id`; department is NOT stored here (it was removed because `employee_id → dept_code` is a transitive dependency). `hours_worked` is a documented derived value kept for fast reports.
- **Keys:** surrogate identity PK (a row is an event); UNIQUE (`employee_id`, `attendance_date`) prevents two records for the same person on the same day.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| attendance_id | NUMBER(10) | No | PK `pk_attendance`, identity | Generated identifier. |
| employee_id | NUMBER(10) | No | NN, FK `fk_attendance_employees` (CASCADE), UQ `uq_attendance_emp_date` | Whose attendance it is. |
| attendance_date | DATE | No | NN, UQ `uq_attendance_emp_date` | The working day. |
| check_in | DATE | Yes | CK `ck_attendance_times` | Empty when absent. |
| check_out | DATE | Yes | CK `ck_attendance_times` (out ≥ in) | Empty until the employee leaves. |
| hours_worked | NUMBER(5,2) | No | NN, DEFAULT 0, CK `ck_attendance_hours` (0–24) | A day has at most 24 hours; 0 for absence. |
| status | VARCHAR2(10) | No | NN, DEFAULT 'Present', CK `ck_attendance_status` | Only Present, Late or Absent are valid. |

### TASKS
- **Purpose:** work assigned to an employee and its progress (generated data).
- **3NF:** all columns depend on `task_id`; the employee's department is reached through EMPLOYEES.
- **Keys:** surrogate identity PK (task titles repeat).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| task_id | NUMBER(10) | No | PK `pk_tasks`, identity | Generated identifier. |
| employee_id | NUMBER(10) | No | NN, FK `fk_tasks_employees` (CASCADE) | A task always has an assignee. |
| task_title | VARCHAR2(100) | No | NN | What has to be done. |
| assigned_date | DATE | No | NN, DEFAULT SYSDATE | Defaults to today when a task is created. |
| due_date | DATE | Yes | CK `ck_tasks_due_date` (≥ assigned) | A deadline cannot be before the assignment. |
| completed_date | DATE | Yes | CK `ck_tasks_completed_date` (≥ assigned) | Empty until the task is finished. |
| status | VARCHAR2(15) | No | NN, DEFAULT 'Pending', CK `ck_tasks_status` | Only Pending, In Progress or Completed. |

### PRODUCTIVITY_RECORDS
- **Purpose:** supervisor evaluations: a score and a letter (300 loaded rows; an employee may have several over time).
- **3NF:** depends on `record_id`. `performance_rating` is derived from the score by fixed thresholds (A ≥ 85, B ≥ 70, C ≥ 55, else D) and stored on purpose so reports and the later procedures use one rule.
- **Keys:** surrogate identity PK, because one employee can have many evaluations.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| record_id | NUMBER(10) | No | PK `pk_productivity_records`, identity | Generated identifier. |
| employee_id | NUMBER(10) | No | NN, FK `fk_productivity_records_employees` (NO ACTION) | Evaluated employee; history must not be lost by accident. |
| productivity_score | NUMBER(5,2) | No | NN, CK `ck_productivity_score` (0–100) | 60 % employee rating + 40 % engagement survey, out of 100. |
| performance_rating | CHAR(1) | No | NN, CK `ck_productivity_rating` | One letter: A, B, C or D. |

### PUBLIC_HOLIDAYS (support)
Purpose: days when attendance changes will be refused by the Phase VI trigger (8 demo dates, generated). PK `holiday_date` (DATE, no), `holiday_name` (VARCHAR2(100), yes).

### AUDIT_LOG (support)
Purpose: the audit trail, written by the Phase VI triggers through the autonomous procedure `log_attempt`: `audit_id` (identity PK), `table_name`, `operation`, `changed_by` (session user), `change_timestamp` (default SYSTIMESTAMP), `old_value`, `new_value` (CLOB, kept for later audit triggers), and, added in Phase VI, `result` (`ALLOWED` or `DENIED`, constraint `ck_audit_result`) and `message` (VARCHAR2(200)). No foreign keys, so audit rows survive any delete.

## 2. Referential actions (Oracle)
| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | Deleting the parent row also deletes all its child rows automatically. | Use when the child has no meaning without the parent, like attendance rows of a deleted employee. |
| ON DELETE SET NULL | Supported (FK column must be nullable) | The parent is deleted and the child stays, but its foreign key becomes NULL. | Use when the child must stay on record, like a department whose supervisor leaves. |
| NO ACTION / RESTRICT | NO ACTION is the default (no clause). RESTRICT keyword is not supported in Oracle. | The delete is refused with ORA-02292 while child rows exist. | Use to protect history, like employees with evaluations or departments with employees. |
| ON UPDATE CASCADE | Not supported in Oracle | – | Oracle cannot update a parent key automatically, see section 4. |

## 3. Foreign-key decision table (all demonstrated in `database/tests/09_cascade_tests.sql`)
| Foreign key | Child → Parent | Rule | Why this rule |
|---|---|---|---|
| fk_departments_supervisors | DEPARTMENTS → SUPERVISORS | ON DELETE SET NULL | A department stays on record if its supervisor leaves; `supervisor_id` is nullable. |
| fk_employees_departments | EMPLOYEES → DEPARTMENTS | NO ACTION | A department with employees cannot be deleted by mistake. |
| fk_attendance_employees | ATTENDANCE → EMPLOYEES | ON DELETE CASCADE | Daily records mean nothing without their employee. |
| fk_tasks_employees | TASKS → EMPLOYEES | ON DELETE CASCADE | Same reason; tasks belong to one assignee. |
| fk_productivity_records_employees | PRODUCTIVITY_RECORDS → EMPLOYEES | NO ACTION | Evaluation history is sensitive and must be removed deliberately, never as a side effect. |

## 4. Key updates without ON UPDATE CASCADE
Oracle does not support ON UPDATE CASCADE, so if a primary key value changes, the child rows are not updated automatically. For this reason I do not use changing values as keys. EmpID and the department code are stable identifiers, and anything that can change, such as a name, is stored in an ordinary column. If a key really must change, I do it in three steps inside one transaction: (1) insert a new parent row with the new key, (2) update the child rows to point to the new key, (3) delete the old parent row. Another option is to make the foreign key DEFERRABLE, so both sides can be updated before the COMMIT.

## 5. Indexes (stored in `wftrack_idx`)
| Index | Columns | Why |
|---|---|---|
| idx_employees_dept_code | employees(dept_code) | Foreign key; speeds employee-department joins and the parent delete check. |
| idx_tasks_employee_id | tasks(employee_id) | Foreign key; joins and ON DELETE CASCADE. |
| idx_productivity_employee_id | productivity_records(employee_id) | Foreign key. |
| idx_attendance_date_status | attendance(attendance_date, status) | Composite; daily absence and late reports. |
| idx_tasks_status_due_date | tasks(status, due_date) | Composite; finds overdue open tasks. |
| idx_employees_upper_name | employees(UPPER(name)) | Function-based; case-insensitive name search. |
Already indexed by unique constraints: `attendance.employee_id` (`uq_attendance_emp_date`) and `departments.supervisor_id` (`uq_departments_supervisor_id`).
**Execution plan, query `SELECT COUNT(*) FROM attendance WHERE attendance_date = DATE '2025-04-15' AND status = 'Absent'`:** before = `TABLE ACCESS FULL | ATTENDANCE`; after = `INDEX RANGE SCAN | IDX_ATTENDANCE_DATE_STATUS`, cost 1.

## 6. Views
| View | Purpose |
|---|---|
| vw_employee_directory | Reporting view: employee, department, supervisor, hire date and rating in one list (4 tables). |
| vw_attendance_by_department | Summary (GROUP BY): records, late days, absences and average hours per department. |
| vw_task_progress | Summary (GROUP BY): tasks and completion percentage per department. |
| vw_staff_public | Protected view WITH READ ONLY, without contact e-mail; chosen because readers must not change data through it (test: ORA-42399). |

## 7. Data cleaning log (`database/dml/06_clean.sql`)
| Step | Rows changed |
|---|---|
| Trim spaces in DepartmentType | 2,020 |
| Trim spaces in Title (32 → 31 distinct) | 8 |
| Remove duplicate people (same e-mail, two EmpIDs) | 2 |
| Remove their survey rows | 2 |
| Convert text to DATE/NUMBER; keep Active, no ExitDate | 2,998 → 1,466 |
| Select employees for the database (stratified by department) | 1,466 → 300 |

## 8. Row counts
supervisors 6 · departments 6 · employees 300 · productivity_records 300 · attendance 5,700 (generated) · tasks 891 (generated) · public_holidays 8 (generated) · audit_log 0 at the end of Phase IV (the Phase VI tests then added rows).

## 9. Phase VI additions
- `audit_log` gets `result` and `message` (see section 1).
- Four holidays are added for the upcoming months (25 and 26 December 2026, 1 and 2 January 2027), so `public_holidays` holds 12 rows.
- View `holidays` is the exam's name for `public_holidays` (`SELECT holiday_date, holiday_name FROM public_holidays`).
- Protected tables with triggers: `attendance` and `tasks` (simple statement triggers) and `productivity_records` (compound trigger).
- Roles `wf_supervisor` (EXECUTE on package `employee_mgmt`, 2 views) and `wf_hr` (read-only: 4 views and `audit_log`); users `sup1`, `hr1`.
