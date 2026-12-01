-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 02_employee_mgmt_body.sql: the code of the package. validate_employee is PRIVATE (not in the specification).
CREATE OR REPLACE PACKAGE BODY employee_mgmt IS

    -- PRIVATE: only the code inside this package can call it
    PROCEDURE validate_employee (p_employee_id IN employees.employee_id%TYPE) IS
        v_exists NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_exists FROM employees WHERE employee_id = p_employee_id;
        IF v_exists = 0 THEN
            RAISE_APPLICATION_ERROR(-20005, 'Employee ' || p_employee_id || ' not found');
        END IF;
    END validate_employee;

    PROCEDURE start_day (
        p_employee_id   IN  attendance.employee_id%TYPE,
        p_date          IN  attendance.attendance_date%TYPE,
        p_status        IN  attendance.status%TYPE DEFAULT 'Present',
        p_attendance_id OUT attendance.attendance_id%TYPE) IS
    BEGIN
        validate_employee(p_employee_id);
        insert_attendance(p_employee_id, p_date, p_status, p_attendance_id);
    END start_day;

    PROCEDURE end_day (
        p_employee_id IN  attendance.employee_id%TYPE,
        p_date        IN  attendance.attendance_date%TYPE,
        p_check_out   IN  attendance.check_out%TYPE,
        p_hours       OUT attendance.hours_worked%TYPE) IS
    BEGIN
        validate_employee(p_employee_id);
        check_out(p_employee_id, p_date, p_check_out, p_hours);
    END end_day;

    PROCEDURE new_task (
        p_employee_id IN  tasks.employee_id%TYPE,
        p_title       IN  VARCHAR2,
        p_due_date    IN  tasks.due_date%TYPE,
        p_task_id     OUT tasks.task_id%TYPE) IS
    BEGIN
        validate_employee(p_employee_id);
        assign_task(p_employee_id, p_title, p_due_date, p_task_id);
    END new_task;

    PROCEDURE set_task_status (
        p_task_id IN     tasks.task_id%TYPE,
        p_status  IN OUT tasks.status%TYPE) IS
    BEGIN
        update_task_status(p_task_id, p_status);
    END set_task_status;

    PROCEDURE save_evaluation (
        p_employee_id IN  productivity_records.employee_id%TYPE,
        p_rating      IN  NUMBER,
        p_engagement  IN  NUMBER,
        p_score       OUT productivity_records.productivity_score%TYPE,
        p_grade       OUT productivity_records.performance_rating%TYPE) IS
    BEGIN
        validate_employee(p_employee_id);
        record_productivity(p_employee_id, p_rating, p_engagement, p_score, p_grade);
    END save_evaluation;

    PROCEDURE start_day_with_task (
        p_employee_id   IN  employees.employee_id%TYPE,
        p_date          IN  DATE,
        p_title         IN  VARCHAR2,
        p_due_date      IN  DATE,
        p_attendance_id OUT attendance.attendance_id%TYPE,
        p_task_id       OUT tasks.task_id%TYPE) IS
    BEGIN
        SAVEPOINT before_day;
        start_day(p_employee_id, p_date, 'Present', p_attendance_id);
        new_task(p_employee_id, p_title, p_due_date, p_task_id);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO before_day;              -- undo the attendance if the task failed
            p_attendance_id := NULL;
            p_task_id := NULL;
            RAISE;                               -- the user still sees the original error
    END start_day_with_task;

    FUNCTION employee_summary (p_employee_id IN employees.employee_id%TYPE) RETURN VARCHAR2 IS
        v_name  employees.name%TYPE;
        v_dept  departments.dept_name%TYPE;
    BEGIN
        validate_employee(p_employee_id);
        SELECT e.name, d.dept_name INTO v_name, v_dept
        FROM employees e JOIN departments d ON d.dept_code = e.dept_code
        WHERE e.employee_id = p_employee_id;
        RETURN v_name || ' (' || v_dept || ') - task completion ' || task_completion_rate(p_employee_id) || '%';
    END employee_summary;

END employee_mgmt;
/
SHOW ERRORS
