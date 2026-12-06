# PesaPap Growth Analytics

**Assignment 5 – Fintech Growth Analytics with SQL, KPIs and an Experiment**

Repository: `plp-da-a7-pesapap-growth-analytics`

## Project summary

PesaPap is a Kenyan digital-payments start-up. This project gives the Head of Growth a clear view of performance:

- Data-quality validation of the signup-date / transaction-date inconsistency
- Eight business questions answered in SQL (validation query + questions a–h)
- A KPI scorecard with a metric dictionary (name, definition, calculation)
- RFM customer segmentation and a monthly cohort retention table (incomplete cells flagged)
- A fully analysed A/B test of a simplified onboarding screen (Group B vs Group A)
- A one-page growth memo with a quantified recommendation

**Headline recommendation:** Roll out the simplified onboarding screen (Group B) to 100% of new users, with a two-week guardrail. The experiment produced a statistically significant +32% relative lift in conversion (10.46% → 13.81%, χ² = 7.82, p = 0.0052). The 95% confidence interval for the absolute difference (+1.01 to +5.67 pp) excludes zero.

## Table descriptions

| Table | Primary key | Foreign keys | Description |
|-------|-------------|--------------|-------------|
| `users` | `user_id` | — | One row per registered user (3,000). Columns: `user_id`, `signup_date`, `county`, `acquisition_channel`. |
| `transactions` | `txn_id` | `user_id` → `users.user_id` | One row per payment (12,000). Columns: `txn_id`, `user_id`, `txn_date`, `product`, `amount`. |
| `experiment` | `user_id` | `user_id` → `users.user_id` | A/B assignment and conversion flag, one row per user (3,000). Columns: `user_id`, `group` (A/B), `converted` (0/1). |

**Data-quality note.** 31.14% of transactions (3,737 of 12,000, worth KES 5.02M and affecting 1,749 users) have a `txn_date` earlier than the user's `signup_date`. All analytical queries exclude these rows with an explicit join filter (`txn_date >= signup_date`). The rows are not deleted from the database, and all users stay in the denominators. The validation query quantifies the issue; the handling decision and justification are documented in the notebook.

## How to run

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/plp-da-a7-pesapap-growth-analytics.git
cd plp-da-a7-pesapap-growth-analytics

# 2. Create a virtual environment (recommended)
python -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Generate the CSVs (seed 77 – required)
python generate_data.py

# 5. Open and run the notebook top-to-bottom
jupyter notebook pesapap_analysis.ipynb
# or
jupyter nbconvert --to notebook --execute pesapap_analysis.ipynb --inplace
```

The notebook builds `pesapap.db` from the CSVs, runs every SQL query from `sql/queries.sql` via `pd.read_sql`, and produces the KPI scorecard, RFM segments, cohort retention table and the full experiment analysis. All outputs are visible after a clean kernel restart and "Run All".

## Key results

| Area | Result |
|------|--------|
| Users / active users | 3,000 users; 2,716 active (90.5%) |
| Valid transactions / value | 8,263 transactions worth KES 10.96M; ARPU KES 3,652 |
| Top product | Send Money (34.9% of value), then Airtime (29.6%) |
| Month-1 retention | About 54% of a signup cohort is active the month after signup |
| Experiment | A = 10.46%, B = 13.81%; +3.34 pp absolute, +32.0% relative lift |
| Significance | χ² = 7.82, p = 0.0052; 95% CI for difference +1.01 to +5.67 pp |

## File inventory

| Path | Purpose |
|------|---------|
| `README.md` | This file |
| `generate_data.py` | PesaPap generator (seed 77), unchanged from the assignment |
| `sql/queries.sql` | Validation query + questions a–h (g and h use CTE + CASE WHEN + LAG) |
| `pesapap_analysis.ipynb` | End-to-end analysis notebook (outputs included) |
| `reports/growth_memo.md` | One-page memo (Result / Impact / Recommendation / Caveats) |
| `.gitignore` | Excludes `*.db` and the generated CSVs |
| `requirements.txt` | pandas, numpy, scipy |

## Headline recommendation (from the memo)

Roll out the simplified onboarding screen. At about 750 signups per month the lift means roughly 25 extra converted users per month (95% CI about 8 to 43). Monitor conversion, first-transaction activation and early revenue per converted user for two weeks after launch. Caveats: group sizes are slightly uneven (p = 0.037), the confidence interval is wide, and conversion is not linked to later transactions in the data.
