-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 05_trg_attendance_rule.sql: simple BEFORE statement trigger. Blocks INSERT/UPDATE/DELETE on ATTENDANCE on weekdays and holidays.
CREATE OR REPLACE TRIGGER trg_attendance_rule
BEFORE INSERT OR UPDATE OR DELETE ON attendance
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    enforce_rule('ATTENDANCE', v_operation);
END trg_attendance_rule;
/
SHOW ERRORS
