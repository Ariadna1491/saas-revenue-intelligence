USE NovaTech_Revenue;
GO

-- Analyze monthly renewal performance
-- by billing frequency.

SELECT

    DATEFROMPARTS(
        YEAR(e.event_date),
        MONTH(e.event_date),
        1
    ) AS month_start,

    s.billing_frequency,

    COUNT(*) AS renewal_opportunities,

    SUM(
        CASE
            WHEN e.event_type = 'Renewal'
            THEN 1
            ELSE 0
        END
    ) AS successful_renewals,

    SUM(
        CASE
            WHEN e.event_type = 'Cancellation'
            THEN 1
            ELSE 0
        END
    ) AS failed_renewals,

    CAST(
        100.0 * SUM(
            CASE
                WHEN e.event_type = 'Renewal'
                THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS renewal_rate_pct,

    SUM(
        CASE
            WHEN e.event_type = 'Renewal'
            THEN e.previous_mrr
            ELSE 0
        END
    ) AS retained_mrr,

    SUM(
        CASE
            WHEN e.event_type = 'Cancellation'
            THEN ABS(e.mrr_change)
            ELSE 0
        END
    ) AS lost_mrr

FROM dbo.subscription_events e

INNER JOIN dbo.subscriptions s
    ON e.subscription_id = s.subscription_id

WHERE e.event_type IN (
    'Renewal',
    'Cancellation'
)

AND e.event_date >= '20250101'
AND e.event_date < '20270101'

GROUP BY

    DATEFROMPARTS(
        YEAR(e.event_date),
        MONTH(e.event_date),
        1
    ),

    s.billing_frequency

ORDER BY
    month_start,
    billing_frequency;
GO

-- Calculate overall renewal performance
-- by billing frequency.

SELECT

    COALESCE(
        s.billing_frequency,
        'Total'
    ) AS billing_frequency,

    COUNT(*) AS renewal_opportunities,

    SUM(
        CASE
            WHEN e.event_type = 'Renewal'
            THEN 1
            ELSE 0
        END
    ) AS successful_renewals,

    SUM(
        CASE
            WHEN e.event_type = 'Cancellation'
            THEN 1
            ELSE 0
        END
    ) AS failed_renewals,

    CAST(
        100.0 * SUM(
            CASE
                WHEN e.event_type = 'Renewal'
                THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS renewal_rate_pct,

    SUM(
        CASE
            WHEN e.event_type = 'Cancellation'
            THEN ABS(e.mrr_change)
            ELSE 0
        END
    ) AS lost_mrr

FROM dbo.subscription_events e

INNER JOIN dbo.subscriptions s
    ON e.subscription_id = s.subscription_id

WHERE e.event_type IN (
    'Renewal',
    'Cancellation'
)

AND e.event_date >= '20250101'
AND e.event_date < '20270101'

GROUP BY GROUPING SETS (

    (s.billing_frequency),

    ()

);
GO

-- Analyze upcoming renewals as of
-- December 31, 2026.

SELECT

    DATEFROMPARTS(
        YEAR(m.next_renewal_date),
        MONTH(m.next_renewal_date),
        1
    ) AS renewal_month,

    m.billing_frequency,

    COUNT(*) AS upcoming_renewals,

    SUM(m.mrr) AS mrr_up_for_renewal,

    SUM(m.mrr) * 12
        AS annualized_recurring_revenue

FROM dbo.monthly_revenue m

WHERE m.month_start = '20261201'

AND m.is_active = 1

AND m.next_renewal_date >= '20270101'

GROUP BY

    DATEFROMPARTS(
        YEAR(m.next_renewal_date),
        MONTH(m.next_renewal_date),
        1
    ),

    m.billing_frequency

ORDER BY
    renewal_month,
    billing_frequency;
GO