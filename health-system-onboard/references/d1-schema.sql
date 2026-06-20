-- Health log master table — one row per user, overwrites in place (no duplicates).
-- Run this once against your D1 database after creating it.

CREATE TABLE IF NOT EXISTS master_log (
  user_id          TEXT PRIMARY KEY,   -- e.g. 'alex'  (your chosen id)
  content          TEXT NOT NULL,      -- the full master log (markdown), newest day on top
  last_logged_date TEXT,               -- e.g. '19 Jun 2026'
  updated_at       TEXT NOT NULL       -- ISO timestamp of last write
);

-- The daily CLOSE skill writes with an upsert that overwrites the same row:
--
-- INSERT INTO master_log (user_id, content, last_logged_date, updated_at)
-- VALUES (?1, ?2, ?3, ?4)
-- ON CONFLICT(user_id) DO UPDATE SET
--   content          = excluded.content,
--   last_logged_date = excluded.last_logged_date,
--   updated_at       = excluded.updated_at;
--
-- The daily OPEN skill reads with:
--
-- SELECT content, last_logged_date FROM master_log WHERE user_id = '<your-id>';
