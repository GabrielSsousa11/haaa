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
from fetch_sources import IMF_INDICATORS, WB_INDICATORS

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
]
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
    return meta, data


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
    order = ["population", "gdp_nominal_usd"] + [k for k in REQUIRED if k not in ("population", "gdp_nominal_usd")]
    for key in order:
        for code, c in countries.items():
            if key in c["indicators"]:
                continue
            if key == "gdp_nominal_usd":
                pc, match = _peer_value(countries, code, "gdp_per_capita_usd", False)
                value = pc * c["indicators"]["population"]["v"]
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


if __name__ == "__main__":
    main()
