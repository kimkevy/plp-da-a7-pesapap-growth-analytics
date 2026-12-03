-- Validation: What are the row counts, primary/foreign key integrity, null counts, and pre-signup transaction anomalies across all three tables?
SELECT
    'users' AS table_name,
    COUNT(*) AS row_count,
    COUNT(DISTINCT user_id) AS distinct_pk_count,
    SUM(CASE WHEN user_id IS NULL OR signup_date IS NULL OR county IS NULL OR acquisition_channel IS NULL THEN 1 ELSE 0 END) AS null_field_rows,
    0 AS orphan_fk_count,
    0 AS pre_signup_txn_count
FROM users
UNION ALL
SELECT
    'transactions' AS table_name,
    COUNT(*) AS row_count,
    COUNT(DISTINCT t.txn_id) AS distinct_pk_count,
    SUM(CASE WHEN t.txn_id IS NULL OR t.user_id IS NULL OR t.txn_date IS NULL OR t.product IS NULL OR t.amount IS NULL THEN 1 ELSE 0 END) AS null_field_rows,
    SUM(CASE WHEN u.user_id IS NULL THEN 1 ELSE 0 END) AS orphan_fk_count,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS pre_signup_txn_count
FROM transactions t
LEFT JOIN users u ON t.user_id = u.user_id
UNION ALL
SELECT
    'experiment' AS table_name,
    COUNT(*) AS row_count,
    COUNT(DISTINCT e.user_id) AS distinct_pk_count,
    SUM(CASE WHEN e.user_id IS NULL OR e."group" IS NULL OR e.converted IS NULL THEN 1 ELSE 0 END) AS null_field_rows,
    SUM(CASE WHEN u.user_id IS NULL THEN 1 ELSE 0 END) AS orphan_fk_count,
    0 AS pre_signup_txn_count
FROM experiment e
LEFT JOIN users u ON e.user_id = u.user_id;

-- a) What is PesaPap's monthly growth trajectory in active transacting users (MAU), transaction volume, total payment volume (TPV in KES), and average transaction value?
SELECT
    strftime('%Y-%m', txn_date) AS txn_month,
    COUNT(DISTINCT user_id) AS monthly_active_users,
    COUNT(*) AS txn_count,
    ROUND(SUM(amount), 2) AS total_tpv_kes,
    ROUND(AVG(amount), 2) AS avg_txn_kes
FROM transactions
GROUP BY strftime('%Y-%m', txn_date)
ORDER BY txn_month;

-- b) How do acquisition channels compare in acquired users, activation rate (users with >= 1 transaction), total TPV, and TPV per acquired user?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS acquired_users,
    COUNT(DISTINCT t.user_id) AS activated_users,
    ROUND(100.0 * COUNT(DISTINCT t.user_id) / COUNT(DISTINCT u.user_id), 2) AS activation_rate_pct,
    COUNT(t.txn_id) AS total_txns,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_tpv_kes,
    ROUND(COALESCE(SUM(t.amount), 0) / COUNT(DISTINCT u.user_id), 2) AS tpv_per_acquired_user_kes
FROM users u
LEFT JOIN transactions t ON u.user_id = t.user_id
GROUP BY u.acquisition_channel
ORDER BY total_tpv_kes DESC;

-- c) Which Kenyan counties drive the highest user base, transaction activity, and total payment volume (TPV)?
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT t.user_id) AS active_users,
    COUNT(t.txn_id) AS total_txns,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_tpv_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_kes
FROM users u
LEFT JOIN transactions t ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY total_tpv_kes DESC;

-- d) What is the product mix across Airtime, Bill Pay, Send Money, and Merchant Pay in transaction share, TPV share, and average ticket size?
SELECT
    product,
    COUNT(*) AS txn_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS txn_share_pct,
    ROUND(SUM(amount), 2) AS total_tpv_kes,
    ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 2) AS tpv_share_pct,
    ROUND(AVG(amount), 2) AS avg_txn_kes
FROM transactions
GROUP BY product
ORDER BY total_tpv_kes DESC;

-- e) How did the onboarding experiment (Control A vs. Simplified Sign-Up B) perform across acquisition channels?
SELECT
    u.acquisition_channel,
    e."group" AS experiment_group,
    COUNT(*) AS assigned_users,
    SUM(e.converted) AS converted_users,
    ROUND(100.0 * SUM(e.converted) / COUNT(*), 2) AS conversion_rate_pct
FROM experiment e
JOIN users u ON e.user_id = u.user_id
GROUP BY u.acquisition_channel, e."group"
ORDER BY u.acquisition_channel, e."group";

-- f) How concentrated is payment volume across user transaction-frequency tiers?
WITH user_totals AS (
    SELECT
        user_id,
        COUNT(*) AS txn_count,
        SUM(amount) AS user_tpv
    FROM transactions
    GROUP BY user_id
)
SELECT
    CASE
        WHEN txn_count = 1 THEN '1 txn'
        WHEN txn_count BETWEEN 2 AND 3 THEN '2-3 txns'
        WHEN txn_count BETWEEN 4 AND 5 THEN '4-5 txns'
        ELSE '6+ txns'
    END AS frequency_tier,
    COUNT(*) AS users_in_tier,
    SUM(txn_count) AS total_txns,
    ROUND(SUM(user_tpv), 2) AS total_tpv_kes,
    ROUND(100.0 * SUM(user_tpv) / SUM(SUM(user_tpv)) OVER (), 2) AS tpv_share_pct
FROM user_totals
GROUP BY frequency_tier
ORDER BY MIN(txn_count);

-- g) What is the month-over-month (MoM) TPV and transaction growth rate, and how does each month classify (Baseline, Growth, Contraction)?
WITH monthly_metrics AS (
    SELECT
        strftime('%Y-%m', txn_date) AS txn_month,
        COUNT(*) AS txn_count,
        ROUND(SUM(amount), 2) AS total_tpv_kes
    FROM transactions
    GROUP BY strftime('%Y-%m', txn_date)
),
monthly_with_lag AS (
    SELECT
        txn_month,
        txn_count,
        total_tpv_kes,
        LAG(total_tpv_kes) OVER (ORDER BY txn_month) AS prev_month_tpv_kes,
        LAG(txn_count) OVER (ORDER BY txn_month) AS prev_month_txn_count
    FROM monthly_metrics
)
SELECT
    txn_month,
    txn_count,
    total_tpv_kes,
    prev_month_tpv_kes,
    ROUND(
        CASE
            WHEN prev_month_tpv_kes IS NULL OR prev_month_tpv_kes = 0 THEN NULL
            ELSE 100.0 * (total_tpv_kes - prev_month_tpv_kes) / prev_month_tpv_kes
        END,
        2
    ) AS mom_tpv_growth_pct,
    CASE
        WHEN prev_month_tpv_kes IS NULL THEN 'Baseline'
        WHEN total_tpv_kes > prev_month_tpv_kes THEN 'Growth'
        WHEN total_tpv_kes < prev_month_tpv_kes THEN 'Contraction'
        ELSE 'Flat'
    END AS mom_tpv_status
FROM monthly_with_lag
ORDER BY txn_month;

-- h) For repeat transactions, how many days elapse between consecutive user transactions, and how does repeat spend compare to the prior transaction?
WITH ordered_txns AS (
    SELECT
        user_id,
        txn_id,
        txn_date,
        amount,
        LAG(txn_date) OVER (PARTITION BY user_id ORDER BY txn_date, txn_id) AS prev_txn_date,
        LAG(amount) OVER (PARTITION BY user_id ORDER BY txn_date, txn_id) AS prev_amount
    FROM transactions
),
repeat_classified AS (
    SELECT
        user_id,
        txn_id,
        amount,
        julianday(txn_date) - julianday(prev_txn_date) AS days_since_prev_txn,
        CASE
            WHEN julianday(txn_date) - julianday(prev_txn_date) = 0 THEN 'Same Day'
            WHEN julianday(txn_date) - julianday(prev_txn_date) <= 7 THEN '1-7 Days'
            WHEN julianday(txn_date) - julianday(prev_txn_date) <= 30 THEN '8-30 Days'
            ELSE '31+ Days'
        END AS repeat_cadence,
        CASE
            WHEN amount > prev_amount THEN 'Higher Spend'
            WHEN amount < prev_amount THEN 'Lower Spend'
            ELSE 'Equal Spend'
        END AS spend_vs_prior
    FROM ordered_txns
    WHERE prev_txn_date IS NOT NULL
)
SELECT
    repeat_cadence,
    spend_vs_prior,
    COUNT(*) AS repeat_txn_count,
    ROUND(AVG(days_since_prev_txn), 1) AS avg_days_gap,
    ROUND(AVG(amount), 2) AS avg_amount_kes
FROM repeat_classified
GROUP BY repeat_cadence, spend_vs_prior
ORDER BY
    CASE repeat_cadence
        WHEN 'Same Day' THEN 1
        WHEN '1-7 Days' THEN 2
        WHEN '8-30 Days' THEN 3
        ELSE 4
    END,
    spend_vs_prior;
