-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 06_trg_tasks_rule.sql: simple BEFORE statement trigger. Blocks INSERT/UPDATE/DELETE on TASKS on weekdays and holidays.
CREATE OR REPLACE TRIGGER trg_tasks_rule
BEFORE INSERT OR UPDATE OR DELETE ON tasks
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    enforce_rule('TASKS', v_operation);
END trg_tasks_rule;
/
SHOW ERRORS
