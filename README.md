# Healthcare Claims Denial Analytics

An end-to-end analysis of claim denials using SQL Server, Python, Excel and Power BI.

> **The data is synthetic.** Results do not describe real healthcare performance.

## Business problem

Which denials could be prevented, which denied claims should be appealed first, and what should be checked before a claim is submitted?

## Key results

| Measure | Value |
|---|---|
| Claims (Jan 2021 to Jun 2024) | 120,000 |
| Denial rate (all / excluding pending) | 28.05% / 30.19% |
| Denied billed charges | USD 74.13 million |
| Expected recovery (modelled, not collected) | USD 32.51 million |
| Share of expected recovery in top 10% of appealable claims | 56.2% |

## Findings

- Medical necessity, coding error and missing authorisation hold 68.5% of denied billed charges.
- Claims missing a required authorisation were denied 70.9% of the time, against 21.2% when obtained.
- Denial rates were 96.1% for documentation scores below 0.55. This is an association, not proof of cause.
- Payer denial rates are similar (27.69% to 28.51%).
- 3,340 records have conflicting authorisation fields. They are flagged, not corrected.

## Dashboard

![Executive Overview](OUTPUTS/01_overview.png)
![Claims Performance](OUTPUTS/02_claims.png)
![Denial Prevention](OUTPUTS/03_prevention.png)
![Payer Performance](OUTPUTS/04_payers.png)
![Financial and Recovery](OUTPUTS/05_recovery.png)
![Claim Detail](OUTPUTS/06_detail.png)

## Workflow

CSV files → SQL Server (staging and reporting views) → Power BI (star schema, DAX, six pages).
Python handles profiling, analysis and charts. Excel independently checks the KPIs.

## Repository structure

| Folder | Contents |
|---|---|
| `RAW Data Sets` | Source CSV files |
| `SQL` | Scripts `01` to `05`, run in order |
| `Python` | Scripts `01` to `08` |
| `Processed data` | Appeal queue |
| `EXCEL` | `Claims_Validation.xlsx` |
| `POWER BI` | `Claims_Denial.pbix` |
| `OUTPUTS` | Charts and dashboard screenshots |

## How to run

1. Create a virtual environment and run `pip install pandas numpy matplotlib seaborn`.
2. Copy the CSV files to `C:\ClaimsData`, with the payer file named `payer_rules.csv`.
3. Run the SQL scripts in SSMS (SQL Server 2017 or later).
4. Run the Python scripts from the project folder.
5. Open the Power BI file and change the server name to your own.

## Limitations

No service dates, payment amounts or appeal results are available. No predictive model was built.
