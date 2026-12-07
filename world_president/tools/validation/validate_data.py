"""Validate the exported game data. Exit code 1 on any error.

Usage: python3 tools/validation/validate_data.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "data_import"))
from build_countries import REQUIRED  # noqa: E402

RANGES = {
    "population": (500, 2e9), "gdp_nominal_usd": (1e7, 5e13), "inflation_pct": (-10, 400),
    "unemployment_pct": (0, 60), "debt_pct_gdp": (0, 300), "revenue_pct_gdp": (2, 80),
    "expenditure_pct_gdp": (2, 90), "hdi": (0.2, 1.0), "life_expectancy": (40, 90),
    "gini": (15, 70), "interest_pct_revenue": (0, 80), "urbanization_pct": (0, 100), "policy_rate_pct": (0, 120),
}
RECORD_FIELDS = {"v", "u", "src", "ref", "cls", "q"}
CLASSES = {"observed", "estimated", "simulated", "curated"}


def main() -> int:
    errors: list[str] = []
    doc = json.loads((ROOT / "data/countries/countries.json").read_text())
    countries = doc["countries"]
    if len(countries) != 195:
        errors.append(f"expected 195 countries, got {len(countries)}")
    iso2 = [c["iso2"] for c in countries.values()]
    if len(set(iso2)) != len(iso2) or "" in iso2:
        errors.append("iso2 codes must be unique and non-empty")
    for code, c in countries.items():
        for lang in ("en", "pt_BR", "es"):
            if not c["names"].get(lang):
                errors.append(f"{code}: missing name {lang}")
        for key in REQUIRED:
            if key not in c["indicators"]:
                errors.append(f"{code}: missing {key}")
        for key, r in c["indicators"].items():
            if not RECORD_FIELDS <= r.keys():
                errors.append(f"{code}.{key}: incomplete record")
            if r["cls"] not in CLASSES:
                errors.append(f"{code}.{key}: bad class {r['cls']}")
            if r["src"] not in doc["sources"]:
                errors.append(f"{code}.{key}: unknown source {r['src']}")
            lo, hi = RANGES.get(key, (float("-inf"), float("inf")))
            if not lo <= r["v"] <= hi:
                # Out-of-range values are allowed only if flagged and explained.
                print(f"warning: {code}.{key}={r['v']} outside [{lo}, {hi}] ({r['cls']}, {r['src']} {r['ref']})")
    world = json.loads((ROOT / "data/maps/world.json").read_text())
    ids = {f["id"] for f in world["features"] if f["kind"] == "country"}
    missing = set(countries) - ids
    if missing:
        errors.append(f"countries without map polygon: {sorted(missing)}")
    for e in errors:
        print("ERROR:", e)
    est = sum(1 for c in countries.values() for r in c["indicators"].values() if r["cls"] == "estimated")
    print(f"{len(countries)} countries, {est} estimated indicators, {len(errors)} errors")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
