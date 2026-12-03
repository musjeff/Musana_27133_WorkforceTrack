-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 04_update_task_status.sql: moves a task Pending -> In Progress -> Completed.
-- Parameters: IN task id; IN OUT status (cleaned and returned). No COMMIT (the caller decides).
CREATE OR REPLACE PROCEDURE update_task_status (
    p_task_id  IN     tasks.task_id%TYPE,
    p_status   IN OUT tasks.status%TYPE
)
IS
    v_current  tasks.status%TYPE;
BEGIN
    p_status := INITCAP(TRIM(p_status));            -- 'in progress ' becomes 'In Progress'

    IF p_status IS NULL OR p_status NOT IN ('Pending', 'In Progress', 'Completed') THEN
        RAISE_APPLICATION_ERROR(-20017, 'Status must be Pending, In Progress or Completed');
    END IF;

    SELECT status INTO v_current FROM tasks WHERE task_id = p_task_id;

    IF v_current = 'Completed' THEN
        RAISE_APPLICATION_ERROR(-20018, 'Task ' || p_task_id || ' is already completed and cannot be changed');
    END IF;
    IF p_status = 'Pending' AND v_current <> 'Pending' THEN
        RAISE_APPLICATION_ERROR(-20018, 'A started task cannot go back to Pending');
    END IF;

    UPDATE tasks
    SET status = p_status,
        completed_date = CASE WHEN p_status = 'Completed' THEN TRUNC(SYSDATE) ELSE NULL END
    WHERE task_id = p_task_id;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20016, 'Task ' || p_task_id || ' not found');
END update_task_status;
/
SHOW ERRORS
