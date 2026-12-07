"""Curated institutional reference data for the 195 playable countries.

The economic indicators come from public APIs (see sources.py). The fields in
this file are institutional classifications that no single public API provides
in machine-readable form. They are curated by the project, simplified for game
purposes, and exported with quality="curated" so the game never presents them
as official statistics. Review them before each data release (docs/DATA.md).

Classifications reflect the situation known at the end of 2025 / start of 2026.
"""

# 193 UN member states (ISO 3166-1 alpha-3) + 2 observer states.
UN_MEMBERS = """
AFG ALB DZA AND AGO ATG ARG ARM AUS AUT AZE BHS BHR BGD BRB BLR BEL BLZ BEN BTN
BOL BIH BWA BRA BRN BGR BFA BDI CPV KHM CMR CAN CAF TCD CHL CHN COL COM COG CRI
CIV HRV CUB CYP CZE PRK COD DNK DJI DMA DOM ECU EGY SLV GNQ ERI EST SWZ ETH FJI
FIN FRA GAB GMB GEO DEU GHA GRC GRD GTM GIN GNB GUY HTI HND HUN ISL IND IDN IRN
IRQ IRL ISR ITA JAM JPN JOR KAZ KEN KIR KWT KGZ LAO LVA LBN LSO LBR LBY LIE LTU
LUX MDG MWI MYS MDV MLI MLT MHL MRT MUS MEX FSM MCO MNG MNE MAR MOZ MMR NAM NRU
NPL NLD NZL NIC NER NGA MKD NOR OMN PAK PLW PAN PNG PRY PER PHL POL PRT QAT KOR
MDA ROU RUS RWA KNA LCA VCT WSM SMR STP SAU SEN SRB SYC SLE SGP SVK SVN SLB SOM
ZAF SSD ESP LKA SDN SUR SWE CHE SYR TJK THA TLS TGO TON TTO TUN TUR TKM TUV UGA
UKR ARE GBR TZA USA URY UZB VUT VEN VNM YEM ZMB ZWE
""".split()

OBSERVER_STATES = ["PSE", "VAT"]

PLAYABLE = UN_MEMBERS + OBSERVER_STATES

# --- Government system -------------------------------------------------------
_GOV = {
    "presidential": """
        ARG BEN BOL BRA BDI CMR CHL COL CRI CYP DOM ECU SLV GNQ GAB GHA GTM GUY
        HND IDN KEN KOR LBR MWI MDV MEX FSM NIC NGA PAN PLW PRY PER PHL SLE KIR
        SYC SSD SUR TJK TKM UGA USA URY UZB VEN ZMB ZWE AGO AZE BLR KAZ CIV TUR
        TCD COM DJI TZA MOZ RWA MRT TUN GMB KGZ NAM DZA EGY CAF""",
    "parliamentary": """
        ALB ARM AUT BGD BWA DEU DMA EST ETH FJI FIN GRC HUN IND IRQ ISR ITA LVA
        LBN MLT MHL MUS MNE NRU NPL MKD PAK SMR SGP SVK SVN ZAF TTO VUT SRB MDA
        GEO IRL CZE CHE BIH ISL CPV SOM HRV BGR POL BRB WSM TGO""",
    "semi_presidential": """
        FRA PRT ROU LTU UKR RUS LKA MNG TLS PSE SEN STP COG COD""",
    "constitutional_monarchy": """
        AND ATG AUS BHS BLZ BEL BTN KHM CAN DNK GRD JAM JPN JOR LSO LIE LUX MYS
        MCO MAR NLD NZL NOR PNG KNA LCA VCT SLB ESP SWE THA TON TUV GBR BHR""",
    "absolute_monarchy": "SAU OMN QAT BRN ARE SWZ KWT",
    "one_party": "CHN CUB LAO PRK VNM ERI",
    "theocracy": "AFG IRN VAT",
    "transitional": "BFA MLI NER GIN SDN MMR GNB MDG LBY SYR YEM HTI",
}
GOV_SYSTEM = {code: system for system, codes in _GOV.items() for code in codes.split()}

# Countries whose national legislature has two chambers (simplified).
BICAMERAL = set("""
USA BRA ARG MEX CHL COL BOL PRY URY DOM HTI JAM TTO BHS BRB BLZ ATG GRD LCA CAN
GBR FRA DEU ITA ESP NLD BEL AUT CHE IRL POL CZE ROU SVN BIH RUS KAZ UZB JPN IND
PAK AUS MYS THA PHL NPL BTN JOR BHR EGY MAR DZA TUN NGA ZAF KEN ETH ZWE NAM LSO
SWZ MDG GAB CMR COG COD CIV BDI RWA LBR SSD SOM YEM BLR KHM TJK PLW FSM
""".split())

# Head-of-government / main election term in years (default by system below).
TERM_OVERRIDES = {
    "USA": 4, "BRA": 4, "ARG": 4, "COL": 4, "CHL": 4, "CRI": 4, "ECU": 4, "BOL": 5,
    "MEX": 6, "VEN": 6, "RUS": 6, "FRA": 5, "PRT": 5, "KOR": 5, "PHL": 6, "IDN": 5,
    "CHN": 5, "VNM": 5, "TUR": 5, "IRN": 4, "EGY": 6, "KAZ": 7, "UZB": 7, "TJK": 7,
    "AUS": 3, "NZL": 3, "SWE": 4, "DEU": 4, "JPN": 4, "GBR": 5, "CAN": 4, "IND": 5,
    "ITA": 5, "ESP": 4, "POL": 4, "UKR": 5, "ZAF": 5, "NGA": 4, "KEN": 5, "USA_": 4,
}
DEFAULT_TERM = {
    "presidential": 5, "parliamentary": 4, "semi_presidential": 5,
    "constitutional_monarchy": 4, "absolute_monarchy": 0, "one_party": 5,
    "theocracy": 0, "transitional": 0,
}

# --- Currency ------------------------------------------------------------------
# Currency unions: the member has no independent policy rate in the game.
CURRENCY_UNIONS = {
    "EUR": "AUT BEL HRV CYP EST FIN FRA DEU GRC IRL ITA LVA LTU LUX MLT NLD PRT SVK SVN ESP",
    "XOF": "BEN BFA CIV GNB MLI NER SEN TGO",
    "XAF": "CMR CAF TCD COG GNQ GAB",
    "XCD": "ATG DMA GRD KNA LCA VCT",
}
# Countries that use another country's currency without a seat in its central bank.
FOREIGN_CURRENCY = {
    "AND": "EUR", "MCO": "EUR", "SMR": "EUR", "VAT": "EUR", "MNE": "EUR",
    "ECU": "USD", "SLV": "USD", "PAN": "USD", "PLW": "USD", "MHL": "USD", "FSM": "USD",
    "TLS": "USD", "KIR": "AUD", "NRU": "AUD", "TUV": "AUD", "LIE": "CHF", "PSE": "ILS",
}
OWN_CURRENCY = {
    "AFG": "AFN", "ALB": "ALL", "DZA": "DZD", "AGO": "AOA", "ARG": "ARS", "ARM": "AMD",
    "AUS": "AUD", "AZE": "AZN", "BHS": "BSD", "BHR": "BHD", "BGD": "BDT", "BRB": "BBD",
    "BLR": "BYN", "BLZ": "BZD", "BTN": "BTN", "BOL": "BOB", "BIH": "BAM", "BWA": "BWP",
    "BRA": "BRL", "BRN": "BND", "BGR": "BGN", "BDI": "BIF", "CPV": "CVE", "KHM": "KHR",
    "CAN": "CAD", "CHL": "CLP", "CHN": "CNY", "COL": "COP", "COM": "KMF", "CRI": "CRC",
    "CUB": "CUP", "CZE": "CZK", "PRK": "KPW", "COD": "CDF", "DNK": "DKK", "DJI": "DJF",
    "DOM": "DOP", "EGY": "EGP", "ERI": "ERN", "SWZ": "SZL", "ETH": "ETB", "FJI": "FJD",
    "GMB": "GMD", "GEO": "GEL", "GHA": "GHS", "GTM": "GTQ", "GIN": "GNF", "GUY": "GYD",
    "HTI": "HTG", "HND": "HNL", "HUN": "HUF", "ISL": "ISK", "IND": "INR", "IDN": "IDR",
    "IRN": "IRR", "IRQ": "IQD", "ISR": "ILS", "JAM": "JMD", "JPN": "JPY", "JOR": "JOD",
    "KAZ": "KZT", "KEN": "KES", "KWT": "KWD", "KGZ": "KGS", "LAO": "LAK", "LBN": "LBP",
    "LSO": "LSL", "LBR": "LRD", "LBY": "LYD", "MDG": "MGA", "MWI": "MWK", "MYS": "MYR",
    "MDV": "MVR", "MRT": "MRU", "MUS": "MUR", "MEX": "MXN", "MNG": "MNT", "MAR": "MAD",
    "MOZ": "MZN", "MMR": "MMK", "NAM": "NAD", "NPL": "NPR", "NZL": "NZD", "NIC": "NIO",
    "NGA": "NGN", "MKD": "MKD", "NOR": "NOK", "OMN": "OMR", "PAK": "PKR", "PNG": "PGK",
    "PRY": "PYG", "PER": "PEN", "PHL": "PHP", "POL": "PLN", "QAT": "QAR", "KOR": "KRW",
    "MDA": "MDL", "ROU": "RON", "RUS": "RUB", "RWA": "RWF", "WSM": "WST", "STP": "STN",
    "SAU": "SAR", "SRB": "RSD", "SYC": "SCR", "SLE": "SLE", "SGP": "SGD", "SLB": "SBD",
    "SOM": "SOS", "ZAF": "ZAR", "SSD": "SSP", "LKA": "LKR", "SDN": "SDG", "SUR": "SRD",
    "SWE": "SEK", "CHE": "CHF", "SYR": "SYP", "TJK": "TJS", "THA": "THB", "TON": "TOP",
    "TTO": "TTD", "TUN": "TND", "TUR": "TRY", "TKM": "TMT", "UGA": "UGX", "UKR": "UAH",
    "ARE": "AED", "GBR": "GBP", "TZA": "TZS", "USA": "USD", "URY": "UYU", "UZB": "UZS",
    "VUT": "VUV", "VEN": "VES", "VNM": "VND", "YEM": "YER", "ZMB": "ZMW", "ZWE": "ZWG",
}

# Central-bank de facto independence (0..1), simplified. Default by group below.
CB_INDEPENDENCE_HIGH = set("""
USA GBR CAN AUS NZL JPN KOR CHE SWE NOR DNK ISL CZE POL HUN ROU ISR CHL BRA MEX COL
PER URY ZAF SGP PHL THA IDN IND MYS GEO ARM KAZ MDA ALB SRB MKD BIH NAM BWA KEN GHA
CRI DOM GTM JAM PRY
""".split())
CB_INDEPENDENCE_LOW = set("""
CHN CUB PRK LAO VNM ERI VEN IRN AFG SYR SDN SSD LBY YEM MMR ZWE TKM BLR ARG TUR
SAU OMN QAT BRN ARE KWT BHR SWZ HTI
""".split())

# Membership in a few international organizations (seed for the diplomacy module).
ORGANIZATIONS = {
    "EU": "AUT BEL BGR HRV CYP CZE DNK EST FIN FRA DEU GRC HUN IRL ITA LVA LTU LUX MLT NLD POL PRT ROU SVK SVN ESP SWE",
    "NATO": "ALB BEL BGR CAN HRV CZE DNK EST FIN FRA DEU GRC HUN ISL ITA LVA LTU LUX MNE NLD MKD NOR POL PRT ROU SVK SVN ESP SWE TUR GBR USA",
    "G7": "CAN FRA DEU ITA JPN GBR USA",
    "G20": "ARG AUS BRA CAN CHN FRA DEU IND IDN ITA JPN KOR MEX RUS SAU ZAF TUR GBR USA",
    "BRICS": "BRA RUS IND CHN ZAF EGY ETH IRN ARE IDN",
    "MERCOSUR": "ARG BRA PRY URY BOL",
    "ASEAN": "BRN KHM IDN LAO MYS MMR PHL SGP THA VNM TLS",
    "AU": " ".join(c for c in "DZA AGO BEN BWA BFA BDI CPV CMR CAF TCD COM COG COD CIV DJI EGY GNQ ERI SWZ ETH GAB GMB GHA GIN GNB KEN LSO LBR LBY MDG MWI MLI MRT MUS MAR MOZ NAM NER NGA RWA STP SEN SYC SLE SOM ZAF SSD SDN TZA TGO TUN UGA ZMB ZWE".split()),
    "OPEC": "DZA COG GNQ GAB IRN IRQ KWT LBY NGA SAU ARE VEN",
    "USMCA": "USA MEX CAN",
    "GCC": "BHR KWT OMN QAT SAU ARE",
}


def currency_for(code: str) -> tuple[str, str]:
    """Return (currency_code, monetary_regime)."""
    for cur, members in CURRENCY_UNIONS.items():
        if code in members.split():
            return cur, "currency_union"
    if code in FOREIGN_CURRENCY:
        return FOREIGN_CURRENCY[code], "foreign_currency"
    return OWN_CURRENCY[code], "own_currency"


def cb_independence(code: str) -> float:
    if code in CB_INDEPENDENCE_HIGH:
        return 0.85
    if code in CB_INDEPENDENCE_LOW:
        return 0.15
    return 0.5


def organizations_for(code: str) -> list[str]:
    return sorted(org for org, members in ORGANIZATIONS.items() if code in members.split())
