> Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack | PDB: c_27133_musana_wftrack_db

# Phase V – recorded test results (expected vs actual)
Test scripts: `01` to `05` in this folder. Employee used: 1001. All tests were run in SQL*Plus on 29 Nov 2026 and rolled back.

| # | Object | Type | Input | Expected | Actual | Result | Screenshot |
|---|---|---|---|---|---|---|---|
| 1 | is_working_day | normal | Tue 2025-04-15 | Y | Y | PASS | 23 |
| 2 | is_working_day | edge | Sat 2025-04-19 | N | N | PASS | 23 |
| 3 | is_working_day | edge | a holiday date | N | N | PASS | 23 |
| 4 | calc_productivity_score | normal | (3, 4) | 68 | 68 | PASS | 24 |
| 5 | calc_productivity_score | edge | (5,5) and (1,1) | 100 and 20 | 100 and 20 | PASS | 24 |
| 6 | calc_productivity_score | invalid | (9, 3) | ORA-20003 | ORA-20003 | PASS | 24 |
| 7 | grade_from_score | edge | 85, 84.99, 70, 55, 54.99, 0 | A B B C D D | A B B C D D | PASS | 25 |
| 8 | grade_from_score | invalid | 150 | ORA-20004 | ORA-20004 | PASS | 25 |
| 9 | task_completion_rate | normal | employee with tasks | completed / total x 100 | matched | PASS | 26 |
| 10 | task_completion_rate | invalid | 99999 | ORA-20005 | ORA-20005 | PASS | 26 |
| 11 | insert_attendance | normal | 1001, Mon 2025-05-05 | new id | new id | PASS | 27 |
| 12 | insert_attendance | invalid | Sunday / duplicate / unknown employee / bad status | 20007 / 20008 / 20005 / 20006 | same | PASS | 27 |
| 13 | check_out | normal | 08:00 to 17:00 | 9 hours | 9 | PASS | 28 |
| 14 | check_out | edge | 08:00 to 20:00 | 12 hours (allowed) | 12 | PASS | 28 |
| 15 | check_out | invalid | twice / no check-in / before check-in / 13 h | 20010 / 20009 / 20011 / 20012 | same | PASS | 28 |
| 16 | assign_task | normal + edge | due in 7 days; due today | new ids | new ids | PASS | 29 |
| 17 | assign_task | invalid | past date / empty title / unknown employee / 150-char title | 20014 / 20013 / 20005 / 20015 | same | PASS | 29 |
| 18 | update_task_status | normal | ' in progress ' then 'COMPLETED' | In Progress, Completed (IN OUT cleaned) | same | PASS | 30 |
| 19 | update_task_status | invalid | change completed / unknown task / 'Done' / back to Pending | 20018 / 20016 / 20017 / 20018 | same | PASS | 30 |
| 20 | record_productivity | normal + edge | (3,4), (5,5), insert path (2,2) | 68 B, 100 A, 40 D | same | PASS | 31 |
| 21 | record_productivity | invalid | rating 0 / NULL / unknown employee | 20003 / 20002 / 20005 | same | PASS | 31 |
| 22 | employee_mgmt | normal | employee_summary, start_day_with_task | text and ids | same | PASS | 32 |
| 23 | employee_mgmt | invalid | call the private validate_employee | PLS-00302 | PLS-00302 | PASS | 32 |
| 24 | regrade_productivity | normal | 50 damaged grades | repaired = wrong_before, wrong_after = 0, total 300 | same | PASS | 33 |
| 25 | window functions | normal | 3 queries | rows returned | rows returned | PASS | 34-36 |
| 26 | start_day_with_task | failing transaction | empty title | attendance 0 before, 0 after failure | 0 / 0 | PASS | 37 |
| 27 | all objects | compile | USER_OBJECTS | all VALID, 0 invalid | same | PASS | 38 |

## How to prove a transaction that fails half-way leaves the data unchanged
start_day_with_task inserts the attendance first and the task second. With an empty title the second step fails; the SAVEPOINT rolls the attendance back, so the count of attendance rows stays 0 (test 26).
