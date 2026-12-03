-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 01_wf_clock.sql: "today" for the business rule. A test date can be set for this session only (used to test weekends/holidays).
CREATE OR REPLACE PACKAGE wf_clock IS
    FUNCTION today RETURN DATE;
    PROCEDURE set_test_date (p_date IN DATE);
    PROCEDURE clear_test_date;
END wf_clock;
/
CREATE OR REPLACE PACKAGE BODY wf_clock IS
    g_test_date DATE := NULL;                 -- lives only in the current session

    FUNCTION today RETURN DATE IS
    BEGIN
        RETURN TRUNC(NVL(g_test_date, SYSDATE));
    END today;

    PROCEDURE set_test_date (p_date IN DATE) IS
    BEGIN
        g_test_date := p_date;
    END set_test_date;

    PROCEDURE clear_test_date IS
    BEGIN
        g_test_date := NULL;
    END clear_test_date;
END wf_clock;
/
SHOW ERRORS
