-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 07_sql_injection_test.sql: attack strings against the safe procedure, compared with unsafe string concatenation.
SET SERVEROUTPUT ON
DECLARE
  TYPE t_list IS TABLE OF VARCHAR2(100);
  v_inputs t_list := t_list('an', 'zzzz', q'[' OR '1'='1]', q'['; DELETE FROM employees; --]');
  rc SYS_REFCURSOR;
  v_id employees.employee_id%TYPE;
  v_name employees.name%TYPE;
  v_job employees.job_title%TYPE;
  v_cnt NUMBER;
  v_unsafe NUMBER;
BEGIN
  FOR i IN 1 .. v_inputs.COUNT LOOP
    search_employees(v_inputs(i), 'NAME', rc);
    v_cnt := 0;
    LOOP
      FETCH rc INTO v_id, v_name, v_job;
      EXIT WHEN rc%NOTFOUND;
      v_cnt := v_cnt + 1;
    END LOOP;
    CLOSE rc;
    DBMS_OUTPUT.PUT_LINE('SAFE   input [' || v_inputs(i) || '] -> ' || v_cnt || ' row(s)');
  END LOOP;
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM employees WHERE name = ''' || q'[x' OR '1'='1]' || '''' INTO v_unsafe;
  DBMS_OUTPUT.PUT_LINE('UNSAFE string concatenation (demo only, not stored) -> ' || v_unsafe || ' row(s)');
  BEGIN
    search_employees('an', 'NAME; DROP TABLE employees', rc);
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('SORT-COLUMN INJECTION blocked: ' || SQLERRM);
  END;
END;
/
SELECT COUNT(*) AS employees_still_there FROM employees;
