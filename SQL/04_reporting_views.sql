USE ClaimsAnalytics;
GO
CREATE OR ALTER VIEW rpt.FactClaim AS
SELECT c.claim_id,
  TRY_CONVERT(date, c.claim_submission_date, 23) AS claim_submission_date,
  c.payer_type, c.provider_specialty,
  c.place_of_service_code, c.place_of_service_desc, c.cpt_code,
  CONCAT(c.payer_type, '|', c.cpt_code) AS payer_cpt_key,
  COALESCE(NULLIF(c.modifier, ''), 'none') AS modifier,
  c.primary_icd10_dx, c.primary_icd10_desc, c.secondary_icd10_dx,
  TRY_CONVERT(int, c.secondary_dx_count) AS secondary_dx_count,
  TRY_CONVERT(bit, c.prior_auth_required) AS prior_auth_required,
  TRY_CONVERT(bit, NULLIF(c.prior_auth_obtained, '')) AS prior_auth_obtained,
  c.prior_auth_number,
  CASE
    WHEN c.prior_auth_required = 'True' AND c.prior_auth_obtained = 'True' THEN 'Required, obtained'
    WHEN c.prior_auth_required = 'True' AND c.prior_auth_obtained = 'False' THEN 'Required, not obtained'
    WHEN c.prior_auth_required = 'False' AND c.prior_auth_obtained = 'False' THEN 'Conflict'
    ELSE 'Not required' END AS auth_status,
  TRY_CONVERT(decimal(4,2), c.documentation_completeness) AS documentation_completeness,
  TRY_CONVERT(decimal(12,2), c.claim_amount_usd) AS claim_amount_usd,
  c.outcome,
  CASE WHEN c.outcome = 'denied' THEN 1 ELSE 0 END AS is_denied,
  COALESCE(d.denial_category, 'Not denied') AS denial_category,
  COALESCE(d.denial_reason_code, 'Not denied') AS denial_reason_code,
  COALESCE(d.denial_code_description, 'Not denied') AS denial_code_description,
  TRY_CONVERT(bit, d.appealable) AS appealable,
  d.recovery_action,
  TRY_CONVERT(decimal(5,2), d.appeal_success_probability) AS appeal_success_probability,
  TRY_CONVERT(decimal(12,2), d.estimated_recovery_usd) AS estimated_recovery_usd
FROM stg.Claims c
LEFT JOIN stg.Denials d ON d.claim_id = c.claim_id;
GO
CREATE OR ALTER VIEW rpt.DimPayerRule AS
SELECT CONCAT(payer_type, '|', cpt_code) AS payer_cpt_key, payer_type, cpt_code,
  TRY_CONVERT(bit, requires_prior_auth) AS requires_prior_auth,
  TRY_CONVERT(int, auth_lead_time_days) AS auth_lead_time_days,
  TRY_CONVERT(decimal(9,6), historical_denial_rate) AS historical_denial_rate,
  TRY_CONVERT(decimal(9,2), avg_payment_turnaround_days) AS avg_payment_turnaround_days,
  TRY_CONVERT(int, timely_filing_limit_days) AS timely_filing_limit_days
FROM stg.PayerRules;
GO
SELECT COUNT(*) AS claims, SUM(is_denied) AS denied,
  SUM(claim_amount_usd) AS total_billed,
  SUM(CASE WHEN is_denied = 1 THEN claim_amount_usd END) AS denied_billed,
  SUM(estimated_recovery_usd) AS expected_recovery,
  SUM(CASE WHEN auth_status = 'Required, not obtained' THEN 1 ELSE 0 END) AS auth_gap
FROM rpt.FactClaim;