-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 03_assign_task.sql: creates a Pending task. Parameters: IN employee, title, due date; OUT new task id.
-- No COMMIT here: the calling program decides.
CREATE OR REPLACE PROCEDURE assign_task (
    p_employee_id  IN  tasks.employee_id%TYPE,
    p_title        IN  VARCHAR2,
    p_due_date     IN  tasks.due_date%TYPE,
    p_task_id      OUT tasks.task_id%TYPE
)
IS
    v_exists  NUMBER;
    v_title   tasks.task_title%TYPE;     -- takes the size of the column, so a column change needs no code change
BEGIN
    SELECT COUNT(*) INTO v_exists FROM employees WHERE employee_id = p_employee_id;
    IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Employee ' || p_employee_id || ' not found');
    END IF;

    IF TRIM(p_title) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20013, 'Task title cannot be empty');
    END IF;

    v_title := TRIM(p_title);            -- raises VALUE_ERROR if longer than the column

    IF p_due_date IS NOT NULL AND TRUNC(p_due_date) < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20014, 'Due date cannot be in the past');
    END IF;

    INSERT INTO tasks (employee_id, task_title, assigned_date, due_date, status)
    VALUES (p_employee_id, v_title, TRUNC(SYSDATE), TRUNC(p_due_date), 'Pending')
    RETURNING task_id INTO p_task_id;

EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20015, 'Task title is too long');
END assign_task;
/
SHOW ERRORS
