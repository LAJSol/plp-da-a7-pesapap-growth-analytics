# Memo: Roll out the simplified sign-up screen?

**To:** Head of Growth, PesaPap  **Re:** Onboarding experiment (3,000 users, Jan–Apr 2026 signups)

## Result
Group B (simplified screen) converted at **13.8%** (215 of 1,557 users) against **10.5%** (151 of 1,443) for group A: **+3.3 percentage points, a 32% relative lift**. A chi-square test gives p = 0.005, so the difference is very unlikely to be chance. The 95% confidence interval for the gain is **+1.0 to +5.7 points**. Groups were similar by county, channel and signup month.

## Impact
Assumptions (not in the data, please correct): about **750 new sign-ups a month** (3,000 over four months) and each extra converted user moves the average of **KES 4,034** of GMV that activated users have moved so far.

| Scenario | Extra converted users / month | Extra converted users / year | Extra GMV / year |
|---|---|---|---|
| Low (CI bottom, +1.0 pp) | ~8 | ~90 | ~KES 0.4M |
| **Central (+3.3 pp)** | **~25** | **~300** | **~KES 1.2M** |
| High (CI top, +5.7 pp) | ~43 | ~510 | ~KES 2.1M |

This is GMV (money moved), not revenue; multiply by PesaPap's fee rate for income. Even the low case is positive, and the change is a screen simplification with little running cost.

## Recommendation
**Roll out the new screen**, in stages (e.g. 50% then 100% of new sign-ups over two to four weeks), keeping a 10% holdout on the old screen to confirm the lift holds. Track conversion and 30-day activation weekly; stop if the lift falls below about +1 point.

## Caveats
- **Wide interval:** the true gain could be about 1 point or about 6. One test often overstates a winner slightly.
- **Size of groups:** the split was 1,443 vs 1,557 (p = 0.039), a minor imbalance; the groups matched on everything else we can see.
- **"Converted" is not defined** in the data, and we only have one outcome. We cannot say whether B users stay active longer or just sign up faster.
- **Data quality:** 31% of transactions (3,737, from 1,749 users) are dated before the user's signup date. I excluded them from the activity KPIs and cohort tables and have not deleted them; the source should be fixed. The experiment table has no dates, so this result is unaffected.
- **Impact figures are estimates** built on the assumptions above, not forecasts. Activity data runs only to 13 June 2026, so June figures are partial.
