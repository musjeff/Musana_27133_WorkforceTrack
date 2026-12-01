-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 05_record_productivity.sql: calculates and saves the score and grade of one employee.
-- Parameters: IN employee, rating, engagement; OUT score, grade. No COMMIT (the caller decides).
CREATE OR REPLACE PROCEDURE record_productivity (
    p_employee_id  IN  productivity_records.employee_id%TYPE,
    p_rating       IN  NUMBER,
    p_engagement   IN  NUMBER,
    p_score        OUT productivity_records.productivity_score%TYPE,
    p_grade        OUT productivity_records.performance_rating%TYPE
)
IS
    v_exists  NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_exists FROM employees WHERE employee_id = p_employee_id;
    IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Employee ' || p_employee_id || ' not found');
    END IF;

    p_score := calc_productivity_score(p_rating, p_engagement);   -- raises -20002 / -20003 if invalid
    p_grade := grade_from_score(p_score);

    UPDATE productivity_records
    SET productivity_score = p_score,
        performance_rating = p_grade
    WHERE employee_id = p_employee_id;

    IF SQL%ROWCOUNT = 0 THEN                                       -- no record yet: create it
        INSERT INTO productivity_records (employee_id, productivity_score, performance_rating)
        VALUES (p_employee_id, p_score, p_grade);
    END IF;
END record_productivity;
/
SHOW ERRORS
