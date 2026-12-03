-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 06_upcoming_month_holidays.sql: holidays of the upcoming month for a given date. Change the date to test month/year end.
SELECT holiday_date, holiday_name
FROM holidays
WHERE holiday_date BETWEEN TRUNC(ADD_MONTHS(DATE '2026-12-15', 1), 'MM')
                       AND LAST_DAY(ADD_MONTHS(DATE '2026-12-15', 1))
ORDER BY holiday_date;
