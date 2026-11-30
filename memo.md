# Insights Memo: Olist's growth has stalled, and there are two reasons

**To:** Olist leadership team · **Date:** Nov 30, 2026 · **Data:** Jan 2017 – Aug 2018, 96.2k delivered orders

## Problem
Olist grew orders **2.4× year on year** (Jan–Aug 2017 vs 2018), but monthly orders have been **flat at ~6–7k since January 2018**. With almost no repeat customers, every order has to come from a new customer, and new-customer growth has stopped. This memo looks at what is holding growth back.

## Findings

**1. 1 in 12 orders arrives late, and late means more than a week.**
8.1% of delivered orders (7,822) arrived after the promised date, on average **8.9 days late**.

**2. Lateness is concentrated in Rio and the north-east.**
Maranhão (19.6% late), Ceará (15.4%) and Bahia (14.0%) are late 2–3× as often as São Paulo (5.9%). **Rio de Janeiro** is the biggest single problem: it's the 2nd-largest market (12.3k orders), it's late 13.5% of the time, and it produces **~21% of all late orders**.

**3. Retention is low for everyone, and lateness makes it slightly worse.**
Only **3.0%** of customers ever buy a second time. Customers whose first order was late return at **2.50% vs 3.04%** for on-time customers (~18% lower; significant at p < 0.01). But even on-time customers almost never come back, so **delivery is not the main cause of poor retention**.

## Recommendations

| # | Action | Estimated impact |
|---|---|---|
| 1 | **Fix Rio delivery:** review carrier performance and consider regional fulfilment for RJ | RJ late rate to SP level (13.5% → 5.9%): **~935 fewer late orders**; overall late rate **8.1% → 7.2%** |
| 2 | **Recalibrate delivery estimates in the north-east** (MA, CE, BA): promise dates customers can rely on | Late rates there to the 8.1% national average: **~370 fewer late orders**; with #1, overall late rate **→ ~6.8%** |
| 3 | **Launch a second-purchase programme:** e.g. a voucher sent after the first order is delivered | Repeat rate 3% → 5%: **~1,860 more returning customers, about +R$0.3M (~2% of revenue)** |

*Assumptions: #1 = 12,310 × (13.5% − 5.9%). #2 = each state's orders × (its late rate − 8.1%). #3 = 93,104 customers × 2 points × R$160 average order, one extra order each. Longer promised dates (#2) might reduce conversion at checkout, so that change should be tested too.*

## Next test: A/B test the second-purchase voucher
- **Who:** new customers after their first delivery, randomly split 50/50.
- **Treatment:** voucher email vs no email (control).
- **Primary metric:** repeat purchase within 90 days. **Guardrail:** margin per order after the discount.
- **Size:** to detect a lift from 3% to 4% (80% power, α = 0.05) we need **~5,300 customers per group**. At ~6.5k new customers a month, that's **about 2 months of enrolment**.
- **Decision rule:** roll out if the repeat rate rises significantly and the extra margin is greater than the cost of the vouchers.

*Limitations: results show correlation, not causation (late orders cluster in far-off states). Review scores were not analysed.*
