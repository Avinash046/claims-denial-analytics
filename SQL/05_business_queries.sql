USE ClaimsAnalytics;
GO
-- 1. Which denial categories matter most?
SELECT denial_category, COUNT(*) AS claims,
  SUM(claim_amount_usd) AS denied_billed,
  SUM(estimated_recovery_usd) AS expected_recovery,
  CAST(100.0 * SUM(SUM(claim_amount_usd)) OVER (ORDER BY SUM(claim_amount_usd) DESC)
       / SUM(SUM(claim_amount_usd)) OVER () AS decimal(5,1)) AS cumulative_pct
FROM rpt.FactClaim
WHERE is_denied = 1
GROUP BY denial_category
ORDER BY denied_billed DESC;

-- 2. How does authorisation status relate to denial?
SELECT auth_status, COUNT(*) AS claims,
  CAST(100.0 * AVG(1.0 * is_denied) AS decimal(5,1)) AS denial_rate_pct
FROM rpt.FactClaim
GROUP BY auth_status;

-- 3. How does documentation relate to denial?
SELECT b.doc_band, COUNT(*) AS claims,
  CAST(100.0 * AVG(1.0 * f.is_denied) AS decimal(5,1)) AS denial_rate_pct
FROM rpt.FactClaim f
CROSS APPLY (SELECT CASE
    WHEN f.documentation_completeness < 0.55 THEN '1: Below 0.55'
    WHEN f.documentation_completeness < 0.75 THEN '2: 0.55 to 0.74'
    ELSE '3: 0.75 and above' END AS doc_band) b
GROUP BY b.doc_band
ORDER BY b.doc_band;

-- 4. How much recovery sits in the top 10% of appealable claims?
WITH top_claims AS (
  SELECT TOP (10) PERCENT estimated_recovery_usd
  FROM rpt.FactClaim
  WHERE appealable = 1
  ORDER BY estimated_recovery_usd DESC)
SELECT COUNT(*) AS claims,
  CAST(100.0 * SUM(estimated_recovery_usd) /
    (SELECT SUM(estimated_recovery_usd) FROM rpt.FactClaim WHERE appealable = 1)
    AS decimal(5,1)) AS share_pct
FROM top_claims;