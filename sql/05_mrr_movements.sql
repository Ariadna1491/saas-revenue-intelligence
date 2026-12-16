USE NovaTech_Revenue;
GO

-- Analyze recurring revenue movements by event type.

SELECT
    event_type,

    COUNT(*) AS event_count,

    SUM(mrr_change) AS total_mrr_movement

FROM dbo.subscription_events

WHERE event_date >= '20250101'

GROUP BY event_type

ORDER BY total_mrr_movement DESC;
GO

-- Calculate monthly recurring revenue movements.

WITH MonthlyMovements AS (

    SELECT
        event_date AS month_start,

        SUM(CASE
            WHEN event_type = 'New Subscription'
            THEN mrr_change
            ELSE 0
        END) AS new_mrr,

        SUM(CASE
            WHEN event_type = 'Upgrade'
            THEN mrr_change
            ELSE 0
        END) AS expansion_mrr,

        SUM(CASE
            WHEN event_type = 'Downgrade'
            THEN mrr_change
            ELSE 0
        END) AS contraction_mrr,

        SUM(CASE
            WHEN event_type = 'Cancellation'
            THEN mrr_change
            ELSE 0
        END) AS churned_mrr,

        SUM(CASE
            WHEN event_type = 'Reactivation'
            THEN mrr_change
            ELSE 0
        END) AS reactivation_mrr

    FROM dbo.subscription_events

    GROUP BY event_date

)

SELECT
    *

FROM MonthlyMovements

WHERE month_start >= '20250101'

ORDER BY month_start;
GO

-- Reconcile the opening and closing MRR bridge.

WITH MonthlyRevenue AS (

    SELECT
        month_start,

        CAST(SUM(mrr) AS DECIMAL(19,2))
            AS closing_mrr

    FROM dbo.monthly_revenue

    GROUP BY month_start

),

OpeningRevenue AS (

    SELECT
        month_start,
        closing_mrr,

        LAG(closing_mrr, 1, 0)
            OVER (ORDER BY month_start)
            AS opening_mrr

    FROM MonthlyRevenue

),

Movements AS (

    SELECT
        event_date AS month_start,

        CAST(SUM(CASE
            WHEN event_type = 'New Subscription'
            THEN mrr_change ELSE 0
        END) AS DECIMAL(19,2)) AS new_mrr,

        CAST(SUM(CASE
            WHEN event_type = 'Upgrade'
            THEN mrr_change ELSE 0
        END) AS DECIMAL(19,2)) AS expansion_mrr,

        CAST(SUM(CASE
            WHEN event_type = 'Downgrade'
            THEN mrr_change ELSE 0
        END) AS DECIMAL(19,2)) AS contraction_mrr,

        CAST(SUM(CASE
            WHEN event_type = 'Cancellation'
            THEN mrr_change ELSE 0
        END) AS DECIMAL(19,2)) AS churned_mrr,

        CAST(SUM(CASE
            WHEN event_type = 'Reactivation'
            THEN mrr_change ELSE 0
        END) AS DECIMAL(19,2)) AS reactivation_mrr

    FROM dbo.subscription_events

    GROUP BY event_date

),

Bridge AS (

    SELECT
        r.month_start,
        r.opening_mrr,

        COALESCE(m.new_mrr, 0) AS new_mrr,
        COALESCE(m.expansion_mrr, 0) AS expansion_mrr,
        COALESCE(m.contraction_mrr, 0) AS contraction_mrr,
        COALESCE(m.churned_mrr, 0) AS churned_mrr,
        COALESCE(m.reactivation_mrr, 0) AS reactivation_mrr,

        r.closing_mrr

    FROM OpeningRevenue r

    LEFT JOIN Movements m
        ON r.month_start = m.month_start

)

SELECT
    *,

    new_mrr
    + expansion_mrr
    + contraction_mrr
    + churned_mrr
    + reactivation_mrr AS net_mrr_change,

    opening_mrr
    + new_mrr
    + expansion_mrr
    + contraction_mrr
    + churned_mrr
    + reactivation_mrr
    - closing_mrr AS reconciliation_difference

FROM Bridge

WHERE month_start >= '20250101'

ORDER BY month_start;
GO