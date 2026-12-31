SELECT @@VERSION
GO

IF DB_ID('ClaimsAnalytics') IS NULL
    CREATE DATABASE ClaimsAnalytics
GO

USE ClaimsAnalytics
GO

IF SCHEMA_ID('stg') IS NULL EXEC('CREATE SCHEMA stg')
IF SCHEMA_ID('rpt') IS NULL EXEC('CREATE SCHEMA rpt')
GO

SELECT name FROM sys.schemas WHERE name IN ('stg', 'rpt')