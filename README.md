# PesaPap Growth Analytics & Onboarding Experiment

## Project Summary
This project analyzes growth performance, user segmentation, cohort retention, and an onboarding A/B experiment for **PesaPap**, a Kenyan digital-payments start-up. Using a reproducible synthetic dataset (`seed = 77`) loaded into SQLite (`pesapap.db`), the analysis delivers a KPI scorecard, SQL-driven business answers, RFM segmentation, cohort retention tracking, and a statistical evaluation of the simplified sign-up screen (Group B vs. Control A).

## Headline Recommendation
**Roll out the simplified sign-up screen (Group B) to 100% of new PesaPap users.**  
Group B increased onboarding conversion from **10.46%** (151 / 1,443) to **13.81%** (215 / 1,557) — an absolute lift of **+3.34 percentage points** (**+31.96% relative lift**, $\chi^2 = 7.8197$, $p = 0.0052$, 95% CI: **[1.01 pp, 5.67 pp]**).

## Table Descriptions & Keys

| Table | Rows | Primary Key | Foreign Key(s) | Description |
| :--- | :---: | :--- | :--- | :--- |
| `users` | 3,000 | `user_id` | — | Registered users with `signup_date` (2026-01-01 to 2026-04-30), `county` (Nairobi, Mombasa, Kisumu, Nakuru, Eldoret), and `acquisition_channel` (Referral, Social, Agent, Search). |
| `transactions` | 12,000 | `txn_id` | `user_id` → `users(user_id)` | Payment transactions with `txn_date` (2026-01-15 to 2026-06-13), `product` (Airtime, Bill Pay, Send Money, Merchant Pay), and `amount` (KES). |
| `experiment` | 3,000 | `user_id` | `user_id` → `users(user_id)` | Onboarding A/B test assignment (`group`: A = Control, B = Simplified Sign-Up) and binary `converted` outcome (`0` or `1`). |

## Repository Structure
- [generate_data.py](file:///d:/plp-da-a7-pesapap-growth-analytics/generate_data.py) — Synthetic data generator (`seed = 77`) creating `users.csv`, `transactions.csv`, and `experiment.csv`.
- [sql/queries.sql](file:///d:/plp-da-a7-pesapap-growth-analytics/sql/queries.sql) — Validation query plus business queries `a`–`h` (with CTE, `CASE WHEN`, and `LAG` in `g` and `h`).
- [pesapap_analysis.ipynb](file:///d:/plp-da-a7-pesapap-growth-analytics/pesapap_analysis.ipynb) — Builds `pesapap.db`, runs all SQL queries via `pd.read_sql`, and computes the KPI scorecard, RFM segments, cohort retention, and A/B test statistics.
- [reports/growth_memo.md](file:///d:/plp-da-a7-pesapap-growth-analytics/reports/growth_memo.md) — One-page executive memo for the Head of Growth.
- [requirements.txt](file:///d:/plp-da-a7-pesapap-growth-analytics/requirements.txt) — Python dependencies (`pandas`, `numpy`, `scipy`).
- [.gitignore](file:///d:/plp-da-a7-pesapap-growth-analytics/.gitignore) — Excludes `*.db` and generated CSV files.

## How to Run
1. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
2. Generate the datasets (`users.csv`, `transactions.csv`, `experiment.csv`):
   ```bash
   python generate_data.py
   ```
3. Open and run all cells in `pesapap_analysis.ipynb` to build `pesapap.db`, execute `sql/queries.sql`, and reproduce all tables and statistical tests.
