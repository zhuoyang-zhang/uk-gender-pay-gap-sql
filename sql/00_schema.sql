-- Schema for the UK Gender Pay Gap SQL project (SQLite)

CREATE TABLE employers (
    employer_id     INTEGER PRIMARY KEY,
    employer_name   TEXT NOT NULL,      -- latest registered name
    company_number  TEXT,
    sector          TEXT,               -- SIC 2007 section from latest report
    employer_size   TEXT
);

CREATE TABLE reports (
    report_id           INTEGER PRIMARY KEY,
    employer_id         INTEGER NOT NULL REFERENCES employers(employer_id),
    reporting_year      TEXT NOT NULL,  -- e.g. '2025-26'
    year_start          INTEGER NOT NULL,
    sector              TEXT,
    sic_first           TEXT,
    employer_size       TEXT,
    diff_mean_hourly    REAL,           -- % by which women's mean hourly pay is lower
    diff_median_hourly  REAL,
    diff_mean_bonus     REAL,
    diff_median_bonus   REAL,
    male_bonus_pct      REAL,           -- % of men receiving a bonus
    female_bonus_pct    REAL,
    female_lower_q      REAL,           -- % women in lowest-paid quarter
    female_lower_mid_q  REAL,
    female_upper_mid_q  REAL,
    female_top_q        REAL,           -- % women in highest-paid quarter
    submitted_late      INTEGER,        -- 1 = submitted after deadline
    due_date            TEXT,
    date_submitted      TEXT
);

CREATE INDEX idx_reports_year   ON reports(year_start);
CREATE INDEX idx_reports_emp    ON reports(employer_id, year_start);
CREATE INDEX idx_reports_sector ON reports(sector, year_start);

-- Some employers filed more than once for the same year: keep the latest submission
CREATE VIEW reports_dedup AS
SELECT * FROM (
    SELECT r.*,
           ROW_NUMBER() OVER (PARTITION BY employer_id, year_start
                              ORDER BY date_submitted DESC, report_id DESC) AS rn
    FROM reports r
) WHERE rn = 1;
