from pathlib import Path
import pandas as pd

RAW = Path(__file__).resolve().parents[1] / "RAW Data Sets"
opts = dict(dtype=str, encoding="utf-8-sig", keep_default_na=False)
claims = pd.read_csv(RAW / "claims_main.csv", **opts)
denials = pd.read_csv(RAW / "denial_labels.csv", **opts)
rules = pd.read_csv(RAW / "payer_rules.csv", **opts)

denied_ids = set(claims.loc[claims["outcome"] == "denied", "claim_id"])
print("Duplicate denial IDs:", denials["claim_id"].duplicated().sum())
print("Denied IDs not matching:", len(denied_ids ^ set(denials["claim_id"])))
print("Duplicate rules:", rules.duplicated(["payer_type", "cpt_code"]).sum())

merged = claims.merge(rules, on=["payer_type", "cpt_code"], how="left",
                      validate="many_to_one", indicator=True)
print("Rows after merge:", len(merged))
print("Claims without a rule:", (merged["_merge"] == "left_only").sum())
print("Auth rule mismatches:",
      (merged["prior_auth_required"] != merged["requires_prior_auth"]).sum())

pair = claims.merge(denials, on="claim_id", suffixes=("_claim", "_label"),
                    validate="one_to_one")
for col in ["denial_category", "denial_reason_code"]:
    print(col, "mismatches:", (pair[col + "_claim"] != pair[col + "_label"]).sum())