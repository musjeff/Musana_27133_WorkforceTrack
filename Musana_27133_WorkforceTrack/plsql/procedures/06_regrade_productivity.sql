-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 06_regrade_productivity.sql: re-checks every grade against its score. Explicit cursor + BULK COLLECT (LIMIT) + FORALL.
-- Parameters: IN p_commit (the caller chooses whether to COMMIT; default FALSE); OUT number of rows changed.
CREATE OR REPLACE PROCEDURE regrade_productivity (
    p_commit        IN  BOOLEAN DEFAULT FALSE,
    p_rows_updated  OUT NUMBER
)
IS
    CURSOR c_records IS
        SELECT record_id, productivity_score, performance_rating
        FROM productivity_records
        ORDER BY record_id;

    TYPE t_ids    IS TABLE OF productivity_records.record_id%TYPE;
    TYPE t_scores IS TABLE OF productivity_records.productivity_score%TYPE;
    TYPE t_grades IS TABLE OF productivity_records.performance_rating%TYPE;

    v_ids        t_ids;
    v_scores     t_scores;
    v_old        t_grades;
    v_upd_ids    t_ids    := t_ids();
    v_upd_grades t_grades := t_grades();
    v_new        VARCHAR2(1);
    c_batch      CONSTANT PLS_INTEGER := 100;      -- rows per group
BEGIN
    p_rows_updated := 0;
    OPEN c_records;
    LOOP
        FETCH c_records BULK COLLECT INTO v_ids, v_scores, v_old LIMIT c_batch;
        EXIT WHEN v_ids.COUNT = 0;

        v_upd_ids.DELETE;
        v_upd_grades.DELETE;
        FOR i IN 1 .. v_ids.COUNT LOOP
            v_new := grade_from_score(v_scores(i));
            IF v_new <> v_old(i) THEN               -- keep only the wrong ones
                v_upd_ids.EXTEND;
                v_upd_ids(v_upd_ids.LAST) := v_ids(i);
                v_upd_grades.EXTEND;
                v_upd_grades(v_upd_grades.LAST) := v_new;
            END IF;
        END LOOP;

        IF v_upd_ids.COUNT > 0 THEN
            FORALL i IN 1 .. v_upd_ids.COUNT
                UPDATE productivity_records
                SET performance_rating = v_upd_grades(i)
                WHERE record_id = v_upd_ids(i);
            p_rows_updated := p_rows_updated + v_upd_ids.COUNT;
        END IF;
    END LOOP;
    CLOSE c_records;

    IF p_commit THEN
        COMMIT;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        IF c_records%ISOPEN THEN
            CLOSE c_records;
        END IF;
        RAISE_APPLICATION_ERROR(-20019, 'Regrade failed: ' || SQLERRM);
END regrade_productivity;
/
SHOW ERRORS
