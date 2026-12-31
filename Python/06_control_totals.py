from pathlib import Path
import pandas as pd

RAW = Path(__file__).resolve().parents[1] / "RAW Data Sets"
claims = pd.read_csv(RAW / "claims_main.csv", encoding="utf-8-sig")
denials = pd.read_csv(RAW / "denial_labels.csv", encoding="utf-8-sig")

denied = claims[claims["outcome"] == "denied"]
appeal_ids = denials.loc[denials["appealable"], "claim_id"]
appeal = denied[denied["claim_id"].isin(appeal_ids)]

print("Total billed:", round(claims["claim_amount_usd"].sum(), 2))
print("Denied billed:", round(denied["claim_amount_usd"].sum(), 2))
print("Expected recovery:", round(denials["estimated_recovery_usd"].sum(), 2))
print("Appealable claims:", len(appeal))
print("Appealable billed:", round(appeal["claim_amount_usd"].sum(), 2))
print("Denial rate %:", round(len(denied) / len(claims) * 100, 2))
print("Rate excluding pending %:",
      round(len(denied) / (claims["outcome"] != "pending").sum() * 100, 2))