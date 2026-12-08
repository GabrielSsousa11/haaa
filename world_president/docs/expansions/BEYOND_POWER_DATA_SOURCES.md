# Beyond Power — data sources

Each record carries its source, reference date, unit, currency, classification (`observada`, `estimada` or `simulada`) and quality (0–1).

## Real companies (`data/business/companies.json`)

- **Procedure.** Values were typed in by hand from the companies' public annual reports and financial statements (investor relations, CVM, SEC EDGAR filings). There was no automated collection.
- **Rounding and conversion.** Values are rounded and converted to USD billions at the average rate of the fiscal year. Employees are in thousands. The market value is an approximate year-end value.
- **Classification.** All records are classified **estimada**, quality 0.6, until each line is checked against the official document. This check is still pending. The game shows the classification and quality on the company page.
- **Checks.** `tools/data_import/companies_reference.py` validates the required fields, the existing countries and sectors, and the operation shares, which it normalises.
- **Exclusion.** TSMC is excluded because Taiwan is not one of the game's 195 countries. In the game, Huawei has no market value: it is not listed.
- **Names only.** No logos. The game states there is no affiliation. Every event after the start of the match is labelled "cenário simulado", and invented misconduct is never attributed to a real company.

| Company | Country | Sector | Fiscal year | Source | Class. | Quality |
|---|---|---|---|---|---|---|
| Petrobras | BRA | oil_gas | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Vale | BRA | mining | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Embraer | BRA | aerospace | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| WEG | BRA | technology | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Ambev | BRA | beverages | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Itaú Unibanco | BRA | banks | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Banco do Brasil | BRA | banks | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Bradesco | BRA | banks | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Gerdau | BRA | steel | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| JBS | BRA | food | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Apple | USA | technology | 2024 (set/2024) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 (set/2024) | estimada | 0.6 |
| Microsoft | USA | technology | 2024 (jun/2024) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 (jun/2024) | estimada | 0.6 |
| NVIDIA | USA | semiconductors | 2025 (jan/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (jan/2025) | estimada | 0.6 |
| Amazon | USA | ecommerce | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Alphabet | USA | technology | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Tesla | USA | automotive | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Boeing | USA | aerospace | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| ExxonMobil | USA | oil_gas | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Ford | USA | automotive | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| General Motors | USA | automotive | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| BYD | CHN | automotive | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Huawei | CHN | telecom | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Alibaba | CHN | ecommerce | 2025 (mar/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (mar/2025) | estimada | 0.6 |
| Tencent | CHN | technology | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Xiaomi | CHN | technology | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Sinopec | CHN | oil_gas | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| CATL | CHN | technology | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Volkswagen | DEU | automotive | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| BMW | DEU | automotive | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Mercedes-Benz | DEU | automotive | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Siemens | DEU | technology | 2024 (set/2024) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 (set/2024) | estimada | 0.6 |
| BASF | DEU | chemicals | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Toyota | JPN | automotive | 2025 (mar/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (mar/2025) | estimada | 0.6 |
| Honda | JPN | automotive | 2025 (mar/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (mar/2025) | estimada | 0.6 |
| Sony | JPN | technology | 2025 (mar/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (mar/2025) | estimada | 0.6 |
| Mitsubishi Heavy Industries | JPN | aerospace | 2025 (mar/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (mar/2025) | estimada | 0.6 |
| Nintendo | JPN | technology | 2025 (mar/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (mar/2025) | estimada | 0.6 |
| Samsung Electronics | KOR | semiconductors | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Hyundai Motor | KOR | automotive | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| LG Electronics | KOR | consumer_goods | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| SK Hynix | KOR | semiconductors | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Airbus | FRA | aerospace | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Nestlé | CHE | food | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Shell | GBR | oil_gas | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| TotalEnergies | FRA | oil_gas | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Saudi Aramco | SAU | oil_gas | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| ASML | NLD | semiconductors | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |
| Reliance Industries | IND | oil_gas | 2025 (mar/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (mar/2025) | estimada | 0.6 |
| Tata Motors | IND | automotive | 2025 (mar/2025) | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2025 (mar/2025) | estimada | 0.6 |
| Mercado Livre | ARG | ecommerce | 2024 | Relatório anual / demonstrações financeiras públicas da empresa, exercício 2024 | estimada | 0.6 |

## Fictional companies

These are generated by `BusinessCatalog.make_fictional`, between 1 and 6 per country depending on GDP.
- They are sized by the simulated size of each sector in the country: industry output, resource production × price, or a share of GDP.
- Their names are generated from syllables.
- They are classified `simulada`, quality 0.

## Sector parameters (`data/business/sectors.json`)

These are calibration parameters of the game: margins, value added, labour, depreciation, beta, volatility and dependencies. They are typical orders of magnitude by sector, classified `simulada`. They are not official statistics.

## Market indices

The game computes its own simulated indices, base 1,000 at the start. The names of real indices (Ibovespa, S&P 500, DAX, Nikkei 225, FTSE 100, CAC 40, Shanghai Composite, Nifty 50, KOSPI) appear only as a reference, with the notice that the game does not reproduce them.
