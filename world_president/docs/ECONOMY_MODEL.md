# Economy model — BEYOND POWER layer

The macro model (output gap, Phillips curve, Taylor rule, fiscal and debt dynamics,
external sector) is described in `ECONOMIC_MODEL.md`, which this file does not
repeat. This file covers the units, periodicity and consistency rules of the
seven BEYOND POWER systems, and the macro formulas changed in F10.

**This is a game model inspired by standard economics. It does not forecast
real outcomes.** Real companies use only public data at the start of 2026;
everything after that is simulated.

## Units and periodicity

| Quantity | Unit | Updated |
|---|---|---|
| Macro stocks (GDP, debt, revenue, spending) | local currency, bn, annual flows | monthly |
| Ratios (debt/GDP, deficit/GDP) | fraction (0.85 = 85%) | monthly |
| Rates (inflation, policy rate, growth) | **annual** fraction | monthly |
| Company accounts (rev, ni, cash, debt, equity, capacity) | USD bn; flows annual | monthly (day 1); decisions on day 15 |
| Share prices, indices | index points / USD per share | daily (trading days), weekly close, monthly fundamentals |
| Megaprojects | USD bn (cost, spent); months (schedule) | monthly, inside the country's sector step |
| Goals and LEGACY | the indicator's own unit; months | monthly |

Money precision: `float` (64-bit in GDScript). Company values are in USD bn,
so the smallest meaningful amount (USD 1,000) is 1e-6, far above double
precision.

## Rate conversion

A compound annual rate `r` is applied monthly as `(1 + r)^(1/12) − 1`
(`BusinessEngine.monthly_rate`). It is never divided by 12. Geometric
depreciation `d` per year becomes `1 − (1 − d)^(1/12)` per month
(megaprojects). Annual **flows** (profit, depreciation charge, dividends) are
divided by 12 to give the month's flow; that is not a rate conversion.

## Consistency rules (section 23) and where they are checked

| Rule | Implementation | Test |
|---|---|---|
| Companies do not create money | balance-sheet identity assets = equity + debt + other liabilities every month; a cash shortfall becomes arrears (`settle_cash`), never negative cash | test_business.balance_sheet_identity_and_no_money_creation; long run (no negative cash) |
| Investments are financed | capex comes from cash, new debt or equity issues; FDI plants are foreign-funded factory projects (no public debt) | test_business.accepting_fdi_starts_a_real_factory_project |
| Jobs ≤ active population, production ≤ capacity | `_labour` caps hiring by labour availability; output ≤ capacity | long run (employees ≥ 0, finite) |
| No invalid negative stocks | cash, employees, capacity, debt ≥ 0 | long run checks every checkpoint |
| Business taxes counted once | corporate tax revenue stays in the macro tax base; company `tax_paid` is the micro view only | test_business.soe_dividends_not_double_counted |
| Private investment not double counted in GDP | companies feed the macro model only through bounded confidence/revenue channels | test_business.market_confidence_channel_bounded |
| Transfers and stock gains are not production | market values never enter GDP | design (`BEYOND_POWER.md`) |
| Megaprojects consume resources | spending, inputs, execution capacity, budget or debt funding | test_projects, integration scenario 3 |
| SOE dividends not duplicated | only dividends above the base payout add revenue | test_business |
| Projections do not change the match | FORECAST runs on copies with their own RNG | test_forecast, integration scenario 7 |

## Macro formulas changed in F10 (with justification)

Both changes were needed because long runs (section 27) showed explosive values
caused by a feedback loop. They are not a recalibration.

1. **Money financing uses the operational deficit, with a cap**
   (`FiscalEngine.step_month`). Before: `money_financing = −nominal_deficit/GDP`.
   In high inflation, nominal interest on local-currency debt mostly compensates
   inflation, so the loop "inflation → rate → interest → deficit → money →
   inflation" reached money financing of 576% of GDP and the 5,000% inflation
   cap for Sudan in 6 years.
   - Now: `operational = (nominal_balance + π · debt · (1 − fx_share)) / GDP`;
     `money_financing = clamp(−operational, 0, 0.15)` (`money_financing_cap`).
   - The monetised part is paid with printed money: it no longer adds to debt.
2. **Default with a captive central bank.** Countries whose central bank can be
   forced to print never defaulted, so debt reached about 500× GDP in 25 years.
   They now default, like the others, when the operational deficit exceeds the
   seigniorage cap or debt/GDP exceeds 2.5 (`insolvency_debt_ratio`).
   Issuers of a reserve currency (USA, JPN, GBR, CHE) and euro-area members are excluded; dollarised economies that only use a reserve currency are not (`FiscalEngine.is_insolvent`). The existing restructuring path (WORLD
   AI, or the player's button) then applies.

3. **No permanent default trap.**
   - Debt above 2.5× GDP ends in default for every non-reserve issuer, not only captive central banks.
   - Leaving default is judged on the premium without the +0.10 default penalty. With the penalty, the premium could never fall below 0.08, so low-debt defaulters stayed in default forever.
   - The base premium added by restructurings now fades (1/60 of the excess per month) and is capped at the reference premium + 0.12. Before, each restructuring added a permanent +3 p.p.
   - With the old rules, 46 countries were in default at the same time after 50 years. With the fix, 0–2 countries are in default at any time over 40 years.

Regression: the whole suite passes. Countries with normal inflation are not
affected: the branch only runs when the risk premium exceeds the default
threshold.

## Business-level changes in F10

- The company tax rate follows the headquarters' current corporate tax every
  month (`BusinessEngine.effective_tax`). It was frozen at creation, so a tax
  cut never reached company results. The value at creation is unchanged, so past
  results are not rewritten.
- Share growth (`momentum`) and productivity growth use the compound monthly
  conversion.

4. **Creditors force a restructuring of runaway defaulted debt.** A country in default whose debt is above twice the insolvency limit (5× GDP) is restructured with a 50% haircut (`FiscalEngine.step_month`, event `restructuring`). A passive player's country reached 89× GDP in a 100-year run because only the WORLD AI restructured.

5. **Long-run substitution of expensive energy (`ResourceMarket.substitution_after`).**
   - Cause found in the F10 audit: non-renewable resources deplete with production (capacity is limited to reserves/6), and nothing replaced them. Around year 45 of a passive run, oil reached 2.8× its reference price and kept rising to the 6× cap. The macro model passes oil to inflation (`0.03·(oil − 1)`), so rich economies sat at 5–10% inflation with a negative output gap, and nominal GDP exploded (US GDP 15.9 million bn US$ at year 100).
   - Now each non-renewable energy resource (oil, gas, coal) accumulates a **substitution stock** `s` while its price is above 1.2× the reference: `s += 0.015 · clamp(price/ref − 1.2, 0, 2)` per month, capped at 0.98. World demand seen by the market is multiplied by `1 − s`. The stock never shrinks, so it is part of the saved `globals.market.<id>.substitution` (read with a default of 0, so old saves load).
   - Result: oil settles at about 1.4–1.5× in years 45–50 instead of 2.8×, and US inflation at year 50 is 1.5% instead of 5.3%.
