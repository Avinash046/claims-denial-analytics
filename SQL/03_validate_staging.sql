USE ClaimsAnalytics;
GO

SELECT 'Claims rows' AS check_name, COUNT(*) AS result, 120000 AS expected FROM stg.Claims
UNION ALL SELECT 'Denial rows', COUNT(*), 33664 FROM stg.Denials
UNION ALL SELECT 'Payer rule rows', COUNT(*), 294 FROM stg.PayerRules
UNION ALL SELECT 'Split rows', COUNT(*), 120000 FROM stg.Split
UNION ALL SELECT 'Duplicate claim IDs', COUNT(*) - COUNT(DISTINCT claim_id), 0 FROM stg.Claims
UNION ALL SELECT 'Bad dates', COUNT(*), 0 FROM stg.Claims
    WHERE TRY_CONVERT(date, claim_submission_date, 23) IS NULL
UNION ALL SELECT 'Bad amounts', COUNT(*), 0 FROM stg.Claims
    WHERE TRY_CONVERT(decimal(12,2), claim_amount_usd) IS NULL
UNION ALL SELECT 'Bad scores', COUNT(*), 0 FROM stg.Claims
    WHERE ISNULL(TRY_CONVERT(decimal(4,2), documentation_completeness), -1) NOT BETWEEN 0 AND 1
UNION ALL SELECT 'Denied claims without detail', COUNT(*), 0 FROM stg.Claims c
    WHERE c.outcome = 'denied'
      AND NOT EXISTS (SELECT 1 FROM stg.Denials d WHERE d.claim_id = c.claim_id)
UNION ALL SELECT 'Claims without payer rule', COUNT(*), 0 FROM stg.Claims c
    WHERE NOT EXISTS (SELECT 1 FROM stg.PayerRules r
                      WHERE r.payer_type = c.payer_type AND r.cpt_code = c.cpt_code)
UNION ALL SELECT 'Auth conflicts', COUNT(*), 3340 FROM stg.Claims
    WHERE prior_auth_required = 'False' AND prior_auth_obtained = 'False';