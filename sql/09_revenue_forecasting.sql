USE NovaTech_Revenue;
GO

-- Historical revenue trend analysis.

WITH MonthlyRevenue AS (

    SELECT

        month_start,

        CAST(SUM(mrr) AS DECIMAL(19,2))
            AS total_mrr,

        SUM(CAST(is_active AS INT))
            AS active_customers

    FROM dbo.monthly_revenue

    GROUP BY month_start

),

RevenueTrend AS (

    SELECT

        month_start,
        total_mrr,
        active_customers,

        LAG(total_mrr) OVER (
            ORDER BY month_start
        ) AS previous_month_mrr,

        AVG(total_mrr) OVER (

            ORDER BY month_start

            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW

        ) AS moving_average_3m,

        AVG(total_mrr) OVER (

            ORDER BY month_start

            ROWS BETWEEN 5 PRECEDING
            AND CURRENT ROW

        ) AS moving_average_6m

    FROM MonthlyRevenue

)

SELECT

    month_start,

    total_mrr,

    total_mrr * 12 AS total_arr,

    active_customers,

    CAST(
        total_mrr / NULLIF(active_customers, 0)
        AS DECIMAL(12,2)
    ) AS arpu,

    previous_month_mrr,

    total_mrr - previous_month_mrr
        AS monthly_mrr_change,

    CAST(
        100.0 *
        (total_mrr - previous_month_mrr)
        / NULLIF(previous_month_mrr, 0)
        AS DECIMAL(10,2)
    ) AS monthly_growth_pct,

    CAST(
        moving_average_3m
        AS DECIMAL(19,2)
    ) AS moving_average_3m,

    CAST(
        moving_average_6m
        AS DECIMAL(19,2)
    ) AS moving_average_6m

FROM RevenueTrend

WHERE month_start >= '20250101'

ORDER BY month_start;
GO

-- Forecast recurring revenue using
-- the last six monthly MRR changes.

WITH MonthlyRevenue AS (

    SELECT

        month_start,

        CAST(SUM(mrr) AS DECIMAL(19,2))
            AS total_mrr

    FROM dbo.monthly_revenue

    GROUP BY month_start

),

MonthlyChanges AS (

    SELECT

        month_start,
        total_mrr,

        total_mrr - LAG(total_mrr) OVER (
            ORDER BY month_start
        ) AS monthly_mrr_change

    FROM MonthlyRevenue

),

RecentChanges AS (

    SELECT TOP (6)

        monthly_mrr_change

    FROM MonthlyChanges

    WHERE monthly_mrr_change IS NOT NULL

    ORDER BY month_start DESC

),

ForecastInputs AS (

    SELECT

        CAST(
            AVG(monthly_mrr_change)
            AS DECIMAL(19,6)
        ) AS average_monthly_change

    FROM RecentChanges

),

LatestRevenue AS (

    SELECT TOP (1)

        month_start,
        total_mrr

    FROM MonthlyRevenue

    ORDER BY month_start DESC

),

ForecastMonths AS (

    SELECT forecast_month

    FROM (
        VALUES
            (1),
            (2),
            (3),
            (4),
            (5),
            (6)
    ) AS f(forecast_month)

),

Forecast AS (

    SELECT

        DATEADD(
            MONTH,
            f.forecast_month,
            r.month_start
        ) AS forecast_date,

        f.forecast_month,

        r.total_mrr AS baseline_mrr,

        i.average_monthly_change,

        CAST(

            r.total_mrr
            + (
                f.forecast_month
                * i.average_monthly_change
            )

            AS DECIMAL(19,2)

        ) AS forecast_mrr

    FROM ForecastMonths f

    CROSS JOIN LatestRevenue r

    CROSS JOIN ForecastInputs i

)

SELECT

    forecast_date,
    forecast_month,
    baseline_mrr,

    CAST(
        average_monthly_change
        AS DECIMAL(19,2)
    ) AS average_monthly_change,

    forecast_mrr,

    forecast_mrr * 12 AS forecast_arr

FROM Forecast

ORDER BY forecast_date;
GO