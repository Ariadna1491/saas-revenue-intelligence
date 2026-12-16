USE NovaTech_Revenue;
GO

CREATE TABLE dbo.subscriptions (
    subscription_id INT NOT NULL PRIMARY KEY,
    customer_id INT NOT NULL UNIQUE,
    initial_plan_id INT NOT NULL,
    plan_id INT NOT NULL,
    start_date DATE NOT NULL,
    billing_frequency NVARCHAR(10) NOT NULL,
    discount_pct TINYINT NOT NULL,
    status NVARCHAR(15) NOT NULL,
    next_renewal_date DATE NULL,

    CONSTRAINT FK_subscriptions_customer
        FOREIGN KEY (customer_id)
        REFERENCES dbo.customers(customer_id),

    CONSTRAINT FK_subscriptions_initial_plan
        FOREIGN KEY (initial_plan_id)
        REFERENCES dbo.plans(plan_id),

    CONSTRAINT FK_subscriptions_current_plan
        FOREIGN KEY (plan_id)
        REFERENCES dbo.plans(plan_id),

    CONSTRAINT FK_subscriptions_start_date
        FOREIGN KEY (start_date)
        REFERENCES dbo.date_dimension([date]),

    CONSTRAINT CK_subscriptions_frequency
        CHECK (
            billing_frequency IN ('Monthly', 'Annual')
        ),

    CONSTRAINT CK_subscriptions_discount
        CHECK (discount_pct < 100),

    CONSTRAINT CK_subscriptions_status
        CHECK (
            (status = 'Active'
             AND next_renewal_date IS NOT NULL
             AND next_renewal_date > start_date)
            OR
            (status = 'Cancelled'
             AND next_renewal_date IS NULL)
        )
);
GO

CREATE TABLE dbo.subscription_events (
    event_id INT NOT NULL PRIMARY KEY,
    subscription_id INT NOT NULL,
    event_date DATE NOT NULL,
    event_type NVARCHAR(30) NOT NULL,
    previous_plan_id INT NULL,
    new_plan_id INT NOT NULL,
    previous_mrr DECIMAL(12,2) NOT NULL,
    new_mrr DECIMAL(12,2) NOT NULL,
    mrr_change DECIMAL(12,2) NOT NULL,

    CONSTRAINT FK_events_subscription
        FOREIGN KEY (subscription_id)
        REFERENCES dbo.subscriptions(subscription_id),

    CONSTRAINT FK_events_date
        FOREIGN KEY (event_date)
        REFERENCES dbo.date_dimension([date]),

    CONSTRAINT FK_events_previous_plan
        FOREIGN KEY (previous_plan_id)
        REFERENCES dbo.plans(plan_id),

    CONSTRAINT FK_events_new_plan
        FOREIGN KEY (new_plan_id)
        REFERENCES dbo.plans(plan_id),

    CONSTRAINT CK_events_type
        CHECK (
            event_type IN (
                'New Subscription',
                'Renewal',
                'Upgrade',
                'Downgrade',
                'Cancellation',
                'Reactivation'
            )
        ),

    CONSTRAINT CK_events_mrr
        CHECK (
            previous_mrr >= 0
            AND new_mrr >= 0
            AND mrr_change = new_mrr - previous_mrr
        )
);
GO

CREATE TABLE dbo.monthly_revenue (
    subscription_id INT NOT NULL,
    month_start DATE NOT NULL,
    plan_id INT NOT NULL,
    billing_frequency NVARCHAR(10) NOT NULL,
    discount_pct TINYINT NOT NULL,
    is_active BIT NOT NULL,
    next_renewal_date DATE NULL,
    mrr DECIMAL(12,2) NOT NULL,

    CONSTRAINT PK_monthly_revenue
        PRIMARY KEY (subscription_id, month_start),

    CONSTRAINT FK_monthly_subscription
        FOREIGN KEY (subscription_id)
        REFERENCES dbo.subscriptions(subscription_id),

    CONSTRAINT FK_monthly_plan
        FOREIGN KEY (plan_id)
        REFERENCES dbo.plans(plan_id),

    CONSTRAINT FK_monthly_date
        FOREIGN KEY (month_start)
        REFERENCES dbo.date_dimension([date]),

    CONSTRAINT CK_monthly_frequency
        CHECK (
            billing_frequency IN ('Monthly', 'Annual')
        ),

    CONSTRAINT CK_monthly_discount
        CHECK (discount_pct < 100),

    CONSTRAINT CK_monthly_first_day
        CHECK (DAY(month_start) = 1),

    CONSTRAINT CK_monthly_activity
        CHECK (
            (is_active = 1
             AND mrr > 0
             AND next_renewal_date IS NOT NULL
             AND next_renewal_date > month_start)
            OR
            (is_active = 0
             AND mrr = 0
             AND next_renewal_date IS NULL)
        )
);
GO

-- Verify that all six database tables were created successfully.
SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;