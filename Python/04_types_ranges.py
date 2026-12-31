from pathlib import Path
import pandas as pd

RAW = Path(__file__).resolve().parents[1] / "RAW Data Sets"
c = pd.read_csv(RAW / "claims_main.csv", dtype=str, encoding="utf-8-sig")

dates = pd.to_datetime(c["claim_submission_date"], format="%Y-%m-%d", errors="coerce")
amount = pd.to_numeric(c["claim_amount_usd"], errors="coerce")
score = pd.to_numeric(c["documentation_completeness"], errors="coerce")
dx = pd.to_numeric(c["secondary_dx_count"], errors="coerce")

for name, col in [("date", dates), ("amount", amount), ("score", score), ("dx count", dx)]:
    print(name, "| invalid:", col.isna().sum(), "| min:", col.min(), "| max:", col.max())

print("Year mismatches:", (pd.to_numeric(c["claim_year"]) != dates.dt.year).sum())
print("Quarter mismatches:", (c["claim_quarter"] != "Q" + dates.dt.quarter.astype(str)).sum())

q1, q3 = amount.quantile([0.25, 0.75])
upper = q3 + 1.5 * (q3 - q1)
print("Upper limit:", round(upper, 2), "| High-value claims:", (amount > upper).sum())