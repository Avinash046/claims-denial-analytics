from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

BASE = Path(__file__).resolve().parents[1]
OUT = BASE / "OUTPUTS"
c = pd.read_csv(BASE / "RAW Data Sets" / "claims_main.csv",
                parse_dates=["claim_submission_date"])
c["is_denied"] = (c["outcome"] == "denied").astype(int)

# 1. Pareto: which categories hold the most denied value?
cat = (c[c["is_denied"] == 1].groupby("denial_category")["claim_amount_usd"]
       .sum().sort_values(ascending=False))
fig, ax = plt.subplots(figsize=(10, 5))
ax.bar(cat.index, cat / 1e6)
ax.set(title="Denied billed amount (synthetic data)", ylabel="USD million")
ax.tick_params(axis="x", rotation=30)
ax2 = ax.twinx()
ax2.plot(cat.index, cat.cumsum() / cat.sum() * 100, color="darkorange", marker="o")
ax2.set(ylim=(0, 105), ylabel="Cumulative %")
fig.tight_layout()
fig.savefig(OUT / "pareto.png", dpi=150)

# 2. Denial rate by documentation score
c["doc_band"] = pd.cut(c["documentation_completeness"], [0, 0.55, 0.75, 1.01],
                       right=False, labels=["Below 0.55", "0.55 to 0.74", "0.75+"])
doc = c.groupby("doc_band", observed=False)["is_denied"].mean() * 100
fig, ax = plt.subplots(figsize=(7, 4))
ax.bar(doc.index.astype(str), doc)
ax.set(title="Denial rate by documentation score (synthetic data)", ylabel="%")
ax.bar_label(ax.containers[0], fmt="%.1f%%")
fig.tight_layout()
fig.savefig(OUT / "documentation.png", dpi=150)

# 3. Monthly denial rate
monthly = c.set_index("claim_submission_date").resample("MS")["is_denied"].mean() * 100
fig, ax = plt.subplots(figsize=(10, 4))
ax.plot(monthly.index, monthly)
ax.set(title="Monthly denial rate (synthetic data)", ylabel="%", ylim=(0, 40))
fig.tight_layout()
fig.savefig(OUT / "monthly_trend.png", dpi=150)

print(doc.round(1))
print("Months:", len(monthly), "| min:", round(monthly.min(), 1),
      "| max:", round(monthly.max(), 1))