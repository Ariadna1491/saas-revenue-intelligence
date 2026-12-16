USE NovaTech_Revenue;
GO

-- Monthly recurring revenue and active subscriptions.

SELECT
    month_start,

    SUM(mrr) AS monthly_recurring_revenue,

    SUM(mrr) * 12 AS annual_recurring_revenue,

    SUM(CAST(is_active AS INT))
        AS active_subscriptions

FROM dbo.monthly_revenue

GROUP BY month_start

ORDER BY month_start;
GO

-- Calculate MoM and YoY recurring revenue growth.

WITH MonthlyRevenue AS (

    SELECT
        month_start,

        CAST(SUM(mrr) AS DECIMAL(19,2))
            AS total_mrr,

        SUM(CAST(is_active AS INT))
            AS active_subscriptions

    FROM dbo.monthly_revenue

    GROUP BY month_start

),

RevenueComparison AS (

    SELECT
        month_start,
        total_mrr,
        active_subscriptions,

        LAG(total_mrr, 1)
            OVER (ORDER BY month_start)
            AS previous_month_mrr,

        LAG(total_mrr, 12)
            OVER (ORDER BY month_start)
            AS previous_year_mrr

    FROM MonthlyRevenue

)

SELECT
    month_start,
    total_mrr,

    total_mrr * 12 AS total_arr,

    previous_month_mrr,
    previous_year_mrr,

    CAST(
        100.0 * (total_mrr - previous_month_mrr)
        / NULLIF(previous_month_mrr, 0)
        AS DECIMAL(10,2)
    ) AS mom_growth_pct,

    CAST(
        100.0 * (total_mrr - previous_year_mrr)
        / NULLIF(previous_year_mrr, 0)
        AS DECIMAL(10,2)
    ) AS yoy_growth_pct,

    active_subscriptions

FROM RevenueComparison

WHERE month_start >= '20250101'

ORDER BY month_start;
GO

-- Analyze recurring revenue by subscription plan.

SELECT
    p.plan_name,

    SUM(CAST(m.is_active AS INT))
        AS active_subscriptions,

    SUM(m.mrr) AS total_mrr,

    SUM(m.mrr) * 12 AS total_arr,

    CAST(
        100.0 * SUM(m.mrr)
        / NULLIF(SUM(SUM(m.mrr)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS percentage_of_total_mrr

FROM dbo.monthly_revenue m

INNER JOIN dbo.plans p
    ON m.plan_id = p.plan_id

WHERE m.month_start = '20261201'

GROUP BY p.plan_name

ORDER BY total_mrr DESC;
GO