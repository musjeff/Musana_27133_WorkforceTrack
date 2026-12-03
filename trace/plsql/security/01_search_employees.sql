-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 01_search_employees.sql: name search with dynamic SQL, protected against SQL injection:
-- (1) the user text goes in as a BIND variable (never glued into the SQL text),
-- (2) the sort column, which cannot be a bind variable, is checked against a white list.
CREATE OR REPLACE PROCEDURE search_employees (
    p_name      IN  VARCHAR2,
    p_order_by  IN  VARCHAR2 DEFAULT 'NAME',
    p_matches   OUT SYS_REFCURSOR
)
IS
    v_order    VARCHAR2(30) := UPPER(TRIM(p_order_by));
    v_pattern  VARCHAR2(200) := '%' || UPPER(TRIM(p_name)) || '%';
    v_sql      VARCHAR2(400);
BEGIN
    IF v_order NOT IN ('NAME', 'EMPLOYEE_ID', 'JOB_TITLE') THEN
        RAISE_APPLICATION_ERROR(-20020, 'Invalid sort column');
    END IF;
    v_sql := 'SELECT employee_id, name, job_title FROM employees WHERE UPPER(name) LIKE :1 ORDER BY ' || v_order;
    OPEN p_matches FOR v_sql USING v_pattern;
END search_employees;
/
SHOW ERRORS
