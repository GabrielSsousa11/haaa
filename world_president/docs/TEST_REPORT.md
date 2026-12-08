# Test report

Last run: BEYOND POWER F10 + full code audit (12/2026). Godot 4.3, headless on Linux (desktop reference; no physical Android device was available).

## 1. Unit and integration suite

`GODOT=<godot> ./run_tests.sh < /dev/null` — every test file under `tests/unit`, `tests/integration`.

| Run | Result |
|---|---|
| Full suite (after the audit fixes) | 134 tests, 0 failed, 366 s |

The runner fails on any `SCRIPT ERROR`, not only on failed checks (a script that did not compile used to abort silently).

Coverage added in F10: integration scenarios 1, 2, 3, 4, 6 and 7 of the master prompt (`tests/integration/test_beyond_power.gd`), the eight domain events, the advisor alerts, firm entry, the monthly compound-rate conversion, the insolvency rule and save migration (schema 2 → 3 with a `.pre_v2` copy).

## 2. Project integrity (`tests/stress/load_all.tscn`)

Loads every `.gd`, `.tscn`, `.tres` and `.json` of the project: 207 files, 0 failures. Translations: 3,400 keys in each of pt-BR, en and es, same key set and placeholders.

## 3. Layout (`tests/smoke/screenshot.tscn`, `only_check`)

Every route is built, scrolled and checked for horizontal overflow and cut-off text. Runs on 12/2026 with `WP_LOCALE` = en, es and pt_BR:

| Resolution | en | es | pt_BR |
|---|---|---|---|
| 412x915 | LAYOUT_OK, 80 pages | LAYOUT_OK, 82 pages | LAYOUT_OK, 83 pages |
| 360x780 | LAYOUT_OK, 81 pages | LAYOUT_OK, 84 pages | LAYOUT_OK, 84 pages |
| 915x412 | LAYOUT_OK, 103 pages | LAYOUT_OK, 103 pages | LAYOUT_OK, 103 pages |

`MISSING_KEYS 0` in all nine runs (the check counts every `Loc.t` call that fell back to the raw key).
The audit found and fixed a Spanish overflow on the capital-flows page (chart legend without word wrap).

Interface size presets above 100% still overflow on narrow phones: see `KNOWN_ISSUES.md` (115% → 12 pages, 130% → 72, 150% → 118; text 150% → 36).

## 4. Stress

| Check | How | Result |
|---|---|---|
| Every country, every mode | `sweep.tscn -- 150 0 200`: all 195 countries, modes realista/sandbox/vitalicio/desafios/observador in turn, 150 days each | no engine or script error, no NaN |
| Random UI use (dashboard) | `monkey.tscn`, 7 runs of 300–500 actions, three languages, countries BRA, SAU, IRN, CHN, GBR, modes sandbox/observador/vitalicio/realista/desafios | no error |
| Random UI use (menu, country select, new game, load) | `monkey.tscn -- <seed> 400 BRA menu`, 3 runs | no error |
| Smoke (real autoloads and scenes) | `smoke.tscn`: 430 days, every route, budget, laws, map, save/load, background save, clock hold | pass |

Parallel sweeps share one autosave file and print file-read errors; run one shard at a time.

## 5. Long runs (`tests/long/long_run.gd`, passive player, sandbox mode, seed 7)

Passive 100-year run from Brazil, final code. `n_issues` = 0 and no `SimDiagnostics` error at every checkpoint.

| Year | Defaults | Max inflation | Max debt/GDP | Companies active / created | Save (zstd) | Memory | Time per month |
|---|---|---|---|---|---|---|---|
| 1 | 0 | 168% VEN | 1.98 JPN | 569 / 569 | 3.0 MB | 150 MB | 0.86 s |
| 5 | 0 | 89% SDN | 1.87 JPN | 569 / 569 | 5.0 MB | 190 MB | 0.81 s |
| 10 | 0 | 170% SDN | 2.48 UKR | 568 / 569 | 5.4 MB | 193 MB | 0.82 s |
| 25 | 1 | 214% SDN | 2.49 SGP | 562 / 594 | 6.0 MB | 199 MB | 0.77 s |
| 50 | 2 | 229% SDN | 4.25 BRA (passive player) | 520 / 740 | 7.4 MB | 209 MB | 0.91 s |
| 100 | 3 | 244% SDN | 10.1 LIE (before removing LIE from the reserve issuers) | 466 / 935 | 9.6 MB | 262 MB | 0.91 s |

Large economies at year 100 (US$ bn, inflation, debt/GDP): USA 123,573 / 3.8% / 1.4; Germany 51,634 / −1.1% / 4.7; Japan 35,283 / 0.4% / 2.2; Brazil (passive) 2,025 / 3.9% / 4.0.

Before the audit fixes the same run gave, at year 100: USA 15.9 million bn US$ / 12.4% / 4.1; Brazil 9.2×; save 12.3 MB; 288 MB.

Fixes found by these runs (all in `docs/ECONOMY_MODEL.md`): hyperinflation by monetisation, unbounded debt, permanent defaults, dollarised and euro-area insolvency limits, forced restructuring of runaway defaulted debt, and long-run substitution of expensive energy (oil ran out around year 45 and pushed inflation to 5–10%).

`tests/long/trace.gd` prints growth, inflation, policy rate, output gap, debt and money financing of five large economies every 5 years (used to find the year-45 drift).

## 6. Final verification of this audit

Suite 134/134, smoke pass, layout OK in nine runs, no `SCRIPT ERROR` anywhere.

Second economy pass (QE, premium-loop fix, AI gas build), 100 years, BRA: ok, 0 issues, max debt 4.2x, max inflation 254% (Sudan), US GDP 790 thousand bn US$ / 1.8% inflation, China still deflating (-3.2%), 0.75–1.07 s per month, 257 MB.
