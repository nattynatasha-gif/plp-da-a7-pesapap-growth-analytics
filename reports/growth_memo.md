# Growth Memo – PesaPap Onboarding Experiment

**To:** Head of Growth  
**From:** Growth Analytics  
**Date:** December 2026  
**Subject:** Roll-out recommendation for the simplified sign-up screen

---

## Result

We tested a simplified onboarding screen (Group B) against the existing flow (Group A) on 3,000 new users.

- Conversion rate A (control): **10.46%** (151 of 1,443)
- Conversion rate B (treatment): **13.81%** (215 of 1,557)
- Absolute lift: **+3.34 percentage points**
- Relative lift: **+32.0%** (95% CI +8.5% to +60.4%)
- Chi-square test: χ² = 7.82, p = **0.0052** → reject H₀ (no difference)
- 95% CI for the absolute difference: **+1.01 to +5.67 pp** (excludes zero)

Groups are balanced on acquisition channel, county and signup month (p = 0.58, 0.70, 0.95). Group sizes are slightly uneven (1,443 vs 1,557; p = 0.037), and B beats A in all 4 channels and 5 counties.

## Impact

At about 750 new users per month, the 3.34 pp lift means roughly **25 extra converted users per month** (95% CI about 8 to 43), or about 100 per 3,000 new users. If each extra converted user is worth the average active user's transaction value (KES 4,034), that is about **KES 100k of extra monthly transaction value** (range about KES 31k to 172k). This is transaction value, not PesaPap's fee income, and it is an assumption-based scenario. The cost of keeping the simplified screen is near zero.

## Recommendation

**Roll out the simplified onboarding screen (Group B) to 100% of new users, with a two-week guardrail.**

Track on a dashboard for two weeks after launch:

1. Daily conversion rate versus the pre-roll-out baseline
2. 7-day activation (first valid transaction) among newly converted users
3. Early revenue per converted user

If any metric degrades materially, reverse the change with a feature flag.

## Caveats

- The experiment measures only the binary conversion flag. Conversion is not linked to later transactions in the data, and active rate (91.0% vs 90.1%) and ARPU (KES 3,575 vs 3,724) did not differ significantly between groups.
- 31.14% of historical transactions (KES 5.02M, 1,749 users) are dated before the user's signup date. They were excluded from all revenue and activity analyses, and future instrumentation should enforce this at write time.
- The confidence interval is wide (+1.0 to +5.7 pp) and the observed lift is probably somewhat optimistic. The test is right at the 80% power threshold (about 1,496 users per group needed; group A has 1,443). Detecting a smaller 1.5 pp lift would need about 6,900 per group.
- Results come from a single synthetic cohort (seed 77). Real traffic may show different baseline conversion or different effects by channel or county.
