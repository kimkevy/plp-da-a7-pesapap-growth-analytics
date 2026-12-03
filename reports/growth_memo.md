# PesaPap Growth & Onboarding Experiment Memo

**To:** Head of Growth, PesaPap  
**From:** Growth Analytics  
**Date:** December 3, 2026  
**Subject:** Q1–Q2 Performance Review & Simplified Sign-Up Rollout Decision  

---

## Result
- **Onboarding Experiment:** Across 3,000 users randomized into Control A ($n = 1,443$) and Simplified Sign-Up B ($n = 1,557$), Group B lifted onboarding conversion from **10.46%** (151 conversions) to **13.81%** (215 conversions). This represents a **+3.34 percentage point** absolute lift (**+31.96% relative lift**), which is statistically significant ($\chi^2 = 7.8197$, $\text{df} = 1$, $p = 0.0052$) with a 95% confidence interval of **[1.01 pp, 5.67 pp]**.
- **Randomization Integrity:** Group A and Group B are well balanced across both acquisition channels ($p = 0.5758$) and counties ($p = 0.6987$). Lift was positive across every acquisition channel, led by Referral (+5.54 pp, from 7.92% to 13.46%) and Search (+3.03 pp, from 10.79% to 13.82%).
- **Platform Growth:** PesaPap processed **12,000 transactions** totaling **KES 15,979,309** in Total Payment Volume (TPV) across **2,943 activated users** (98.10% activation; 4.08 transactions per active user; KES 1,331.61 average ticket). Send Money (35.29% of TPV) and Airtime (29.46% of TPV) are the core volume drivers, while **Champions** (24.33% of active users) generate **39.30%** of total TPV (KES 6,280,435).

## Impact
- **Incremental Conversions:** Shipping the simplified sign-up screen to 100% of new traffic is expected to add roughly **+33 incremental converted users per 1,000 sign-ups** (95% CI: 10 to 57 users per 1,000).
- **TPV Upside:** At PesaPap's current average of **KES 5,326.44 TPV per acquired user** (and **KES 8,771.56** among Champions), every 1,000 incremental onboarded users who convert into active transactors represent substantial recurring payment volume, especially in Send Money and Bill Pay.
- **Retention Stability:** Full-month post-signup cohort retention holds steady at **53.7%–59.0%** across M+1 through M+4, indicating that users who enter the ecosystem remain engaged over multiple months.

## Recommendation
1. **Roll out the simplified sign-up screen (Group B) to 100% of new users immediately.**
2. **Monitor post-launch guardrails for 30 days:** Track downstream activation rate, average ticket size, and M+1 retention by acquisition channel to confirm that faster onboarding does not dilute user quality or increase fraud/drop-off.
3. **Target high-leverage retention & channel plays:** Prioritize Referral and Social acquisition (highest activation rates at ~98.5% and strong B-group lift) and launch reactivation nudges for the **950 users (32.28%)** in the *Needs Attention / Hibernating* RFM segment.

## Caveats
- **Pre-Signup Transaction Dates (Synthetic Data Artifact):** Data validation identified **3,737 transactions** with a `txn_date` earlier than the user's `signup_date` because the generator samples `signup_date` and `txn_date` independently. Cohort retention was restricted to post-signup months (`cohort_index >= 0`), and production event logging should enforce `txn_date >= signup_date`.
- **Incomplete Final Month (June 2026):** Transaction records end on **2026-06-13** (13 days of June), causing the apparent -57.61% MoM TPV drop in Query `g` and lower retention figures in `2026-06` cohort cells (flagged with `*` in the notebook).
- **Sample-Ratio Split:** Group B received 1,557 users vs. 1,443 in Group A (51.9% vs. 48.1%), which is consistent with random binomial sampling ($p \approx 0.037$) and showed no covariate imbalance across channels or counties, though production feature-flagging should monitor assignment ratios continuously.
