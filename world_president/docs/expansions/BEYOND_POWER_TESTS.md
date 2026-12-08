# Beyond Power — tests

Baseline before the expansion: 56/56 tests and the smoke test pass (`ce02d15`).

After F1–F3: **73/73**. The new tests are in `tests/unit/test_business.gd`.

| Test | What it checks |
|---|---|
| init_creates_real_and_fictional_companies | There are more than 300 companies and at least 45 real ones; each has a valid country and a data classification. Huawei (unlisted, no market value) is present. Brazil has an index. |
| balance_sheet_identity_and_no_money_creation | After 12 months, assets = equity + debt + other liabilities (gap < 1e-6). Values are finite; debt and employees are not negative. |
| profit_flows_into_cash_and_equity | Equity changes exactly by profit less dividends. |
| determinism | Same seed gives the same companies and the same market. |
| business_rng_does_not_touch_world_rng | The main RNG sequence is not changed. |
| attractiveness_bounds_and_tax_weight | Scores are within 0..100 and the weights sum to 1. A tax cut alone moves the score by at most its weight. |
| fiscal_npv_additionality | incremental = with − without. Deadweight is within 0.1..0.8. A bigger incentive costs more. No incentive means no tax expenditure. |
| acceptance_follows_terms | More incentive makes acceptance more likely; the probability stays within 3%..97%. |
| accepting_fdi_starts_a_real_factory_project | A foreign-funded factory starts; public debt does not change; the company records the plant. |
| respond_reject_and_counter | Rejection works, closed proposals cannot be answered, and a counter-proposal gets a valid answer. |
| soe_dividends_not_double_counted | The base payout adds no revenue; only the extra dividend does. |
| privatization_moves_debt_by_sale_value | Proceeds reduce the debt (×fx); a foreign company cannot be nationalised. |
| prices_positive_and_index_continuity | After 18 months prices are positive; rebalancing and delisting keep the index level. |
| split_keeps_market_value | A split happens above the threshold and keeps the market value. |
| market_confidence_channel_bounded | The market effect stays within ±0.05 and business revenue within ±0.03. |
| old_save_starts_lazily | A pre-expansion save starts the systems on first use, and the business data survives save/load. |
| fictional_companies_carry_no_real_names | Fictional companies do not reuse a real name and are classified `simulada`. |

The visual tests (`tests/smoke/screenshot.gd`) now also open the business hub, the 5 sub-pages, the market, two companies and one proposal.
