-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 05_audit_log_queries.sql: audit log queries (Phase VI).
SET LINESIZE 200
COLUMN message FORMAT A60
COLUMN changed_by FORMAT A14
-- 1. Every attempt, newest last
SELECT audit_id, change_timestamp, changed_by, table_name, operation, result, message FROM audit_log ORDER BY audit_id;
-- 2. Denied attempts only
SELECT audit_id, change_timestamp, changed_by, table_name, operation, message FROM audit_log WHERE result = 'DENIED' ORDER BY audit_id;
-- 3. How many allowed and denied attempts per table
SELECT table_name, result, COUNT(*) AS attempts FROM audit_log GROUP BY table_name, result ORDER BY table_name, result;
-- 4. Attempts per user
SELECT changed_by, result, COUNT(*) AS attempts FROM audit_log GROUP BY changed_by, result ORDER BY changed_by, result;
-- 5. Attempts by a given user (change the name)
SELECT audit_id, change_timestamp, table_name, operation, result FROM audit_log WHERE changed_by = 'SUP1' ORDER BY audit_id;
