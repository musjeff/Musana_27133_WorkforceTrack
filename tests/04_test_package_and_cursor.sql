-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 04_test_package_and_cursor.sql: package employee_mgmt and the bulk procedure regrade_productivity. Ends with ROLLBACK.
SET SERVEROUTPUT ON
SELECT object_name, object_type, status FROM user_objects WHERE object_name = 'EMPLOYEE_MGMT';      -- both VALID
SELECT employee_mgmt.employee_summary(1001) FROM dual;
DECLARE v_a NUMBER; v_t NUMBER;
BEGIN
  employee_mgmt.start_day_with_task(1001, DATE '2025-05-07', 'Package task', SYSDATE + 3, v_a, v_t);
  DBMS_OUTPUT.PUT_LINE('attendance_id = ' || v_a || ', task_id = ' || v_t);
END;
/
BEGIN employee_mgmt.validate_employee(1001); END;      -- PLS-00302: the procedure is private (good result)
/
ROLLBACK;
-- regrade_productivity: damage 50 grades, repair them
UPDATE productivity_records SET performance_rating = 'D' WHERE record_id IN
  (SELECT record_id FROM productivity_records ORDER BY record_id FETCH FIRST 50 ROWS ONLY);
SELECT COUNT(*) AS wrong_before FROM productivity_records
WHERE performance_rating <> CASE WHEN productivity_score >= 85 THEN 'A' WHEN productivity_score >= 70 THEN 'B'
                                 WHEN productivity_score >= 55 THEN 'C' ELSE 'D' END;
DECLARE v_n NUMBER;
BEGIN regrade_productivity(FALSE, v_n); DBMS_OUTPUT.PUT_LINE('Rows repaired = ' || v_n); END;
/
SELECT COUNT(*) AS wrong_after FROM productivity_records
WHERE performance_rating <> CASE WHEN productivity_score >= 85 THEN 'A' WHEN productivity_score >= 70 THEN 'B'
                                 WHEN productivity_score >= 55 THEN 'C' ELSE 'D' END;               -- 0
SELECT COUNT(*) AS total FROM productivity_records;                                                  -- 300
ROLLBACK;
