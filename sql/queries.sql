-- =============================================================================
-- PesaPap Growth Analytics – SQL Queries
-- All queries assume a SQLite database (pesapap.db) with tables:
--   users(user_id PK, signup_date, county, acquisition_channel)
--   transactions(txn_id PK, user_id FK, txn_date, product, amount)
--   experiment(user_id PK/FK, group, converted)
-- Data-quality note: transactions with txn_date < signup_date are excluded
-- from analytical queries via an INNER JOIN filter (see validation query).
-- =============================================================================


-- -----------------------------------------------------------------------------
-- VALIDATION: Quantify the signup-date data-quality issue
-- Business question: How many transactions occur before the user signed up,
-- and what share of total volume / users does this affect?
-- -----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS txns_before_signup,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
          / COUNT(*), 2) AS pct_before_signup,
    COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date THEN t.user_id END)
        AS users_with_bad_txns
FROM transactions t
JOIN users u ON t.user_id = u.user_id;


-- -----------------------------------------------------------------------------
-- (a) How many users signed up each month, and what is the monthly growth rate?
-- Business question: What is the pace of new-user acquisition over time?
-- -----------------------------------------------------------------------------
WITH monthly_signups AS (
    SELECT
        strftime('%Y-%m', signup_date) AS signup_month,
        COUNT(*) AS new_users
    FROM users
    GROUP BY 1
)
SELECT
    signup_month,
    new_users,
    LAG(new_users) OVER (ORDER BY signup_month) AS prev_month_users,
    ROUND(
        100.0 * (new_users - LAG(new_users) OVER (ORDER BY signup_month))
        / NULLIF(LAG(new_users) OVER (ORDER BY signup_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_signups
ORDER BY signup_month;


-- -----------------------------------------------------------------------------
-- (b) What is total revenue, transaction count and average transaction value
--     by product?
-- Business question: Which products drive the most volume and value?
-- (Only transactions on or after signup_date are included.)
-- -----------------------------------------------------------------------------
SELECT
    t.product,
    COUNT(*) AS txn_count,
    ROUND(SUM(t.amount), 0) AS total_revenue,
    ROUND(AVG(t.amount), 2) AS avg_txn_value,
    ROUND(100.0 * SUM(t.amount) / SUM(SUM(t.amount)) OVER (), 2) AS revenue_share_pct
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
ORDER BY total_revenue DESC;


-- -----------------------------------------------------------------------------
-- (c) Which acquisition channels produce the highest-value users
--     (by total spend and by average revenue per user)?
-- Business question: Where should marketing budget be prioritised?
-- -----------------------------------------------------------------------------
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS users,
    COUNT(t.txn_id) AS txn_count,
    ROUND(SUM(t.amount), 0) AS total_revenue,
    ROUND(SUM(t.amount) * 1.0 / COUNT(DISTINCT u.user_id), 2) AS arpu
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
   AND t.txn_date >= u.signup_date
GROUP BY u.acquisition_channel
ORDER BY arpu DESC;


-- -----------------------------------------------------------------------------
-- (d) What is the distribution of users and revenue by county?
-- Business question: Which regions are the strongest markets for PesaPap?
-- -----------------------------------------------------------------------------
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS users,
    COUNT(t.txn_id) AS txn_count,
    ROUND(COALESCE(SUM(t.amount), 0), 0) AS total_revenue,
    ROUND(COALESCE(SUM(t.amount), 0) * 1.0 / COUNT(DISTINCT u.user_id), 2) AS arpu
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
   AND t.txn_date >= u.signup_date
GROUP BY u.county
ORDER BY total_revenue DESC;


-- -----------------------------------------------------------------------------
-- (e) What share of users are active (made at least one valid transaction)
--     and what is the average number of transactions per active user?
-- Business question: How engaged is the user base after onboarding?
-- -----------------------------------------------------------------------------
SELECT
    (SELECT COUNT(*) FROM users) AS total_users,
    COUNT(DISTINCT t.user_id) AS active_users,
    ROUND(100.0 * COUNT(DISTINCT t.user_id)
          / (SELECT COUNT(*) FROM users), 2) AS active_user_pct,
    COUNT(t.txn_id) AS total_valid_txns,
    ROUND(COUNT(t.txn_id) * 1.0 / COUNT(DISTINCT t.user_id), 2)
        AS avg_txns_per_active_user
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date;


-- -----------------------------------------------------------------------------
-- (f) Who are the top 10 users by total spend, and what products do they use?
-- Business question: Who are the highest-value customers worth protecting?
-- -----------------------------------------------------------------------------
SELECT
    t.user_id,
    u.county,
    u.acquisition_channel,
    COUNT(*) AS txn_count,
    ROUND(SUM(t.amount), 0) AS total_spend,
    GROUP_CONCAT(DISTINCT t.product) AS products_used
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.user_id, u.county, u.acquisition_channel
ORDER BY total_spend DESC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- (g) Month-over-month revenue growth (with CTE, CASE WHEN and LAG)
-- Business question: Is overall transaction revenue growing or contracting,
-- and by how much each month?
-- -----------------------------------------------------------------------------
WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        ROUND(SUM(t.amount), 0) AS revenue,
        COUNT(*) AS txn_count
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY 1
)
SELECT
    txn_month,
    revenue,
    txn_count,
    LAG(revenue) OVER (ORDER BY txn_month) AS prev_month_revenue,
    CASE
        WHEN LAG(revenue) OVER (ORDER BY txn_month) IS NULL THEN NULL
        WHEN LAG(revenue) OVER (ORDER BY txn_month) = 0 THEN NULL
        ELSE ROUND(
            100.0 * (revenue - LAG(revenue) OVER (ORDER BY txn_month))
            / LAG(revenue) OVER (ORDER BY txn_month),
            2
        )
    END AS mom_growth_pct
FROM monthly_revenue
ORDER BY txn_month;


-- -----------------------------------------------------------------------------
-- (h) Cohort retention by signup month (with CTE, CASE WHEN and LAG)
-- Business question: What percentage of each signup cohort remains active
-- in subsequent months, and how does retention trend over time?
-- -----------------------------------------------------------------------------
WITH user_cohort AS (
    SELECT
        user_id,
        strftime('%Y-%m', signup_date) AS cohort_month
    FROM users
),
user_activity AS (
    SELECT DISTINCT
        t.user_id,
        strftime('%Y-%m', t.txn_date) AS activity_month
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
),
cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM user_cohort
    GROUP BY 1
),
retention AS (
    SELECT
        c.cohort_month,
        a.activity_month,
        COUNT(DISTINCT a.user_id) AS active_users
    FROM user_cohort c
    JOIN user_activity a ON c.user_id = a.user_id
    GROUP BY 1, 2
)
SELECT
    r.cohort_month,
    r.activity_month,
    cs.cohort_size,
    r.active_users,
    ROUND(100.0 * r.active_users / cs.cohort_size, 2) AS retention_pct,
    LAG(r.active_users) OVER (
        PARTITION BY r.cohort_month
        ORDER BY r.activity_month
    ) AS prev_month_active,
    CASE
        WHEN LAG(r.active_users) OVER (
                 PARTITION BY r.cohort_month
                 ORDER BY r.activity_month
             ) IS NULL THEN NULL
        WHEN LAG(r.active_users) OVER (
                 PARTITION BY r.cohort_month
                 ORDER BY r.activity_month
             ) = 0 THEN NULL
        ELSE ROUND(
            100.0 * (
                r.active_users - LAG(r.active_users) OVER (
                    PARTITION BY r.cohort_month
                    ORDER BY r.activity_month
                )
            ) / LAG(r.active_users) OVER (
                PARTITION BY r.cohort_month
                ORDER BY r.activity_month
            ),
            2
        )
    END AS mom_retention_change_pct
FROM retention r
JOIN cohort_sizes cs ON r.cohort_month = cs.cohort_month
ORDER BY r.cohort_month, r.activity_month;
