-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 05_staging_load.sql (Task 7): staging tables hold the raw CSV text; nothing is rejected.
-- The data is loaded by database/dml/load_staging.py (python-oracledb) from employee_data.csv and employee_engagement_survey_data.csv.
CREATE TABLE stg_employee_raw (
  empid VARCHAR2(200), firstname VARCHAR2(200), lastname VARCHAR2(200), startdate VARCHAR2(200),
  exitdate VARCHAR2(200), title VARCHAR2(200), supervisor VARCHAR2(200), ademail VARCHAR2(200),
  businessunit VARCHAR2(200), employeestatus VARCHAR2(200), employeetype VARCHAR2(200), payzone VARCHAR2(200),
  employeeclassificationtype VARCHAR2(200), terminationtype VARCHAR2(200), terminationdescription VARCHAR2(200),
  departmenttype VARCHAR2(200), division VARCHAR2(200), dob VARCHAR2(200), state VARCHAR2(200),
  jobfunctiondescription VARCHAR2(200), gendercode VARCHAR2(200), locationcode VARCHAR2(200),
  racedesc VARCHAR2(200), maritaldesc VARCHAR2(200), performance_score VARCHAR2(200),
  current_employee_rating VARCHAR2(200)
) TABLESPACE wftrack_data;
CREATE TABLE stg_survey_raw (
  employee_id VARCHAR2(200), survey_date VARCHAR2(200), engagement_score VARCHAR2(200),
  satisfaction_score VARCHAR2(200), work_life_balance_score VARCHAR2(200)
) TABLESPACE wftrack_data;
-- After running load_staging.py: SELECT COUNT(*) FROM stg_employee_raw; -> 3000   SELECT COUNT(*) FROM stg_survey_raw; -> 3000
