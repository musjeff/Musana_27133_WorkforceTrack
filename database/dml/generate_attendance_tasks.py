# Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
# generate_attendance_tasks.py - Phase IV: the Kaggle dataset has NO attendance, tasks or holidays, so these
# three tables are GENERATED (random, fixed seed = repeatable) for the 300 loaded employees. Labelled as generated data.
import datetime as dt
import getpass
import os
import random
import oracledb

USER = "musana_admin"
PASSWORD = os.environ.get("WFTRACK_ADMIN_PASSWORD") or getpass.getpass("Password of musana_admin: ")   # never written in the code
DSN = "localhost:1521/c_27133_musana_wftrack_db"
random.seed(27133)

HOLIDAYS = [  # demo list of public holidays (Rwanda-style), used by the restriction trigger in Phase VI
    (dt.date(2025, 4, 7), "Genocide against the Tutsi Memorial Day"), (dt.date(2025, 4, 18), "Good Friday"),
    (dt.date(2025, 4, 21), "Easter Monday"), (dt.date(2025, 5, 1), "Labour Day"),
    (dt.date(2025, 7, 1), "Independence Day"), (dt.date(2025, 7, 4), "Liberation Day"),
    (dt.date(2025, 8, 15), "Assumption Day"), (dt.date(2025, 12, 25), "Christmas Day")]

TASKS = {
    "PROD": ["Inspect production line", "Record batch output", "Maintain equipment log", "Quality check on batch"],
    "ITIS": ["Resolve support tickets", "Update network inventory", "Apply security patches", "Back up servers"],
    "SALES": ["Follow up client leads", "Prepare sales report", "Update CRM records", "Visit key account"],
    "SWE": ["Write unit tests", "Develop feature module", "Fix reported bugs", "Review pull requests"],
    "ADMIN": ["File monthly records", "Prepare meeting minutes", "Order office supplies", "Update staff register"],
    "EXEC": ["Review quarterly targets", "Approve department budget", "Prepare board briefing", "Meet department heads"]}


def workdays(start, end, holidays):
    d = start
    while d <= end:
        if d.weekday() < 5 and d not in holidays:
            yield d
        d += dt.timedelta(days=1)


def make_attendance(emp_ids):
    rows = []
    days = list(workdays(dt.date(2025, 4, 1), dt.date(2025, 4, 30), {h for h, _ in HOLIDAYS}))
    for emp in emp_ids:
        for d in days:
            r = random.random()
            if r < 0.05:
                rows.append((emp, d, None, None, 0, "Absent"))
                continue
            late = r < 0.15
            cin = dt.datetime.combine(d, dt.time(8, 0)) + dt.timedelta(minutes=random.randint(31, 120) if late else random.randint(-30, 30))
            cout = dt.datetime.combine(d, dt.time(17, 0)) + dt.timedelta(minutes=random.randint(-30, 60))
            rows.append((emp, d, cin, cout, round((cout - cin).total_seconds() / 3600, 2), "Late" if late else "Present"))
    return rows


def make_tasks(emps):
    rows = []
    for emp, dept in emps:
        for title in random.sample(TASKS[dept], random.randint(2, 4)):
            assigned = dt.date(2025, 4, 1) + dt.timedelta(days=random.randint(0, 19))
            due = assigned + dt.timedelta(days=random.randint(3, 14))
            r = random.random()
            if r < 0.55:
                status, done = "Completed", assigned + dt.timedelta(days=random.randint(1, (due - assigned).days + 2))
            else:
                status, done = ("In Progress" if r < 0.80 else "Pending"), None
            rows.append((emp, title, assigned, due, done, status))
    return rows


def main():
    conn = oracledb.connect(user=USER, password=PASSWORD, dsn=DSN)
    cur = conn.cursor()
    cur.execute("SELECT employee_id, dept_code FROM employees ORDER BY employee_id")
    emps = cur.fetchall()
    print("Employees found:", len(emps))
    for t in ("tasks", "attendance", "public_holidays"):   # makes the script safe to run again
        cur.execute(f"DELETE FROM {t}")
    cur.executemany("INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (:1, :2)", HOLIDAYS)
    cur.executemany("INSERT INTO attendance (employee_id, attendance_date, check_in, check_out, hours_worked, status) "
                    "VALUES (:1, :2, :3, :4, :5, :6)", make_attendance([e for e, _ in emps]))
    cur.executemany("INSERT INTO tasks (employee_id, task_title, assigned_date, due_date, completed_date, status) "
                    "VALUES (:1, :2, :3, :4, :5, :6)", make_tasks(emps))
    conn.commit()
    for t in ("public_holidays", "attendance", "tasks"):
        cur.execute(f"SELECT COUNT(*) FROM {t}")
        print(f"Rows now in {t}: {cur.fetchone()[0]}")
    conn.close()


if __name__ == "__main__":
    main()
