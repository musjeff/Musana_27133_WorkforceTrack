-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 01_employee_mgmt_spec.sql: public interface of the package (what other users are allowed to call).
CREATE OR REPLACE PACKAGE employee_mgmt IS
    PROCEDURE start_day (
        p_employee_id   IN  attendance.employee_id%TYPE,
        p_date          IN  attendance.attendance_date%TYPE,
        p_status        IN  attendance.status%TYPE DEFAULT 'Present',
        p_attendance_id OUT attendance.attendance_id%TYPE);

    PROCEDURE end_day (
        p_employee_id IN  attendance.employee_id%TYPE,
        p_date        IN  attendance.attendance_date%TYPE,
        p_check_out   IN  attendance.check_out%TYPE,
        p_hours       OUT attendance.hours_worked%TYPE);

    PROCEDURE new_task (
        p_employee_id IN  tasks.employee_id%TYPE,
        p_title       IN  VARCHAR2,
        p_due_date    IN  tasks.due_date%TYPE,
        p_task_id     OUT tasks.task_id%TYPE);

    PROCEDURE set_task_status (
        p_task_id IN     tasks.task_id%TYPE,
        p_status  IN OUT tasks.status%TYPE);

    PROCEDURE save_evaluation (
        p_employee_id IN  productivity_records.employee_id%TYPE,
        p_rating      IN  NUMBER,
        p_engagement  IN  NUMBER,
        p_score       OUT productivity_records.productivity_score%TYPE,
        p_grade       OUT productivity_records.performance_rating%TYPE);

    -- One transaction: attendance + first task together, or nothing.
    PROCEDURE start_day_with_task (
        p_employee_id   IN  employees.employee_id%TYPE,
        p_date          IN  DATE,
        p_title         IN  VARCHAR2,
        p_due_date      IN  DATE,
        p_attendance_id OUT attendance.attendance_id%TYPE,
        p_task_id       OUT tasks.task_id%TYPE);

    FUNCTION employee_summary (p_employee_id IN employees.employee_id%TYPE) RETURN VARCHAR2;
END employee_mgmt;
/
SHOW ERRORS
