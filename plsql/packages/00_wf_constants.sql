-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 00_wf_constants.sql: business values kept in one place, so they are not hard-coded in procedures.
CREATE OR REPLACE PACKAGE wf_constants IS
    c_weight_rating      CONSTANT NUMBER := 0.6;   -- 60% of the score comes from the rating
    c_weight_engagement  CONSTANT NUMBER := 0.4;   -- 40% from engagement
    c_max_scale          CONSTANT NUMBER := 5;     -- rating and engagement are on a 1-5 scale
    c_grade_a            CONSTANT NUMBER := 85;
    c_grade_b            CONSTANT NUMBER := 70;
    c_grade_c            CONSTANT NUMBER := 55;
    c_max_daily_hours    CONSTANT NUMBER := 12;
END wf_constants;
/
SHOW ERRORS
