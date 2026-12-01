-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 01_insert_attendance.sql: records a check-in. Parameters: IN employee, date, status; OUT new attendance id.
-- No COMMIT here: the calling program decides (see plsql/README.md, answer 5).
CREATE OR REPLACE PROCEDURE insert_attendance (
    p_employee_id    IN  attendance.employee_id%TYPE,
    p_date           IN  attendance.attendance_date%TYPE,
    p_status         IN  attendance.status%TYPE DEFAULT 'Present',
    p_attendance_id  OUT attendance.attendance_id%TYPE
)
IS
    v_exists  NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_exists FROM employees WHERE employee_id = p_employee_id;
    IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Employee ' || p_employee_id || ' not found');
    END IF;

    IF p_status NOT IN ('Present', 'Late', 'Absent') THEN
        RAISE_APPLICATION_ERROR(-20006, 'Status must be Present, Late or Absent');
    END IF;

    IF is_working_day(p_date) = 'N' THEN
        RAISE_APPLICATION_ERROR(-20007, TO_CHAR(p_date, 'YYYY-MM-DD') || ' is a weekend or a public holiday');
    END IF;

    INSERT INTO attendance (employee_id, attendance_date, check_in, status)
    VALUES (p_employee_id, TRUNC(p_date), TRUNC(p_date) + 8/24, p_status)   -- check-in at 08:00
    RETURNING attendance_id INTO p_attendance_id;

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20008, 'Attendance already recorded for employee '
                                         || p_employee_id || ' on ' || TO_CHAR(p_date, 'YYYY-MM-DD'));
END insert_attendance;
/
SHOW ERRORS
