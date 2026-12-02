-- =====================================================================
-- PesaPap growth analytics: sql/queries.sql
-- Tables: users(user_id PK), transactions(txn_id PK, user_id FK),
--         experiment(user_id PK/FK)
-- Each query starts with a marker line (see the ones below) so the
-- notebook can load it from this file; the business question sits directly above the SQL.
-- NOTE: questions a-h below are my own drafts because the brief did
-- not include the official list. Replace them if your course gives them.
-- =====================================================================

-- ==== validation ====
-- Business question: Can we trust the dates? Are there transactions
-- dated BEFORE the user's own signup date (impossible in real life)?
SELECT
    COUNT(*)                                             AS total_txns,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
                                                         AS txns_before_signup,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
          / COUNT(*), 1)                                 AS pct_txns_before_signup,
    COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date THEN t.user_id END)
                                                         AS users_affected,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END)
                                                         AS amount_affected_kes
FROM transactions AS t
JOIN users        AS u ON u.user_id = t.user_id;

-- ==== clean_view ====
-- Handling decision: keep raw data untouched; analyse only transactions
-- on or after signup via a view (justification in the notebook).
CREATE VIEW valid_txn AS
SELECT t.*
FROM transactions AS t
JOIN users        AS u ON u.user_id = t.user_id
WHERE t.txn_date >= u.signup_date;

-- ==== a ====
-- Business question: How many users transact each month, and how much
-- money (GMV, in KES) do they move? (Jan starts 15 Jan, Jun ends 13 Jun)
SELECT
    strftime('%Y-%m', v.txn_date)   AS month,
    COUNT(*)                        AS txns,
    COUNT(DISTINCT v.user_id)       AS active_users,
    ROUND(SUM(v.amount))            AS gmv_kes
FROM valid_txn AS v
GROUP BY month
ORDER BY month;

-- ==== b ====
-- Business question: Which products drive volume and value, and what is
-- the average ticket size of each?
SELECT
    v.product,
    COUNT(*)                                            AS txns,
    ROUND(SUM(v.amount))                                AS gmv_kes,
    ROUND(100.0 * SUM(v.amount) / SUM(SUM(v.amount)) OVER (), 1) AS pct_of_gmv,
    ROUND(AVG(v.amount))                                AS avg_txn_kes
FROM valid_txn AS v
GROUP BY v.product
ORDER BY gmv_kes DESC;

-- ==== c ====
-- Business question: Which counties have the most users, and how much do
-- their users transact per head?
SELECT
    u.county,
    COUNT(DISTINCT u.user_id)                               AS users,
    COUNT(DISTINCT v.user_id)                               AS active_users,
    ROUND(COALESCE(SUM(v.amount), 0) / COUNT(DISTINCT u.user_id)) AS gmv_per_user_kes
FROM users     AS u
LEFT JOIN valid_txn AS v ON v.user_id = u.user_id
GROUP BY u.county
ORDER BY gmv_per_user_kes DESC;

-- ==== d ====
-- Business question: Which acquisition channel brings the users who
-- actually activate (make at least one valid transaction)?
SELECT
    u.acquisition_channel                                   AS channel,
    COUNT(DISTINCT u.user_id)                               AS users,
    COUNT(DISTINCT v.user_id)                               AS activated_users,
    ROUND(100.0 * COUNT(DISTINCT v.user_id)
          / COUNT(DISTINCT u.user_id), 1)                   AS activation_pct,
    ROUND(COALESCE(SUM(v.amount), 0) / COUNT(DISTINCT u.user_id)) AS gmv_per_user_kes
FROM users     AS u
LEFT JOIN valid_txn AS v ON v.user_id = u.user_id
GROUP BY channel
ORDER BY activation_pct DESC;

-- ==== e ====
-- Business question: Who are our top 10 users by spend (for VIP
-- outreach), and how do they rank?
SELECT
    RANK() OVER (ORDER BY SUM(v.amount) DESC) AS spend_rank,
    v.user_id,
    u.county,
    u.acquisition_channel                     AS channel,
    COUNT(*)                                  AS txns,
    ROUND(SUM(v.amount))                      AS total_spend_kes
FROM valid_txn AS v
JOIN users     AS u ON u.user_id = v.user_id
GROUP BY v.user_id
ORDER BY spend_rank
LIMIT 10;

-- ==== f ====
-- Business question: How many registered users never made a valid
-- transaction (dormant sign-ups), by channel?
SELECT
    u.acquisition_channel       AS channel,
    COUNT(*)                    AS never_transacted
FROM users AS u
LEFT JOIN valid_txn AS v ON v.user_id = u.user_id
WHERE v.txn_id IS NULL
GROUP BY channel
ORDER BY never_transacted DESC;

-- ==== g ====
-- Business question: How is GMV growing month over month, and which
-- months are growth, decline or incomplete?  (CTE + CASE WHEN + LAG)
WITH monthly AS (
    SELECT
        strftime('%Y-%m', v.txn_date) AS month,
        ROUND(SUM(v.amount))          AS gmv_kes,
        MAX(v.txn_date)               AS last_txn_in_month
    FROM valid_txn AS v
    GROUP BY month
),
with_prev AS (
    SELECT
        m.*,
        LAG(m.gmv_kes) OVER (ORDER BY m.month) AS prev_gmv_kes
    FROM monthly AS m
)
SELECT
    w.month,
    w.gmv_kes,
    w.prev_gmv_kes,
    ROUND(100.0 * (w.gmv_kes - w.prev_gmv_kes) / w.prev_gmv_kes, 1) AS mom_growth_pct,
    CASE
        WHEN w.month = '2026-01'                       THEN 'partial (data starts 15 Jan)'
        WHEN w.last_txn_in_month < date(w.month || '-01', '+1 month', '-1 day')
                                                       THEN 'partial (data ends ' || w.last_txn_in_month || ')'
        WHEN w.gmv_kes > w.prev_gmv_kes                THEN 'growth'
        ELSE 'decline'
    END AS status
FROM with_prev AS w
ORDER BY w.month;

-- ==== h ====
-- Business question: How long do users wait between consecutive
-- transactions, i.e. how many are habitual vs occasional?
-- (CTE + CASE WHEN + LAG)
WITH gaps AS (
    SELECT
        v.user_id,
        v.txn_date,
        julianday(v.txn_date)
          - julianday(LAG(v.txn_date) OVER (PARTITION BY v.user_id
                                            ORDER BY v.txn_date, v.txn_id)) AS days_since_prev
    FROM valid_txn AS v
)
SELECT
    CASE
        WHEN g.days_since_prev IS NULL THEN '0 first transaction'
        WHEN g.days_since_prev <= 7    THEN '1 within a week'
        WHEN g.days_since_prev <= 30   THEN '2 within a month'
        ELSE                                '3 over a month'
    END                                  AS gap_band,
    COUNT(*)                             AS txns,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_txns
FROM gaps AS g
GROUP BY gap_band
ORDER BY gap_band;
