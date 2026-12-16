USE NovaTech_Revenue;
GO

-- Analyze customer and revenue retention
-- by acquisition cohort.

WITH CustomerCohorts AS (

    SELECT
        customer_id,

        DATEFROMPARTS(
            YEAR(acquisition_date),
            MONTH(acquisition_date),
            1
        ) AS cohort_month

    FROM dbo.customers

),

CohortSizes AS (

    SELECT
        cohort_month,

        COUNT(*) AS cohort_size

    FROM CustomerCohorts

    GROUP BY cohort_month

),

CohortActivity AS (

    SELECT

        c.cohort_month,
        m.month_start AS activity_month,

        DATEDIFF(
            MONTH,
            c.cohort_month,
            m.month_start
        ) AS months_since_acquisition,

        SUM(CAST(m.is_active AS INT))
            AS active_customers,

        CAST(SUM(m.mrr) AS DECIMAL(19,2))
            AS cohort_mrr

    FROM CustomerCohorts c

    INNER JOIN dbo.subscriptions s
        ON c.customer_id = s.customer_id

    INNER JOIN dbo.monthly_revenue m
        ON s.subscription_id = m.subscription_id

    GROUP BY
        c.cohort_month,
        m.month_start

),

CohortRevenue AS (

    SELECT

        cohort_month,
        activity_month,
        months_since_acquisition,
        active_customers,
        cohort_mrr,

        MAX(
            CASE
                WHEN months_since_acquisition = 0
                THEN cohort_mrr
            END
        ) OVER (
            PARTITION BY cohort_month
        ) AS initial_cohort_mrr

    FROM CohortActivity

)

SELECT

    r.cohort_month,
    r.activity_month,
    r.months_since_acquisition,

    s.cohort_size,

    r.active_customers,

    s.cohort_size - r.active_customers
        AS inactive_customers,

    CAST(
        100.0 * r.active_customers
        / NULLIF(s.cohort_size, 0)
        AS DECIMAL(10,2)
    ) AS customer_retention_pct,

    r.initial_cohort_mrr,

    r.cohort_mrr,

    CAST(
        100.0 * r.cohort_mrr
        / NULLIF(r.initial_cohort_mrr, 0)
        AS DECIMAL(10,2)
    ) AS cohort_revenue_retention_pct

FROM CohortRevenue r

INNER JOIN CohortSizes s
    ON r.cohort_month = s.cohort_month

ORDER BY
    r.cohort_month,
    r.months_since_acquisition;
GO