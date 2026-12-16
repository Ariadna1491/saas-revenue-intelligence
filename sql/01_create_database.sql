USE master;
GO

IF DB_ID('NovaTech_Revenue') IS NULL
BEGIN
    EXEC('CREATE DATABASE NovaTech_Revenue');
END;
GO

USE NovaTech_Revenue;
GO

SELECT
    name AS database_name,
    create_date
FROM sys.databases
WHERE name = 'NovaTech_Revenue';

CREATE TABLE dbo.date_dimension (
    [date] DATE NOT NULL PRIMARY KEY,
    [year] SMALLINT NOT NULL,
    [month] TINYINT NOT NULL,
    month_name NVARCHAR(20) NOT NULL,
    [quarter] TINYINT NOT NULL,
    year_month CHAR(7) NOT NULL
);
GO

CREATE TABLE dbo.customers (
    customer_id INT NOT NULL PRIMARY KEY,
    customer_name NVARCHAR(100) NOT NULL,
    segment NVARCHAR(30) NOT NULL,
    industry NVARCHAR(80) NOT NULL,
    country NVARCHAR(80) NOT NULL,
    acquisition_date DATE NOT NULL,

    CONSTRAINT CK_customers_segment
        CHECK (
            segment IN (
                'SMB',
                'Mid-Market',
                'Enterprise'
            )
        ),

    CONSTRAINT FK_customers_acquisition_date
        FOREIGN KEY (acquisition_date)
        REFERENCES dbo.date_dimension([date])
);
GO

CREATE TABLE dbo.plans (
    plan_id INT NOT NULL PRIMARY KEY,
    plan_name NVARCHAR(50) NOT NULL UNIQUE,
    monthly_base_price DECIMAL(12,2) NOT NULL,

    CONSTRAINT CK_plans_price
        CHECK (monthly_base_price > 0)
);
GO

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO