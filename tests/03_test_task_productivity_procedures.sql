-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 03_test_task_productivity_procedures.sql: assign_task, update_task_status, record_productivity. Ends with ROLLBACK.
SET SERVEROUTPUT ON
DECLARE v_id NUMBER;
BEGIN assign_task(1001, 'Prepare weekly report', SYSDATE + 7, v_id); DBMS_OUTPUT.PUT_LINE('1. task_id = ' || v_id); END;   -- normal
/
DECLARE v_id NUMBER;
BEGIN assign_task(1001, 'Due today task', SYSDATE, v_id); DBMS_OUTPUT.PUT_LINE('2. task_id = ' || v_id); END;            -- edge: due today
/
DECLARE v_id NUMBER;
BEGIN assign_task(1001, 'Old task', SYSDATE - 3, v_id); END;                 -- ORA-20014
/
DECLARE v_id NUMBER;
BEGIN assign_task(1001, '   ', SYSDATE + 1, v_id); END;                      -- ORA-20013
/
DECLARE v_id NUMBER;
BEGIN assign_task(99999, 'Some task', SYSDATE + 1, v_id); END;               -- ORA-20005
/
DECLARE v_id NUMBER;
BEGIN assign_task(1001, RPAD('x', 150, 'x'), SYSDATE + 1, v_id); END;        -- ORA-20015
/
DECLARE v_id NUMBER; v_st VARCHAR2(15);
BEGIN
  assign_task(1001, 'Status test', SYSDATE + 5, v_id);
  v_st := '  in progress ';  update_task_status(v_id, v_st);  DBMS_OUTPUT.PUT_LINE('S1. ' || v_st);   -- In Progress
  v_st := 'COMPLETED';      update_task_status(v_id, v_st);  DBMS_OUTPUT.PUT_LINE('S2. ' || v_st);   -- Completed
  v_st := 'Pending';  BEGIN update_task_status(v_id, v_st);   EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('S3. ' || SQLERRM); END;  -- 20018
  v_st := 'Completed'; BEGIN update_task_status(999999, v_st); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('S4. ' || SQLERRM); END;  -- 20016
  v_st := 'Done';     BEGIN update_task_status(v_id, v_st);   EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('S5. ' || SQLERRM); END;  -- 20017
  assign_task(1001, 'Back test', SYSDATE + 5, v_id);
  v_st := 'In Progress'; update_task_status(v_id, v_st);
  v_st := 'Pending';  BEGIN update_task_status(v_id, v_st);   EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('S6. ' || SQLERRM); END;  -- 20018
END;
/
DECLARE v_s NUMBER; v_g CHAR(1);
BEGIN
  record_productivity(1001, 3, 4, v_s, v_g);  DBMS_OUTPUT.PUT_LINE('P1. ' || v_s || ' ' || v_g);   -- 68 B
  record_productivity(1001, 5, 5, v_s, v_g);  DBMS_OUTPUT.PUT_LINE('P2. ' || v_s || ' ' || v_g);   -- 100 A
  DELETE FROM productivity_records WHERE employee_id = 1001;
  record_productivity(1001, 2, 2, v_s, v_g);  DBMS_OUTPUT.PUT_LINE('P3. ' || v_s || ' ' || v_g);   -- 40 D (inserted)
  BEGIN record_productivity(1001, 0, 3, v_s, v_g);    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('P4. ' || SQLERRM); END;  -- 20003
  BEGIN record_productivity(1001, 3, NULL, v_s, v_g); EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('P5. ' || SQLERRM); END;  -- 20002
  BEGIN record_productivity(99999, 3, 3, v_s, v_g);   EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('P6. ' || SQLERRM); END;  -- 20005
END;
/
ROLLBACK;
SELECT COUNT(*) AS records_for_1001 FROM productivity_records WHERE employee_id = 1001;               -- 1
