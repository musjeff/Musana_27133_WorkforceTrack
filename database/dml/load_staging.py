# Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
# load_staging.py - Phase IV, Task 7: load the two raw Kaggle CSV files into the staging tables (all text, nothing cleaned).
import csv, getpass, os, sys
import oracledb

FOLDER = r"C:\wftrack"   # folder that holds the two raw CSV files
USER = "musana_admin"
PASSWORD = os.environ.get("WFTRACK_ADMIN_PASSWORD") or getpass.getpass("Password of musana_admin: ")   # never written in the code
DSN = "localhost:1521/c_27133_musana_wftrack_db"

EMP_COLS = ["empid", "firstname", "lastname", "startdate", "exitdate", "title", "supervisor", "ademail",
            "businessunit", "employeestatus", "employeetype", "payzone", "employeeclassificationtype",
            "terminationtype", "terminationdescription", "departmenttype", "division", "dob", "state",
            "jobfunctiondescription", "gendercode", "locationcode", "racedesc", "maritaldesc",
            "performance_score", "current_employee_rating"]
SURVEY_COLS = ["employee_id", "survey_date", "engagement_score", "satisfaction_score", "work_life_balance_score"]


def read_csv(path, ncols):
    with open(path, newline="", encoding="utf-8-sig") as f:
        rows = list(csv.reader(f))
    header, data = rows[0], rows[1:]
    bad = [i for i, r in enumerate(data, start=2) if len(r) != ncols]
    if len(header) != ncols or bad:
        sys.exit(f"{path}: expected {ncols} columns, header has {len(header)}, bad rows: {bad[:5]}")
    return [tuple(v if v != "" else None for v in r) for r in data]


def load(cur, table, cols, path):
    rows = read_csv(path, len(cols))
    cur.execute(f"TRUNCATE TABLE {table}")
    binds = ", ".join(f":{i + 1}" for i in range(len(cols)))
    cur.executemany(f"INSERT INTO {table} ({', '.join(cols)}) VALUES ({binds})", rows)
    print(f"{table}: {len(rows)} rows read from {os.path.basename(path)}")


def main():
    conn = oracledb.connect(user=USER, password=PASSWORD, dsn=DSN)
    cur = conn.cursor()
    cur.execute("SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') FROM dual")
    print("Connected as %s in %s" % cur.fetchone())
    load(cur, "stg_employee_raw", EMP_COLS, os.path.join(FOLDER, "employee_data.csv"))
    load(cur, "stg_survey_raw", SURVEY_COLS, os.path.join(FOLDER, "employee_engagement_survey_data.csv"))
    conn.commit()
    for t in ("stg_employee_raw", "stg_survey_raw"):
        cur.execute(f"SELECT COUNT(*) FROM {t}")
        print(f"Rows now in {t}: {cur.fetchone()[0]}")
    conn.close()


if __name__ == "__main__":
    main()
