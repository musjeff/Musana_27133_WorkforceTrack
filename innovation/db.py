# Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
"""db.py: the only place that opens Oracle connections.
The app uses TWO database users, each with the least privilege it needs:
  'sup' (sup1, role wf_supervisor): can only EXECUTE the package employee_mgmt (and search_employees); no table access.
  'hr'  (hr1,  role wf_hr)        : read-only on views and the audit log; cannot change anything.
Passwords are never written in the code: they come from environment variables or from a local .env file (not committed)."""
import os
import re
import oracledb


def _load_env_file():
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".env")
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line and not line.startswith("#") and "=" in line:
                    key, value = line.split("=", 1)
                    os.environ.setdefault(key.strip(), value.strip())


_load_env_file()

DSN = os.environ.get("WFTRACK_DSN", "localhost:1521/c_27133_musana_wftrack_db")
OWNER = os.environ.get("WFTRACK_OWNER", "musana_admin")      # schema that owns the package and the views
if not re.fullmatch(r"[A-Za-z][A-Za-z0-9_$]*", OWNER):       # it is put in SQL text, so it must be a plain name
    raise RuntimeError("WFTRACK_OWNER must be a plain schema name")

_ACCOUNTS = {
    "sup": ("WFTRACK_SUP_USER", "sup1", "WFTRACK_SUP_PASSWORD"),
    "hr":  ("WFTRACK_HR_USER", "hr1", "WFTRACK_HR_PASSWORD"),
}


def connect(role):
    """Open a connection for 'sup' or 'hr'."""
    user_var, default_user, pass_var = _ACCOUNTS[role]
    password = os.environ.get(pass_var)
    if not password or password.startswith("<"):
        raise RuntimeError("Password not set: put %s in the .env file (see .env.example)." % pass_var)
    return oracledb.connect(user=os.environ.get(user_var, default_user), password=password, dsn=DSN)


def friendly_error(exc):
    """Turn an Oracle error into the first line of its message, and say if it came from OUR rules (ORA-20xxx)."""
    err = exc.args[0] if exc.args else exc
    text = getattr(err, "message", str(err))
    first = text.strip().split("\n")[0]
    code = getattr(err, "code", None)
    return first, (code is not None and 20000 <= code <= 20999)


def error_code(exc):
    """The Oracle error number of an exception (for example 20008 for ORA-20008), or None."""
    err = exc.args[0] if exc.args else exc
    return getattr(err, "code", None)
