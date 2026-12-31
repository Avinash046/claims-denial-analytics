from pathlib import Path
import pandas as pd

RAW = Path(__file__).resolve().parents[1] / "RAW Data Sets"
claims = pd.read_csv(RAW / "claims_main.csv", dtype=str, encoding="utf-8-sig",
                     keep_default_na=False, na_values=[""])

print("Duplicate claim IDs:", claims["claim_id"].duplicated().sum())

blanks = claims.isna().sum()
print(blanks[blanks > 0])

print(claims["outcome"].value_counts())