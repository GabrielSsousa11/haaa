#!/usr/bin/env python3
"""WORLD BUSINESS — real company registry (initial conditions).

Generates data/business/companies.json from the table below and validates it.

Provenance and honesty rules (docs/expansions/BEYOND_POWER_DATA_SOURCES.md):
  * Figures are APPROXIMATE values entered by hand from the companies' public
    annual reports / 10-K / 20-F / integrated reports for the fiscal year
    named in `fy`, rounded and converted to USD bn at the period's average
    exchange rate. They are classified "estimada" (quality 0.6) until each
    line is checked against the filing; the game labels them that way.
  * Market values are rough end-of-2024 references ("estimada").
  * Operations (`ops`) split revenue by country and by the simulation driver
    that moves it (industry output, resource production x price, or nominal
    demand). The split is an ESTIMATE from segment/geographic disclosures,
    simplified to the 195 countries of the game.
  * No logos, no implied sponsorship; everything that happens to these
    companies after 01/01/2026 is simulated and fictional.
  * Taiwan is not one of the game's 195 countries, so TSMC is not imported.

Usage:  python3 tools/data_import/companies_reference.py   (writes + validates)
"""
import json
import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "data", "business", "companies.json")
COUNTRIES = os.path.join(ROOT, "data", "countries", "countries.json")

SRC = "Relatório anual / demonstrações financeiras públicas da empresa"

# fields: id, name, country, sector, subsector, ownership, state_share, listed,
#   ticker, exchange, fy, rev, ni, equity, cash, debt, emp_k, mcap, rd, capex,
#   ops [(country, driver, share)], note, (bank: assets, loans, deposits)
C = []


def add(**k):
    C.append(k)


# ---------------------------------------------------------------- Brazil
add(id="petrobras", name="Petrobras", country="BRA", sector="oil_gas", subsector="exploração, produção e refino",
    ownership="mixed", state_share=0.366, listed=True, ticker="PETR4", exchange="B3", fy="2024",
    rev=91.4, ni=7.5, equity=70, cash=10, debt=60, emp_k=41.6, mcap=85, rd=0.8, capex=16.6,
    ops=[("BRA", "resource:oil", 0.65), ("BRA", "industry:refinery", 0.35)],
    note="União detém maioria do capital votante; participação no capital total aprox. 36,6% (União, BNDES e BNDESPar).")
add(id="vale", name="Vale", country="BRA", sector="mining", subsector="minério de ferro e metais básicos",
    ownership="private", state_share=0.0, listed=True, ticker="VALE3", exchange="B3", fy="2024",
    rev=38.1, ni=5.9, equity=37, cash=5.0, debt=15.5, emp_k=64, mcap=40, rd=0.8, capex=6.4,
    ops=[("BRA", "resource:iron_ore", 0.75), ("BRA", "resource:copper", 0.08), ("CAN", "resource:nickel", 0.12), ("IDN", "resource:nickel", 0.05)],
    note="Empregados próprios; terceirizados não incluídos.")
add(id="embraer", name="Embraer", country="BRA", sector="aerospace", subsector="aeronaves comerciais, executivas e defesa",
    ownership="private", state_share=0.054, listed=True, ticker="EMBR3", exchange="B3", fy="2024",
    rev=6.4, ni=0.35, equity=2.6, cash=2.0, debt=2.8, emp_k=21, mcap=6.5, rd=0.3, capex=0.5,
    ops=[("BRA", "industry:aerospace", 1.0)],
    note="O governo detém golden share; BNDESPar com participação minoritária.")
add(id="weg", name="WEG", country="BRA", sector="technology", subsector="motores, equipamentos elétricos e automação",
    ownership="private", state_share=0.0, listed=True, ticker="WEGE3", exchange="B3", fy="2024",
    rev=7.0, ni=1.06, equity=4.2, cash=1.6, debt=0.7, emp_k=47, mcap=36, rd=0.17, capex=0.45,
    ops=[("BRA", "industry:electrical_equipment", 0.5), ("USA", "industry:electrical_equipment", 0.2), ("MEX", "industry:electrical_equipment", 0.1),
         ("CHN", "industry:electrical_equipment", 0.1), ("DEU", "industry:electrical_equipment", 0.1)])
add(id="ambev", name="Ambev", country="BRA", sector="beverages", subsector="cervejas e refrigerantes",
    ownership="private", state_share=0.0, listed=True, ticker="ABEV3", exchange="B3", fy="2024",
    rev=16.5, ni=2.7, equity=16, cash=4.5, debt=0.5, emp_k=43, mcap=30, rd=0.0, capex=1.2,
    ops=[("BRA", "industry:beverages", 0.6), ("ARG", "industry:beverages", 0.12), ("CAN", "industry:beverages", 0.1),
         ("DOM", "industry:beverages", 0.08), ("BOL", "industry:beverages", 0.05), ("PRY", "industry:beverages", 0.05)],
    note="Controlada por grupo cervejeiro estrangeiro (participação majoritária).")
add(id="itau", name="Itaú Unibanco", country="BRA", sector="banks", subsector="banco múltiplo",
    ownership="private", state_share=0.0, listed=True, ticker="ITUB4", exchange="B3", fy="2024",
    rev=30.0, ni=7.7, equity=36, cash=0, debt=0, emp_k=96, mcap=48, rd=0.0, capex=0.8,
    assets=440, loans=210, deposits=190,
    ops=[("BRA", "gdp", 0.9), ("CHL", "gdp", 0.07), ("COL", "gdp", 0.03)],
    note="Receita = margem financeira líquida + tarifas (aproximação).")
add(id="banco_do_brasil", name="Banco do Brasil", country="BRA", sector="banks", subsector="banco múltiplo",
    ownership="mixed", state_share=0.5, listed=True, ticker="BBAS3", exchange="B3", fy="2024",
    rev=25.0, ni=7.0, equity=33, cash=0, debt=0, emp_k=86, mcap=22, rd=0.0, capex=0.6,
    assets=380, loans=200, deposits=180,
    ops=[("BRA", "gdp", 1.0)], note="União detém cerca de 50% do capital.")
add(id="bradesco", name="Bradesco", country="BRA", sector="banks", subsector="banco múltiplo e seguros",
    ownership="private", state_share=0.0, listed=True, ticker="BBDC4", exchange="B3", fy="2024",
    rev=21.0, ni=3.6, equity=30, cash=0, debt=0, emp_k=85, mcap=20, rd=0.0, capex=0.6,
    assets=330, loans=160, deposits=170, ops=[("BRA", "gdp", 1.0)])
add(id="gerdau", name="Gerdau", country="BRA", sector="steel", subsector="aços longos e planos",
    ownership="private", state_share=0.0, listed=True, ticker="GGBR4", exchange="B3", fy="2024",
    rev=12.4, ni=0.83, equity=9.5, cash=1.0, debt=2.5, emp_k=25, mcap=6, rd=0.0, capex=1.1,
    ops=[("BRA", "industry:steel", 0.45), ("USA", "industry:steel", 0.45), ("PER", "industry:steel", 0.05), ("ARG", "industry:steel", 0.05)])
add(id="jbs", name="JBS", country="BRA", sector="food", subsector="proteína animal",
    ownership="private", state_share=0.0, listed=True, ticker="JBSS3", exchange="B3", fy="2024",
    rev=77.2, ni=1.7, equity=7.5, cash=6.0, debt=17, emp_k=280, mcap=13, rd=0.0, capex=1.8,
    ops=[("USA", "industry:meat_processing", 0.5), ("BRA", "industry:meat_processing", 0.3), ("AUS", "industry:meat_processing", 0.1),
         ("MEX", "industry:meat_processing", 0.05), ("GBR", "industry:meat_processing", 0.05)],
    note="BNDESPar detinha participação minoritária; tratada como privada.")

# ---------------------------------------------------------------- United States
add(id="apple", name="Apple", country="USA", sector="technology", subsector="eletrônicos de consumo e serviços",
    ownership="multinational", state_share=0.0, listed=True, ticker="AAPL", exchange="Nasdaq", fy="2024 (set/2024)",
    rev=391.0, ni=93.7, equity=57, cash=65, debt=107, emp_k=164, mcap=3800, rd=31.4, capex=9.4,
    ops=[("USA", "gdp", 0.38), ("CAN", "gdp", 0.02), ("BRA", "gdp", 0.01), ("MEX", "gdp", 0.01), ("DEU", "gdp", 0.07), ("GBR", "gdp", 0.06),
         ("FRA", "gdp", 0.05), ("ITA", "gdp", 0.03), ("ESP", "gdp", 0.02), ("NLD", "gdp", 0.02), ("CHE", "gdp", 0.01), ("CHN", "gdp", 0.17),
         ("JPN", "gdp", 0.07), ("KOR", "gdp", 0.02), ("AUS", "gdp", 0.02), ("IND", "gdp", 0.02), ("SAU", "gdp", 0.01), ("ARE", "gdp", 0.01)],
    note="Montagem terceirizada (fornecedores na Ásia) não é modelada como estabelecimento próprio.")
add(id="microsoft", name="Microsoft", country="USA", sector="technology", subsector="software e nuvem",
    ownership="multinational", state_share=0.0, listed=True, ticker="MSFT", exchange="Nasdaq", fy="2024 (jun/2024)",
    rev=245.1, ni=88.1, equity=268, cash=75.5, debt=45, emp_k=228, mcap=3100, rd=29.5, capex=44.5,
    ops=[("USA", "gdp", 0.51), ("DEU", "gdp", 0.06), ("GBR", "gdp", 0.06), ("JPN", "gdp", 0.05), ("FRA", "gdp", 0.04), ("CHN", "gdp", 0.03),
         ("CAN", "gdp", 0.03), ("IND", "gdp", 0.03), ("AUS", "gdp", 0.03), ("BRA", "gdp", 0.02), ("ITA", "gdp", 0.02), ("ESP", "gdp", 0.02),
         ("NLD", "gdp", 0.02), ("KOR", "gdp", 0.02), ("ARE", "gdp", 0.01), ("SAU", "gdp", 0.01), ("MEX", "gdp", 0.01), ("CHE", "gdp", 0.01),
         ("SWE", "gdp", 0.01), ("POL", "gdp", 0.01)])
add(id="nvidia", name="NVIDIA", country="USA", sector="semiconductors", subsector="GPUs e computação acelerada",
    ownership="multinational", state_share=0.0, listed=True, ticker="NVDA", exchange="Nasdaq", fy="2025 (jan/2025)",
    rev=130.5, ni=72.9, equity=79.3, cash=43.2, debt=8.5, emp_k=36, mcap=3300, rd=12.9, capex=3.2, momentum=0.25,
    ops=[("USA", "industry:data_centers", 0.6), ("CHN", "industry:data_centers", 0.13), ("SGP", "industry:data_centers", 0.07),
         ("DEU", "industry:data_centers", 0.05), ("JPN", "industry:data_centers", 0.05), ("KOR", "industry:data_centers", 0.05), ("IND", "industry:data_centers", 0.05)],
    note="Produção terceirizada (foundries); receita de clientes em Taiwan redistribuída entre os demais mercados.")
add(id="amazon", name="Amazon", country="USA", sector="ecommerce", subsector="varejo online e nuvem",
    ownership="multinational", state_share=0.0, listed=True, ticker="AMZN", exchange="Nasdaq", fy="2024",
    rev=638.0, ni=59.2, equity=286, cash=101, debt=58, emp_k=1556, mcap=2300, rd=88.5, capex=83,
    ops=[("USA", "gdp", 0.69), ("DEU", "gdp", 0.07), ("GBR", "gdp", 0.06), ("JPN", "gdp", 0.04), ("FRA", "gdp", 0.03), ("CAN", "gdp", 0.03),
         ("ITA", "gdp", 0.02), ("ESP", "gdp", 0.02), ("IND", "gdp", 0.02), ("BRA", "gdp", 0.01), ("MEX", "gdp", 0.01)],
    note="P&D = 'technology and infrastructure' (definição da própria empresa).")
add(id="alphabet", name="Alphabet", country="USA", sector="technology", subsector="busca, publicidade e nuvem",
    ownership="multinational", state_share=0.0, listed=True, ticker="GOOGL", exchange="Nasdaq", fy="2024",
    rev=350.0, ni=100.1, equity=325, cash=95.7, debt=10.9, emp_k=183, mcap=2300, rd=49.3, capex=52.5,
    ops=[("USA", "gdp", 0.49), ("DEU", "gdp", 0.06), ("GBR", "gdp", 0.06), ("FRA", "gdp", 0.04), ("ITA", "gdp", 0.03), ("ESP", "gdp", 0.03),
         ("NLD", "gdp", 0.02), ("TUR", "gdp", 0.01), ("POL", "gdp", 0.01), ("SAU", "gdp", 0.01), ("ZAF", "gdp", 0.01), ("ARE", "gdp", 0.01),
         ("JPN", "gdp", 0.05), ("IND", "gdp", 0.03), ("AUS", "gdp", 0.03), ("KOR", "gdp", 0.02), ("IDN", "gdp", 0.02), ("PHL", "gdp", 0.01),
         ("CAN", "gdp", 0.03), ("BRA", "gdp", 0.02), ("MEX", "gdp", 0.01)])
add(id="tesla", name="Tesla", country="USA", sector="automotive", subsector="veículos elétricos e armazenamento",
    ownership="multinational", state_share=0.0, listed=True, ticker="TSLA", exchange="Nasdaq", fy="2024",
    rev=97.7, ni=7.1, equity=72.9, cash=36.6, debt=7.6, emp_k=125.7, mcap=1300, rd=4.5, capex=11.3,
    ops=[("USA", "industry:automotive", 0.49), ("CHN", "industry:automotive", 0.21), ("DEU", "industry:automotive", 0.1), ("GBR", "gdp", 0.03),
         ("NOR", "gdp", 0.03), ("CAN", "gdp", 0.03), ("AUS", "gdp", 0.02), ("KOR", "gdp", 0.02), ("FRA", "gdp", 0.02), ("NLD", "gdp", 0.02),
         ("JPN", "gdp", 0.01), ("CHE", "gdp", 0.02)])
add(id="boeing", name="Boeing", country="USA", sector="aerospace", subsector="aviação comercial, defesa e espaço",
    ownership="multinational", state_share=0.0, listed=True, ticker="BA", exchange="NYSE", fy="2024",
    rev=66.5, ni=-11.8, equity=-3.9, cash=26.3, debt=53.2, emp_k=172, mcap=132, rd=3.8, capex=2.2,
    ops=[("USA", "industry:aerospace", 1.0)], note="Patrimônio líquido negativo no fim de 2024.")
add(id="exxonmobil", name="ExxonMobil", country="USA", sector="oil_gas", subsector="petróleo, gás e refino integrados",
    ownership="multinational", state_share=0.0, listed=True, ticker="XOM", exchange="NYSE", fy="2024",
    rev=349.6, ni=33.7, equity=263.7, cash=23.0, debt=41.7, emp_k=60.9, mcap=470, rd=1.0, capex=24.3,
    ops=[("USA", "resource:oil", 0.45), ("USA", "industry:refinery", 0.25), ("GUY", "resource:oil", 0.07), ("CAN", "resource:oil", 0.06),
         ("QAT", "resource:natural_gas", 0.06), ("AUS", "resource:natural_gas", 0.06), ("PNG", "resource:natural_gas", 0.05)])
add(id="ford", name="Ford", country="USA", sector="automotive", subsector="veículos leves e comerciais",
    ownership="multinational", state_share=0.0, listed=True, ticker="F", exchange="NYSE", fy="2024",
    rev=185.0, ni=5.9, equity=44.8, cash=28.6, debt=160, emp_k=171, mcap=39, rd=8.0, capex=8.7,
    ops=[("USA", "industry:automotive", 0.67), ("CAN", "industry:automotive", 0.05), ("MEX", "industry:automotive", 0.04), ("DEU", "industry:automotive", 0.06),
         ("GBR", "industry:automotive", 0.05), ("TUR", "industry:automotive", 0.03), ("CHN", "industry:automotive", 0.03), ("AUS", "gdp", 0.02),
         ("THA", "industry:automotive", 0.02), ("ZAF", "industry:automotive", 0.02)],
    note="Dívida inclui o braço financeiro (Ford Credit).")
add(id="general_motors", name="General Motors", country="USA", sector="automotive", subsector="veículos leves",
    ownership="multinational", state_share=0.0, listed=True, ticker="GM", exchange="NYSE", fy="2024",
    rev=187.4, ni=6.0, equity=63.1, cash=19.9, debt=128, emp_k=162, mcap=53, rd=9.2, capex=10.8,
    ops=[("USA", "industry:automotive", 0.8), ("CAN", "industry:automotive", 0.05), ("MEX", "industry:automotive", 0.04),
         ("KOR", "industry:automotive", 0.04), ("BRA", "industry:automotive", 0.04), ("CHN", "industry:automotive", 0.03)],
    note="Dívida inclui o braço financeiro (GM Financial).")

# ---------------------------------------------------------------- China
add(id="byd", name="BYD", country="CHN", sector="automotive", subsector="veículos elétricos e baterias",
    ownership="private", state_share=0.0, listed=True, ticker="1211 / 002594", exchange="HKEX / SZSE", fy="2024",
    rev=107.0, ni=5.6, equity=27, cash=14, debt=4, emp_k=900, mcap=110, rd=7.4, capex=13, momentum=0.15,
    ops=[("CHN", "industry:automotive", 0.7), ("CHN", "industry:batteries", 0.1), ("CHN", "industry:electronics", 0.12),
         ("BRA", "gdp", 0.03), ("THA", "gdp", 0.02), ("MEX", "gdp", 0.01), ("HUN", "gdp", 0.01), ("TUR", "gdp", 0.01)])
add(id="huawei", name="Huawei", country="CHN", sector="telecom", subsector="equipamentos de telecomunicações e eletrônicos",
    ownership="private", state_share=0.0, listed=False, ticker="", exchange="", fy="2024",
    rev=119.7, ni=8.7, equity=60, cash=50, debt=26, emp_k=208, mcap=None, rd=24.8, capex=7,
    ops=[("CHN", "industry:telecom_equipment", 0.4), ("CHN", "industry:electronics", 0.35), ("SAU", "gdp", 0.03), ("ARE", "gdp", 0.03),
         ("DEU", "gdp", 0.03), ("ZAF", "gdp", 0.02), ("TUR", "gdp", 0.02), ("IDN", "gdp", 0.02), ("THA", "gdp", 0.02), ("MYS", "gdp", 0.02),
         ("BRA", "gdp", 0.02), ("MEX", "gdp", 0.02), ("EGY", "gdp", 0.02)],
    note="Empresa de capital fechado, pertencente aos funcionários por meio de entidade sindical; sem ações negociadas.")
add(id="alibaba", name="Alibaba", country="CHN", sector="ecommerce", subsector="comércio eletrônico e nuvem",
    ownership="private", state_share=0.0, listed=True, ticker="BABA / 9988", exchange="NYSE / HKEX", fy="2025 (mar/2025)",
    rev=137.3, ni=17.9, equity=148, cash=55, debt=34, emp_k=124, mcap=205, rd=8.0, capex=12,
    ops=[("CHN", "gdp", 0.9), ("TUR", "gdp", 0.02), ("KOR", "gdp", 0.02), ("ESP", "gdp", 0.02), ("BRA", "gdp", 0.02), ("FRA", "gdp", 0.02)])
add(id="tencent", name="Tencent", country="CHN", sector="technology", subsector="redes sociais, jogos e pagamentos",
    ownership="private", state_share=0.0, listed=True, ticker="0700", exchange="HKEX", fy="2024",
    rev=91.7, ni=26.9, equity=135, cash=60, debt=50, emp_k=110, mcap=490, rd=9.8, capex=10.7,
    ops=[("CHN", "gdp", 0.9), ("USA", "gdp", 0.04), ("JPN", "gdp", 0.02), ("KOR", "gdp", 0.02), ("DEU", "gdp", 0.02)])
add(id="xiaomi", name="Xiaomi", country="CHN", sector="technology", subsector="smartphones, eletrônicos e veículos elétricos",
    ownership="private", state_share=0.0, listed=True, ticker="1810", exchange="HKEX", fy="2024",
    rev=50.8, ni=3.3, equity=30, cash=24, debt=5, emp_k=43, mcap=110, rd=3.3, capex=2.5, momentum=0.12,
    ops=[("CHN", "industry:electronics", 0.55), ("CHN", "industry:automotive", 0.06), ("IND", "gdp", 0.06), ("IDN", "gdp", 0.04),
         ("DEU", "gdp", 0.03), ("ESP", "gdp", 0.03), ("ITA", "gdp", 0.03), ("FRA", "gdp", 0.03), ("BRA", "gdp", 0.02), ("MEX", "gdp", 0.02),
         ("VNM", "gdp", 0.02), ("THA", "gdp", 0.02), ("PHL", "gdp", 0.02), ("TUR", "gdp", 0.02), ("POL", "gdp", 0.02)])
add(id="sinopec", name="Sinopec", country="CHN", sector="oil_gas", subsector="refino e petroquímica",
    ownership="mixed", state_share=0.69, listed=True, ticker="600028 / 0386", exchange="SSE / HKEX", fy="2024",
    rev=426.0, ni=7.0, equity=114, cash=15, debt=45, emp_k=360, mcap=80, rd=2.0, capex=23,
    ops=[("CHN", "industry:refinery", 0.7), ("CHN", "industry:petrochemicals", 0.2), ("CHN", "resource:oil", 0.1)],
    note="Controlada pelo grupo estatal China Petrochemical Corporation (aprox. 69%).")
add(id="catl", name="CATL", country="CHN", sector="technology", subsector="baterias de íon-lítio",
    ownership="private", state_share=0.0, listed=True, ticker="300750", exchange="SZSE", fy="2024",
    rev=50.3, ni=7.0, equity=34, cash=42, debt=14, emp_k=131, mcap=150, rd=2.6, capex=4.3, momentum=0.08,
    ops=[("CHN", "industry:batteries", 0.85), ("DEU", "industry:batteries", 0.15)])

# ---------------------------------------------------------------- Germany
add(id="volkswagen", name="Volkswagen", country="DEU", sector="automotive", subsector="veículos de passeio e comerciais",
    ownership="private", state_share=0.118, listed=True, ticker="VOW3", exchange="Xetra", fy="2024",
    rev=351.3, ni=13.4, equity=211, cash=43, debt=250, emp_k=680, mcap=48, rd=23.0, capex=13.5,
    ops=[("DEU", "industry:automotive", 0.25), ("FRA", "gdp", 0.06), ("GBR", "gdp", 0.06), ("ITA", "gdp", 0.05), ("ESP", "industry:automotive", 0.05),
         ("CZE", "industry:automotive", 0.05), ("POL", "industry:automotive", 0.03), ("USA", "industry:automotive", 0.15), ("MEX", "industry:automotive", 0.03),
         ("BRA", "industry:automotive", 0.04), ("ARG", "industry:automotive", 0.01), ("CHN", "industry:automotive", 0.15), ("JPN", "gdp", 0.01),
         ("KOR", "gdp", 0.01), ("ZAF", "industry:automotive", 0.01), ("SWE", "gdp", 0.02), ("NLD", "gdp", 0.02)],
    note="Estado da Baixa Saxônia: aprox. 11,8% do capital (20% dos votos). Dívida inclui serviços financeiros.")
add(id="bmw", name="BMW", country="DEU", sector="automotive", subsector="veículos premium",
    ownership="private", state_share=0.0, listed=True, ticker="BMW", exchange="Xetra", fy="2024",
    rev=154.1, ni=8.3, equity=107, cash=18.7, debt=110, emp_k=159, mcap=50, rd=10.0, capex=9.5,
    ops=[("DEU", "industry:automotive", 0.16), ("CHN", "industry:automotive", 0.2), ("USA", "industry:automotive", 0.18), ("GBR", "industry:automotive", 0.08),
         ("FRA", "gdp", 0.05), ("ITA", "gdp", 0.05), ("ESP", "gdp", 0.03), ("KOR", "gdp", 0.04), ("JPN", "gdp", 0.03), ("AUT", "industry:automotive", 0.02),
         ("NLD", "gdp", 0.02), ("BEL", "gdp", 0.02), ("CHE", "gdp", 0.02), ("SWE", "gdp", 0.02), ("AUS", "gdp", 0.02), ("CAN", "gdp", 0.02),
         ("ZAF", "industry:automotive", 0.02), ("POL", "gdp", 0.02)], note="Dívida inclui serviços financeiros.")
add(id="mercedes_benz", name="Mercedes-Benz", country="DEU", sector="automotive", subsector="veículos premium e vans",
    ownership="private", state_share=0.0, listed=True, ticker="MBG", exchange="Xetra", fy="2024",
    rev=157.6, ni=11.2, equity=99, cash=16, debt=120, emp_k=175, mcap=55, rd=10.9, capex=8.5,
    ops=[("DEU", "industry:automotive", 0.17), ("CHN", "industry:automotive", 0.2), ("USA", "industry:automotive", 0.2), ("GBR", "gdp", 0.05),
         ("FRA", "gdp", 0.04), ("ITA", "gdp", 0.04), ("KOR", "gdp", 0.05), ("JPN", "gdp", 0.04), ("ESP", "gdp", 0.03), ("CHE", "gdp", 0.02),
         ("AUS", "gdp", 0.03), ("CAN", "gdp", 0.03), ("NLD", "gdp", 0.02), ("BEL", "gdp", 0.02), ("AUT", "gdp", 0.02), ("SWE", "gdp", 0.02),
         ("TUR", "gdp", 0.02)], note="Dívida inclui serviços financeiros.")
add(id="siemens", name="Siemens", country="DEU", sector="technology", subsector="automação industrial, infraestrutura e mobilidade",
    ownership="multinational", state_share=0.0, listed=True, ticker="SIE", exchange="Xetra", fy="2024 (set/2024)",
    rev=82.1, ni=9.7, equity=57.6, cash=10.2, debt=54, emp_k=312, mcap=155, rd=6.8, capex=2.6,
    ops=[("DEU", "industry:industrial_equipment", 0.13), ("USA", "industry:industrial_equipment", 0.25), ("CHN", "industry:industrial_equipment", 0.08),
         ("GBR", "gdp", 0.04), ("FRA", "gdp", 0.04), ("ITA", "gdp", 0.03), ("ESP", "gdp", 0.02), ("IND", "industry:electrical_equipment", 0.03),
         ("NLD", "gdp", 0.02), ("CHE", "gdp", 0.02), ("AUT", "gdp", 0.03), ("BRA", "gdp", 0.02), ("MEX", "gdp", 0.02), ("SAU", "gdp", 0.02),
         ("JPN", "gdp", 0.02), ("KOR", "gdp", 0.02), ("AUS", "gdp", 0.02), ("CAN", "gdp", 0.02), ("TUR", "gdp", 0.02), ("POL", "gdp", 0.02),
         ("SWE", "gdp", 0.02), ("ARE", "gdp", 0.02)])
add(id="basf", name="BASF", country="DEU", sector="chemicals", subsector="química diversificada",
    ownership="multinational", state_share=0.0, listed=True, ticker="BAS", exchange="Xetra", fy="2024",
    rev=70.7, ni=1.4, equity=41, cash=2.8, debt=22, emp_k=112, mcap=38, rd=2.2, capex=5.2,
    ops=[("DEU", "industry:chemicals", 0.26), ("BEL", "industry:chemicals", 0.05), ("FRA", "industry:chemicals", 0.03), ("ESP", "industry:chemicals", 0.03),
         ("ITA", "industry:chemicals", 0.03), ("NLD", "industry:chemicals", 0.03), ("USA", "industry:chemicals", 0.23), ("CHN", "industry:chemicals", 0.14),
         ("BRA", "industry:chemicals", 0.04), ("JPN", "gdp", 0.03), ("KOR", "gdp", 0.03), ("IND", "gdp", 0.03), ("MEX", "gdp", 0.03)])

# ---------------------------------------------------------------- Japan
add(id="toyota", name="Toyota", country="JPN", sector="automotive", subsector="veículos de passeio, híbridos e comerciais",
    ownership="multinational", state_share=0.0, listed=True, ticker="7203", exchange="Tokyo", fy="2025 (mar/2025)",
    rev=315.5, ni=31.3, equity=242, cash=60, debt=250, emp_k=384, mcap=262, rd=8.4, capex=14,
    ops=[("JPN", "industry:automotive", 0.3), ("USA", "industry:automotive", 0.3), ("CHN", "industry:automotive", 0.08), ("THA", "industry:automotive", 0.03),
         ("IDN", "industry:automotive", 0.03), ("IND", "industry:automotive", 0.02), ("GBR", "industry:automotive", 0.03), ("FRA", "industry:automotive", 0.02),
         ("CZE", "industry:automotive", 0.02), ("TUR", "industry:automotive", 0.02), ("BRA", "industry:automotive", 0.02), ("MEX", "industry:automotive", 0.02),
         ("CAN", "industry:automotive", 0.04), ("AUS", "gdp", 0.04), ("SAU", "gdp", 0.03), ("ARE", "gdp", 0.02), ("ZAF", "industry:automotive", 0.02)],
    note="Dívida inclui serviços financeiros.")
add(id="honda", name="Honda", country="JPN", sector="automotive", subsector="automóveis e motocicletas",
    ownership="multinational", state_share=0.0, listed=True, ticker="7267", exchange="Tokyo", fy="2025 (mar/2025)",
    rev=142.4, ni=5.5, equity=84, cash=30, debt=90, emp_k=194, mcap=47, rd=7.4, capex=4.6,
    ops=[("JPN", "industry:automotive", 0.13), ("USA", "industry:automotive", 0.47), ("CAN", "industry:automotive", 0.04), ("MEX", "industry:automotive", 0.03),
         ("CHN", "industry:automotive", 0.07), ("IND", "industry:automotive", 0.05), ("THA", "industry:automotive", 0.03), ("IDN", "industry:automotive", 0.03),
         ("VNM", "gdp", 0.02), ("GBR", "gdp", 0.01), ("DEU", "gdp", 0.02), ("BRA", "industry:automotive", 0.03), ("TUR", "gdp", 0.01)],
    note="Dívida inclui serviços financeiros.")
add(id="sony", name="Sony", country="JPN", sector="technology", subsector="jogos, entretenimento e eletrônicos",
    ownership="multinational", state_share=0.0, listed=True, ticker="6758", exchange="Tokyo", fy="2025 (mar/2025)",
    rev=85.0, ni=7.5, equity=55, cash=12, debt=15, emp_k=112, mcap=127, rd=5.0, capex=3.0,
    ops=[("JPN", "gdp", 0.25), ("USA", "gdp", 0.32), ("DEU", "gdp", 0.05), ("GBR", "gdp", 0.05), ("FRA", "gdp", 0.04), ("ITA", "gdp", 0.03),
         ("ESP", "gdp", 0.03), ("CHN", "gdp", 0.06), ("CAN", "gdp", 0.03), ("AUS", "gdp", 0.03), ("KOR", "gdp", 0.02), ("IND", "gdp", 0.02),
         ("BRA", "gdp", 0.02), ("MEX", "gdp", 0.02), ("SAU", "gdp", 0.01), ("ARE", "gdp", 0.01), ("THA", "gdp", 0.01)])
add(id="mitsubishi_heavy", name="Mitsubishi Heavy Industries", country="JPN", sector="aerospace", subsector="energia, defesa, aeroespacial e máquinas",
    ownership="multinational", state_share=0.0, listed=True, ticker="7011", exchange="Tokyo", fy="2025 (mar/2025)",
    rev=33.0, ni=1.6, equity=14.5, cash=2.5, debt=8, emp_k=77, mcap=47, rd=1.0, capex=1.7,
    ops=[("JPN", "industry:industrial_equipment", 0.25), ("JPN", "industry:defense_equipment", 0.1), ("JPN", "industry:aerospace", 0.05),
         ("JPN", "industry:electrical_equipment", 0.15), ("USA", "industry:industrial_equipment", 0.15), ("SAU", "gdp", 0.05), ("THA", "gdp", 0.05),
         ("IDN", "gdp", 0.05), ("DEU", "gdp", 0.05), ("GBR", "gdp", 0.05), ("IND", "gdp", 0.05)],
    note="'Mitsubishi' na lista ilustrativa foi interpretada como a Mitsubishi Heavy Industries (o grupo tem várias empresas independentes).")
add(id="nintendo", name="Nintendo", country="JPN", sector="technology", subsector="jogos eletrônicos",
    ownership="multinational", state_share=0.0, listed=True, ticker="7974", exchange="Tokyo", fy="2025 (mar/2025)",
    rev=7.6, ni=1.83, equity=17, cash=14, debt=0, emp_k=8.2, mcap=77, rd=0.9, capex=0.1,
    ops=[("JPN", "gdp", 0.22), ("USA", "gdp", 0.37), ("CAN", "gdp", 0.03), ("BRA", "gdp", 0.01), ("MEX", "gdp", 0.01), ("GBR", "gdp", 0.05),
         ("DEU", "gdp", 0.05), ("FRA", "gdp", 0.05), ("ITA", "gdp", 0.03), ("ESP", "gdp", 0.03), ("NLD", "gdp", 0.02), ("AUS", "gdp", 0.04),
         ("CHN", "gdp", 0.03), ("KOR", "gdp", 0.02)])

# ---------------------------------------------------------------- South Korea
add(id="samsung", name="Samsung Electronics", country="KOR", sector="semiconductors", subsector="memórias, smartphones e eletrônicos",
    ownership="multinational", state_share=0.0, listed=True, ticker="005930", exchange="KRX", fy="2024",
    rev=220.6, ni=25.4, equity=294, cash=81, debt=10, emp_k=262, mcap=240, rd=25.7, capex=39,
    ops=[("KOR", "industry:semiconductors", 0.25), ("KOR", "industry:electronics", 0.1), ("VNM", "industry:electronics", 0.1), ("USA", "gdp", 0.25),
         ("CHN", "gdp", 0.1), ("DEU", "gdp", 0.05), ("IND", "gdp", 0.05), ("BRA", "gdp", 0.03), ("GBR", "gdp", 0.03), ("MEX", "gdp", 0.02), ("JPN", "gdp", 0.02)])
add(id="hyundai", name="Hyundai Motor", country="KOR", sector="automotive", subsector="automóveis",
    ownership="multinational", state_share=0.0, listed=True, ticker="005380", exchange="KRX", fy="2024",
    rev=128.5, ni=9.7, equity=72, cash=14, debt=110, emp_k=120, mcap=31, rd=3.0, capex=6.6,
    ops=[("KOR", "industry:automotive", 0.38), ("USA", "industry:automotive", 0.32), ("IND", "industry:automotive", 0.07), ("CZE", "industry:automotive", 0.04),
         ("TUR", "industry:automotive", 0.02), ("BRA", "industry:automotive", 0.03), ("CHN", "industry:automotive", 0.02), ("DEU", "gdp", 0.03),
         ("GBR", "gdp", 0.02), ("FRA", "gdp", 0.02), ("AUS", "gdp", 0.02), ("CAN", "gdp", 0.03)],
    note="Número de empregados consolidado estimado. Dívida inclui serviços financeiros.")
add(id="lg_electronics", name="LG Electronics", country="KOR", sector="consumer_goods", subsector="eletrodomésticos e eletrônicos",
    ownership="multinational", state_share=0.0, listed=True, ticker="066570", exchange="KRX", fy="2024",
    rev=64.3, ni=0.4, equity=17, cash=6.5, debt=11, emp_k=74, mcap=9, rd=3.0, capex=3.0,
    ops=[("KOR", "industry:consumer_appliances", 0.35), ("USA", "gdp", 0.25), ("MEX", "industry:consumer_appliances", 0.05), ("VNM", "industry:electronics", 0.05),
         ("DEU", "gdp", 0.05), ("GBR", "gdp", 0.03), ("FRA", "gdp", 0.03), ("IND", "gdp", 0.05), ("BRA", "gdp", 0.04), ("CHN", "gdp", 0.04),
         ("POL", "industry:consumer_appliances", 0.03), ("IDN", "gdp", 0.03)])
add(id="sk_hynix", name="SK Hynix", country="KOR", sector="semiconductors", subsector="memórias (DRAM e NAND)",
    ownership="private", state_share=0.0, listed=True, ticker="000660", exchange="KRX", fy="2024",
    rev=48.5, ni=14.5, equity=55, cash=10, debt=16, emp_k=32, mcap=85, rd=3.5, capex=13, momentum=0.1,
    ops=[("KOR", "industry:semiconductors", 0.8), ("CHN", "industry:semiconductors", 0.2)])

# ---------------------------------------------------------------- Others
add(id="airbus", name="Airbus", country="FRA", sector="aerospace", subsector="aviação comercial, helicópteros e defesa",
    ownership="mixed", state_share=0.257, listed=True, ticker="AIR", exchange="Euronext Paris", fy="2024",
    rev=74.9, ni=4.6, equity=23, cash=28, debt=11, emp_k=157, mcap=130, rd=3.5, capex=3.5,
    ops=[("FRA", "industry:aerospace", 0.35), ("DEU", "industry:aerospace", 0.3), ("ESP", "industry:aerospace", 0.1), ("GBR", "industry:aerospace", 0.1),
         ("USA", "industry:aerospace", 0.05), ("CHN", "industry:aerospace", 0.05), ("CAN", "industry:aerospace", 0.05)],
    note="Sede legal nos Países Baixos e operacional em Toulouse; França e Alemanha (aprox. 10,8% cada) e Espanha (aprox. 4,1%) são acionistas.")
add(id="nestle", name="Nestlé", country="CHE", sector="food", subsector="alimentos e bebidas",
    ownership="multinational", state_share=0.0, listed=True, ticker="NESN", exchange="SIX", fy="2024",
    rev=104.0, ni=12.4, equity=39, cash=7.5, debt=64, emp_k=277, mcap=215, rd=1.9, capex=6.0,
    ops=[("USA", "industry:food_processing", 0.32), ("CHE", "industry:food_processing", 0.02), ("BRA", "industry:food_processing", 0.04), ("MEX", "industry:food_processing", 0.04),
         ("CHN", "industry:food_processing", 0.05), ("DEU", "industry:food_processing", 0.03), ("FRA", "industry:food_processing", 0.04), ("GBR", "industry:food_processing", 0.03),
         ("ITA", "industry:food_processing", 0.02), ("ESP", "industry:food_processing", 0.02), ("IND", "industry:food_processing", 0.02), ("PHL", "industry:food_processing", 0.02),
         ("CAN", "industry:food_processing", 0.02), ("AUS", "industry:food_processing", 0.02), ("JPN", "industry:food_processing", 0.02), ("IDN", "industry:food_processing", 0.02),
         ("TUR", "industry:food_processing", 0.02), ("POL", "industry:food_processing", 0.02), ("ZAF", "industry:food_processing", 0.02), ("THA", "industry:food_processing", 0.02),
         ("MYS", "industry:food_processing", 0.02), ("ARG", "industry:food_processing", 0.01), ("COL", "industry:food_processing", 0.01), ("CHL", "industry:food_processing", 0.01),
         ("SAU", "industry:food_processing", 0.01), ("NGA", "industry:food_processing", 0.01), ("EGY", "industry:food_processing", 0.01), ("PAK", "industry:food_processing", 0.01),
         ("VNM", "industry:food_processing", 0.01), ("KOR", "industry:food_processing", 0.01)])
add(id="shell", name="Shell", country="GBR", sector="oil_gas", subsector="petróleo, gás natural liquefeito e refino",
    ownership="multinational", state_share=0.0, listed=True, ticker="SHEL", exchange="LSE", fy="2024",
    rev=284.3, ni=16.1, equity=178, cash=39.1, debt=76.9, emp_k=96, mcap=195, rd=1.1, capex=21.1,
    ops=[("GBR", "resource:natural_gas", 0.05), ("NLD", "resource:natural_gas", 0.03), ("NOR", "resource:oil", 0.05), ("USA", "resource:oil", 0.2),
         ("BRA", "resource:oil", 0.1), ("NGA", "resource:oil", 0.05), ("KAZ", "resource:oil", 0.03), ("OMN", "resource:oil", 0.03),
         ("QAT", "resource:natural_gas", 0.05), ("AUS", "resource:natural_gas", 0.08), ("MYS", "resource:natural_gas", 0.03), ("EGY", "resource:natural_gas", 0.02),
         ("USA", "industry:refinery", 0.1), ("NLD", "industry:refinery", 0.05), ("DEU", "industry:refinery", 0.03), ("SGP", "industry:refinery", 0.03),
         ("CAN", "industry:refinery", 0.03)])
add(id="totalenergies", name="TotalEnergies", country="FRA", sector="oil_gas", subsector="energia integrada",
    ownership="multinational", state_share=0.0, listed=True, ticker="TTE", exchange="Euronext Paris", fy="2024",
    rev=214.6, ni=15.8, equity=118, cash=25.8, debt=55, emp_k=102, mcap=125, rd=1.1, capex=17.8,
    ops=[("FRA", "industry:refinery", 0.15), ("FRA", "gdp", 0.07), ("NOR", "resource:oil", 0.05), ("GBR", "resource:oil", 0.04), ("AGO", "resource:oil", 0.06),
         ("NGA", "resource:oil", 0.05), ("BRA", "resource:oil", 0.04), ("QAT", "resource:natural_gas", 0.06), ("ARE", "resource:oil", 0.06),
         ("KAZ", "resource:oil", 0.03), ("USA", "resource:natural_gas", 0.08), ("AUS", "resource:natural_gas", 0.03), ("LBY", "resource:oil", 0.03),
         ("COG", "resource:oil", 0.03), ("GAB", "resource:oil", 0.02), ("BEL", "industry:refinery", 0.05), ("DEU", "industry:refinery", 0.03)])
add(id="saudi_aramco", name="Saudi Aramco", country="SAU", sector="oil_gas", subsector="petróleo, gás, refino e química",
    ownership="mixed", state_share=0.97, listed=True, ticker="2222", exchange="Tadawul", fy="2024",
    rev=480.4, ni=106.2, equity=420, cash=75, debt=80, emp_k=74, mcap=1800, rd=1.0, capex=50.4,
    ops=[("SAU", "resource:oil", 0.72), ("SAU", "industry:refinery", 0.12), ("SAU", "industry:petrochemicals", 0.09), ("CHN", "industry:refinery", 0.02),
         ("KOR", "industry:refinery", 0.03), ("USA", "industry:refinery", 0.02)],
    note="Governo saudita (aprox. 81,5%) e fundo soberano PIF (aprox. 16%) — tratada como estatal listada.")
add(id="asml", name="ASML", country="NLD", sector="semiconductors", subsector="equipamentos de litografia",
    ownership="multinational", state_share=0.0, listed=True, ticker="ASML", exchange="Euronext Amsterdam", fy="2024",
    rev=30.6, ni=8.2, equity=20, cash=14, debt=4, emp_k=44, mcap=285, rd=4.6, capex=2.3,
    ops=[("CHN", "industry:semiconductors", 0.36), ("KOR", "industry:semiconductors", 0.2), ("USA", "industry:semiconductors", 0.16), ("JPN", "industry:semiconductors", 0.05),
         ("NLD", "gdp", 0.03)], note="Receita de clientes em Taiwan (fora dos 195 países) redistribuída proporcionalmente.")
add(id="reliance", name="Reliance Industries", country="IND", sector="oil_gas", subsector="refino, petroquímica, varejo e telecomunicações",
    ownership="private", state_share=0.0, listed=True, ticker="RELIANCE", exchange="NSE", fy="2025 (mar/2025)",
    rev=114.0, ni=8.2, equity=100, cash=26, debt=41, emp_k=236, mcap=193, rd=0.6, capex=15.7,
    ops=[("IND", "industry:refinery", 0.45), ("IND", "industry:petrochemicals", 0.1), ("IND", "resource:natural_gas", 0.03), ("IND", "industry:telecommunications", 0.12),
         ("IND", "gdp", 0.3)], note="Grupo controlador familiar com cerca de metade do capital.")
add(id="tata_motors", name="Tata Motors", country="IND", sector="automotive", subsector="veículos de passeio, comerciais e premium (JLR)",
    ownership="multinational", state_share=0.0, listed=True, ticker="TATAMOTORS", exchange="NSE", fy="2025 (mar/2025)",
    rev=52.0, ni=3.3, equity=13.6, cash=8, debt=12, emp_k=91, mcap=34, rd=3.0, capex=5.0,
    ops=[("IND", "industry:automotive", 0.3), ("GBR", "industry:automotive", 0.35), ("SVK", "industry:automotive", 0.05), ("CHN", "gdp", 0.05),
         ("USA", "gdp", 0.15), ("DEU", "gdp", 0.05), ("SAU", "gdp", 0.02), ("ZAF", "gdp", 0.03)],
    note="Em 2025 o grupo foi cindido em empresas de veículos de passeio e comerciais; aqui tratado como grupo consolidado pré-cisão (exercício encerrado em mar/2025).")
add(id="mercadolibre", name="Mercado Livre", country="ARG", sector="ecommerce", subsector="comércio eletrônico e serviços financeiros",
    ownership="multinational", state_share=0.0, listed=True, ticker="MELI", exchange="Nasdaq", fy="2024",
    rev=20.8, ni=1.9, equity=4.0, cash=3.0, debt=6.0, emp_k=84, mcap=86, rd=2.8, capex=0.9, momentum=0.12,
    ops=[("BRA", "gdp", 0.55), ("MEX", "gdp", 0.22), ("ARG", "gdp", 0.19), ("CHL", "gdp", 0.02), ("COL", "gdp", 0.02)],
    note="Fundada na Argentina; sede operacional em Montevidéu; listada nos EUA.")


FIELDS_REQ = ["id", "name", "country", "sector", "subsector", "ownership", "state_share", "listed", "fy", "rev", "ni",
              "equity", "cash", "debt", "emp_k", "rd", "capex", "ops"]
OWNERSHIP = ["private", "state", "mixed", "cooperative", "multinational"]


def main() -> int:
    countries = set(json.load(open(COUNTRIES, encoding="utf-8"))["countries"].keys())
    sectors = set(json.load(open(os.path.join(ROOT, "data", "business", "sectors.json"), encoding="utf-8"))["sectors"].keys())
    errors = []
    out = []
    seen = set()
    for c in C:
        for f in FIELDS_REQ:
            if f not in c:
                errors.append("%s: missing %s" % (c.get("id"), f))
        if c["id"] in seen:
            errors.append("duplicate id " + c["id"])
        seen.add(c["id"])
        if c["country"] not in countries:
            errors.append("%s: unknown country %s" % (c["id"], c["country"]))
        if c["sector"] not in sectors:
            errors.append("%s: unknown sector %s" % (c["id"], c["sector"]))
        if c["ownership"] not in OWNERSHIP:
            errors.append("%s: bad ownership" % c["id"])
        if not 0.0 <= c["state_share"] <= 1.0:
            errors.append("%s: state_share" % c["id"])
        if c["listed"] and not c.get("mcap"):
            errors.append("%s: listed without market value" % c["id"])
        if c["rev"] <= 0 or c["emp_k"] <= 0:
            errors.append("%s: revenue/employees must be positive" % c["id"])
        if c["sector"] == "banks" and not all(k in c for k in ("assets", "loans", "deposits")):
            errors.append("%s: bank without balance sheet" % c["id"])
        ops = []
        tot = sum(s for _, _, s in c["ops"])
        for cc, drv, s in c["ops"]:
            if cc not in countries:
                # Not one of the 195 countries (e.g. Singapore if absent): share moves to the home country.
                cc, drv = c["country"], "gdp"
            if not (drv == "gdp" or drv.startswith("industry:") or drv.startswith("resource:")):
                errors.append("%s: bad driver %s" % (c["id"], drv))
            ops.append([cc, drv, round(s / tot, 4)])
        merged = {}
        for cc, drv, s in ops:
            merged[(cc, drv)] = merged.get((cc, drv), 0.0) + s
        rec = {k: v for k, v in c.items() if k != "ops"}
        rec["ops"] = [[k[0], k[1], round(v, 4)] for k, v in merged.items()]
        rec["kind"] = "real"
        rec["prov"] = {
            "src": SRC + ", exercício " + c["fy"],
            "unit": "USD bilhões (convertido pela taxa média do exercício); empregados em milhares",
            "cls": "estimada", "q": 0.6,
            "method": "valores aproximados e arredondados inseridos manualmente; conferência linha a linha com o documento oficial pendente",
            "mcap_ref": "valor de mercado aproximado no fim de 2024" if c.get("mcap") else "",
        }
        out.append(rec)
    if errors:
        print("\n".join(errors))
        return 1
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    doc = {
        "schema_version": 1,
        "description": "WORLD BUSINESS: condições iniciais das empresas reais (estimadas). Eventos futuros são simulados.",
        "companies": out,
    }
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(doc, f, ensure_ascii=False, indent=1)
    print("wrote %d companies to %s" % (len(out), os.path.relpath(OUT, ROOT)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
