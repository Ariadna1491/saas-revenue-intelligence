USE NovaTech_Revenue;
GO

-- Monthly recurring revenue detail.

CREATE OR ALTER VIEW dbo.vw_monthly_revenue_detail
AS

SELECT

    m.month_start,
    m.subscription_id,

    c.customer_id,
    c.customer_name,
    c.segment,
    c.industry,
    c.country,
    c.acquisition_date,

    m.plan_id,
    p.plan_name,
    p.monthly_base_price,

    m.billing_frequency,
    m.discount_pct,
    m.is_active,
    m.next_renewal_date,

    m.mrr,

    m.mrr * 12 AS arr

FROM dbo.monthly_revenue m

INNER JOIN dbo.subscriptions s
    ON m.subscription_id = s.subscription_id

INNER JOIN dbo.customers c
    ON s.customer_id = c.customer_id

INNER JOIN dbo.plans p
    ON m.plan_id = p.plan_id;
GO

-- Subscription lifecycle and revenue movements.

CREATE OR ALTER VIEW dbo.vw_subscription_events_detail
AS

SELECT

    e.event_id,
    e.event_date,

    DATEFROMPARTS(
        YEAR(e.event_date),
        MONTH(e.event_date),
        1
    ) AS month_start,

    e.subscription_id,

    c.customer_id,
    c.customer_name,
    c.segment,
    c.industry,
    c.country,

    s.billing_frequency,

    e.event_type,

    e.previous_plan_id,

    pp.plan_name AS previous_plan_name,

    e.new_plan_id,

    np.plan_name AS new_plan_name,

    e.previous_mrr,
    e.new_mrr,
    e.mrr_change

FROM dbo.subscription_events e

INNER JOIN dbo.subscriptions s
    ON e.subscription_id = s.subscription_id

INNER JOIN dbo.customers c
    ON s.customer_id = c.customer_id

LEFT JOIN dbo.plans pp
    ON e.previous_plan_id = pp.plan_id

LEFT JOIN dbo.plans np
    ON e.new_plan_id = np.plan_id;
GO

-- Monthly financial and retention KPIs.

CREATE OR ALTER VIEW dbo.vw_monthly_revenue_kpis
AS

WITH MonthlyRevenue AS (

    SELECT

        month_start,

        CAST(SUM(mrr) AS DECIMAL(19,2))
            AS closing_mrr,

        SUM(CAST(is_active AS INT))
            AS active_customers

    FROM dbo.monthly_revenue

    GROUP BY month_start

),

OpeningBalances AS (

    SELECT

        month_start,
        closing_mrr,
        active_customers,

        LAG(closing_mrr) OVER (
            ORDER BY month_start
        ) AS opening_mrr,

        LAG(active_customers) OVER (
            ORDER BY month_start
        ) AS opening_customers,

        LAG(closing_mrr, 12) OVER (
            ORDER BY month_start
        ) AS previous_year_mrr

    FROM MonthlyRevenue

),

Movements AS (

    SELECT

        month_start,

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
        END) AS DECIMAL(19,2)) AS reactivation_mrr,

        SUM(CASE
            WHEN event_type = 'Cancellation'
            THEN 1 ELSE 0
        END) AS churned_customers

    FROM dbo.vw_subscription_events_detail

    GROUP BY month_start

)

SELECT

    b.month_start,

    b.opening_mrr,
    b.closing_mrr,

    b.closing_mrr * 12 AS arr,

    b.opening_customers,
    b.active_customers,

    COALESCE(m.new_mrr, 0) AS new_mrr,

    COALESCE(m.expansion_mrr, 0) AS expansion_mrr,

    COALESCE(m.contraction_mrr, 0) AS contraction_mrr,

    COALESCE(m.churned_mrr, 0) AS churned_mrr,

    COALESCE(m.reactivation_mrr, 0) AS reactivation_mrr,

    COALESCE(m.churned_customers, 0)
        AS churned_customers,

    b.closing_mrr - b.opening_mrr
        AS net_mrr_change,

    CAST(
        b.closing_mrr
        / NULLIF(b.active_customers, 0)
        AS DECIMAL(12,2)
    ) AS arpu,

    CAST(
        100.0 * (b.closing_mrr - b.opening_mrr)
        / NULLIF(b.opening_mrr, 0)
        AS DECIMAL(10,2)
    ) AS mom_growth_pct,

    CAST(
        100.0 * (b.closing_mrr - b.previous_year_mrr)
        / NULLIF(b.previous_year_mrr, 0)
        AS DECIMAL(10,2)
    ) AS yoy_growth_pct,

    CAST(
        100.0 * COALESCE(m.churned_customers, 0)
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

LEFT JOIN Movements m
    ON b.month_start = m.month_start;
GO

-- Customer and revenue cohort retention.

CREATE OR ALTER VIEW dbo.vw_cohort_retention
AS

WITH CohortActivity AS (

    SELECT

        DATEFROMPARTS(
            YEAR(acquisition_date),
            MONTH(acquisition_date),
            1
        ) AS cohort_month,

        month_start AS activity_month,

        COUNT(*) AS cohort_size,

        SUM(CAST(is_active AS INT))
            AS active_customers,

        CAST(SUM(mrr) AS DECIMAL(19,2))
            AS cohort_mrr

    FROM dbo.vw_monthly_revenue_detail

    GROUP BY

        DATEFROMPARTS(
            YEAR(acquisition_date),
            MONTH(acquisition_date),
            1
        ),

        month_start

),

CohortMetrics AS (

    SELECT

        *,

        DATEDIFF(
            MONTH,
            cohort_month,
            activity_month
        ) AS months_since_acquisition,

        FIRST_VALUE(cohort_size) OVER (

            PARTITION BY cohort_month
            ORDER BY activity_month

        ) AS initial_cohort_size,

        FIRST_VALUE(cohort_mrr) OVER (

            PARTITION BY cohort_month
            ORDER BY activity_month

        ) AS initial_cohort_mrr

    FROM CohortActivity

)

SELECT

    cohort_month,
    activity_month,
    months_since_acquisition,

    initial_cohort_size AS cohort_size,

    active_customers,

    initial_cohort_size - active_customers
        AS inactive_customers,

    initial_cohort_mrr,
    cohort_mrr,

    CAST(
        100.0 * active_customers
        / NULLIF(initial_cohort_size, 0)
        AS DECIMAL(10,2)
    ) AS customer_retention_pct,

    CAST(
        100.0 * cohort_mrr
        / NULLIF(initial_cohort_mrr, 0)
        AS DECIMAL(10,2)
    ) AS cohort_revenue_retention_pct

FROM CohortMetrics;
GO

-- Historical renewal performance.

CREATE OR ALTER VIEW dbo.vw_renewal_performance
AS

SELECT

    month_start,
    billing_frequency,

    COUNT(*) AS renewal_opportunities,

    SUM(CASE
        WHEN event_type = 'Renewal'
        THEN 1 ELSE 0
    END) AS successful_renewals,

    SUM(CASE
        WHEN event_type = 'Cancellation'
        THEN 1 ELSE 0
    END) AS failed_renewals,

    CAST(
        100.0 * SUM(CASE
            WHEN event_type = 'Renewal'
            THEN 1 ELSE 0
        END) / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS renewal_rate_pct,

    SUM(CASE
        WHEN event_type = 'Renewal'
        THEN previous_mrr ELSE 0
    END) AS retained_mrr,

    SUM(CASE
        WHEN event_type = 'Cancellation'
        THEN ABS(mrr_change) ELSE 0
    END) AS lost_mrr

FROM dbo.vw_subscription_events_detail

WHERE event_type IN (
    'Renewal',
    'Cancellation'
)

GROUP BY
    month_start,
    billing_frequency;
GO

-- Validate analytical views.

SELECT
    TABLE_SCHEMA,
    TABLE_NAME

FROM INFORMATION_SCHEMA.VIEWS

WHERE TABLE_SCHEMA = 'dbo'

ORDER BY TABLE_NAME;
GO

SELECT
    'Monthly Revenue Detail' AS view_name,
    COUNT(*) AS record_count
FROM dbo.vw_monthly_revenue_detail

UNION ALL

SELECT
    'Subscription Events Detail',
    COUNT(*)
FROM dbo.vw_subscription_events_detail

UNION ALL

SELECT
    'Monthly Revenue KPIs',
    COUNT(*)
FROM dbo.vw_monthly_revenue_kpis

UNION ALL

SELECT
    'Cohort Retention',
    COUNT(*)
FROM dbo.vw_cohort_retention

UNION ALL

SELECT
    'Renewal Performance',
    COUNT(*)
FROM dbo.vw_renewal_performance;
GO

SELECT *
FROM dbo.vw_monthly_revenue_kpis
WHERE month_start = '20261201';
GO