-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 05_test_transaction_and_compile.sql: proof that a failing transaction leaves the data unchanged, and that all objects compiled.
SET SERVEROUTPUT ON
SELECT COUNT(*) AS attendance_before FROM attendance WHERE employee_id = 1001 AND attendance_date = DATE '2025-05-08';   -- 0
DECLARE v_a NUMBER; v_t NUMBER;
BEGIN
  employee_mgmt.start_day_with_task(1001, DATE '2025-05-08', '   ', SYSDATE + 1, v_a, v_t);                             -- empty title fails
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Failed as expected: ' || SQLERRM);
END;
/
SELECT COUNT(*) AS attendance_after_failure FROM attendance WHERE employee_id = 1001 AND attendance_date = DATE '2025-05-08';  -- 0
DECLARE v_a NUMBER; v_t NUMBER;
BEGIN
  employee_mgmt.start_day_with_task(1001, DATE '2025-05-08', 'Good task', SYSDATE + 1, v_a, v_t);
  DBMS_OUTPUT.PUT_LINE('Success: attendance_id = ' || v_a || ', task_id = ' || v_t);
END;
/
SELECT COUNT(*) AS attendance_after_success FROM attendance WHERE employee_id = 1001 AND attendance_date = DATE '2025-05-08';  -- 1
ROLLBACK;
SELECT COUNT(*) AS attendance_after_rollback FROM attendance WHERE employee_id = 1001 AND attendance_date = DATE '2025-05-08'; -- 0
SELECT object_type, object_name, status FROM user_objects
WHERE object_type IN ('PROCEDURE','FUNCTION','PACKAGE','PACKAGE BODY') ORDER BY object_type, object_name;
SELECT COUNT(*) AS invalid_objects FROM user_objects WHERE status = 'INVALID';                        -- 0
