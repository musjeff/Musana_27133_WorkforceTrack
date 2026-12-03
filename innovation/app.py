# Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
"""app.py: WorkforceTrack web interface (Flask). Phase VII innovation: user interface + security view.
The app NEVER changes tables directly. Every change is a call to the PL/SQL package employee_mgmt, so the
weekday/holiday trigger of Phase VI still applies: if the app inserts on a weekday, the database denies it."""
import datetime
import os
import re
import secrets
import oracledb
from flask import Flask, render_template, request, redirect, url_for, flash, session, abort
import barcode128
import db

app = Flask(__name__)
app.secret_key = os.environ.get("SECRET_KEY", secrets.token_hex(16))
PKG = db.OWNER + ".employee_mgmt."


# ---------------------------------------------------------------- helpers
@app.before_request
def csrf_protect():
    """Every POST must carry the token that was put in the session (blocks forged form posts)."""
    if "csrf" not in session:
        session["csrf"] = secrets.token_hex(16)
    if request.method == "POST" and request.form.get("csrf") != session["csrf"]:
        abort(400, "Bad CSRF token")


@app.context_processor
def inject_csrf():
    return {"csrf": session.get("csrf", ""), "today": datetime.date.today(),
            "weekday": datetime.date.today().strftime("%A")}


def rows(role, sql, params=None):
    """Read-only query with bind variables."""
    conn = db.connect(role)
    try:
        cur = conn.cursor()
        cur.execute(sql, params or {})
        cols = [c[0].lower() for c in cur.description]
        return [dict(zip(cols, r)) for r in cur.fetchall()]
    finally:
        conn.close()


def call_package(proc, make_args, show):
    """Run one package procedure as the supervisor user, COMMIT on success, ROLLBACK on any error.
    make_args(cur) returns (arguments, list of OUT variables); show(outs) builds the success message."""
    try:
        conn = db.connect("sup")
    except RuntimeError as e:
        flash(str(e), "error")
        return
    try:
        cur = conn.cursor()
        args, outs = make_args(cur)
        cur.callproc(PKG + proc, args)
        conn.commit()                                   # the caller commits (see plsql/README.md, answer 5)
        flash(show(outs), "ok")
    except oracledb.DatabaseError as e:
        conn.rollback()
        message, ours = db.friendly_error(e)
        flash(("Refused by the database: " if ours else "Database error: ") + message, "denied" if ours else "error")
    except (ValueError, TypeError) as e:
        flash("Invalid input: please check the values you typed.", "error")
    finally:
        conn.close()


def to_date(text):
    return datetime.datetime.strptime(text, "%Y-%m-%d")


# ---------------------------------------------------------------- pages
@app.route("/")
def dashboard():
    try:
        staff = rows("hr", "SELECT COUNT(*) AS n FROM %s.vw_staff_public" % db.OWNER)[0]["n"]
        att = rows("hr", "SELECT * FROM %s.vw_attendance_by_department ORDER BY dept_name" % db.OWNER)
        tasks = rows("hr", "SELECT * FROM %s.vw_task_progress ORDER BY dept_name" % db.OWNER)
        prod = rows("hr", "SELECT * FROM %s.vw_productivity_by_department ORDER BY dept_name" % db.OWNER)
        audit = rows("hr", "SELECT result, COUNT(*) AS n FROM %s.audit_log GROUP BY result" % db.OWNER)
    except (RuntimeError, oracledb.DatabaseError) as e:
        flash(str(e), "error")
        return render_template("dashboard.html", staff=0, att=[], tasks=[], prod=[], kpi={}, audit={})
    total_tasks = sum(r["total_tasks"] for r in tasks) or 1
    kpi = {
        "staff": staff,
        "records": sum(r["records"] for r in att),
        "completion": round(100 * sum(r["completed"] for r in tasks) / total_tasks, 1),
        "avg_score": round(sum(r["avg_score"] * r["employees"] for r in prod) / (sum(r["employees"] for r in prod) or 1), 1),
    }
    return render_template("dashboard.html", kpi=kpi, att=att, tasks=tasks, prod=prod,
                           audit={r["result"]: r["n"] for r in audit})


@app.route("/attendance", methods=["GET", "POST"])
def attendance():
    if request.method == "POST":
        action = request.form.get("action")
        try:
            emp = int(request.form["employee_id"])
            if action == "checkin":
                day = to_date(request.form["date"])
                call_package("start_day",
                             lambda c: ([emp, day, request.form.get("status", "Present"), c.var(int)], None),
                             lambda o: "Check-in recorded.")
            else:
                day = to_date(request.form["date"])
                out_time = datetime.datetime.strptime(request.form["date"] + " " + request.form["time"], "%Y-%m-%d %H:%M")
                def make(c):
                    hours = c.var(oracledb.NUMBER)
                    return [emp, day, out_time, hours], hours
                call_package("end_day", make, lambda h: "Check-out recorded. Hours worked: %s" % h.getvalue())
        except (KeyError, ValueError):
            flash("Invalid input: please check the values you typed.", "error")
        return redirect(url_for("attendance"))
    return render_template("attendance.html")


@app.route("/tasks", methods=["GET", "POST"])
def tasks():
    if request.method == "POST":
        action = request.form.get("action")
        try:
            if action == "assign":
                emp = int(request.form["employee_id"])
                due = to_date(request.form["due_date"])
                title = request.form["title"]
                def make(c):
                    task_id = c.var(int)
                    return [emp, title, due, task_id], task_id
                call_package("new_task", make, lambda t: "Task created with id %s." % t.getvalue())
            else:
                task_id = int(request.form["task_id"])
                def make(c):
                    status = c.var(str)                  # IN OUT parameter: goes in as typed, comes back cleaned
                    status.setvalue(0, request.form["status"])
                    return [task_id, status], status
                call_package("set_task_status", make, lambda s: "Task status is now: %s" % s.getvalue())
        except (KeyError, ValueError):
            flash("Invalid input: please check the values you typed.", "error")
        return redirect(url_for("tasks"))
    return render_template("tasks.html")


@app.route("/evaluation", methods=["GET", "POST"])
def evaluation():
    if request.method == "POST":
        try:
            emp = int(request.form["employee_id"])
            rating = float(request.form["rating"])
            engagement = float(request.form["engagement"])
            def make(c):
                score, grade = c.var(oracledb.NUMBER), c.var(str)
                return [emp, rating, engagement, score, grade], (score, grade)
            call_package("save_evaluation", make,
                         lambda o: "Evaluation saved. Score %s, grade %s." % (o[0].getvalue(), o[1].getvalue()))
        except (KeyError, ValueError):
            flash("Invalid input: please check the values you typed.", "error")
        return redirect(url_for("evaluation"))
    return render_template("evaluation.html")


@app.route("/search", methods=["GET", "POST"])
def search():
    found, term = None, ""
    if request.method == "POST":
        term = request.form.get("name", "")
        try:
            conn = db.connect("sup")
            try:
                cur = conn.cursor()
                out = cur.var(oracledb.DB_TYPE_CURSOR)
                # search_employees uses a BIND variable inside, so the text can never become SQL code
                cur.callproc(db.OWNER + ".search_employees", [term, request.form.get("order_by", "NAME"), out])
                found = out.getvalue().fetchall()
            finally:
                conn.close()
        except oracledb.DatabaseError as e:
            flash("Refused by the database: " + db.friendly_error(e)[0], "denied")
        except RuntimeError as e:
            flash(str(e), "error")
    return render_template("search.html", found=found, term=term)


@app.route("/scan", methods=["GET", "POST"])
def scan():
    """Barcode badge scan. A USB barcode scanner works like a keyboard: it types the employee id and presses Enter.
    First scan of the day = check-in (employee_mgmt.start_day). Scanning again = check-out (employee_mgmt.end_day)."""
    if request.method == "POST":
        code = request.form.get("code", "").strip()
        if not re.fullmatch(r"\d{1,10}", code):                  # a badge holds digits only: reject everything else
            flash("Not a valid badge code.", "error")
            return redirect(url_for("scan"))
        emp = int(code)
        try:
            person = rows("sup", "SELECT name, dept_name FROM %s.vw_employee_directory WHERE employee_id = :id" % db.OWNER,
                          {"id": emp})
            if not person:
                flash("Unknown badge: no employee %s." % emp, "error")
                return redirect(url_for("scan"))
            who = "%s (%s)" % (person[0]["name"], person[0]["dept_name"])
            day = datetime.datetime.combine(datetime.date.today(), datetime.time())
            conn = db.connect("sup")
            try:
                cur = conn.cursor()
                try:
                    cur.callproc(PKG + "start_day", [emp, day, "Present", cur.var(int)])
                    conn.commit()
                    flash("%s: CHECK-IN recorded." % who, "ok")
                except oracledb.DatabaseError as e:
                    conn.rollback()
                    if db.error_code(e) == 20008:                   # already checked in today -> this scan is the check-out
                        hours = cur.var(oracledb.NUMBER)
                        cur.callproc(PKG + "end_day", [emp, day, datetime.datetime.now(), hours])
                        conn.commit()
                        flash("%s: CHECK-OUT recorded. Hours worked: %s" % (who, hours.getvalue()), "ok")
                    else:
                        raise
            finally:
                conn.close()
        except oracledb.DatabaseError as e:
            message, ours = db.friendly_error(e)
            flash(("Refused by the database: " if ours else "Database error: ") + message, "denied" if ours else "error")
        except RuntimeError as e:
            flash(str(e), "error")
        return redirect(url_for("scan"))
    return render_template("scan.html")


@app.route("/badge/<int:emp_id>")
def badge(emp_id):
    """Printable employee badge with a Code 128 barcode of the employee id."""
    try:
        person = rows("sup", "SELECT employee_id, name, job_title, dept_name FROM %s.vw_employee_directory "
                             "WHERE employee_id = :id" % db.OWNER, {"id": emp_id})
    except (RuntimeError, oracledb.DatabaseError) as e:
        flash(str(e), "error")
        return redirect(url_for("search"))
    if not person:
        abort(404)
    return render_template("badge.html", p=person[0], code=barcode128.svg(str(emp_id)))


@app.route("/security", methods=["GET", "POST"])
def security():
    """Live proof that the app cannot bypass the PL/SQL rules: the supervisor account has no table privileges."""
    if request.method == "POST":
        sql = {"read": "SELECT COUNT(*) FROM %s.attendance" % db.OWNER,
               "write": "UPDATE %s.attendance SET status = status WHERE 1 = 0" % db.OWNER}.get(request.form.get("test"))
        if sql:
            try:
                conn = db.connect("sup")
                try:
                    conn.cursor().execute(sql)
                    flash("Unexpected: the supervisor account could reach the table!", "error")
                finally:
                    conn.close()
            except oracledb.DatabaseError as e:
                flash("Blocked as designed: " + db.friendly_error(e)[0], "denied")
            except RuntimeError as e:
                flash(str(e), "error")
        return redirect(url_for("security"))
    return render_template("security.html")


@app.route("/audit")
def audit():
    result = request.args.get("result", "")
    if result not in ("", "ALLOWED", "DENIED"):         # white list: never put raw request text in SQL
        result = ""
    try:
        log = rows("hr", "SELECT audit_id, TO_CHAR(change_timestamp, 'YYYY-MM-DD HH24:MI:SS') AS at_time, changed_by, "
                         "table_name, operation, result, message FROM %s.audit_log "
                         "WHERE (:r IS NULL OR result = :r) ORDER BY audit_id DESC FETCH FIRST 50 ROWS ONLY" % db.OWNER,
                   {"r": result or None})
        per_user = rows("hr", "SELECT changed_by, result, COUNT(*) AS n FROM %s.audit_log "
                              "GROUP BY changed_by, result ORDER BY changed_by, result" % db.OWNER)
    except (RuntimeError, oracledb.DatabaseError) as e:
        flash(str(e), "error")
        log, per_user = [], []
    return render_template("audit.html", log=log, per_user=per_user, result=result)


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)       # local only
