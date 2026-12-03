> Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
> PDB: c_27133_musana_wftrack_db

# Phase V – PL/SQL design answers

## Objects built
- Procedures (6): insert_attendance, check_out, assign_task, update_task_status, record_productivity, regrade_productivity
- Functions (4): is_working_day, calc_productivity_score, grade_from_score, task_completion_rate
- Packages: wf_constants (business values) and employee_mgmt (public: start_day, end_day, new_task, set_task_status, save_evaluation, start_day_with_task, employee_summary; private: validate_employee)
- Explicit cursor: regrade_productivity uses BULK COLLECT ... LIMIT 100 and FORALL
- Window functions (3): RANK, LAG, running total (SUM OVER) – see `analytics/`

## Run order
1. `packages/00_wf_constants.sql`
2. `functions/01` to `functions/04`
3. `procedures/01` to `procedures/06`
4. `packages/01_employee_mgmt_spec.sql`, then `packages/02_employee_mgmt_body.sql`

## 1. Business problems and why in the database
- insert_attendance records a check-in only on a valid working day; check_out closes the day and calculates the hours.
- assign_task and update_task_status control the task life cycle.
- record_productivity saves the score and the grade of an employee; regrade_productivity repairs all grades in bulk if the grade limits change.
- Functions: is_working_day checks weekends and holidays; calc_productivity_score and grade_from_score do the calculations; task_completion_rate gives a percentage.
- The logic lives in the database so every user and every application (SQL*Plus, the Streamlit dashboard) follows the same rules, data is not sent back and forth, and the rules cannot be bypassed.

## 2. Surviving column changes
Variables and parameters are declared with %TYPE (for example employees.employee_id%TYPE, tasks.task_title%TYPE), so if a column type or size changes the code adapts without editing. For example, assign_task copies the title into a variable of the column's type, so a longer column needs no change.

## 3. Values that may change
The score weights (60% rating, 40% engagement), the 1-5 scale, the grade limits (85, 70, 55) and the maximum daily hours (12) are not written inside the procedures. They are constants in the package wf_constants, so there is one place to change.

## 4. Oracle errors and user messages
- NO_DATA_FOUND: a task or a check-in does not exist, turned into -20016 or -20009.
- DUP_VAL_ON_INDEX: attendance already recorded for this employee and day, turned into -20008.
- VALUE_ERROR: a task title longer than the column, turned into -20015.
- Foreign key and CHECK errors are prevented by checking before inserting (unknown employee -20005, invalid status -20006 or -20017, past due date -20014).
- Every subprogram raises a user-defined error with RAISE_APPLICATION_ERROR (codes -20001 to -20020) with a plain message.

## 5. Where COMMIT happens
COMMIT is not inside the procedures. The calling program decides, because the caller may combine several procedures into one transaction (for example start_day_with_task = attendance + task) that must succeed or fail together. The batch procedure regrade_productivity commits only when the caller asks for it (parameter p_commit), so the caller keeps control.

## 6. What each window function tells the business
- RANK of productivity score within each department: shows the best and the weakest employees, so a supervisor can reward or train.
- LAG of hours worked per day: compares a day with the previous day to spot sudden drops in hours.
- Running total (SUM OVER) of completed tasks per department by date: shows whether a department is on track during the month.

## 7. Proof that everything compiled
After creating the objects I ran a query on USER_OBJECTS for every procedure, function and package (all VALID) and SELECT COUNT(*) FROM user_objects WHERE status = 'INVALID' (result 0). Evidence: `screenshots/38_all_objects_valid.png`.

## 8. Naming convention
- Procedures: verb_noun (insert_attendance). Functions: a noun or a question (calc_productivity_score, is_working_day).
- Package: employee_mgmt, wf_constants. Cursor: c_<name>. Constants: c_<name>.
- Parameters: p_<name>. Local variables: v_<name>. Collection types: t_<name>.
A convention makes the code easy to read, and it shows at a glance what is a parameter, a variable or a column.

## Tests
Scripts and recorded results are in `../tests/` (see `phase5_test_results.md`). Screenshots (with the PDB name) are in `../screenshots/` (23–38).

## Phase VI
Triggers, the audit logger and the security code are in `triggers/` and `security/`; the report is `../docs/phase6_report.pdf`.
