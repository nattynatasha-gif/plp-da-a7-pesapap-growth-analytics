# PesaPap Growth Analytics

**Assignment 5 – Fintech Growth Analytics with SQL, KPIs and an Experiment**

Repository: `plp-da-a7-pesapap-growth-analytics`

## Project summary

PesaPap is a Kenyan digital-payments start-up. This project delivers a clear view of growth performance for the Head of Growth:

- Data-quality validation of the signup-date / transaction-date inconsistency
- Eight business questions answered in SQL (validation + a–h)
- A KPI scorecard with precise metric definitions
- RFM customer segmentation and a monthly cohort retention table
- A fully analysed A/B test of a simplified onboarding screen (Group B vs Group A)
- A one-page growth memo with a quantified recommendation

**Headline recommendation:** Roll out the simplified onboarding screen (Group B) to 100 % of new users. The experiment produced a statistically significant ~32 % relative lift in conversion (p ≪ 0.05); the 95 % confidence interval for the absolute difference excludes zero.

## Table descriptions

| Table | Primary key | Foreign keys | Description |
|-------|-------------|--------------|-------------|
| `users` | `user_id` | — | One row per registered user. Columns: `user_id`, `signup_date`, `county`, `acquisition_channel`. |
| `transactions` | `txn_id` | `user_id` → `users.user_id` | One row per payment. Columns: `txn_id`, `user_id`, `txn_date`, `product`, `amount`. |
| `experiment` | `user_id` | `user_id` → `users.user_id` | A/B assignment and conversion flag. Columns: `user_id`, `group` (A/B), `converted` (0/1). |

**Data-quality note.** Approximately 31 % of transactions have `txn_date` earlier than the user’s `signup_date`. All analytical queries exclude these rows with an explicit join filter (`txn_date >= signup_date`). The validation query quantifies the issue; the handling decision and justification are documented in the notebook.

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

The notebook builds `pesapap.db`, runs every SQL query via `pd.read_sql`, produces the KPI scorecard, RFM segments, cohort retention table and the full experiment analysis. All outputs are visible after a clean kernel restart and “Run All”.

## File inventory

| Path | Purpose |
|------|---------|
| `README.md` | This file |
| `generate_data.py` | PesaPap generator (seed 77), unchanged from the assignment |
| `sql/queries.sql` | Validation query + questions a–h (g & h use CTE + CASE WHEN + LAG) |
| `pesapap_analysis.ipynb` | End-to-end analysis notebook |
| `reports/growth_memo.md` | One-page memo (Result / Impact / Recommendation / Caveats) |
| `.gitignore` | Excludes `*.db` and the generated CSVs |
| `requirements.txt` | pandas, numpy, scipy |

## Headline recommendation (from the memo)

Roll out the simplified onboarding screen. Expected incremental conversions are material at current signup volume; monitor early retention and revenue per newly converted user for two weeks post-launch.
