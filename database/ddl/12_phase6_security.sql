-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 12_phase6_security.sql: least privilege. Run as musana_admin in c_27133_musana_wftrack_db.
-- Replace <your_password> (twice) with your own passwords before running. Never commit real passwords.
CREATE ROLE wf_supervisor;
GRANT CREATE SESSION TO wf_supervisor;
GRANT EXECUTE ON employee_mgmt TO wf_supervisor;
GRANT SELECT ON vw_employee_directory TO wf_supervisor;
GRANT SELECT ON vw_task_progress TO wf_supervisor;

CREATE ROLE wf_hr;
GRANT CREATE SESSION TO wf_hr;
GRANT SELECT ON vw_employee_directory TO wf_hr;
GRANT SELECT ON vw_attendance_by_department TO wf_hr;
GRANT SELECT ON vw_task_progress TO wf_hr;
GRANT SELECT ON vw_staff_public TO wf_hr;
GRANT SELECT ON audit_log TO wf_hr;

CREATE USER sup1 IDENTIFIED BY "<your_password>" DEFAULT TABLESPACE wftrack_data QUOTA 0 ON wftrack_data;
CREATE USER hr1 IDENTIFIED BY "<your_password>" DEFAULT TABLESPACE wftrack_data QUOTA 0 ON wftrack_data;
GRANT wf_supervisor TO sup1;
GRANT wf_hr TO hr1;
