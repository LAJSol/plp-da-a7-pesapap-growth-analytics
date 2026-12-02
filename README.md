# PesaPap Growth Analytics

A growth analysis for PesaPap, a Kenyan digital-payments start-up: SQL answers to business questions, a KPI scorecard with a metric dictionary, RFM segments, cohort retention, and an analysis of an onboarding A/B experiment (group B saw a simplified sign-up screen).

## Headline recommendation
**Roll out the simplified sign-up screen, in stages with a small holdout.** Group B converted at 13.8% vs 10.5% for group A (+3.3 pp, +32% relative lift; chi-square p = 0.005; 95% CI +1.0 to +5.7 pp). At roughly 750 sign-ups a month that is about 25 extra converted users a month (about KES 1.2M extra GMV a year under stated assumptions). See `reports/growth_memo.md`.

**Data-quality finding:** 3,737 of 12,000 transactions (31.1%, 1,749 users) are dated before the user's signup date. They are kept in the raw table, excluded from analysis through a `valid_txn` view, and justified in the notebook.

## Tables (SQLite database `pesapap.db`)
| Table | Rows | Primary key | Foreign key | Columns |
|---|---|---|---|---|
| `users` | 3,000 | `user_id` | none | `user_id`, `signup_date` (text, YYYY-MM-DD), `county`, `acquisition_channel` |
| `transactions` | 12,000 | `txn_id` | `user_id` → `users.user_id` | `txn_id`, `user_id`, `txn_date` (text), `product`, `amount` (KES) |
| `experiment` | 3,000 | `user_id` | `user_id` → `users.user_id` | `user_id`, `group` (A/B), `converted` (0/1) |

Relationships: one user has many transactions (`users` 1 → N `transactions`) and one experiment row (`users` 1 → 1 `experiment`). The notebook creates the tables with explicit `CREATE TABLE` so these keys are declared. The view `valid_txn` holds transactions on or after signup.

## How to run
1. `pip install -r requirements.txt` (plus Jupyter to open the notebook)
2. `python generate_data.py` creates `users.csv`, `transactions.csv`, `experiment.csv` (seed 77). **Run this first.**
3. Open `pesapap_analysis.ipynb` and **Restart kernel and Run All**. It builds `pesapap.db`, runs every query in `sql/queries.sql` via `pd.read_sql`, and produces the KPIs, RFM, cohorts and experiment analysis.

## Repository contents
| Path | What it is |
|---|---|
| `generate_data.py` | The PesaPap data generator, unchanged |
| `sql/queries.sql` | Validation query and questions a–h, each with its business question above it (g and h use CTE + `CASE WHEN` + `LAG`) |
| `pesapap_analysis.ipynb` | Full analysis |
| `reports/growth_memo.md` | One-page memo: Result, Impact, Recommendation, Caveats |
| `.gitignore`, `requirements.txt` | Excludes `*.db` and `*.csv`; lists pandas, numpy, scipy, seaborn, matplotlib |

## Notes
- GMV means money moved by users, not PesaPap revenue (no fee data).
- Data runs 15 Jan to 13 Jun 2026, so January and June are partial months and are flagged in the cohort table and in query g.
