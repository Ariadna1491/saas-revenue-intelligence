USE NovaTech_Revenue;
GO

-- Calculate monthly customer and revenue retention.

WITH MonthlyRevenue AS (

    SELECT
        month_start,

        CAST(SUM(mrr) AS DECIMAL(19,2))
            AS closing_mrr,

        SUM(CAST(is_active AS INT))
            AS closing_customers

    FROM dbo.monthly_revenue

    GROUP BY month_start

),

OpeningBalances AS (

    SELECT
        month_start,
        closing_mrr,
        closing_customers,

        LAG(closing_mrr) OVER (
            ORDER BY month_start
        ) AS opening_mrr,

        LAG(closing_customers) OVER (
            ORDER BY month_start
        ) AS opening_customers

    FROM MonthlyRevenue

),

MonthlyMovements AS (

    SELECT

        DATEFROMPARTS(
            YEAR(event_date),
            MONTH(event_date),
            1
        ) AS month_start,

        CAST(SUM(
            CASE
                WHEN event_type = 'Upgrade'
                THEN mrr_change
                ELSE 0
            END
        ) AS DECIMAL(19,2)) AS expansion_mrr,

        CAST(SUM(
            CASE
                WHEN event_type = 'Downgrade'
                THEN mrr_change
                ELSE 0
            END
        ) AS DECIMAL(19,2)) AS contraction_mrr,

        CAST(SUM(
            CASE
                WHEN event_type = 'Cancellation'
                THEN mrr_change
                ELSE 0
            END
        ) AS DECIMAL(19,2)) AS churned_mrr,

        SUM(
            CASE
                WHEN event_type = 'Cancellation'
                THEN 1
                ELSE 0
            END
        ) AS churned_customers

    FROM dbo.subscription_events

    GROUP BY DATEFROMPARTS(
        YEAR(event_date),
        MONTH(event_date),
        1
    )

)

SELECT

    b.month_start,
    b.opening_customers,
    b.closing_customers,

    COALESCE(m.churned_customers, 0)
        AS churned_customers,

    b.opening_mrr,
    b.closing_mrr,

    COALESCE(m.expansion_mrr, 0)
        AS expansion_mrr,

    COALESCE(m.contraction_mrr, 0)
        AS contraction_mrr,

    COALESCE(m.churned_mrr, 0)
        AS churned_mrr,

    CAST(
        100.0 *
        COALESCE(m.churned_customers, 0)
        / NULLIF(b.opening_customers, 0)
        AS DECIMAL(10,2)
    ) AS customer_churn_rate_pct,

    CAST(
        100.0 * (
            b.opening_mrr
            + COALESCE(m.expansion_mrr, 0)
            + COALESCE(m.contraction_mrr, 0)
            + COALESCE(m.churned_mrr, 0)
        ) / NULLIF(b.opening_mrr, 0)
        AS DECIMAL(10,2)
    ) AS nrr_pct,

    CAST(
        100.0 * (
            b.opening_mrr
            + COALESCE(m.contraction_mrr, 0)
            + COALESCE(m.churned_mrr, 0)
        ) / NULLIF(b.opening_mrr, 0)
        AS DECIMAL(10,2)
    ) AS grr_pct

FROM OpeningBalances b

LEFT JOIN MonthlyMovements m
    ON b.month_start = m.month_start

WHERE b.month_start >= '20250101'

ORDER BY b.month_start;
GO