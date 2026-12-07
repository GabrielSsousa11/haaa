"""Reference endowments for natural resources (Marco 2).

Oil, gas and coal production come from the Our World in Data energy dataset
(observed). For metals, minerals and agricultural goods there is no single free
machine-readable source with full coverage, so this module keeps APPROXIMATE
world production totals and producer shares rounded from public summaries
(USGS Mineral Commodity Summaries, FAO statistics). They are exported with
class "estimated" and source "WP-APPROX" and are never shown as official
figures. Unlisted countries receive the remaining share in proportion to a
proxy (mineral rents, agriculture value added, forest area).

Units: world_production is per year in the unit given; ref_price_usd is per unit.
"""

# id: (unit, world_production, ref_price_usd, reserves_to_production_years or None for renewable, proxy)
WORLD = {
    "oil":         ("Mbbl", 30000.0, 75.0e6, 30, "oil"),
    "natural_gas": ("bcm", 4100.0, 300.0e6, 40, "gas"),
    "coal":        ("Mt", 9000.0, 120.0e6, 120, "coal"),
    "iron_ore":    ("Mt", 2500.0, 100.0e6, 70, "mineral"),
    "copper":      ("kt", 23000.0, 9.0e6, 40, "mineral"),
    "gold":        ("t", 3300.0, 110.0e6, 20, "mineral"),
    "silver":      ("t", 25000.0, 1.2e6, 22, "mineral"),
    "lithium":     ("kt", 240.0, 55.0e6, 120, "mineral"),
    "uranium":     ("t", 60000.0, 0.19e6, 90, "mineral"),
    "nickel":      ("kt", 3700.0, 16.0e6, 35, "mineral"),
    "bauxite":     ("Mt", 450.0, 65.0e6, 70, "mineral"),
    "rare_earths": ("kt", 390.0, 8.0e6, 200, "mineral"),
    "cobalt":      ("kt", 290.0, 30.0e6, 40, "mineral"),
    "phosphate":   ("Mt", 240.0, 100.0e6, 250, "mineral"),
    "potash":      ("Mt", 45.0, 300.0e6, 100, "mineral"),
    "timber":      ("Mm3", 4000.0, 45.0e6, None, "forest"),
    "water":       ("km3", 4000.0, 0.0, None, "water"),
    "wheat":       ("Mt", 790.0, 230.0e6, None, "agri"),
    "corn":        ("Mt", 1220.0, 190.0e6, None, "agri"),
    "rice":        ("Mt", 530.0, 450.0e6, None, "agri"),
    "soy":         ("Mt", 420.0, 400.0e6, None, "agri"),
    "coffee":      ("Mt", 10.5, 6000.0e6, None, "agri"),
    "sugar":       ("Mt", 180.0, 450.0e6, None, "agri"),
    "cotton":      ("Mt", 25.0, 1700.0e6, None, "agri"),
    "meat":        ("Mt", 360.0, 3500.0e6, None, "agri"),
    "fish":        ("Mt", 180.0, 2000.0e6, None, "fish"),
}

SHARES = {
    "iron_ore": {"AUS": .37, "BRA": .17, "CHN": .11, "IND": .11, "RUS": .035, "IRN": .04, "CAN": .022,
                 "ZAF": .025, "UKR": .02, "KAZ": .01, "SWE": .014, "USA": .019},
    "copper": {"CHL": .235, "COD": .144, "PER": .113, "CHN": .078, "USA": .048, "IDN": .048, "RUS": .042,
               "AUS": .035, "KAZ": .03, "MEX": .03, "ZMB": .03, "CAN": .018, "POL": .017},
    "gold": {"CHN": .11, "RUS": .095, "AUS": .087, "CAN": .061, "USA": .048, "GHA": .04, "MEX": .04,
             "KAZ": .039, "UZB": .036, "PER": .03, "IDN": .03, "BRA": .02, "ZAF": .03, "SDN": .025, "MLI": .02},
    "silver": {"MEX": .25, "CHN": .135, "PER": .125, "BOL": .057, "CHL": .055, "POL": .05, "RUS": .049,
               "AUS": .038, "USA": .043, "ARG": .03, "KAZ": .04},
    "lithium": {"AUS": .37, "CHL": .2, "CHN": .17, "ZWE": .09, "ARG": .075, "BRA": .04, "CAN": .02, "USA": .01},
    "uranium": {"KAZ": .38, "CAN": .16, "NAM": .12, "AUS": .08, "UZB": .07, "RUS": .05, "NER": .04,
                "CHN": .03, "IND": .015, "ZAF": .01, "UKR": .01, "USA": .01},
    "nickel": {"IDN": .59, "PHL": .09, "RUS": .055, "CAN": .05, "CHN": .03, "AUS": .02, "BRA": .02},
    "bauxite": {"GIN": .29, "AUS": .22, "CHN": .2, "BRA": .07, "IND": .05, "IDN": .04, "JAM": .01,
                "RUS": .015, "KAZ": .01, "SAU": .01, "VNM": .01},
    "rare_earths": {"CHN": .69, "USA": .115, "MMR": .08, "AUS": .033, "THA": .03, "NGA": .03, "IND": .007,
                    "RUS": .007, "MDG": .005, "VNM": .003, "BRA": .001},
    "cobalt": {"COD": .76, "IDN": .1, "RUS": .03, "AUS": .01, "PHL": .013, "CUB": .01, "CAN": .013,
               "MDG": .01, "PNG": .01, "TUR": .01, "CHN": .008},
    "phosphate": {"CHN": .44, "MAR": .14, "USA": .085, "RUS": .06, "JOR": .04, "SAU": .04, "BRA": .025,
                  "EGY": .02, "PER": .02, "VNM": .02, "TUN": .015, "IND": .01, "ISR": .01, "KAZ": .007},
    "potash": {"CAN": .34, "RUS": .18, "BLR": .17, "CHN": .15, "ISR": .055, "JOR": .04, "DEU": .04,
               "CHL": .02, "LAO": .02, "USA": .01, "ESP": .01},
    "wheat": {"CHN": .177, "IND": .14, "RUS": .105, "USA": .07, "FRA": .045, "CAN": .045, "PAK": .035,
              "UKR": .03, "AUS": .04, "DEU": .028, "TUR": .025, "ARG": .02, "KAZ": .02, "GBR": .018,
              "IRN": .015, "POL": .016, "EGY": .012, "ROU": .013},
    "corn": {"USA": .31, "CHN": .24, "BRA": .1, "ARG": .045, "UKR": .025, "IND": .03, "MEX": .022,
             "ZAF": .013, "IDN": .02, "RUS": .012, "CAN": .012, "FRA": .012, "NGA": .01, "ROU": .007},
    "rice": {"CHN": .27, "IND": .26, "BGD": .07, "IDN": .065, "VNM": .055, "THA": .04, "MMR": .025,
             "PHL": .025, "PAK": .018, "JPN": .015, "BRA": .015, "KHM": .012, "USA": .013, "NGA": .01,
             "EGY": .009, "KOR": .008, "NPL": .008, "LKA": .005},
    "soy": {"BRA": .40, "USA": .28, "ARG": .12, "CHN": .05, "IND": .03, "PRY": .025, "CAN": .016,
            "RUS": .015, "BOL": .008, "UKR": .01, "URY": .007},
    "coffee": {"BRA": .37, "VNM": .17, "COL": .07, "IDN": .07, "ETH": .05, "HND": .035, "PER": .025,
               "IND": .035, "UGA": .04, "MEX": .02, "GTM": .02, "NIC": .015, "LAO": .01, "CIV": .01,
               "KEN": .005, "TZA": .005, "CRI": .007},
    "sugar": {"BRA": .23, "IND": .18, "THA": .06, "CHN": .055, "USA": .045, "PAK": .04, "MEX": .035,
              "RUS": .035, "FRA": .025, "AUS": .025, "DEU": .02, "EGY": .015, "GTM": .015, "TUR": .015, "POL": .012},
    "cotton": {"CHN": .24, "IND": .22, "BRA": .14, "USA": .11, "PAK": .05, "AUS": .045, "TUR": .035,
               "UZB": .03, "BFA": .01, "MLI": .01, "GRC": .01, "ARG": .01, "BEN": .01, "TKM": .01, "CIV": .01},
    "meat": {"CHN": .27, "USA": .13, "BRA": .085, "RUS": .04, "DEU": .02, "MEX": .02, "ARG": .017,
             "ESP": .02, "IND": .025, "FRA": .015, "VNM": .015, "CAN": .015, "AUS": .015, "POL": .014,
             "TUR": .01, "GBR": .011, "JPN": .011, "ZAF": .01, "NLD": .008, "COL": .008, "PHL": .01,
             "IDN": .015, "THA": .01, "PAK": .015},
    "fish": {"CHN": .36, "IDN": .12, "IND": .09, "VNM": .05, "PER": .03, "RUS": .03, "USA": .025,
             "BGD": .03, "NOR": .02, "JPN": .02, "PHL": .025, "CHL": .02, "MMR": .015, "THA": .015,
             "EGY": .01, "KOR": .01, "MEX": .01, "MYS": .01, "ECU": .008, "BRA": .008, "ISL": .007, "MAR": .008},
}

# Proved reserves where the reserves-to-production default would be misleading.
# Oil: billion barrels -> Mbbl; gas: trillion m3 -> bcm (approximate, public summaries).
RESERVES = {
    "oil": {code: v * 1000.0 for code, v in {
        "VEN": 303, "SAU": 267, "IRN": 209, "CAN": 168, "IRQ": 145, "ARE": 113, "KWT": 102, "RUS": 80,
        "USA": 55, "LBY": 48, "NGA": 37, "KAZ": 30, "QAT": 25, "CHN": 26, "BRA": 15}.items()},
    "natural_gas": {code: v * 1000.0 for code, v in {
        "RUS": 47, "IRN": 34, "QAT": 24, "TKM": 14, "USA": 13, "CHN": 8.4, "VEN": 6.3, "SAU": 6,
        "ARE": 6, "NGA": 5.8}.items()},
}

# Energy content used to convert OWID TWh into physical units (approximate).
TWH_PER_UNIT = {"oil": 1.7, "natural_gas": 10.5, "coal": 6.0}
OWID_PRODUCTION = {"oil": "oil_production", "natural_gas": "gas_production", "coal": "coal_production"}
OWID_ELECTRICITY = {
    "hydro": "hydro_electricity", "solar": "solar_electricity", "wind": "wind_electricity",
    "nuclear": "nuclear_electricity", "coal": "coal_electricity", "gas": "gas_electricity",
    "oil": "oil_electricity", "biomass": "biofuel_electricity",
    "geothermal": "other_renewable_exc_biofuel_electricity",
}
