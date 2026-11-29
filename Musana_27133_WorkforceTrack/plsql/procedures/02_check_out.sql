-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 02_check_out.sql: records the check-out time and calculates hours_worked.
-- Parameters: IN employee, date, check-out time; OUT hours worked. No COMMIT (the caller decides).
CREATE OR REPLACE PROCEDURE check_out (
    p_employee_id  IN  attendance.employee_id%TYPE,
    p_date         IN  attendance.attendance_date%TYPE,
    p_check_out    IN  attendance.check_out%TYPE,
    p_hours        OUT attendance.hours_worked%TYPE
)
IS
    v_check_in   attendance.check_in%TYPE;
    v_check_out  attendance.check_out%TYPE;
BEGIN
    SELECT check_in, check_out
    INTO v_check_in, v_check_out
    FROM attendance
    WHERE employee_id = p_employee_id
      AND attendance_date = TRUNC(p_date);

    IF v_check_out IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(-20010, 'Employee ' || p_employee_id || ' already checked out on '
                                         || TO_CHAR(p_date, 'YYYY-MM-DD'));
    END IF;
    IF p_check_out < v_check_in THEN
        RAISE_APPLICATION_ERROR(-20011, 'Check-out cannot be before check-in');
    END IF;

    p_hours := ROUND((p_check_out - v_check_in) * 24, 2);
    IF p_hours > wf_constants.c_max_daily_hours THEN
        RAISE_APPLICATION_ERROR(-20012, 'A day cannot be longer than ' || wf_constants.c_max_daily_hours || ' hours');
    END IF;

    UPDATE attendance
    SET check_out = p_check_out,
        hours_worked = p_hours
    WHERE employee_id = p_employee_id
      AND attendance_date = TRUNC(p_date);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20009, 'No check-in found for employee ' || p_employee_id
                                         || ' on ' || TO_CHAR(p_date, 'YYYY-MM-DD'));
END check_out;
/
SHOW ERRORS
