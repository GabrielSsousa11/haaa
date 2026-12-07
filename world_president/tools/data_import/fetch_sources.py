"""Download raw public data into tools/data_import/cache/ (not committed).

Sources (all free, public):
  * World Bank WDI API  - https://api.worldbank.org/v2  (CC BY 4.0)
  * IMF World Economic Outlook DataMapper API - https://www.imf.org/external/datamapper
    (IMF data terms: free reuse with attribution)
  * UNDP Human Development Report composite indices (CC BY 3.0 IGO)
  * Natural Earth admin-0 countries 1:50m (public domain)

Usage:  python3 tools/data_import/fetch_sources.py [--force]
"""
from __future__ import annotations

import json
import sys
import time
import subprocess
from pathlib import Path

CACHE = Path(__file__).resolve().parent / "cache"

WB_INDICATORS = {
    "population": "SP.POP.TOTL",
    "gdp_nominal_usd": "NY.GDP.MKTP.CD",
    "gdp_ppp_usd": "NY.GDP.MKTP.PP.CD",
    "gdp_per_capita_usd": "NY.GDP.PCAP.CD",
    "gdp_growth_pct": "NY.GDP.MKTP.KD.ZG",
    "inflation_pct": "FP.CPI.TOTL.ZG",
    "unemployment_pct": "SL.UEM.TOTL.ZS",
    "reserves_usd": "FI.RES.TOTL.CD",
    "exports_usd": "NE.EXP.GNFS.CD",
    "imports_usd": "NE.IMP.GNFS.CD",
    "gini": "SI.POV.GINI",
    "poverty_pct": "SI.POV.DDAY",
    "life_expectancy": "SP.DYN.LE00.IN",
    "urbanization_pct": "SP.URB.TOTL.IN.ZS",
    "area_km2": "AG.SRF.TOTL.K2",
    "consumption_pct_gdp": "NE.CON.PRVT.ZS",
    "investment_pct_gdp": "NE.GDI.TOTL.ZS",
    "gov_consumption_pct_gdp": "NE.CON.GOVT.ZS",
    "military_pct_gdp": "MS.MIL.XPND.GD.ZS",
    "lending_rate_pct": "FR.INR.LEND",
    "pop_growth_pct": "SP.POP.GROW",
    "pop_0_14_pct": "SP.POP.0014.TO.ZS",
    "pop_65_up_pct": "SP.POP.65UP.TO.ZS",
    "electricity_access_pct": "EG.ELC.ACCS.ZS",
    "natural_resource_rents_pct_gdp": "NY.GDP.TOTL.RT.ZS",
    "industry_pct_gdp": "NV.IND.TOTL.ZS",
    "agriculture_pct_gdp": "NV.AGR.TOTL.ZS",
    "co2_per_capita": "EN.GHG.CO2.PC.CE.AR5",
    "interest_pct_revenue": "GC.XPN.INTP.RV.ZS",
    "central_revenue_pct_gdp": "GC.REV.XGRT.GD.ZS",
}

IMF_INDICATORS = {
    "imf_debt_pct_gdp": "GGXWDG_NGDP",
    "imf_revenue_pct_gdp": "rev",
    "imf_expenditure_pct_gdp": "exp",
    "imf_growth_pct": "NGDP_RPCH",
    "imf_inflation_pct": "PCPIPCH",
    "imf_unemployment_pct": "LUR",
    "imf_gdp_usd_bn": "NGDPD",
}

UNDP_URL = "https://hdr.undp.org/sites/default/files/2025_HDR/HDR25_Composite_indices_complete_time_series.csv"
NE_URL = ("https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/"
          "geojson/ne_50m_admin_0_countries.geojson")


def _get(url: str, retries: int = 4) -> bytes:
    """Download with the system curl (honours the proxy CA bundle), with backoff."""
    for attempt in range(retries):
        proc = subprocess.run(["curl", "-sS", "-f", "-L", "-m", "180", url], capture_output=True)
        if proc.returncode == 0:
            return proc.stdout
        if attempt == retries - 1:
            raise RuntimeError(f"download failed: {url}: {proc.stderr.decode(errors='replace')}")
        wait = 2 ** (attempt + 1)
        print(f"  retry in {wait}s")
        time.sleep(wait)
    raise RuntimeError("unreachable")


def _save(name: str, data: bytes, force: bool) -> None:
    path = CACHE / name
    path.write_bytes(data)
    print(f"  saved {path.name} ({len(data)//1024} KiB)")


def main() -> None:
    force = "--force" in sys.argv
    CACHE.mkdir(exist_ok=True)

    def need(name: str) -> bool:
        return force or not (CACHE / name).exists()

    if need("wb_countries.json"):
        print("World Bank country metadata")
        _save("wb_countries.json", _get("https://api.worldbank.org/v2/country?format=json&per_page=400"), force)

    for key, code in WB_INDICATORS.items():
        name = f"wb_{key}.json"
        if need(name):
            print(f"World Bank {code}")
            # mrnev=1: most recent non-empty value per country.
            url = f"https://api.worldbank.org/v2/country/all/indicator/{code}?format=json&mrnev=1&per_page=20000"
            _save(name, _get(url), force)

    for key, code in IMF_INDICATORS.items():
        name = f"{key}.json"
        if need(name):
            print(f"IMF WEO {code}")
            _save(name, _get(f"https://www.imf.org/external/datamapper/api/v1/{code}?periods=2024,2025,2026"), force)

    if need("undp_hdr.csv"):
        print("UNDP HDR")
        _save("undp_hdr.csv", _get(UNDP_URL), force)

    if need("ne_50m_admin_0.geojson"):
        print("Natural Earth 1:50m")
        _save("ne_50m_admin_0.geojson", _get(NE_URL), force)

    stamp = {"fetched_at": time.strftime("%Y-%m-%d")}
    (CACHE / "fetch_stamp.json").write_text(json.dumps(stamp))
    print("done")


if __name__ == "__main__":
    main()
