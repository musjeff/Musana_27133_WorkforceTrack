-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 13_phase7_innovation.sql: what the web app (innovation/) needs. Run as musana_admin in c_27133_musana_wftrack_db.
-- A view for the productivity chart, and two grants. The app users still have NO privilege on any table.
CREATE OR REPLACE VIEW vw_productivity_by_department AS
SELECT d.dept_name,
       COUNT(*) AS employees,
       ROUND(AVG(p.productivity_score), 1) AS avg_score,
       SUM(CASE WHEN p.performance_rating = 'A' THEN 1 ELSE 0 END) AS grade_a,
       SUM(CASE WHEN p.performance_rating = 'B' THEN 1 ELSE 0 END) AS grade_b,
       SUM(CASE WHEN p.performance_rating = 'C' THEN 1 ELSE 0 END) AS grade_c,
       SUM(CASE WHEN p.performance_rating = 'D' THEN 1 ELSE 0 END) AS grade_d
FROM productivity_records p
JOIN employees e ON e.employee_id = p.employee_id
JOIN departments d ON d.dept_code = e.dept_code
GROUP BY d.dept_name;

GRANT SELECT ON vw_productivity_by_department TO wf_hr;
GRANT EXECUTE ON search_employees TO wf_supervisor;
