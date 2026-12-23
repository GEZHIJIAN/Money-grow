-- Money Grow: Unified Global Opportunity Data Model
-- SQLite-compatible DDL (also portable to PostgreSQL with minor type changes).
-- All timestamps are ISO-8601 UTC strings; monetary values keep their original currency.

PRAGMA foreign_keys = ON;

-- 1. Curated global source registry, seeded from scripts/sources.json
CREATE TABLE IF NOT EXISTS data_sources (
    id                TEXT PRIMARY KEY,
    name              TEXT NOT NULL,
    category          TEXT NOT NULL CHECK (category IN ('jobs', 'salary', 'technology', 'monetization')),
    region            TEXT NOT NULL,
    url               TEXT NOT NULL,
    access_mode       TEXT NOT NULL CHECK (access_mode IN ('official_api', 'official_dataset', 'public_web', 'authorized_connector')),
    reliability_tier  TEXT NOT NULL CHECK (reliability_tier IN ('high', 'medium')),
    terms_note        TEXT NOT NULL DEFAULT '',
    enabled           INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1)),
    created_at        TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_sources_category ON data_sources(category);

-- 2. Normalized job postings from any global source
CREATE TABLE IF NOT EXISTS jobs (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    source_id         TEXT NOT NULL REFERENCES data_sources(id),
    external_id       TEXT NOT NULL,
    title             TEXT NOT NULL,
    company           TEXT NOT NULL,
    location          TEXT,
    region            TEXT NOT NULL DEFAULT 'Global',
    country_code      TEXT,
    remote_type       TEXT CHECK (remote_type IN ('onsite', 'hybrid', 'remote', 'unknown')),
    employment_type   TEXT CHECK (employment_type IN ('full_time', 'part_time', 'contract', 'internship', 'unknown')),
    seniority         TEXT,
    salary_min        REAL,
    salary_max        REAL,
    salary_currency   TEXT,
    salary_period     TEXT CHECK (salary_period IN ('hourly', 'daily', 'monthly', 'annual', 'unknown')),
    salary_basis      TEXT CHECK (salary_basis IN ('gross', 'net', 'gross_plus_equity', 'unknown')),
    skills_json       TEXT NOT NULL DEFAULT '[]',
    url               TEXT NOT NULL,
    posted_at         TEXT,
    collected_at      TEXT NOT NULL DEFAULT (datetime('now')),
    raw_hash          TEXT,
    UNIQUE (source_id, external_id)
);

CREATE INDEX IF NOT EXISTS idx_jobs_region ON jobs(region);
CREATE INDEX IF NOT EXISTS idx_jobs_posted ON jobs(posted_at);
CREATE INDEX IF NOT EXISTS idx_jobs_company ON jobs(company);

-- 3. Salary benchmarks and labor-market observations
CREATE TABLE IF NOT EXISTS salary_benchmarks (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    source_id         TEXT NOT NULL REFERENCES data_sources(id),
    role_title        TEXT NOT NULL,
    region            TEXT NOT NULL DEFAULT 'Global',
    country_code      TEXT,
    currency          TEXT NOT NULL,
    period            TEXT NOT NULL CHECK (period IN ('hourly', 'monthly', 'annual')),
    percentile_25     REAL,
    percentile_50     REAL,
    percentile_75     REAL,
    sample_size       INTEGER,
    methodology_note  TEXT NOT NULL DEFAULT '',
    observed_at       TEXT,
    url               TEXT NOT NULL,
    UNIQUE (source_id, role_title, region, currency, period, observed_at)
);

CREATE INDEX IF NOT EXISTS idx_salary_region ON salary_benchmarks(region);

-- 4. Frontier technology and tooling signals
CREATE TABLE IF NOT EXISTS tech_signals (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    source_id         TEXT NOT NULL REFERENCES data_sources(id),
    title             TEXT NOT NULL,
    category          TEXT NOT NULL,
    maturity          TEXT CHECK (maturity IN ('research', 'emerging', 'adoption', 'mainstream', 'unknown')),
    summary           TEXT NOT NULL DEFAULT '',
    url               TEXT NOT NULL,
    published_at      TEXT,
    collected_at      TEXT NOT NULL DEFAULT (datetime('now')),
    UNIQUE (source_id, url)
);

-- 5. Monetization channels and demand signals
CREATE TABLE IF NOT EXISTS monetization_signals (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    source_id         TEXT NOT NULL REFERENCES data_sources(id),
    title             TEXT NOT NULL,
    channel           TEXT NOT NULL,
    demand_level      TEXT CHECK (demand_level IN ('low', 'medium', 'high', 'unknown')),
    startup_cost_band TEXT CHECK (startup_cost_band IN ('near_zero', 'low', 'medium', 'high', 'unknown')),
    evidence_url      TEXT NOT NULL,
    observed_at       TEXT,
    UNIQUE (source_id, evidence_url)
);

-- 6. Client profile (PII minimized; no bank, ID, password, or contact fields)
CREATE TABLE IF NOT EXISTS client_profiles (
    id                    TEXT PRIMARY KEY,
    created_at            TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at            TEXT NOT NULL DEFAULT (datetime('now')),
    skills_json           TEXT NOT NULL DEFAULT '[]',
    target_roles_json     TEXT NOT NULL DEFAULT '[]',
    preferred_regions_json TEXT NOT NULL DEFAULT '[]',
    remote_preference     TEXT CHECK (remote_preference IN ('remote', 'hybrid', 'onsite', 'any')),
    preferred_currency    TEXT,
    income_target         REAL,
    weekly_hours_available REAL,
    authorization_level   TEXT NOT NULL DEFAULT 'L0' CHECK (authorization_level IN ('L0', 'L1', 'L2', 'L3')),
    allowlist_json        TEXT NOT NULL DEFAULT '{}'
);

-- 7. Six-dimension scored opportunities produced by scripts/opportunity_score.py
CREATE TABLE IF NOT EXISTS opportunities (
    id                TEXT PRIMARY KEY,
    profile_id        TEXT REFERENCES client_profiles(id),
    kind              TEXT CHECK (kind IN ('job', 'salary_move', 'side_income', 'tech_monetization', 'other')),
    ref_table         TEXT,
    ref_id            INTEGER,
    title             TEXT NOT NULL,
    source_id         TEXT REFERENCES data_sources(id),
    score_fit         REAL CHECK (score_fit BETWEEN 0 AND 5),
    score_income      REAL CHECK (score_income BETWEEN 0 AND 5),
    score_cost        REAL CHECK (score_cost BETWEEN 0 AND 5),
    score_window      REAL CHECK (score_window BETWEEN 0 AND 5),
    score_competition REAL CHECK (score_competition BETWEEN 0 AND 5),
    score_risk        REAL CHECK (score_risk BETWEEN 0 AND 5),
    total_score       REAL NOT NULL DEFAULT 0,
    confidence        TEXT NOT NULL DEFAULT 'partial' CHECK (confidence IN ('full', 'partial')),
    blocked           INTEGER NOT NULL DEFAULT 0 CHECK (blocked IN (0, 1)),
    block_reason      TEXT,
    rationale         TEXT NOT NULL DEFAULT '',
    evaluated_at      TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_opp_profile ON opportunities(profile_id);
CREATE INDEX IF NOT EXISTS idx_opp_score ON opportunities(total_score DESC);

-- 8. Generated briefs (summary only; resumes and transcripts are never stored here)
CREATE TABLE IF NOT EXISTS briefs (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    profile_id        TEXT REFERENCES client_profiles(id),
    generated_at      TEXT NOT NULL DEFAULT (datetime('now')),
    recap_conclusion  TEXT NOT NULL DEFAULT '',
    recap_confirmed   TEXT NOT NULL DEFAULT '',
    recap_next_step   TEXT NOT NULL DEFAULT '',
    top_opportunities_json TEXT NOT NULL DEFAULT '[]',
    source_citations_json  TEXT NOT NULL DEFAULT '[]'
);

-- 9. Immutable audit log of any assisted action (read-only actions need not be logged)
CREATE TABLE IF NOT EXISTS action_logs (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    profile_id        TEXT REFERENCES client_profiles(id),
    authorization_level TEXT NOT NULL CHECK (authorization_level IN ('L0', 'L1', 'L2', 'L3')),
    action            TEXT NOT NULL,
    target            TEXT NOT NULL,
    result            TEXT NOT NULL,
    created_at        TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Convenience views
CREATE VIEW IF NOT EXISTS v_active_jobs AS
SELECT j.*, s.name AS source_name, s.reliability_tier
FROM jobs j
JOIN data_sources s ON s.id = j.source_id
WHERE s.enabled = 1 AND (j.posted_at IS NULL OR j.posted_at >= datetime('now', '-90 days'));

CREATE VIEW IF NOT EXISTS v_top_opportunities AS
SELECT o.*, s.name AS source_name
FROM opportunities o
LEFT JOIN data_sources s ON s.id = o.source_id
WHERE o.blocked = 0
ORDER BY o.total_score DESC, o.title;

CREATE VIEW IF NOT EXISTS v_salary_by_region AS
SELECT region, currency, period, role_title,
       AVG(percentile_25) AS avg_p25,
       AVG(percentile_50) AS avg_p50,
       AVG(percentile_75) AS avg_p75,
       COUNT(*) AS observation_count
FROM salary_benchmarks
GROUP BY region, currency, period, role_title;
