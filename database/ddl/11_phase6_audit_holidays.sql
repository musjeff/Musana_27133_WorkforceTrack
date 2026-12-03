-- Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
-- 11_phase6_audit_holidays.sql: Phase VI. Audit log gets a result column; holidays for the upcoming months.
ALTER TABLE audit_log ADD (result VARCHAR2(10), message VARCHAR2(200));
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_result CHECK (result IN ('ALLOWED', 'DENIED'));

INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-02', 'Day after New Year''s Day');
COMMIT;

-- The exam calls the table HOLIDAYS: this view gives that name to the Phase IV table public_holidays.
CREATE OR REPLACE VIEW holidays AS
SELECT holiday_date, holiday_name FROM public_holidays;
