-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- Business question: how do the hours of one employee change compared with the previous working day?
-- Decision: a sudden drop can show illness or a problem, so the supervisor can talk to the employee.
SELECT attendance_date, status, hours_worked,
       LAG(hours_worked) OVER (ORDER BY attendance_date) AS previous_hours,
       hours_worked - LAG(hours_worked) OVER (ORDER BY attendance_date) AS change_in_hours
FROM attendance
WHERE employee_id = 1001
  AND attendance_date BETWEEN DATE '2025-04-01' AND DATE '2025-04-30'
ORDER BY attendance_date;
-- Result: one row per working day of April 2025 for employee 1001, with the previous day's hours and the change; the first day has no previous value, and an absent day shows 0 hours.
