USE NovaTech_Revenue;
GO

-- Validate the number of imported records.

SELECT 'Customers' AS Dataset, COUNT(*) AS Records
FROM dbo.customers

UNION ALL

SELECT 'Plans', COUNT(*)
FROM dbo.plans

UNION ALL

SELECT 'Subscriptions', COUNT(*)
FROM dbo.subscriptions

UNION ALL

SELECT 'Subscription Events', COUNT(*)
FROM dbo.subscription_events

UNION ALL

SELECT 'Monthly Revenue', COUNT(*)
FROM dbo.monthly_revenue

UNION ALL

SELECT 'Date Dimension', COUNT(*)
FROM dbo.date_dimension;
GO

-- Reconcile monthly recurring revenue movements.

WITH MonthlyMRR AS (

    SELECT
        month_start,
        CAST(SUM(mrr) AS DECIMAL(19,2)) AS closing_mrr

    FROM dbo.monthly_revenue

    GROUP BY month_start

),

MonthlyMovements AS (

    SELECT
        event_date,
        CAST(SUM(mrr_change) AS DECIMAL(19,2)) AS net_movements

    FROM dbo.subscription_events

    GROUP BY event_date

),

Reconciliation AS (

    SELECT
        m.month_start,

        LAG(m.closing_mrr, 1, 0)
            OVER (ORDER BY m.month_start) AS opening_mrr,

        COALESCE(e.net_movements, 0) AS net_movements,

        m.closing_mrr

    FROM MonthlyMRR m

    LEFT JOIN MonthlyMovements e
        ON m.month_start = e.event_date

)

SELECT
    month_start,
    opening_mrr,
    net_movements,
    closing_mrr,

    opening_mrr + net_movements - closing_mrr
        AS reconciliation_difference

FROM Reconciliation

ORDER BY month_start;
GO

-- Validate the closing MRR for December 2026.

SELECT
    month_start,
    SUM(mrr) AS total_mrr,
    COUNT(*) AS subscription_records,
    SUM(CAST(is_active AS INT)) AS active_subscriptions

FROM dbo.monthly_revenue

WHERE month_start = '2026-12-01'

GROUP BY month_start;
GO