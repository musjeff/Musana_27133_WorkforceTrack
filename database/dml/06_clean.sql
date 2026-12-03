-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack (Workforce Monitoring and Productivity System)
-- 06_clean.sql (Task 8). Rows changed by each step are written after the statement.
UPDATE stg_employee_raw SET departmenttype = TRIM(departmenttype) WHERE departmenttype <> TRIM(departmenttype);  -- 2020 rows: extra spaces in "Production"
UPDATE stg_employee_raw SET title = TRIM(title) WHERE title <> TRIM(title);                                      -- 8 rows: "Data Analyst " vs "Data Analyst"
SELECT COUNT(DISTINCT title) AS titles, COUNT(DISTINCT departmenttype) AS departments FROM stg_employee_raw;      -- 31 titles (was 32), 6 departments: spelling variants merged
DELETE FROM stg_employee_raw WHERE empid IN (                                                                    -- 2 rows: same person/e-mail under two EmpIDs (kept the lower ID)
  SELECT empid FROM (SELECT empid, ROW_NUMBER() OVER (PARTITION BY LOWER(ademail) ORDER BY TO_NUMBER(empid)) AS rn FROM stg_employee_raw) WHERE rn > 1);
DELETE FROM stg_survey_raw WHERE employee_id NOT IN (SELECT empid FROM stg_employee_raw);                        -- 2 rows: survey rows of the removed duplicates
CREATE TABLE stg_employee_clean AS                                                                               -- 1466 rows: real DATE/NUMBER types; Active employees without exit date only
SELECT TO_NUMBER(e.empid) AS empid, e.firstname || ' ' || e.lastname AS name, e.title, e.supervisor, e.ademail AS contact,
       TO_DATE(e.startdate, 'DD-Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH') AS hire_date, e.departmenttype AS dept_name,
       TO_NUMBER(e.current_employee_rating) AS rating, TO_NUMBER(s.engagement_score) AS engagement
FROM stg_employee_raw e JOIN stg_survey_raw s ON s.employee_id = e.empid
WHERE e.employeestatus = 'Active' AND e.exitdate IS NULL;
COMMIT;
