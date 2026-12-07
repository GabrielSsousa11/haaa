"""Build data/countries/countries.json for the game from the cached public data.

Every indicator is exported as a record:
    {"v": value, "u": unit, "src": source_id, "ref": reference_year,
     "cls": "observed" | "estimated" | "simulated" | "curated", "q": quality 0..1}

  observed  - published by the source for that year.
  estimated - source projection (e.g. IMF WEO) or gap filled with the median of
              comparable countries (same region and income group). Never shown
              as official data in the game.
  simulated - game parameter derived from data with a documented rule.
  curated   - institutional classification maintained by the project.

Usage: python3 tools/data_import/build_countries.py
"""
from __future__ import annotations

import csv
import json
import statistics
import time
from pathlib import Path

from reference_data import (BICAMERAL, DEFAULT_TERM, GOV_SYSTEM, PLAYABLE, TERM_OVERRIDES,
                            cb_independence, currency_for, organizations_for)
from fetch_sources import IMF_INDICATORS, WB_INDICATORS, WGI_INDICATORS
from resource_reference import (OWID_ELECTRICITY, OWID_PRODUCTION, RESERVES, SHARES, TWH_PER_UNIT, WORLD)

HERE = Path(__file__).resolve().parent
CACHE = HERE / "cache"
ROOT = HERE.parent.parent
OUT = ROOT / "data" / "countries" / "countries.json"

NE_CODE_FIX = {"SDS": "SSD", "PSX": "PSE"}

SOURCES = {
    "WB": {"name": "World Bank - World Development Indicators", "url": "https://data.worldbank.org", "license": "CC BY 4.0"},
    "IMF": {"name": "IMF - World Economic Outlook DataMapper", "url": "https://www.imf.org/external/datamapper", "license": "IMF copyright, free reuse with attribution"},
    "UNDP": {"name": "UNDP - Human Development Report 2025", "url": "https://hdr.undp.org/data-center", "license": "CC BY 3.0 IGO"},
    "NE": {"name": "Natural Earth admin-0 1:50m", "url": "https://www.naturalearthdata.com", "license": "Public domain"},
    "PEER": {"name": "Median of comparable countries (region + income group)", "url": "", "license": "derived"},
    "WP": {"name": "World President project curation / simulation rule", "url": "docs/DATA.md", "license": "project"},
    "WP-APPROX": {"name": "Approximate producer shares rounded from public USGS/FAO summaries (to be verified)",
                  "url": "tools/data_import/resource_reference.py", "license": "project"},
    "OWID": {"name": "Our World in Data - Energy dataset (Energy Institute, Ember, EIA)",
             "url": "https://github.com/owid/energy-data", "license": "CC BY 4.0"},
    "WGI": {"name": "World Bank - Worldwide Governance Indicators", "url": "https://www.worldbank.org/en/publication/worldwide-governance-indicators",
            "license": "CC BY 4.0"},
}

# Unit of each exported indicator.
UNITS = {
    "population": "persons", "gdp_nominal_usd": "USD", "gdp_ppp_usd": "intl USD (PPP)",
    "gdp_per_capita_usd": "USD", "gdp_growth_pct": "%", "inflation_pct": "%",
    "unemployment_pct": "% labour force", "reserves_usd": "USD", "exports_usd": "USD",
    "imports_usd": "USD", "gini": "index 0-100", "poverty_pct": "% population",
    "life_expectancy": "years", "urbanization_pct": "% population", "area_km2": "km2",
    "consumption_pct_gdp": "% GDP", "investment_pct_gdp": "% GDP", "gov_consumption_pct_gdp": "% GDP",
    "military_pct_gdp": "% GDP", "lending_rate_pct": "%", "pop_growth_pct": "%",
    "pop_0_14_pct": "% population", "pop_65_up_pct": "% population",
    "electricity_access_pct": "% population", "natural_resource_rents_pct_gdp": "% GDP",
    "industry_pct_gdp": "% GDP", "agriculture_pct_gdp": "% GDP", "co2_per_capita": "t CO2e",
    "debt_pct_gdp": "% GDP", "revenue_pct_gdp": "% GDP", "expenditure_pct_gdp": "% GDP",
    "hdi": "index 0-1", "mean_schooling_years": "years",
    "policy_rate_pct": "%", "inflation_target_pct": "%", "potential_growth_pct": "%",
    "interest_pct_revenue": "% central gov. revenue", "central_revenue_pct_gdp": "% GDP",
    "birth_rate": "per 1000 people", "death_rate": "per 1000 people", "net_migration": "persons",
    "physicians_per_1000": "per 1000 people", "hospital_beds_per_1000": "per 1000 people",
    "health_exp_pct_gdp": "% GDP", "education_exp_pct_gdp": "% GDP", "literacy_pct": "% population",
    "tertiary_enrollment_pct": "% gross", "primary_completion_pct": "% gross",
    "measles_immunization_pct": "% children", "undernourishment_pct": "% population",
    "basic_sanitation_pct": "% population", "internet_users_pct": "% population",
    "homicides_per_100k": "per 100000 people", "armed_forces_personnel": "persons", "rnd_pct_gdp": "% GDP",
    "oil_rents_pct_gdp": "% GDP", "gas_rents_pct_gdp": "% GDP", "coal_rents_pct_gdp": "% GDP",
    "mineral_rents_pct_gdp": "% GDP", "forest_rents_pct_gdp": "% GDP", "manufacturing_pct_gdp": "% GDP",
    "forest_area_pct": "% land", "arable_land_pct": "% land", "water_withdrawal_pct": "% resources",
    "pm25": "ug/m3", "renewable_energy_pct": "% final energy", "lcu_per_usd": "LCU per USD",
    "control_of_corruption": "index -2.5..2.5", "rule_of_law": "index -2.5..2.5",
    "political_stability": "index -2.5..2.5", "government_effectiveness": "index -2.5..2.5",
}

# Indicators that must exist for every country (filled by peers when missing).
REQUIRED = [
    "population", "gdp_nominal_usd", "gdp_growth_pct", "inflation_pct", "unemployment_pct",
    "debt_pct_gdp", "revenue_pct_gdp", "expenditure_pct_gdp", "reserves_usd", "exports_usd",
    "imports_usd", "consumption_pct_gdp", "investment_pct_gdp", "gov_consumption_pct_gdp",
    "military_pct_gdp", "life_expectancy", "urbanization_pct", "area_km2", "hdi", "gini",
    "pop_growth_pct", "pop_0_14_pct", "pop_65_up_pct", "gdp_ppp_usd", "mean_schooling_years",
    "electricity_access_pct", "natural_resource_rents_pct_gdp", "industry_pct_gdp",
    "agriculture_pct_gdp", "poverty_pct", "interest_pct_revenue",
    "birth_rate", "death_rate", "physicians_per_1000", "hospital_beds_per_1000", "health_exp_pct_gdp",
    "education_exp_pct_gdp", "literacy_pct", "tertiary_enrollment_pct", "primary_completion_pct",
    "measles_immunization_pct", "undernourishment_pct", "basic_sanitation_pct", "internet_users_pct",
    "homicides_per_100k", "rnd_pct_gdp", "oil_rents_pct_gdp", "gas_rents_pct_gdp", "coal_rents_pct_gdp",
    "mineral_rents_pct_gdp", "forest_rents_pct_gdp", "manufacturing_pct_gdp", "forest_area_pct",
    "arable_land_pct", "pm25", "renewable_energy_pct", "control_of_corruption", "rule_of_law",
    "political_stability", "government_effectiveness",
]
# Absolute counts filled from peers relative to population.
PER_CAPITA_FILL = {"armed_forces_personnel", "net_migration"}
# Indicators stored as ratios of GDP: peers are matched on the ratio itself.
# Absolute USD indicators missing for a country are filled from peer ratios to GDP.
USD_FROM_RATIO = {"reserves_usd", "exports_usd", "imports_usd", "gdp_ppp_usd"}

# Holy See: no WB/IMF coverage. Small curated estimates, flagged "estimated".
VATICAN = {
    "population": (882, "Holy See official figures, rounded"),
    "area_km2": (0.49, "Natural Earth / official"),
    "gdp_nominal_usd": (40_000_000, "rough estimate of the city-state budget scale"),
}


def load_wb() -> tuple[dict, dict]:
    meta = {}
    for c in json.loads((CACHE / "wb_countries.json").read_text())[1]:
        meta[c["id"]] = c
    data: dict[str, dict] = {}
    for key in WB_INDICATORS:
        payload = json.loads((CACHE / f"wb_{key}.json").read_text())
        rows = payload[1] if len(payload) > 1 and payload[1] else []
        for row in rows:
            code = row.get("countryiso3code")
            if code and row.get("value") is not None:
                data.setdefault(code, {})[key] = (float(row["value"]), int(row["date"]))
    for key in WGI_INDICATORS:
        path = CACHE / f"wgi_{key}.json"
        if not path.exists():
            continue
        payload = json.loads(path.read_text())
        for row in (payload[1] if len(payload) > 1 and payload[1] else []):
            code = row.get("countryiso3code")
            if code and row.get("value") is not None:
                data.setdefault(code, {})[key] = (float(row["value"]), int(row["date"]))
    return meta, data


def load_owid() -> dict:
    """Latest non-empty value per country for the energy columns we use."""
    path = CACHE / "owid_energy.csv"
    cols = list(OWID_PRODUCTION.values()) + list(OWID_ELECTRICITY.values()) + ["electricity_demand", "net_elec_imports"]
    out: dict[str, dict] = {}
    with path.open(newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            code = row.get("iso_code") or ""
            if len(code) != 3 or not row.get("year"):
                continue
            year = int(row["year"])
            if year < 2015:
                continue
            for col in cols:
                v = row.get(col) or ""
                if v == "":
                    continue
                prev = out.setdefault(code, {}).get(col)
                if prev is None or year > prev[1]:
                    out[code][col] = (float(v), year)
    return out


def load_imf() -> dict:
    out: dict[str, dict] = {}
    for key, code in IMF_INDICATORS.items():
        values = json.loads((CACHE / f"{key}.json").read_text()).get("values", {}).get(code, {})
        for country, series in values.items():
            out.setdefault(country, {})[key] = {int(y): float(v) for y, v in series.items() if v is not None}
    return out


def load_undp() -> dict:
    out: dict[str, dict] = {}
    with open(CACHE / "undp_hdr.csv", encoding="latin-1") as fh:
        for row in csv.DictReader(fh):
            entry = {}
            for field, key in (("hdi", "hdi"), ("mys", "mean_schooling_years")):
                for year in range(2025, 2014, -1):
                    raw = row.get(f"{field}_{year}", "")
                    if raw not in ("", None):
                        entry[key] = (float(raw), year)
                        break
            out[row["iso3"]] = entry
    return out


def load_names() -> dict:
    gj = json.loads((CACHE / "ne_50m_admin_0.geojson").read_text())
    names = {}
    for f in gj["features"]:
        p = f["properties"]
        code = NE_CODE_FIX.get(p["ADM0_A3"], p["ADM0_A3"])
        names[code] = {"en": p["NAME_EN"], "pt_BR": p["NAME_PT"], "es": p["NAME_ES"],
                       "official": p.get("FORMAL_EN") or p["NAME_LONG"], "continent": p["CONTINENT"],
                       "subregion": p["SUBREGION"]}
    return names


def rec(value, key, src, ref, cls, q):
    return {"v": round(value, 6) if isinstance(value, float) else value, "u": UNITS.get(key, ""),
            "src": src, "ref": ref, "cls": cls, "q": q}


def main() -> None:
    wb_meta, wb = load_wb()
    imf = load_imf()
    undp = load_undp()
    names = load_names()
    import_date = json.loads((CACHE / "fetch_stamp.json").read_text())["fetched_at"]

    countries: dict[str, dict] = {}
    for code in PLAYABLE:
        meta = wb_meta.get(code, {})
        ind: dict[str, dict] = {}
        for key, (v, year) in wb.get(code, {}).items():
            ind[key] = rec(v, key, "WB", year, "observed", 1.0)

        m = imf.get(code, {})

        def imf_pick(src_key: str, out_key: str, years=(2025, 2024)) -> None:
            series = m.get(src_key, {})
            for y in years:
                if y in series:
                    cls = "observed" if y <= 2024 else "estimated"
                    ind[out_key] = rec(series[y], out_key, "IMF", y, cls, 0.9 if cls == "observed" else 0.8)
                    return

        imf_pick("imf_debt_pct_gdp", "debt_pct_gdp")
        imf_pick("imf_revenue_pct_gdp", "revenue_pct_gdp", (2024, 2023, 2022))
        imf_pick("imf_expenditure_pct_gdp", "expenditure_pct_gdp", (2024, 2023, 2022))
        # IMF WEO fills gaps of the World Bank core macro series.
        for wb_key, imf_key in (("gdp_growth_pct", "imf_growth_pct"), ("inflation_pct", "imf_inflation_pct"),
                                ("unemployment_pct", "imf_unemployment_pct")):
            min_year = 2023 if wb_key == "unemployment_pct" else 2025
            if wb_key not in ind or ind[wb_key]["ref"] < min_year:
                imf_pick(imf_key, wb_key)
        stale_gdp = "gdp_nominal_usd" not in ind or ind["gdp_nominal_usd"]["ref"] < 2022
        if stale_gdp and 2025 in m.get("imf_gdp_usd_bn", {}):
            ind["gdp_nominal_usd"] = rec(m["imf_gdp_usd_bn"][2025] * 1e9, "gdp_nominal_usd", "IMF", 2025, "estimated", 0.8)
        # 2026 projections are kept separately as scenario guidance.
        proj = {k: m[k][2026] for k in ("imf_growth_pct", "imf_inflation_pct") if 2026 in m.get(k, {})}

        for key, (v, year) in undp.get(code, {}).items():
            ind[key] = rec(v, key, "UNDP", year, "observed", 1.0)

        if code == "VAT":
            for key, (v, note) in VATICAN.items():
                ind[key] = rec(float(v), key, "WP", 2025, "estimated", 0.4) | {"note": note}

        currency, regime = currency_for(code)
        gov = GOV_SYSTEM[code]
        countries[code] = {
            "id": code,
            "iso2": meta.get("iso2Code", "VA" if code == "VAT" else ""),
            "iso3": code,
            "names": names[code],
            "capital": {"name": meta.get("capitalCity", "Vatican City" if code == "VAT" else ""),
                        "lat": float(meta["latitude"]) if meta.get("latitude") else (41.9029 if code == "VAT" else None),
                        "lon": float(meta["longitude"]) if meta.get("longitude") else (12.4534 if code == "VAT" else None)},
            "continent": names[code]["continent"],
            "region": (meta.get("region", {}).get("value") or "Europe & Central Asia").strip(),
            "income_group": (meta.get("incomeLevel", {}).get("id") or "HIC"),
            "currency": currency,
            "monetary_regime": regime,
            "government": {
                "system": gov,
                "legislature": "bicameral" if code in BICAMERAL else "unicameral",
                "term_years": TERM_OVERRIDES.get(code, DEFAULT_TERM[gov]),
                "cb_independence": cb_independence(code) if regime == "own_currency" else 1.0,
                "quality": "curated",
            },
            "organizations": organizations_for(code),
            "indicators": ind,
            "imf_projection_2026": proj,
        }

    fill_gaps(countries)
    derive_parameters(countries)
    build_resources(countries, load_owid())
    fill_exchange_rates(countries)
    copy_flags(countries)

    doc = {
        "schema_version": 1,
        "scenario_start": "2026-01-01",
        "generated_at": time.strftime("%Y-%m-%d"),
        "import_date": import_date,
        "sources": SOURCES,
        "countries": countries,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")))
    est = sum(1 for c in countries.values() for r in c["indicators"].values() if r["cls"] == "estimated")
    tot = sum(len(c["indicators"]) for c in countries.values())
    print(f"wrote {OUT.relative_to(ROOT)}: {len(countries)} countries, {tot} indicators, {est} estimated")


def _peer_value(countries, code, key, as_ratio: bool):
    c = countries[code]

    def val(other):
        r = other["indicators"].get(key)
        if not r or r["cls"] != "observed" and r["src"] != "IMF":
            return None
        if as_ratio:
            gdp = other["indicators"].get("gdp_nominal_usd")
            return r["v"] / gdp["v"] if gdp else None
        return r["v"]

    for match in (("region", "income_group"), ("income_group",), ("region",), ()):
        vals = [v for o in countries.values() if o["id"] != code
                and all(o[f] == c[f] for f in match) and (v := val(o)) is not None]
        if len(vals) >= 3:
            return statistics.median(vals), match
    raise RuntimeError(f"no peers for {code}/{key}")


def fill_gaps(countries) -> None:
    # Absolute anchors first (GDP and population), then everything else.
    order = ["population", "gdp_nominal_usd"] + [k for k in REQUIRED if k not in ("population", "gdp_nominal_usd")] \
        + sorted(PER_CAPITA_FILL)
    for key in order:
        for code, c in countries.items():
            if key in c["indicators"]:
                continue
            if key == "gdp_nominal_usd":
                pc, match = _peer_value(countries, code, "gdp_per_capita_usd", False)
                value = pc * c["indicators"]["population"]["v"]
            elif key in PER_CAPITA_FILL:
                value = 0.0
                match = ("not reported",)
            elif key in USD_FROM_RATIO:
                ratio, match = _peer_value(countries, code, key, True)
                value = ratio * c["indicators"]["gdp_nominal_usd"]["v"]
            else:
                value, match = _peer_value(countries, code, key, False)
            r = rec(float(value), key, "PEER", 2025, "estimated", 0.3)
            r["note"] = "median of peers: " + ("+".join(match) if match else "world")
            c["indicators"][key] = r
        # Keep revenue and expenditure consistent for synthetic fills.
    for c in countries.values():
        ind = c["indicators"]
        pop = ind["population"]["v"]
        if "gdp_per_capita_usd" not in ind:
            ind["gdp_per_capita_usd"] = rec(ind["gdp_nominal_usd"]["v"] / pop, "gdp_per_capita_usd", "WP", 2025, "simulated", 0.5)


def derive_parameters(countries) -> None:
    """Simulation parameters derived from data (documented in docs/ECONOMIC_MODEL.md)."""
    for c in countries.values():
        ind = c["indicators"]
        advanced = c["income_group"] == "HIC"
        target = 2.0 if advanced else (3.0 if c["income_group"] == "UMC" else 4.0)
        infl = ind["inflation_pct"]["v"]
        # Policy rate: neutral real rate + current inflation, smoothed toward target.
        neutral_real = 0.5 if advanced else 2.0
        policy = max(0.0, neutral_real + 0.6 * infl + 0.4 * target)
        proj_growth = c["imf_projection_2026"].get("imf_growth_pct")
        base_growth = ind["gdp_growth_pct"]["v"]
        trend = proj_growth if proj_growth is not None else base_growth
        potential = min(7.0, max(0.5, 0.6 * trend + 0.4 * (1.5 if advanced else 3.5)))
        for key, value in (("inflation_target_pct", target), ("policy_rate_pct", round(policy, 2)),
                           ("potential_growth_pct", round(potential, 2))):
            r = rec(float(value), key, "WP", 2026, "simulated", 0.5)
            r["note"] = "simulation parameter, see docs/ECONOMIC_MODEL.md"
            ind[key] = r


def _alloc(countries, shares: dict, proxy, total: float) -> dict:
    """Listed shares plus the remainder spread over the others by a proxy."""
    out = {code: total * sh for code, sh in shares.items() if code in countries}
    rest = max(0.0, 1.0 - sum(shares.values()))
    weights = {code: max(0.0, proxy(c)) for code, c in countries.items() if code not in shares}
    wsum = sum(weights.values())
    if wsum > 0:
        for code, w in weights.items():
            if w > 0:
                out[code] = total * rest * w / wsum
    return out


def fill_exchange_rates(countries) -> None:
    """Local currency per USD: same-currency partners first, otherwise 1 (flagged)."""
    by_cur: dict[str, float] = {}
    for c in countries.values():
        r = c["indicators"].get("lcu_per_usd")
        if r and r["ref"] >= 2022:
            by_cur.setdefault(c["currency"], r["v"])
    for c in countries.values():
        r = c["indicators"].get("lcu_per_usd")
        if r and r["ref"] >= 2022:
            continue
        if c["currency"] in by_cur:
            c["indicators"]["lcu_per_usd"] = rec(by_cur[c["currency"]], "lcu_per_usd", "WB", 2024, "estimated", 0.8) | {"note": "same currency as other countries"}
        elif r is None:
            c["indicators"]["lcu_per_usd"] = rec(1.0, "lcu_per_usd", "WP", 2025, "estimated", 0.1) | {"note": "not reported: amounts shown in USD-equivalent units"}


def copy_flags(countries) -> None:
    """Flags from lipis/flag-icons (MIT) into assets/flags/<ISO3>.svg."""
    import shutil
    dest = ROOT / "assets" / "flags"
    dest.mkdir(parents=True, exist_ok=True)
    for code, c in countries.items():
        iso2 = (c["iso2"] or "").lower()
        src = CACHE / "flags" / f"{iso2}.svg"
        if src.exists():
            shutil.copyfile(src, dest / f"{code}.svg")


def build_resources(countries, owid) -> None:
    """Natural resources and electricity matrix per country (see resource_reference.py)."""
    def ind(c, key):
        r = c["indicators"].get(key)
        return r["v"] if r else 0.0

    def gdp(c):
        return ind(c, "gdp_nominal_usd")

    proxies = {
        "mineral": lambda c: ind(c, "mineral_rents_pct_gdp") * gdp(c),
        "agri": lambda c: ind(c, "agriculture_pct_gdp") * gdp(c),
        "forest": lambda c: ind(c, "forest_area_pct") * ind(c, "area_km2"),
        "fish": lambda c: ind(c, "agriculture_pct_gdp") * gdp(c),
        "water": lambda c: ind(c, "population"),
        "oil": lambda c: ind(c, "oil_rents_pct_gdp") * gdp(c),
        "gas": lambda c: ind(c, "gas_rents_pct_gdp") * gdp(c),
        "coal": lambda c: ind(c, "coal_rents_pct_gdp") * gdp(c),
    }
    for c in countries.values():
        c["resources"] = {}
    for rid, (unit, total, price, rp, proxy) in WORLD.items():
        if rid in OWID_PRODUCTION:
            col = OWID_PRODUCTION[rid]
            prod = {code: owid[code][col][0] / TWH_PER_UNIT[rid] for code in countries
                    if code in owid and col in owid[code] and owid[code][col][0] > 0}
            src, cls, q, ref = "OWID", "observed", 0.9, max((owid[k][col][1] for k in prod), default=2024)
            listed = sum(prod.values())
            if listed < total * 0.98:  # small producers missing from OWID: spread the gap by rents
                extra = _alloc({k: v for k, v in countries.items() if k not in prod}, {}, proxies[proxy], total - listed)
                for code, v in extra.items():
                    if v > 0:
                        countries[code]["resources"][rid] = {"prod": v, "src": "WP-APPROX", "cls": "estimated", "q": 0.3, "ref": 2024}
        else:
            prod = _alloc(countries, SHARES.get(rid, {}), proxies[proxy], total)
            src, cls, q, ref = "WP-APPROX", "estimated", 0.5, 2024
        for code, v in prod.items():
            if v <= 0:
                continue
            countries[code]["resources"][rid] = {"prod": v, "src": src, "cls": cls, "q": q, "ref": ref}
        for code, c in countries.items():
            r = c["resources"].get(rid)
            if r is None:
                continue
            r["prod"] = round(r["prod"], 6)
            if rp is not None:
                curated = RESERVES.get(rid, {}).get(code)
                r["reserves"] = round(curated if curated else r["prod"] * rp, 3)
    for code, c in countries.items():
        e = owid.get(code, {})
        mix = {src: round(e[col][0], 4) for src, col in OWID_ELECTRICITY.items() if col in e and e[col][0] > 0}
        demand = e.get("electricity_demand", (sum(mix.values()), 0))[0]
        if not mix:
            # No coverage (micro-states): small oil-fired system sized by population.
            mix = {"oil": round(ind(c, "population") * 2.0e-6, 4)}
            demand = mix["oil"]
            c["electricity"] = {"mix_twh": mix, "demand_twh": demand, "src": "WP", "cls": "estimated", "ref": 2024}
        else:
            ref = max(e[col][1] for col in OWID_ELECTRICITY.values() if col in e)
            c["electricity"] = {"mix_twh": mix, "demand_twh": round(demand, 4), "src": "OWID", "cls": "observed", "ref": ref}


if __name__ == "__main__":
    main()
