-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 02_calc_productivity_score.sql: score out of 100 = 60% rating + 40% engagement (both on a 1-5 scale).
CREATE OR REPLACE FUNCTION calc_productivity_score (
    p_rating      IN NUMBER,
    p_engagement  IN NUMBER
) RETURN NUMBER
IS
BEGIN
    IF p_rating IS NULL OR p_engagement IS NULL THEN
        RAISE_APPLICATION_ERROR(-20002, 'Rating and engagement are required');
    END IF;
    IF p_rating NOT BETWEEN 1 AND wf_constants.c_max_scale
       OR p_engagement NOT BETWEEN 1 AND wf_constants.c_max_scale THEN
        RAISE_APPLICATION_ERROR(-20003, 'Rating and engagement must be between 1 and ' || wf_constants.c_max_scale);
    END IF;

    RETURN ROUND((p_rating / wf_constants.c_max_scale * wf_constants.c_weight_rating
                + p_engagement / wf_constants.c_max_scale * wf_constants.c_weight_engagement) * 100, 2);
END calc_productivity_score;
/
SHOW ERRORS
