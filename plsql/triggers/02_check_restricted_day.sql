-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 02_check_restricted_day.sql: returns 'HOLIDAY', 'WEEKDAY' or 'ALLOWED' for a date (default: today from wf_clock).
-- Holidays count only if they fall in the current month or the upcoming month (ADD_MONTHS handles the year change).
CREATE OR REPLACE FUNCTION check_restricted_day (p_date IN DATE DEFAULT NULL)
RETURN VARCHAR2
IS
    v_date          DATE := TRUNC(NVL(p_date, wf_clock.today));
    v_window_start  DATE := TRUNC(v_date, 'MM');                    -- first day of this month
    v_window_end    DATE := LAST_DAY(ADD_MONTHS(v_date, 1));        -- last day of the upcoming month
    v_count         NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM holidays
    WHERE TRUNC(holiday_date) = v_date
      AND TRUNC(holiday_date) BETWEEN v_window_start AND v_window_end;
    IF v_count > 0 THEN
        RETURN 'HOLIDAY';
    END IF;

    IF TO_CHAR(v_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
        RETURN 'WEEKDAY';
    END IF;

    RETURN 'ALLOWED';
END check_restricted_day;
/
SHOW ERRORS
