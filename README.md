# Workforce Monitoring and Productivity System (WorkforceTrack)

| | |
|---|---|
| **Student** | Musana Jean Bosco · ID **27133** · Group **C** |
| **Course** | INSY 8311 – Database Development with PL/SQL · AUCA, 2026-2027 Semester I |
| **Instructor** | Eric Maniraguha |
| **Repository** | [github.com/musjeff/Musana_27133_WorkforceTrack](https://github.com/musjeff/Musana_27133_WorkforceTrack) |
| **Database** | Oracle 21c XE · pluggable database `c_27133_musana_wftrack_db` · schema `musana_admin` |
| **Status** | Phases 0–VI finished · Phase VII (innovation) planned |

## 1. Project summary
WorkforceTrack is an Oracle database that records daily attendance, task assignment and productivity evaluation of employees, per department. Business rules live in the database (procedures, functions, a package, triggers), every attempt to change data is audited, and access is limited by roles. 300 real employees from a public dataset are loaded; attendance, tasks and holidays are generated and clearly labelled.

## 2. Problem statement
Organisations that record attendance, hours and tasks on paper or spreadsheets get inaccurate, alterable data and cannot compare productivity between departments. Long-term absence reduces firm revenue and productivity (Aarstad & Kvitastein, 2023). Supervisors and HR managers need a reliable, auditable record.

## 3. Objectives
**Main:** build a secure, auditable Oracle database that tracks attendance, tasks and productivity per employee and department.
**Specific:** (1) model the attendance → task → evaluation process and normalise it to 3NF; (2) implement procedures, functions, a cursor and a package; (3) enforce rules with triggers and audit every attempt; (4) give users a web interface and dashboard on the live database (Phase VII).

## 4. Data source
Kaggle – [Employee/HR Dataset (All in One)](https://www.kaggle.com/datasets/ravindrasinghrana/employeedataset), licence **CC0 Public Domain**. Files used: `employee_data.csv` (3,000 rows × 26 columns) and `employee_engagement_survey_data.csv` (3,000 rows), stored unchanged in `data/raw/`.
- **Loaded from the dataset:** 300 employees (stratified over 6 departments), their supervisors, titles, start dates, ratings and engagement scores.
- **Generated (not in the dataset):** 5,700 attendance rows (April 2025 weekdays), 891 tasks and 8 public holidays, made by `database/dml/generate_attendance_tasks.py` (seed 27133).
- **Quality report and cleaning log:** [data/dataset_card.md](data/dataset_card.md) (for example 2,020 department values with extra spaces, 2 duplicate e-mails, 991 "Active" employees with an exit date).

## 5. Database design
Eight tables in 3NF: `supervisors`, `departments`, `employees`, `attendance`, `tasks`, `productivity_records`, `public_holidays`, `audit_log`. All constraints are named (`pk_`, `fk_`, `uq_`, `ck_`, `nn_`), indexes `idx_`, views `vw_`. Foreign-key delete rules: SET NULL (department → supervisor), NO ACTION (employee → department, productivity), CASCADE (attendance and tasks → employee).

![ERD](docs/design/erd.png)

Details: [normalization.md](docs/design/normalization.md) · [data_dictionary.md](docs/design/data_dictionary.md) · [erd.dot](docs/design/erd.dot)

## 6. Repository structure
```
Musana_27133_WorkforceTrack/
├── README.md
├── data/                 dataset card, quality check script, raw CSV files
├── database/
│   ├── setup/            Phase III: PDB, user, tablespaces
│   ├── ddl/              Phase IV/VI: tables, constraints, indexes, views, audit + security
│   ├── dml/              Phase IV: staging, cleaning, loading, generated data
│   └── tests/            Phase IV: constraint, cascade and validation tests
├── plsql/                Phase V/VI
│   ├── README.md         Phase V design answers
│   ├── functions/  procedures/  packages/  analytics/
│   ├── triggers/         Phase VI: clock, rule function, audit logger, triggers
│   └── security/         Phase VI: SQL-injection-safe search
├── queries/              test, audit-log, holiday and injection queries
├── tests/                Phase V and VI test scripts and recorded results
├── trace/                Phase VI: TKPROF reports of two transactions
├── screenshots/          evidence of every phase (numbered, PDB name visible)
└── docs/
    ├── research/  proposal/  presentation/       Phase 0
    ├── business_process/                         Phase I
    ├── design/                                   Phase II
    └── phase6_report.pdf                         Phase VI report
```

## 7. Phases

### Phase 0 – Research, proposal and slides
Research log with 6 sources read: [docs/research/research_log.md](docs/research/research_log.md) · proposal: [docs/proposal/WorkforceTrack_proposal.docx](docs/proposal/WorkforceTrack_proposal.docx) · slides: [docs/presentation/WorkforceTrack_presentation.pdf](docs/presentation/WorkforceTrack_presentation.pdf)

### Phase I – Business process modelling
**Process:** daily attendance recording, task assignment and productivity evaluation. An employee checks in on a valid working day, the supervisor assigns and confirms tasks, the system records check-out and hours, and the supervisor records a productivity evaluation; HR reads the reports; every change is audited. **Actors:** Employee, Supervisor, Oracle database system, HR Manager, Payroll (external). **Tool:** diagrams.net.
**Published diagram link:** `https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=workforce-track-bussiness-process.io.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Page-1%22%20id%3D%22OSYf2NrhQzPhhY8aSy27%22%3E7V1bd5u4Fv41WavnIVkS4vqYOEl71mpPe5o57fRplgxyzBQjH4ybuL9%2BJECOEXKMBcK4M3lojQBh69v69kV7iws0WTy%2FzfBy%2FoFGJLmwQPR8gW4vLMu3EfuXN2zKBttxy4bHLI7KJvjS8BD%2FJFUjqFrXcURWtQtzSpM8XtYbQ5qmJMxrbTjL6FP9shlN6k9d4kfSaHgIcdJs%2FRpH%2Bbz6WQ54aX9H4se5eDIE1ZkFFhdXDas5jujTThO6u0CTjNK8%2FLR4npCEj50Yl%2FK%2B%2Bz1nt18sI2ne5oZ3v1%2F%2B9%2BOXm8CGi%2BTtbfR1dr%2BKLqHV7KbqeZVvxCCsnuJFglN2dDOnWfyTpjlO2CnAGp7mcU4eljjk1z4xGeAX5Qt%2BGrKPszhJJjShWdETciPfc23ezvrYaZ8Vf6x9lWf0O9k5g64dG%2FGeym%2F1Ayfr6ls90ez7jGbswZaLF%2Fy56XS1LK4EeYbD7xfWhEsejpMNl4Y8J2mEU349b8%2Fx6jtvTiP%2B%2BzMarcM8%2FhHnm6vqSSTLyfPOkFTD%2BpbQBckz3uV8B3nbrXB%2B2hET6JdtVTdCFKq54FeHuJLRx23PLzCyDxWSR6Bq2U1UX4V%2FB2vWPZtb5DCyTJ6X5N%2Fpis3PqgWvluUUnMXPJGqCH0Zk6k%2BVILsoQJEK5K8M5Dh9LHDkQ06XJF1pAeQ18RFNohMY1PBxjOHj6uOT0XUa8dHVmH2zYOYVwBwBwGRO%2BEwCcao16opZIY26BeqjDo2NevUcEjUoX2OapNE1Vy%2FsKEzwahWH9ZGvwxSRGV4n%2BXs8JckNY6bH4rQY%2F1IH3ST87CccRVze%2BX0WsFWIHB50IbgZSTDjtPqv3UHiNQGvnvCJxmxoXqaIWwdLprAVXTNCrm7aVUZSP5Y01ZDUT46zR5I3%2Bilw3%2F5ofVFAQB95Jv15HWvVJMRJ%2FJhy4WD9EwbyDZ83MbMrrqsTiziKeJeSpDTn3wW65vZNRnDODCELXO%2FoMYZwSLNIT2E1ZyYEdn1qegNNTdRhJmZzupiuVzoKS6ZHPyRhqKLHqe%2FYjhKeLwxobkA81fUUNzBSygUe82Gn7CLWjO61kAoOIwXtOlLmdBfqYFu0mzr10U9pYXfuQlU19TbFwm4qDjXhcSUV5wyGjtNZxxUM3kIATqIMyXOc%2F86Pr6DrVcffimN3e3z7XD2oONjsHHwiWczGmQtL2ZayMS%2B78wNbNJT9Ic8XDS8dFkeb3SO5y3JsSvXVgvDGotYlokeyPm6t1y1J0mUDwbRi72BZG%2FR8CIwc4qk0S%2BB6CLsqVrpLSwnIyJ%2Bsb6Kn5BXmt8xN3gHE%2BuMmrzM3nYRytiRRJwjnAD20ZQJ3VEwge2PI0mUCWed5AzNBFXqpAoN4KiSnrekvxHVX6JjkFjJUl7UjDBGyin9WX4XLyJL%2F%2BmI8nJsL55a1xOmcaZT8t8JSKnrv1Xf8z8fWNKKULSEVrcVKXEJnsxUxA3Rg2iClbLRmScE1c4YkSRv8IjsS7M%2F3j4uzXFhuUnwXWPuK7v%2FXPEB8s2CzJU4vc7os%2FUGwfC56EefZp0f%2B%2F0NOM%2B4YYpWXWD6BjTJ%2FSHl9X1oF2rCmVmwRgxTT3zalVmzHNP6DOySv%2BvxGPBRHtgKMeSi2pw9Xl9hnGBJnzwrD3jl5zewKBpxYK9AYeac58lL403btK6c29tDc2PudLbCD3mFwSlNt6x06u77hq37hqKwv%2B1AYp631ZQdSR2BY68s2rpRPT8q%2FlQuIb1Y5zte84ROTdCaQ%2F9JiCuswR6M6pjAwxRNOl3DswOtT%2F1tGDI8tRwOBhgYEioi4TNbCOd7U7%2BgfAcs4U9sK%2F%2BYETO1Be5err6yjo3jjYvCmOteNpTlQ7mrgYJqDhiXx3WyPfXkjunS%2BL9%2BkySclza8LWtmh%2Bb4YRSZ1KWAqR0n6Y5QObtLQdrfIOaDrXGvYFf6OROSOP9DKpkh3M0jkQluflMhhjcSdV0l8VITtOHWVLhtVbdnaBa%2BbBqa5%2BkRuNUGhDxQEC4o%2F1bS%2FAYEDlGLQoN5aqsObYpn2knGCnoGt4GK%2FTgpu4A9ECv5pwJph90iwJh7aA9YEJ%2BE6KU3vOZsjHC%2BeBKG5UHXY9vYAqqGz1aT9w3OeiWI7q9m1texLcAV8eGC1qstithDnkTC6K%2FnJMhO3ZnTJRriU%2BcAwpQv5HpolMHAsS%2BmFu7fwXsUfR1jT%2FUeyJZpw%2FTqJI2Ms7o4jaU0jZlK5NCFdLBPCUws0E9MUKdVizuxZVzAX23a7R0xOl917kGKFrI2EYj1Qn2TaecCeI3U0cCKwW9kU2lkCrkJ4zj5L4NvdQ2s%2BUApXdcslT9ODXl2LWq2FzXzugNshmbWTIT4jrjrTOPKC6R6Dm6azOFu88HZMe8tXlRwhhOpxx8bqUX%2Bs3T1f9W9fk%2BFC%2F%2BoAXq2XDaWyDEvO%2FjJNx25XOnb%2BoeO9dAyuXA%2B4I2bjE8WwZgAjgI%2BKYd16oGUMS6wST7bGNhdmXqPKr9ALZSmySiS7W2ZwKE%2Fk%2Fhj8RLGsPgOPn6v8uFoZMNdK%2FBqsrWhVMEnJ18I53bdW2B9MZx7T2savvu0edEu9dscVt0JICnDKkYu2Whz59Y6gHCk1rMU96zSU4Nqe63uvhKeaIRJoI2ePQVcmy4Y04hHuKC7vEOm2SZ41c28bGUKf6nTSSMMtO%2B%2BQiHt4TQPaEsMYSxry0FkyzKgooGnKQzkhoLUpL6UqDZw74lWetbYlL8Tpl7LkefkFeBPirJApXlfA9RRl%2F6T8iUXxcHuT8EDoBViSEXiEsb%2Bp9Wne9PdOlJ3Sp8r4ygSnKL1YRzEfQ5IKWjVQmu%2FYdWwRcEzxevcMll%2BwbE8I7EgUh1xtB3UD8kjejWXggLx3ohjAFEbRTOk2QuChgCgjso0yHT7z%2F3hPH7Vm%2FeG1TVtyF82tbXony1CJPKzegsN2HbVS%2FRKTp2JSLWmW95b5LeVpQnnojS1ker%2BSpw6urL4Id1zOumPX6xuRLenf1lnegVQoGUgdGSZc%2F0S1HjqE%2B7kkXMa3Eafbu8UyoRvCqZfvt3MtbfDHI6%2FVqbojrkEQqopXKDGElACKjHnafpf4Sm%2BJJ8SNAD9385jhKCY18zlyGITKpJQgYD6uowJXCpYwkqGc1nEYkmXpP1ogIT%2B496eXreI3MZTDsVL5HTK2F4Z%2FnsGSnRRD5Fl1oge%2BdYDpu%2BQYCpkfCf1vwzL7JKX9hjlSRwPb2%2F6JMiAiTPxZqGYPj2CXKFWDG%2Fpkqkw0vE8w33yNVCrhgm%2F1y4MrIcXhvNyYrTjOMxynxbEGg7RYd5NC78hYkrJ%2FnpkT%2B9zyvsxEIc8j4QkklXfZutvpIHmHroG30%2FErv1w7nuv%2Fk5nxeqKcVN4AjxW1wWK1%2Fjj3WAPAAWR2TCgXAHjLF%2B0U2oQmzPq8XC%2BLb48zc9uvObL%2BNxZXEJpqZLC5AAfwqAi8deu5e1IkN2HhJoQJXWkiplDxTh0xWyoYtI0F4YQDeWYqvq2mDsalqaXMOFs3oIOcekdo4IBOUH8jxvGaWojdL6Wpu258t02hhK6Uz95eUZtXzUGXyFAHbw4AH79aGKbQvY63L889y7jGYPM5o4Xj1utC6oFyMWiZWkcNTrCbBhviyUShcxlYBSzD76ZRL%2BlOSZkCERGeGmuqrtuDEsbGIrMilm9wt4dAnRfzUB3SLJ%2FTR5ri5O6lVULv5Zr3lO8nWQjUnyTPN9X7l%2FA6p3Vxi5kuyfjVX%2FFmy91iz4fmlmvijHr%2FhwGMi3KUWnJ772IA24iBYteOHRyr3cs0oBo8Ne6QLQZfqx4qumOGafFyH3FBJWGvWVlQ8pt0469yP45tDWqtwTZhvPGLyr7VX6%2BnsJ6gx3EKo%2BwRWt6VpvOwTQIRXQ28HADbJHudrzj%2BHaVRfwf3QOpINptMy2Kb9wWcryz2teJxVsKoXZm6jZvu2xnXtDAqEuKasqfpp21fL7XvhVS6flpG87J8Dd1yx1dh0r37zI4%2F4JSJcHah434p9gAJ6u6XVIFiG4twQ0WEuzeMAHDvru%2BbGMEphsTqE6PWzvXDZpWTxYU1%2BZjhMvDNvGw8xSu9vXVUu7m8iiQytv2tKlbZG5LbLRYamzKEkeX3iaQit2E2w3uKUB%2FWS5L9iFfU1DyUN3UwFulqp6c10dumgOxLKDGJ3jYzpYHe3TbxZAjsoLFqD%2FEaj2ONrpMnkPT1OqZxrUrJ%2FiBydB1LqRywUS9k%2BoUAXTdastWW%2FnmvSvW4s4eo2xnFOpRIju9fAwzwogcpy%2FzTeprE4R%2Fvyne46tWXHN5yqVFfYmwnCL%2FNS2BGyPD98Ls%2Frtft2SKvWThHrm4ZCZI6ggNnHWjGsV%2BkqprGEV7NCzGCZpc1Wi4hjUZSHF8q%2BNV9NZCL5MrhYSMpgSJ98Gx0Ay8mKj6BSVH12Zc2kLICPXlFwZg2CBT1tmeDxuctGp%2FZYMTkhyk8XDmGZQ4PY3HGAfAozGRDM0JGQKM0ix1mlO%2FY80JnbKDmH2jEXYi7vwA%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E`
[Diagram (PDF)](docs/business_process/business_process_diagram.pdf) · [Explanation (PDF)](docs/business_process/business_process_explanation.pdf) · [Process to database mapping](docs/business_process/process_to_database_mapping.md)

### Phase II – Data, normalisation and logical design
UNF → 3NF with real rows, ERD and data dictionary (see section 5), dataset card and quality report ([data/dataset_card.md](data/dataset_card.md)), `data/quality_check.py`.

### Phase III – Pluggable database creation
PDB `c_27133_musana_wftrack_db` (group C), admin user `musana_admin`, tablespaces `wftrack_data`, `wftrack_idx`, `wftrack_temp`, EM Express on port 5533. Scripts: [database/setup/](database/setup/) (order in `00_run_order.md`). Evidence: `screenshots/01–07`.

### Phase IV – Table implementation and data insertion
- **DDL:** [database/ddl/01–04](database/ddl/) – 8 tables, 27 NOT NULL, 8 PK, 4 UNIQUE, 5 FK, 8 CHECK constraints, 6 indexes (execution plan before/after: full table scan → index range scan), 4 views (one read-only).
- **Data:** [database/dml/](database/dml/) – staging → clean → load pipeline with Python (`load_staging.py`) and SQL (`05`–`07`), then the generated data.
- **Tests:** [database/tests/](database/tests/) – constraint violations, delete rules (NO ACTION, CASCADE, SET NULL) and validation queries; [queries/test_queries.sql](queries/test_queries.sql).
- **Row counts:** supervisors 6 · departments 6 · employees 300 · productivity_records 300 · attendance 5,700 · tasks 891 · public_holidays 8.
- Evidence: `screenshots/09–22`.

### Phase V – PL/SQL development
Design answers (8 questions): [plsql/README.md](plsql/README.md).
| Component | Objects |
|---|---|
| Procedures (6) | `insert_attendance`, `check_out`, `assign_task`, `update_task_status` (IN OUT), `record_productivity`, `regrade_productivity` |
| Functions (4) | `is_working_day`, `calc_productivity_score`, `grade_from_score`, `task_completion_rate` |
| Packages | `wf_constants` (business values), `employee_mgmt` (7 public subprograms, private `validate_employee`, transaction `start_day_with_task` with SAVEPOINT) |
| Cursor | `regrade_productivity`: explicit cursor, `BULK COLLECT ... LIMIT 100`, `FORALL` |
| Window functions | `RANK`, `LAG`, running `SUM OVER` in [plsql/analytics/](plsql/analytics/) |
Errors use `RAISE_APPLICATION_ERROR` codes -20001 to -20020; no COMMIT inside procedures (the caller decides). Tests: [tests/01–05](tests/) and [tests/phase5_test_results.md](tests/phase5_test_results.md) (27 tests: normal, edge, invalid; transaction rollback proof; all objects VALID). Evidence: `screenshots/23–38`.

### Phase VI – Advanced programming and auditing
**Mandatory rule:** nobody can INSERT, UPDATE or DELETE on the protected tables (`attendance`, `tasks`, `productivity_records`) on weekdays (Monday–Friday) or on public holidays; weekends are allowed. Every attempt, allowed or denied, is logged.
| Part | What was built |
|---|---|
| Holidays and audit | view `holidays` over `public_holidays`; `audit_log` with `result` (ALLOWED/DENIED) and `message` – [database/ddl/11](database/ddl/11_phase6_audit_holidays.sql) |
| Function | `check_restricted_day` returns HOLIDAY, WEEKDAY or ALLOWED; only holidays of the current and the upcoming month count (`ADD_MONTHS` handles month and year end) |
| Test clock | package `wf_clock`: a session test date to prove weekend and holiday behaviour on a normal weekday |
| Logging | `log_attempt` (autonomous transaction, so a DENIED line survives the rollback) and `enforce_rule` |
| Triggers | simple statement triggers on `attendance` and `tasks`; compound trigger on `productivity_records` (one audit line per statement) – [plsql/triggers/](plsql/triggers/) |
| Trace | two transactions traced and formatted with TKPROF: [trace/txn1_tkprof.txt](trace/txn1_tkprof.txt), [trace/txn2_tkprof.txt](trace/txn2_tkprof.txt) |
| Security | roles `wf_supervisor` (package only) and `wf_hr` (read-only), users `sup1`, `hr1` – [database/ddl/12](database/ddl/12_phase6_security.sql); `search_employees` with bind variable and white list against SQL injection – [plsql/security/](plsql/security/) |
**Key finding (TKPROF):** `FORALL` fires a statement trigger once per element, so a bulk update of 29 rows wrote 29 audit lines; a batch flag is the planned fix.
**Report with answers to the 8 questions:** [docs/phase6_report.pdf](docs/phase6_report.pdf) · tests: [tests/06_phase6_rule_tests.sql](tests/06_phase6_rule_tests.sql), [tests/phase6_test_results.md](tests/phase6_test_results.md) · queries: [queries/05](queries/05_audit_log_queries.sql)–[07](queries/07_sql_injection_test.sql). Evidence: `screenshots/39–55`.

### Phase VII – Innovation (planned)
Option **User interface + security view**: a Python Streamlit app on the live Oracle database that calls the PL/SQL package, with a KPI dashboard and an audit tab showing denied actions.

## 8. How to run everything (as `musana_admin` unless stated)
1. **Phase III** (as SYSDBA, in the root): `database/setup/01` … `05`.
2. **Phase IV:** `database/ddl/01`–`04`; `python database/dml/load_staging.py` (folder `C:\wftrack` with the two CSV files); `database/dml/05`–`07`; `python database/dml/generate_attendance_tasks.py`; tests in `database/tests/`.
3. **Phase V:** `plsql/packages/00_wf_constants.sql`; `plsql/functions/01`–`04`; `plsql/procedures/01`–`06`; `plsql/packages/01` then `02`.
4. **Phase VI:** `database/ddl/11`; `plsql/triggers/01` … `07` in order; `database/ddl/12` (roles and users); `plsql/security/01`.
Connection: `sqlplus musana_admin/<password>@localhost:1521/c_27133_musana_wftrack_db`.
Note: after the Phase VI triggers exist, changes to the protected tables are only allowed on weekends that are not public holidays; to test on a weekday use `EXEC wf_clock.set_test_date(DATE '2026-12-05')` (and `EXEC wf_clock.clear_test_date` afterwards).

## 9. Known limitations
- Attendance, tasks and holidays are generated demo data.
- Holidays must be loaded before the month starts, otherwise they are not enforced.
- Bulk updates with `FORALL` write one audit line per element (see Phase VI).
- The Streamlit interface and dashboard belong to Phase VII.

## 10. Tools
Oracle Database 21c XE, SQL*Plus, SQL Developer, EM Express, TKPROF, draw.io (diagrams.net), Python (pandas, python-oracledb), Graphviz, GitHub.

## References (APA)
- Aarstad, J., & Kvitastein, O. A. (2023). Effect of long-term absenteeism on the operating revenues, productivity, and employment of enterprises. *Administrative Sciences, 13*(6), 156. https://doi.org/10.3390/admsci13060156
- Madyatmadja, E. D., & Adora, C. (2019). Designing and using a MySQL database for human resource management. *Advances in Science, Technology and Engineering Systems Journal, 4*(6), 285–290. https://doi.org/10.25046/aj040636
- Oracle. (n.d.). *Oracle Database PL/SQL language reference, 21c: PL/SQL triggers*. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/plsql-triggers.html
- ravindrasinghrana. (n.d.). *Employee/HR dataset (All in One)* [Data set]. Kaggle. https://www.kaggle.com/datasets/ravindrasinghrana/employeedataset


