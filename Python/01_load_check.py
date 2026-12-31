from pathlib import Path
import pandas as pd

RAW = Path(__file__).resolve().parents[1] / "RAW Data Sets"
files = ["claims_main.csv", "denial_labels.csv", "payer_rules.csv",
         "train_test_split.csv", "data_dictionary.csv"]

for name in files:
    df = pd.read_csv(RAW / name, dtype=str, encoding="utf-8-sig")
    print(name, df.shape)