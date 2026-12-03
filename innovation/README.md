# Innovation: WorkforceTrack web interface with barcode badges

**Option from Phase 0:** *User interface with a security view* (the app calls the PL/SQL procedures and shows the audit log).
**What changed from Phase 0, and why:** the plan named Streamlit; I built the interface with **Flask** (Python 3) instead, because it is a small pure-Python tool that is easy to install and to explain line by line. The idea is the same: a web app on the real Oracle PDB that calls the PL/SQL package. I also added **barcode badges**: every employee gets a printable Code 128 badge, and scanning it records check-in and check-out.

## What it does
| Page | What it does | Database object used |
|---|---|---|
| Dashboard | KPIs, productivity, task completion and attendance by department, allowed/denied counts | views `vw_staff_public`, `vw_attendance_by_department`, `vw_task_progress`, `vw_productivity_by_department`, table `audit_log` (read-only account) |
| Attendance | check-in and check-out forms | `employee_mgmt.start_day`, `employee_mgmt.end_day` |
| Tasks | assign a task, change its status (IN OUT parameter) | `employee_mgmt.new_task`, `employee_mgmt.set_task_status` |
| Evaluation | score and grade of an employee | `employee_mgmt.save_evaluation` |
| **Scan badge** | a barcode scanner (or typing the number) records check-in on the first scan of the day and check-out on the second | `employee_mgmt.start_day`, `employee_mgmt.end_day` |
| **Badge** | printable employee badge with a Code 128 barcode (from the Search page) | view `vw_employee_directory`; `barcode128.py` draws the barcode |
| Search | name search protected against SQL injection | procedure `search_employees` (bind variable, white list) |
| Audit log | every allowed and denied attempt with the database user, filter by result | `audit_log` (read-only account) |
| Security | buttons that try to bypass the rules and must fail | privileges of `sup1` |

## Tools and versions
Python 3 · Flask 3 · python-oracledb 2 (thin mode, no Oracle client needed) · Oracle Database 21c XE · any modern browser. Barcode: Code 128 subset B, written in `barcode128.py` (no library). A USB barcode scanner behaves like a keyboard, so it needs no driver; camera scanning is optional and needs a browser with `BarcodeDetector`.

## Files
`app.py` (pages and calls), `db.py` (connections, errors), `barcode128.py` (barcode), `templates/` (pages), `requirements.txt`, `.env.example` (settings without secrets), `screenshots/`.

## How to connect it to the PDB and run it
1. Run `database/ddl/12_phase6_security.sql` (roles and the users `sup1`, `hr1`; put your own passwords where it says `<your_password>`) and `database/ddl/13_phase7_innovation.sql` as `musana_admin`.
2. Install: `python -m pip install -r requirements.txt` (inside the `innovation` folder).
3. Copy `.env.example` to `.env` and write your passwords in it: `WFTRACK_SUP_PASSWORD=<your_password>` and `WFTRACK_HR_PASSWORD=<your_password>`. The file `.env` is in `.gitignore` and is never committed.
4. Start: `python app.py` and open http://127.0.0.1:5000 (local computer only).

## Security of the tool
- **Two accounts, least privilege.** The app connects as `sup1` (role `wf_supervisor`: can only EXECUTE the package `employee_mgmt` and `search_employees`) and as `hr1` (role `wf_hr`: can only read views and the audit log). Neither has any privilege on a table, so the app cannot change data except through PL/SQL.
- **Rules stay in the database.** If the app inserts on a weekday or a holiday, the Phase VI trigger denies it and the app shows the database message; the denied attempt appears in the audit log with the user `SUP1`.
- **The Security page** runs a `SELECT` and a harmless `UPDATE` directly on the table as `sup1`; the database answers ORA-00942, which proves the app cannot bypass the package.
- **SQL injection:** all queries use bind variables; the one dynamic part (the sort column) is checked against a white list; the barcode scan accepts digits only.
- **Forms:** a CSRF token is checked on every POST.
- **Secrets:** passwords are read from the local `.env` file or from environment variables and are never in the code or in GitHub.
- **Limits:** the app is a local demo (no login page, no HTTPS); an application login would be the next step.

## Screenshots
Evidence of the working tool is in `screenshots/`.
