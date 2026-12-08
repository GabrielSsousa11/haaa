extends TestCase
## Formulas from the design document, checked against hand-computed values.


func test_calendar() -> void:
	check(SimCalendar.format_date(0) == "01/01/2026", "start date")
	check(SimCalendar.format_date(31) == "01/02/2026", "1 Feb")
	check(SimCalendar.format_date(365) == "01/01/2027", "next year")
	check(SimCalendar.date_of(0).weekday == 3, "1 Jan 2026 is Thursday")
	check(SimCalendar.days_in_month(2028, 2) == 29, "leap year")
	var c := SimCalendar.cycles_for(31)
	check(c["month"] and not c["quarter"], "month cycle on 1 Feb")
	check(SimCalendar.cycles_for(90)["quarter"], "quarter cycle on 1 Apr")
	check(SimCalendar.cycles_for(365)["year"], "year cycle")


func test_real_interest_rate() -> void:
	var c := CountryState.new()
	c.policy_rate = 0.15
	c.inflation_expected = 0.05
	# juros_reais = (1 + i) / (1 + pi_e) - 1
	check_near(c.real_interest_rate(), 1.15 / 1.05 - 1.0, 1e-9, "Fisher equation")


func test_taylor_rule() -> void:
	var c := CountryState.new()
	c.neutral_real_rate = 0.02
	c.inflation = 0.06
	c.inflation_target = 0.03
	c.output_gap = 0.01
	# 0.02 + 0.06 + 0.5*(0.03) + 0.5*(0.01) = 0.10
	check_near(MonetaryEngine.taylor_target(c), 0.10, 1e-9, "Taylor target")
	c.inflation = -0.10
	check(MonetaryEngine.taylor_target(c) >= 0.0, "zero lower bound")


func test_central_bank_autonomy() -> void:
	var c := CountryState.new()
	c.ai_controlled = false
	c.cb_independence = 0.85
	c.policy_rate = 0.05
	c.player_rate_request = 0.30
	c.inflation = 0.03
	c.inflation_target = 0.03
	c.neutral_real_rate = 0.02
	check(not MonetaryEngine.player_controls_rate(c), "independent bank ignores the player")
	MonetaryEngine.step_rate(c, 0.0)
	check(c.policy_rate < 0.1, "rate follows the rule, not the request")
	c.cb_independence = 0.2
	check(MonetaryEngine.player_controls_rate(c), "dependent bank obeys")
	MonetaryEngine.step_rate(c, 0.0)
	check_near(c.policy_rate, 0.30, 1e-9, "player rate applied")
	c.monetary_regime = "currency_union"
	MonetaryEngine.step_rate(c, 0.0225)
	check_near(c.policy_rate, 0.0225, 1e-9, "union members import the union rate")


func test_debt_identity() -> void:
	var w := new_world(7)
	var c := w.country("DEU")
	var debt_before := c.debt
	var world := w.world.duplicate()
	FiscalEngine.step_month(c, world, 0.0)
	# divida_final = divida_inicial - resultado_nominal (monthly share)
	check_near(c.debt, debt_before - c.nominal_balance / 12.0, 1e-6, "debt dynamics")
	check_near(c.nominal_balance, c.primary_balance - c.interest_paid, 1e-9, "nominal = primary - interest")
	check_near(c.primary_balance, c.revenue - c.expenditure, 1e-9, "primary = revenue - primary spending")


func test_revenue_calibration_matches_data() -> void:
	for id in ["BRA", "USA", "DEU", "NGA", "JPN"]:
		var c := repo().build_country(id, SimRng.new(1))
		var data_ratio := float(repo().indicator(id, "revenue_pct_gdp")["v"]) / 100.0
		check_near(FiscalEngine.revenue_ratio(c), data_ratio, 0.002, id + " revenue/GDP calibrated to data")


func test_laffer_diminishing_returns() -> void:
	var c := repo().build_country("FRA", SimRng.new(1))
	var prev := -1.0
	var gains: Array[float] = []
	for r in [0.2, 0.3, 0.4, 0.5, 0.6]:
		c.tax_rates["income"] = r
		var rev := FiscalEngine.tax_revenue_ratio(c, "income")
		if prev >= 0.0:
			gains.append(rev - prev)
		prev = rev
	for i in range(1, gains.size()):
		check(gains[i] < gains[i - 1], "each extra point of tax yields less revenue")
	c.tax_rates["tariff"] = 0.6
	var high := FiscalEngine.tax_revenue_ratio(c, "tariff")
	c.tax_rates["tariff"] = 0.45
	check(FiscalEngine.tax_revenue_ratio(c, "tariff") > high, "beyond the peak, higher tariffs collect less")


func test_privatization_is_patrimonial() -> void:
	var c := repo().build_country("BRA", SimRng.new(1))
	var rev := FiscalEngine.revenue_ratio(c)
	var debt := c.debt
	FiscalEngine.apply_patrimonial_adjustment(c, 50.0)
	check_near(c.debt, debt - 50.0, 1e-9, "proceeds reduce debt")
	check_near(FiscalEngine.revenue_ratio(c), rev, 1e-12, "proceeds are not recurring revenue")


func test_keyword_analyzer() -> void:
	check(PolicyService.suggest_category("Construção de escolas e formação de professores").category == "education", "pt")
	check(PolicyService.suggest_category("New hospital network and vaccination").category == "health", "en")
	check(PolicyService.suggest_category("Plan de carreteras y ferrocarril").category == "infrastructure", "es")
	check(PolicyService.suggest_category("blah").category == "", "no guess without evidence")


func test_program_funding() -> void:
	var c := repo().build_country("BRA", SimRng.new(1))
	var income := float(c.tax_rates["income"])
	var p := PolicyService.make_program({"category": "education", "cost_ratio": 0.01, "funding": "taxes"}, 1)
	PolicyService.apply_changes(c, {"program": p})
	check(float(c.tax_rates["income"]) > income, "tax-funded program raises income tax")
	check(c.programs.size() == 1, "program registered")
	var admin := float(c.spending["administration"])
	var p2 := PolicyService.make_program({"category": "health", "cost_ratio": 0.005, "funding": "cuts"}, 2)
	PolicyService.apply_changes(c, {"program": p2})
	check(float(c.spending["administration"]) < admin, "cut-funded program reduces administration")
	PolicyService.apply_changes(c, {"program_cancel": "P1"})
	check(c.programs.size() == 1, "program cancelled")


func test_event_whitelist() -> void:
	var c := CountryState.new()
	var debt := c.debt
	EventManager.apply_country_effects(c, {"debt": -1000.0, "stability": 5.0})
	check(c.debt == debt, "non-whitelisted field untouched")
	check(c.stability <= 1.0, "whitelisted field clamped")


func test_insolvency_rule_exempts_only_reserve_issuers() -> void:
	var c := CountryState.new()
	c.id = "XXX"
	c.currency = "USD"  # uses the dollar without issuing it
	c.debt = c.nominal_gdp() * 3.0
	check(FiscalEngine.is_insolvent(c), "a dollarised country at 3x GDP is insolvent")
	c.id = "USA"
	check(not FiscalEngine.is_insolvent(c), "the issuer of a reserve currency is exempt")
	c.id = "DEU"
	c.currency = "EUR"
	check(not FiscalEngine.is_insolvent(c), "euro-area members get twice the limit (3x is fine)")
	c.debt = c.nominal_gdp() * 5.5
	check(FiscalEngine.is_insolvent(c), "...but not without bound")
	c.debt = c.nominal_gdp() * 3.0
	c.id = "BRA"
	c.currency = "BRL"
	check(FiscalEngine.is_insolvent(c), "other currencies default above the limit")
	c.debt = c.nominal_gdp() * 2.0
	check(not FiscalEngine.is_insolvent(c), "below the limit nothing changes")


func test_creditors_force_restructuring_of_runaway_defaulted_debt() -> void:
	var w := new_world()
	var c := w.country("BRA")
	c.in_default = true
	c.debt = c.nominal_gdp() * 8.0
	var ev := FiscalEngine.step_month(c, w.world, 0.0)
	check(ev == "restructuring", "a defaulted debt above 5x GDP is restructured by the creditors, got '%s'" % ev)
	check(c.debt_ratio() < 8.0 * 0.6, "the haircut cut the debt")


func test_unconventional_easing_only_at_the_rate_floor() -> void:
	var c := CountryState.new()
	c.policy_rate = 0.03
	c.output_gap = -0.06
	c.inflation = 0.0
	c.inflation_expected = 0.0
	c.inflation_target = 0.03
	check_near(MonetaryEngine.unconventional_easing(c), 0.0, 1e-9, "no QE while the rate can still fall")
	c.policy_rate = 0.0
	var q := MonetaryEngine.unconventional_easing(c)
	check(q > 0.0 and q <= 0.08, "QE kicks in at the floor in a slump, bounded (got %f)" % q)
	c.output_gap = 0.02
	c.inflation = 0.04
	c.inflation_expected = 0.04
	check_near(MonetaryEngine.unconventional_easing(c), 0.0, 1e-9, "no QE in a boom")
	c.output_gap = -0.06
	c.in_default = true
	check_near(MonetaryEngine.unconventional_easing(c), 0.0, 1e-9, "no QE for a defaulted issuer")


func test_risk_premium_ignores_deficit_caused_by_its_own_interest() -> void:
	var w := new_world()
	var c := w.country("BRA")
	c.debt = c.nominal_gdp() * 2.0
	c.risk_premium = c.reference_risk_premium
	var base := FiscalEngine.risk_premium_target(c, w.world)
	c.risk_premium = c.reference_risk_premium + 0.05
	var high := FiscalEngine.risk_premium_target(c, w.world)
	# A higher premium raises the deficit by debt x delta; the deficit term must
	# not feed that back, so the target may not grow faster than the debt term.
	check(high - base < 0.05 * 1.0, "no runaway feedback (delta %f)" % (high - base))
