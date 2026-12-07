class_name TradeEngine
extends RefCounted
## Foreign trade, exchange rate, current account and international reserves.
## Exports follow world demand and price competitiveness (real exchange rate);
## imports follow domestic demand, relative prices and tariffs.


## Real exchange rate index (higher = domestic goods cheaper abroad).
static func real_exchange_rate(c: CountryState, world: Dictionary) -> float:
	return c.fx * float(world.get("price_index", 1.0)) / maxf(c.price_level, 1e-9)


## Monthly update. Returns {"fx_change": float, "event": String}.
static func step_month(c: CountryState, world: Dictionary, rng: SimRng) -> Dictionary:
	var event := ""
	var rer_before := real_exchange_rate(c, world)
	var w_growth := float(world.get("growth", 0.03))
	var w_infl := float(world.get("inflation", 0.03))
	var oil_change := float(world.get("oil_change", 0.0))
	var tension := float(world.get("trade_tension", 0.0))

	# --- Exchange rate (floating own currencies only) -----------------------------
	var fx_change := 0.0
	if c.controls_own_rate():
		var drift := pow((1.0 + c.inflation) / (1.0 + w_infl), 1.0 / 12.0) - 1.0  # relative PPP
		drift += 0.3 * (c.risk_premium - c.risk_premium_prev)  # risk repricing
		var carry := (c.real_interest_rate() - float(world.get("interest_rate", 0.04)) + w_infl) - c.risk_premium
		drift -= 0.02 * clampf(carry, -0.1, 0.1) / 12.0                # carry attracts capital
		# Long-run anchor: the real exchange rate mean-reverts (PPP).
		var rer := real_exchange_rate(c, world)
		drift -= 0.04 * log(maxf(rer, 0.01))
		if rng != null:
			drift += rng.normal(ModelParams.get_p("fx_noise"))
		# Central bank smooths large moves while it has reserves.
		var import_months := c.reserves_usd / maxf(c.imports / 12.0, 1e-6)
		if absf(drift) > 0.02 and import_months > 2.0:
			var intervention := drift * 0.5
			drift -= intervention
			c.reserves_usd = maxf(0.0, c.reserves_usd - absf(intervention) * c.imports * 0.5)
		# Currency crisis: reserves exhausted while the premium is high.
		if import_months < 1.0 and c.risk_premium > 0.06 and not c.fx_crisis:
			drift += 0.2
			c.risk_premium += 0.02
			c.fx_crisis = true
			event = "currency_crisis"
		elif import_months > 3.0 and c.fx_crisis:
			c.fx_crisis = false
		drift = clampf(drift, -0.08, 0.6)
		c.fx *= 1.0 + drift
		fx_change = drift
	c.risk_premium_prev = c.risk_premium
	c.hist_fx.append(c.fx)
	while c.hist_fx.size() > 13:
		c.hist_fx.pop_front()

	# --- Exports ----------------------------------------------------------------------
	var rer_after := real_exchange_rate(c, world)
	var rer_growth := rer_after / maxf(rer_before, 1e-9) - 1.0
	# With the resource market active, commodity prices act through
	# commodity_balance_adj (ResourceMarket) instead of this shortcut.
	var commodity := 0.0 if c.sectors.has("resources") else c.resource_rents_share * 2.0 * oil_change
	var volume_growth := ModelParams.get_p("export_world_elasticity") * w_growth / 12.0 \
		+ ModelParams.get_p("export_price_elasticity") * rer_growth + commodity - 0.02 * tension / 12.0
	volume_growth = clampf(volume_growth, -0.04, 0.04)
	c.export_volume *= 1.0 + volume_growth
	# Exports in USD: volume x world prices.
	c.exports *= (1.0 + volume_growth) * (1.0 + w_infl / 12.0)

	# --- Imports ----------------------------------------------------------------------
	var gdp_usd := c.nominal_gdp() / c.fx
	var tariff_change := float(c.tax_rates.get("tariff", 0.0)) - float(c.base_tax_rates.get("tariff", 0.0))
	var demand := 1.0 + (ModelParams.get_p("import_demand_elasticity") - 1.0) * c.output_gap
	var price := pow(maxf(rer_after, 0.05), -ModelParams.get_p("import_price_elasticity"))
	var tariff := clampf(1.0 - ModelParams.get_p("tariff_import_elasticity") * tariff_change, 0.2, 1.5)
	c.imports = c.base_import_share * gdp_usd * demand * price * tariff

	# --- Current account and reserves --------------------------------------------------
	var foreign_interest := c.debt * c.debt_fx_share * c.avg_debt_rate / c.fx
	c.current_account = c.exports - c.imports + c.commodity_balance_adj - foreign_interest
	# The structural current-account balance is financed by capital flows; only
	# deviations from it move reserves.
	var ca_gap := c.current_account - c.base_current_account_ratio * gdp_usd
	c.reserves_usd = maxf(0.0, c.reserves_usd + 0.25 * ca_gap / 12.0)
	return {"fx_change": fx_change, "event": event}


## Net-export contribution to the output-gap target: change of the trade balance
## relative to GDP compared with the starting structure.
static func net_export_gap(c: CountryState) -> float:
	var gdp_usd := maxf(c.nominal_gdp() / c.fx, 1e-6)
	var nx := (c.exports - c.imports + c.commodity_balance_adj) / gdp_usd
	var nx0 := c.base_export_share - c.base_import_share
	return clampf(nx - nx0, -0.1, 0.1)
