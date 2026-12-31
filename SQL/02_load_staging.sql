USE ClaimsAnalytics;
GO
DROP TABLE IF EXISTS stg.Claims, stg.Denials, stg.PayerRules, stg.Split;

CREATE TABLE stg.Claims (
    claim_id varchar(100), claim_submission_date varchar(100), claim_year varchar(100),
    claim_quarter varchar(100), payer_type varchar(100), provider_specialty varchar(100),
    place_of_service_code varchar(100), place_of_service_desc varchar(100),
    cpt_code varchar(100), modifier varchar(100), primary_icd10_dx varchar(100),
    primary_icd10_desc varchar(100), secondary_icd10_dx varchar(100),
    secondary_dx_count varchar(100), prior_auth_required varchar(100),
    prior_auth_obtained varchar(100), prior_auth_number varchar(100),
    documentation_completeness varchar(100), claim_amount_usd varchar(100),
    outcome varchar(100), denial_reason_code varchar(100), denial_category varchar(100),
    dataset_version varchar(100), synthetic_flag varchar(100), generation_date varchar(100));

CREATE TABLE stg.Denials (
    claim_id varchar(100), denial_category varchar(100), denial_reason_code varchar(100),
    denial_code_description varchar(100), appealable varchar(100),
    appeal_success_probability varchar(100), recovery_action varchar(100),
    estimated_recovery_usd varchar(100), dataset_version varchar(100));

CREATE TABLE stg.PayerRules (
    payer_type varchar(100), cpt_code varchar(100), requires_prior_auth varchar(100),
    auth_lead_time_days varchar(100), historical_denial_rate varchar(100),
    avg_payment_turnaround_days varchar(100), timely_filing_limit_days varchar(100),
    dataset_version varchar(100));

CREATE TABLE stg.Split (
    claim_id varchar(100), split varchar(100), dataset_version varchar(100));
GO

BULK INSERT stg.Claims FROM 'C:\ClaimsData\claims_main.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a');

BULK INSERT stg.Denials FROM 'C:\ClaimsData\denial_labels.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a');

BULK INSERT stg.PayerRules FROM 'C:\ClaimsData\payer_rules.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a');

BULK INSERT stg.Split FROM 'C:\ClaimsData\train_test_split.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a');
GO

SELECT 'Claims' AS table_name, COUNT(*) AS row_count FROM stg.Claims
UNION ALL SELECT 'Denials', COUNT(*) FROM stg.Denials
UNION ALL SELECT 'PayerRules', COUNT(*) FROM stg.PayerRules
UNION ALL SELECT 'Split', COUNT(*) FROM stg.Split;