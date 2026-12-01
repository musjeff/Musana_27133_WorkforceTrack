-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 01_is_working_day.sql: returns 'Y' if the date is Mon-Fri and not a public holiday, else 'N'.
CREATE OR REPLACE FUNCTION is_working_day (p_date IN DATE)
RETURN VARCHAR2
IS
    v_day_name  VARCHAR2(3);
    v_count     NUMBER;
BEGIN
    IF p_date IS NULL THEN
        RAISE_APPLICATION_ERROR(-20001, 'Date cannot be empty');
    END IF;

    v_day_name := TO_CHAR(p_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
    IF v_day_name IN ('SAT', 'SUN') THEN
        RETURN 'N';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM public_holidays
    WHERE TRUNC(holiday_date) = TRUNC(p_date);

    IF v_count > 0 THEN
        RETURN 'N';
    END IF;
    RETURN 'Y';
END is_working_day;
/
SHOW ERRORS
