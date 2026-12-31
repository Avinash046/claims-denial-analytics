from pathlib import Path
import pandas as pd

RAW = Path(__file__).resolve().parents[1] / "RAW Data Sets"
c = pd.read_csv(RAW / "claims_main.csv", dtype=str, encoding="utf-8-sig",
                keep_default_na=False)

checks = {
    "Category blank rule broken":
        (c["denial_category"] == "") != (c["outcome"] != "denied"),
    "Auth required but status blank":
        (c["prior_auth_required"] == "True") & (c["prior_auth_obtained"] == ""),
    "Auth number rule broken":
        (c["prior_auth_number"] != "") != (c["prior_auth_obtained"] == "True"),
    "Secondary diagnosis rule broken":
        (c["secondary_icd10_dx"] == "") != (c["secondary_dx_count"] == "0"),
    "Auth conflict":
        (c["prior_auth_required"] == "False") & (c["prior_auth_obtained"] == "False"),
}

for name, rows in checks.items():
    print(name, rows.sum())