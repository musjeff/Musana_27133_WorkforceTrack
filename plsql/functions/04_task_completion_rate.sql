-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 04_task_completion_rate.sql: percentage of an employee's tasks with status Completed.
CREATE OR REPLACE FUNCTION task_completion_rate (
    p_employee_id IN employees.employee_id%TYPE
) RETURN NUMBER
IS
    v_exists  NUMBER;
    v_total   NUMBER;
    v_done    NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_exists FROM employees WHERE employee_id = p_employee_id;
    IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Employee ' || p_employee_id || ' not found');
    END IF;

    SELECT COUNT(*), NVL(SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END), 0)
    INTO v_total, v_done
    FROM tasks
    WHERE employee_id = p_employee_id;

    IF v_total = 0 THEN
        RETURN 0;
    END IF;
    RETURN ROUND(v_done / v_total * 100, 1);
END task_completion_rate;
/
SHOW ERRORS
