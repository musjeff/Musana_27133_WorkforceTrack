-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 03_log_attempt.sql: writes one audit line (user, time, table, operation, result). AUTONOMOUS_TRANSACTION:
-- it commits on its own, so a DENIED attempt stays in the log even when the user's action is cancelled.
CREATE OR REPLACE PROCEDURE log_attempt (
    p_table_name  IN VARCHAR2,
    p_operation   IN VARCHAR2,
    p_result      IN VARCHAR2,
    p_message     IN VARCHAR2 DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO audit_log (table_name, operation, changed_by, change_timestamp, result, message)
    VALUES (UPPER(p_table_name), UPPER(p_operation), SYS_CONTEXT('USERENV', 'SESSION_USER'),
            SYSTIMESTAMP, p_result, SUBSTR(p_message, 1, 200));
    COMMIT;
END log_attempt;
/
SHOW ERRORS
