-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 07_trg_productivity_compound.sql: compound trigger on PRODUCTIVITY_RECORDS.
-- BEFORE STATEMENT: enforce the rule. AFTER EACH ROW: collect the affected employee ids.
-- AFTER STATEMENT: write ONE audit line (rows changed + ids) instead of one line per row.
CREATE OR REPLACE TRIGGER trg_productivity_compound
FOR INSERT OR UPDATE OR DELETE ON productivity_records
COMPOUND TRIGGER

    TYPE t_ids IS TABLE OF productivity_records.employee_id%TYPE INDEX BY PLS_INTEGER;
    g_ids          t_ids;
    g_count        PLS_INTEGER := 0;
    g_operation    VARCHAR2(10);
    c_max_listed   CONSTANT PLS_INTEGER := 10;

    BEFORE STATEMENT IS
    BEGIN
        g_ids.DELETE;
        g_count := 0;
        g_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
        IF check_restricted_day <> 'ALLOWED' THEN
            enforce_rule('PRODUCTIVITY_RECORDS', g_operation);   -- logs DENIED and raises the error
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        g_count := g_count + 1;
        IF g_count <= c_max_listed THEN
            g_ids(g_count) := CASE WHEN DELETING THEN :OLD.employee_id ELSE :NEW.employee_id END;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_list VARCHAR2(100);
    BEGIN
        FOR i IN 1 .. g_ids.COUNT LOOP
            v_list := v_list || CASE WHEN i > 1 THEN ', ' END || g_ids(i);
        END LOOP;
        log_attempt('PRODUCTIVITY_RECORDS', g_operation, 'ALLOWED',
                    g_operation || ' changed ' || g_count || ' row(s). Employees: ' || NVL(v_list, '-')
                    || CASE WHEN g_count > c_max_listed THEN ' ...' END);
    END AFTER STATEMENT;

END trg_productivity_compound;
/
SHOW ERRORS
