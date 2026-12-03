-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 03_grade_from_score.sql: letter grade from a score (A >= 85, B >= 70, C >= 55, else D).
CREATE OR REPLACE FUNCTION grade_from_score (p_score IN NUMBER)
RETURN VARCHAR2
IS
BEGIN
    IF p_score IS NULL OR p_score NOT BETWEEN 0 AND 100 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Score must be between 0 and 100');
    END IF;

    RETURN CASE
               WHEN p_score >= wf_constants.c_grade_a THEN 'A'
               WHEN p_score >= wf_constants.c_grade_b THEN 'B'
               WHEN p_score >= wf_constants.c_grade_c THEN 'C'
               ELSE 'D'
           END;
END grade_from_score;
/
SHOW ERRORS
