> Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack | PDB: c_27133_musana_wftrack_db

# Phase VI – recorded test results
| # | Test | Expected | Actual | Result | Screenshot |
|---|---|---|---|---|---|
| 1 | INSERT, UPDATE, DELETE on a weekday (Tue 2026-12-01) | ORA-20100 denied | ORA-20100 with clear message | PASS | 42 |
| 2 | INSERT on a weekend (Sat 2026-12-05) | allowed | 1 row created | PASS | 44 |
| 3 | INSERT on a holiday (Sat 2026-12-26) | ORA-20101 denied | ORA-20101 | PASS | 43 |
| 4 | Every attempt in audit_log with the user's name | ALLOWED and DENIED lines, user MUSANA_ADMIN / SUP1 | as expected | PASS | 45, 54 |
| 5 | Error message is clear | "Action denied: ... Try again on a weekend." | as expected | PASS | 42, 43 |
| 6 | Denied attempt survives the ROLLBACK | DENIED line still in audit_log | still there | PASS | 41 |
| 7 | Compound trigger: one audit line for one 3-row UPDATE | 1 ALLOWED line, 3 rows | 1 line | PASS | 46 |
| 8 | TKPROF output for two transactions | two reports | trace/txn1_tkprof.txt, trace/txn2_tkprof.txt | PASS | 47–51 |
| 9 | SQL injection attempt fails | 0 rows, employees still 300 | 0 rows, 300 | PASS | 55 |
| 10 | User without privileges is blocked | ORA-00942 / PLS-00201 | as expected (hr1, sup1) | PASS | 52, 53 |
