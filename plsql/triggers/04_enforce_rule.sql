-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 04_enforce_rule.sql: applies the Phase VI rule. Allowed -> logs ALLOWED. Weekday or holiday -> logs DENIED and raises a clear error.
CREATE OR REPLACE PROCEDURE enforce_rule (
    p_table_name  IN VARCHAR2,
    p_operation   IN VARCHAR2
)
IS
    v_reason  VARCHAR2(10) := check_restricted_day;
    v_today   VARCHAR2(20) := TO_CHAR(wf_clock.today, 'DY YYYY-MM-DD', 'NLS_DATE_LANGUAGE=ENGLISH');
    v_msg     VARCHAR2(200);
BEGIN
    IF v_reason = 'ALLOWED' THEN
        log_attempt(p_table_name, p_operation, 'ALLOWED', 'Weekend, not a holiday: ' || v_today);
    ELSIF v_reason = 'HOLIDAY' THEN
        v_msg := 'Action denied: ' || p_operation || ' on ' || UPPER(p_table_name)
                 || ' is not allowed on a public holiday (' || v_today || ').';
        log_attempt(p_table_name, p_operation, 'DENIED', v_msg);
        RAISE_APPLICATION_ERROR(-20101, v_msg);
    ELSE
        v_msg := 'Action denied: ' || p_operation || ' on ' || UPPER(p_table_name)
                 || ' is not allowed on weekdays (Monday-Friday). Today is ' || v_today || '. Try again on a weekend.';
        log_attempt(p_table_name, p_operation, 'DENIED', v_msg);
        RAISE_APPLICATION_ERROR(-20100, v_msg);
    END IF;
END enforce_rule;
/
SHOW ERRORS
