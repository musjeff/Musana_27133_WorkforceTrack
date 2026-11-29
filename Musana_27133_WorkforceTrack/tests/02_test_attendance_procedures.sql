-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 02_test_attendance_procedures.sql: insert_attendance and check_out (employee 1001). Ends with ROLLBACK.
SET SERVEROUTPUT ON
DECLARE v_id NUMBER;
BEGIN
  insert_attendance(1001, DATE '2025-05-05', 'Present', v_id);               -- normal
  DBMS_OUTPUT.PUT_LINE('1. Created attendance_id = ' || v_id);
END;
/
DECLARE v_id NUMBER;
BEGIN insert_attendance(1001, DATE '2025-05-04', 'Present', v_id); END;      -- Sunday: ORA-20007
/
DECLARE v_id NUMBER;
BEGIN insert_attendance(1001, DATE '2025-05-05', 'Present', v_id); END;      -- duplicate: ORA-20008
/
DECLARE v_id NUMBER;
BEGIN insert_attendance(99999, DATE '2025-05-06', 'Present', v_id); END;     -- unknown employee: ORA-20005
/
DECLARE v_id NUMBER;
BEGIN insert_attendance(1001, DATE '2025-05-06', 'Sick', v_id); END;         -- bad status: ORA-20006
/
DECLARE v_id NUMBER; v_h NUMBER;
BEGIN
  insert_attendance(1001, DATE '2025-05-06', 'Present', v_id);
  check_out(1001, DATE '2025-05-05', TO_DATE('2025-05-05 17:00','YYYY-MM-DD HH24:MI'), v_h);
  DBMS_OUTPUT.PUT_LINE('check_out normal: Hours = ' || v_h);                  -- 9
END;
/
DECLARE v_h NUMBER;
BEGIN check_out(1001, DATE '2025-05-05', TO_DATE('2025-05-05 18:00','YYYY-MM-DD HH24:MI'), v_h); END;  -- ORA-20010
/
DECLARE v_h NUMBER;
BEGIN check_out(1001, DATE '2025-05-07', TO_DATE('2025-05-07 17:00','YYYY-MM-DD HH24:MI'), v_h); END;  -- ORA-20009
/
DECLARE v_h NUMBER;
BEGIN check_out(1001, DATE '2025-05-06', TO_DATE('2025-05-06 07:00','YYYY-MM-DD HH24:MI'), v_h); END;  -- ORA-20011
/
DECLARE v_h NUMBER;
BEGIN check_out(1001, DATE '2025-05-06', TO_DATE('2025-05-06 21:00','YYYY-MM-DD HH24:MI'), v_h); END;  -- ORA-20012 (13 h)
/
DECLARE v_h NUMBER;
BEGIN
  check_out(1001, DATE '2025-05-06', TO_DATE('2025-05-06 20:00','YYYY-MM-DD HH24:MI'), v_h);           -- edge: exactly 12 h
  DBMS_OUTPUT.PUT_LINE('check_out edge: Hours = ' || v_h);
END;
/
ROLLBACK;
