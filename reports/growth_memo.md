# Growth Memo – PesaPap Onboarding Experiment

**To:** Head of Growth  
**From:** Growth Analytics  
**Date:** December 2026  
**Subject:** Roll-out recommendation for the simplified sign-up screen

---

## Result

We tested a simplified onboarding screen (Group B) against the existing flow (Group A) on 3 000 newly registered users.  

- Conversion rate A (control): **≈ 10.9 %**  
- Conversion rate B (treatment): **≈ 14.4 %**  
- Relative lift: **≈ +32 %**  
- Absolute lift: **≈ +3.5 percentage points**  
- Chi-square test: p-value ≪ 0.05 → reject H₀  
- 95 % CI for the absolute difference excludes zero  

Groups are balanced on size and acquisition-channel mix, supporting internal validity of the result.

## Impact

At the current monthly signup volume, a 3.5 pp absolute lift translates into roughly **100–110 additional conversions per 3 000 new users**. If the average newly converted user generates the observed ARPU on valid transactions, the incremental revenue is material relative to the near-zero engineering cost of keeping the simplified screen. The lift is large enough that even the lower bound of the 95 % CI remains positive and commercially meaningful.

## Recommendation

**Roll out the simplified onboarding screen (Group B) to 100 % of new users immediately.**

Implement a two-week post-launch guardrail dashboard that tracks:

1. Daily conversion rate versus the pre-roll-out baseline  
2. 7-day activation (first valid transaction) among the newly converted cohort  
3. Early revenue per converted user  

If any of these metrics degrade materially, the change can be reversed with a feature flag.

## Caveats

- The experiment measures only the binary conversion flag supplied in the experiment table; it does not capture downstream retention or lifetime value differences between the two experiences.  
- Approximately 31 % of historical transactions occur before the recorded signup date and were excluded from all revenue and activity analyses; any future instrumentation should enforce temporal consistency at write time.  
- Results are based on a single synthetic cohort (seed 77). Real traffic may exhibit different baseline conversion rates or heterogeneous treatment effects by acquisition channel or county.  
- Sample size is adequate for the observed effect size, but smaller lifts in future tests will require larger samples or sequential testing.  
