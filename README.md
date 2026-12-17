# SaaS Revenue Intelligence

### End-to-End Financial Data Analytics | SQL Server, Python & Power BI

![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?logo=powerbi&logoColor=black)
![Pandas](https://img.shields.io/badge/Pandas-150458?logo=pandas&logoColor=white)
![NumPy](https://img.shields.io/badge/NumPy-013243?logo=numpy&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-F37626?logo=jupyter&logoColor=white)

## Project Overview

An end-to-end financial analytics project designed to simulate the revenue operations of NovaTech Solutions, a fictional subscription-based SaaS company.

The project integrates relational database design, SQL analytics, Python data processing, revenue forecasting, and interactive Power BI dashboards to support strategic financial decision-making.

## Business Objectives

- Monitor monthly and annual recurring revenue.
- Analyze subscription revenue movements.
- Identify customer churn and retention patterns.
- Evaluate net and gross revenue retention.
- Monitor subscription renewal performance.
- Identify upcoming renewal opportunities.
- Forecast recurring revenue for the next six months.
- Validate financial data accuracy across analytical platforms.

## Business Impact & Operational Efficiency

When recurring revenue changes, Finance needs to explain why. The MRR movement bridge breaks down the change, and the retention dashboard lets analysts explore customer losses without rebuilding a spreadsheet for each question. The renewal pipeline helps the team decide which contracts to review next.

### Illustrative monthly time savings

These are hypothetical staffing assumptions, not measured results. Both workflows start with available source data and end with a reviewed report.

| Task | Manual | Using the project | Time saved |
|---|---:|---:|---:|
| Calculate and check revenue and retention metrics | 120 min | 10 min | 110 min |
| Assemble and review the reporting package | 180 min | 15 min | 165 min |

Across 12 monthly cycles, 275 minutes per cycle would free up **55 hours per year** for activities such as investigating churn and reviewing upcoming renewals.

To test this estimate, time both workflows on the same data across several cycles, including refreshes, corrections and review. Compare output accuracy and deduct setup and maintenance time before reporting net savings.

## Technology Stack

| Technology | Purpose |
|---|---|
| SQL Server | Database management and analytical queries |
| T-SQL | Revenue calculations and business intelligence views |
| Python | Data generation, processing and analysis |
| Pandas | Data transformation and reconciliation |
| NumPy | Numerical analysis and forecasting |
| Matplotlib | Data visualization |
| Jupyter Notebook | Exploratory analysis and documentation |
| Power BI | Interactive business intelligence dashboards |
| DAX | Financial measures and KPI calculations |
| Git / GitHub | Version control and project documentation |

## Dataset

The project uses synthetic financial and subscription data covering December 2024 through December 2026.

| Dataset | Records |
|---|---:|
| Date dimension | 761 |
| Customers | 300 |
| Subscription plans | 4 |
| Subscriptions | 300 |
| Subscription events | 2,825 |
| Monthly revenue records | 4,697 |
| Total | 8,887 |

The business model includes four subscription tiers:

- Starter
- Professional
- Business
- Enterprise

Both monthly and annual billing frequencies are supported.

## Data Architecture

Synthetic Data → SQL Server → Analytical Views → Python Analytics → Power BI

The analytical workflow includes:

1. Synthetic data generation.
2. Relational database implementation.
3. Data ingestion and validation.
4. SQL-based financial analysis.
5. Python-based analytics and forecasting.
6. Cross-platform financial reconciliation.
7. Interactive Power BI reporting.

## Key Financial Metrics

### December 2026

| KPI | Result |
|---|---:|
| Monthly Recurring Revenue (MRR) | $180,014.25 |
| Annual Recurring Revenue (ARR) | $2,160,171.00 |
| Active Customers | 264 |
| Average Revenue per User (ARPU) | $681.87 |
| Month-over-Month Revenue Growth | 1.80% |
| Year-over-Year Revenue Growth | 91.95% |
| Net Revenue Retention (NRR) | 97.89% |
| Gross Revenue Retention (GRR) | 96.42% |
| Customer Churn Rate | 2.71% |
| Customer Retention Rate | 97.29% |
| Revenue Churn Rate | 2.50% |

## Revenue Analytics

### Executive Revenue Dashboard

![Executive Revenue Dashboard](visualizations/executive_revenue_dashboard.png)

### Monthly Revenue Evolution

![MRR Evolution](visualizations/mrr_evolution_growth.png)

### MRR Movement Bridge

The revenue bridge reconciles opening MRR with closing MRR through:

- New MRR
- Expansion MRR
- Contraction MRR
- Churned MRR
- Reactivation MRR

![MRR Waterfall](visualizations/mrr_waterfall_bridge.png)

## Customer and Revenue Retention

Cohort analysis evaluates subscription retention and revenue performance over the customer lifecycle.

### Customer Retention

![Customer Retention](visualizations/customer_retention_heatmap.png)

### Revenue Retention

![Revenue Retention](visualizations/revenue_retention_heatmap.png)

## Renewal Intelligence

| Historical Renewal KPI | Result |
|---|---:|
| Renewal Opportunities | 2,387 |
| Successful Renewals | 2,335 |
| Failed Renewals | 52 |
| Overall Renewal Rate | 97.82% |
| Monthly Renewal Rate | 98.12% |
| Annual Renewal Rate | 91.26% |
| Lost Renewal MRR | $28,760.85 |

![Renewal Performance](visualizations/renewal_performance.png)

### Upcoming Renewal Pipeline

![Renewal Pipeline](visualizations/upcoming_renewal_pipeline.png)

## Revenue Forecasting

Four forecasting models were evaluated using historical revenue data and a six-month validation period.

| Forecast Model | MAE | RMSE | MAPE |
|---|---:|---:|---:|
| Historical Growth | $5,239.94 | $6,108.30 | 3.21% |
| Linear Regression | $11,253.62 | $13,931.87 | 6.68% |
| Naive Forecast | $24,680.65 | $29,700.77 | 14.71% |
| Moving Average | $29,557.19 | $33,656.47 | 17.87% |

Historical Growth was selected because it achieved the lowest validation error among the evaluated models.

![Forecast Model Comparison](visualizations/forecast_model_comparison.png)

### Six-Month Revenue Projection

| Month | Forecast MRR |
|---|---:|
| January 2027 | $187,827.22 |
| February 2027 | $195,640.18 |
| March 2027 | $203,453.15 |
| April 2027 | $211,266.12 |
| May 2027 | $219,079.08 |
| June 2027 | $226,892.05 |

- Projected six-month MRR growth: 26.04%
- Projected ARR by June 2027: $2.72M
- Historical validation MAPE: 3.21%

![Revenue Forecast](visualizations/revenue_forecast_2027.png)

Forecasts are illustrative projections based on synthetic historical data and do not represent guaranteed future performance.

## Data Quality and Reconciliation

- 35 out of 35 data quality checks passed.
- SQL and Python analytical results reconciled successfully.
- Revenue movement reconciliation.
- Referential integrity and duplicate validation.
- Financial consistency checks.

![Data Quality](visualizations/data_quality_score.png)

## Power BI Dashboard

The interactive Power BI report consists of five analytical pages:

1. Executive Revenue Overview
2. Customer Retention
3. Revenue Retention
4. Renewal Intelligence
5. Revenue Forecast

The report includes a relational data model, DAX measures, financial KPIs, conditional formatting, cohort matrices, interactive charts and revenue forecasting.

[Download Power BI Report](powerbi/saas_revenue_intelligence.pbix)

### Executive Revenue Overview

![Executive Revenue Overview](visualizations/powerbi_executive_overview.png)

### Customer Retention

![Customer Retention](visualizations/powerbi_customer_retention.png)

### Revenue Retention

![Revenue Retention](visualizations/powerbi_revenue_retention.png)

### Renewal Intelligence

![Renewal Intelligence](visualizations/powerbi_renewal_intelligence.png)

### Revenue Forecast

![Revenue Forecast](visualizations/powerbi_revenue_forecast.png)


## Repository Structure

```text
saas-revenue-intelligence/
├── data/
├── docs/
├── notebooks/
│   ├── 01_data_quality_validation.ipynb
│   └── 02_revenue_analytics.ipynb
├── powerbi/
│   └── saas_revenue_intelligence.pbix
├── reports/
├── sql/
├── src/
├── visualizations/
└── README.md
```

## Business Insights

- Recurring revenue grew 91.95% year over year.
- Net revenue retention below 100% indicates an opportunity to improve expansion revenue and reduce revenue losses.
- Monthly subscriptions demonstrated higher renewal rates than annual subscriptions.
- Historical Growth achieved the lowest forecasting error among the four evaluated models.
- Cohort analysis provides visibility into long-term customer retention and revenue expansion.

## Author

**Ariadna Geremias**

Financial Operations | Revenue Analytics | Business Intelligence | Data Science

Combining over seven years of professional experience in Billing, Accounts Receivable and Financial Operations with technical expertise in SQL, Python and Power BI.

GitHub: https://github.com/Ariadna1491

## Disclaimer

This project was developed for educational and professional portfolio purposes. NovaTech Solutions is a fictional company, and all underlying business data is synthetic.
