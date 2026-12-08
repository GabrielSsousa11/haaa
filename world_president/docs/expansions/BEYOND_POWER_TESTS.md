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

### WORLD FORECAST (`test_forecast.gd`)

| Test | What it checks |
|---|---|
| live_match_is_never_modified | After simulating a tax change and a megaproject, the whole world state and the main RNG are identical, and the projected megaproject does not exist in the match. |
| no_decision_means_zero_impact | Without a decision, every metric's difference to the reference is zero in every scenario (same seeds). With 8 paths the spread is illustrative and has no percentiles. |
| corporate_tax_cut_uses_the_engine | 8.7: a corporate tax cut has a fiscal cost and raises debt in the central case. All values are finite, there are monthly paths, it goes through Congress or decree, and the advisor's last line says the result is not guaranteed. |
| social_program_cost_formula | 8.8: direct = beneficiaries × monthly value × months; total = direct + admin; the annual fiscal impact includes it; the cost is limited by duration; transfers lower poverty and, when debt-funded, raise debt. |
| horizons_levels_and_percentiles | 10 years only at the advanced level; percentiles only with ≥ 20 paths, otherwise "illustrative". |
| jobs_progress_cancel_and_cache | Progress never goes back; a job run step by step gives the same result as at once; a repeated request uses the cache; cancellation drops the copies. |
| compare_and_studies | Up to 3 proposals are compared with pros/cons/cost and no winner; studies can be saved, listed and deleted, and live outside the match. |

Screenshots also open the forecast hub (two saved studies), a finished result and a comparison.

### WORLD CABINET and goals (`test_cabinet.gd`)

| Test | What it checks |
|---|---|
| neutral_factors_reproduce_the_previous_formula | Regression: with neutral factors the new efficiency equals `0.7 + 0.6·competência` for every ministry. |
| efficiency_is_bounded | Every factor stays within 0.85–1.1, the product within 0..1 and the multiplier within 0.7–1.3; 10× the budget adds less than 0.05. |
| cabinet_never_takes_forbidden_decisions | 14 months of cabinet steps leave the world byte-identical outside the cabinet storage; proposals wait for the president. |
| resignation_needs_a_cause_and_respects_the_cooldown | No resignation in a content cabinet; with budget cuts and low satisfaction one minister resigns for "budget_cuts", an interim takes over and the 180-day cooldown stops a second one. |
| evaluation_rewards_results_not_spending | Same results with 50% more money score lower. |
| proposal_lifecycle | Adjust (cost follows scale, 50–150%), postpone and return, revision (smaller version), approve through the legislative route, reject, no double decision. |
| proposals_expire_without_immediate_recreation | Expired proposals are not raised again right away. |
| meetings | Positions for every participant, no decision creates nothing, cooldowns, the chosen option is a pending proposal, individual meeting raises trust. |
| progress_formulas | 10.5: unemployment 8 → 6 with target 5 = 66.67%; increase; exceeding/negative kept internally and clamped when shown; no division by zero. |
| maintenance_goal_uses_compliant_periods | 10.6: progress = share of compliant periods; ceiling for lower-is-better indicators. |
| plan_score_is_normalised_by_category | 10.10: five trivial goals do not outweigh one failed goal in another category (score 50). |
| revision_keeps_the_original_and_costs_credibility | 10.9: original kept and revision recorded; an unjustified revision of a promise costs double; a justified one costs nothing. |
| new_goal_risk_uses_feasibility_before_a_trend_exists | Without 3 months of history the risk comes from the feasibility class, not "100%". |

Screenshots also open the cabinet hub, its 6 sub-pages, two minister pages, a meeting, the goal editor, a goal and a proposal.

### WORLD AGENDA (`test_agenda.gd`)

| Test | What it checks |
|---|---|
| templates_propose_moderate_goals | Every template produces finite targets in the right direction, classed conservative or moderate. |
| plan_is_optional | A new game invites a plan without creating state; skipping is respected; excluded drafts are left out; one plan per term; promise flag kept; plans mix change and maintenance goals. |
| increase_decrease_and_maintain_through_the_month_step | Increase, decrease and maintenance goals close at the deadline with a grade in 0..1; an easy ceiling is kept every month. |
| promises_move_credibility_with_shocks_and_effort | Broken promises lower credibility, less with a recorded shock; kept ones raise it; ministerial goals do not count; applied once. |
| approval_term_bounded_and_zero_without_agenda | Regression: no agenda → 0; bounded ±0,03. |
| term_closing_starts_a_new_record | Closing a term grades plan goals and promises, starts term 2 without a plan; an empty term has no grade; earlier records are not rewritten. |
| election_closes_the_term_in_the_real_loop | Integration with the real daily loop: an election closes term 1, a new term begins, goals are tracked monthly, approval stays finite. |

Screenshots also open the agenda hub, plan creation with a template, and the 7 sections.

### WORLD LEGACY (`test_legacy.gd`)

| Test | What it checks |
|---|---|
| snapshot_is_kept_and_old_saves_are_flagged | The start snapshot holds the 11.2 fields and is never overwritten; an old save starts a limited record without invented history. |
| no_change_scores_fifty_and_scores_are_bounded | No change = 50 per dimension; extreme changes stay within 0–100. |
| weights_and_bands | Weights sum to 100%, configured weights are renormalised, band thresholds 95/85/70/55/40/20. |
| shared_luck_is_not_competence | Growing like every other country gives no relative credit; outgrowing comparable countries does. |
| end_of_term_spree_lowers_the_fiscal_score | A last-month primary balance 4 p.p. below the term average lowers the fiscal score. |
| achievements_need_a_sustained_streak | 11 months are not enough, a failed month resets the streak, 12 unlock it with the date, minimum time in office respected. |
| closing_records_and_continuity | Closing a term changes nothing else in the match, the record has the 11.9 fields, re-election starts a new record, earlier records are never rewritten, gallery without duplicates and split realistic/sandbox. |
| sandbox_terms_are_flagged | Sandbox options are recorded as advantages and the term goes to the sandbox gallery. |

`test_agenda.election_closes_the_term_in_the_real_loop` also checks that the election registers the WORLD LEGACY term. Screenshots open the 5 legacy pages and the end-of-term screen.

### Integration (`tests/integration/test_beyond_power.gd`, section 26)

| Test | What it checks |
|---|---|
| tax_cut_reaches_companies_market_and_budget | Scenario 1, 120 days of the real loop. A corporate tax cut lowers revenue, raises debt, lowers the tax companies pay and raises their after-tax profit. The index is not punished. |
| fdi_from_proposal_to_jobs | Scenario 2. Proposal (fiscal cost shown) → accepted → a real factory construction project → months advance → capacity and jobs when the plant opens. |
| megaproject_financing_construction_stages | Scenario 3. Study → approval → construction spends money, the budget feels it, commitments are tracked, no instant completion. |
| financial_crisis_propagates | Scenario 4. A financial_turmoil world event raises the risk premium, the market falls, there is no boom, and advisors raise alerts. |
| migration_of_a_pre_expansion_save | Scenario 6. A schema-2 save without BEYOND POWER state loads. The original is kept (`.pre_v2`), the date is kept, indicators are unchanged, companies and LEGACY start lazily (term flagged as partial), there is no debt jump, and the save → reload is identical. |
| forecast_never_changes_the_match | Scenario 7. The state hash is unchanged after a finished and a cancelled forecast, and the match then continues byte for byte like a twin that never forecast. |
| domain_events_only_for_the_live_match | Copies emit nothing; the live match publishes `market_index_updated`; all names are known. |
| advisor_business_market_and_megaproject_alerts | No false alarm. Market fall, company distress and a late megaproject are reported with measured causes, a shortcut and translations. No lazy state is created. |

Scenario 5 (full term) is `test_agenda.election_closes_the_term_in_the_real_loop`.

### Long runs (`tests/long/long_run.gd`, section 27)

Outside the suite (15–30 min). Results are in `docs/TEST_REPORT.md`.
