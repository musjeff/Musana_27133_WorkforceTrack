-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 01_test_functions.sql: normal, edge and invalid tests for the 4 functions.
SET SERVEROUTPUT ON
-- is_working_day
SELECT is_working_day(DATE '2025-04-15') AS tuesday FROM dual;            -- Y
SELECT is_working_day(DATE '2025-04-19') AS saturday FROM dual;           -- N
SELECT holiday_date, holiday_name FROM public_holidays ORDER BY 1;
-- take a holiday date from the list above and test it (expect N):
-- SELECT is_working_day(DATE '2025-04-07') FROM dual;
-- calc_productivity_score
SELECT calc_productivity_score(5, 5) AS best FROM dual;                   -- 100
SELECT calc_productivity_score(3, 4) AS normal FROM dual;                 -- 68
SELECT calc_productivity_score(1, 1) AS lowest FROM dual;                 -- 20
SELECT calc_productivity_score(9, 3) AS invalid FROM dual;                -- ORA-20003
-- grade_from_score (boundaries)
SELECT grade_from_score(85) g85, grade_from_score(84.99) g8499, grade_from_score(70) g70,
       grade_from_score(55) g55, grade_from_score(54.99) g5499, grade_from_score(0) g0 FROM dual;  -- A B B C D D
SELECT grade_from_score(150) FROM dual;                                   -- ORA-20004
-- task_completion_rate
SELECT employee_id, COUNT(*) AS total_tasks, SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed
FROM tasks GROUP BY employee_id FETCH FIRST 3 ROWS ONLY;
-- SELECT task_completion_rate(<ID FROM THE LIST ABOVE>) FROM dual;       -- completed / total * 100
SELECT task_completion_rate(99999) FROM dual;                             -- ORA-20005
