-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 06_phase6_rule_tests.sql: weekday / holiday / weekend tests of the Phase VI rule, using the session test date.
SET LINESIZE 200
-- Weekday (Tuesday 1 Dec 2026): INSERT, UPDATE, DELETE must be denied
EXEC wf_clock.set_test_date(DATE '2026-12-01')
INSERT INTO attendance (employee_id, attendance_date, status) VALUES (1001, DATE '2025-06-02', 'Present');
UPDATE attendance SET status = 'Late' WHERE employee_id = 1001 AND attendance_date = DATE '2025-04-15';
DELETE FROM attendance WHERE employee_id = 1001 AND attendance_date = DATE '2025-04-15';
INSERT INTO tasks (employee_id, task_title) VALUES (1001, 'Trigger test');
-- Holiday (Saturday 26 Dec 2026): INSERT must be denied
EXEC wf_clock.set_test_date(DATE '2026-12-26')
INSERT INTO attendance (employee_id, attendance_date, status) VALUES (1001, DATE '2025-06-02', 'Present');
-- Normal weekend (Saturday 5 Dec 2026): INSERT must be allowed
EXEC wf_clock.set_test_date(DATE '2026-12-05')
INSERT INTO attendance (employee_id, attendance_date, status) VALUES (1001, DATE '2025-06-02', 'Present');
INSERT INTO tasks (employee_id, task_title) VALUES (1001, 'Weekend task');
ROLLBACK;
EXEC wf_clock.clear_test_date
-- Every attempt is in the audit log with the user's name
SELECT audit_id, changed_by, change_timestamp, table_name, operation, result FROM audit_log ORDER BY audit_id;
