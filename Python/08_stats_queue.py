from math import ceil
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

BASE = Path(__file__).resolve().parents[1]
RAW, OUT = BASE / "RAW Data Sets", BASE / "OUTPUTS"
c = pd.read_csv(RAW / "claims_main.csv", dtype={"cpt_code": str})
d = pd.read_csv(RAW / "denial_labels.csv")
c["is_denied"] = (c["outcome"] == "denied").astype(int)

# 1. Correlation
corr = c[["claim_amount_usd", "documentation_completeness",
          "secondary_dx_count", "is_denied"]].corr()
print(corr["is_denied"].round(3))
fig, ax = plt.subplots(figsize=(8, 6))
sns.heatmap(corr, annot=True, fmt=".2f", cmap="vlag", vmin=-1, vmax=1, ax=ax)
fig.tight_layout()
fig.savefig(OUT / "correlation.png", dpi=150)

# 2. Claim amount distribution
print(c["claim_amount_usd"].describe().round(2))
fig, ax = plt.subplots(figsize=(8, 4))
sns.histplot(c["claim_amount_usd"], bins=50, log_scale=True, ax=ax)
ax.set(title="Claim amount, log scale (synthetic data)", xlabel="USD")
fig.tight_layout()
fig.savefig(OUT / "amounts.png", dpi=150)

# 3. Appeal queue
cols = ["claim_id", "payer_type", "cpt_code", "claim_amount_usd"]
queue = (d[d["appealable"]]
         .merge(c[cols], on="claim_id", validate="one_to_one")
         .sort_values(["estimated_recovery_usd", "claim_id"],
                      ascending=[False, True]))
queue.insert(0, "rank", range(1, len(queue) + 1))
top = queue.head(ceil(len(queue) * 0.10))
share = top["estimated_recovery_usd"].sum() / queue["estimated_recovery_usd"].sum()
print("Queue:", len(queue), "| Top 10%:", len(top), "| Share %:", round(share * 100, 1))
queue.to_csv(BASE / "Processed data" / "appeal_queue.csv", index=False)