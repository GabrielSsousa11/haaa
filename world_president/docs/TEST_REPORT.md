# Test report

Last run: BEYOND POWER F10 + full code audit (12/2026). Godot 4.3, headless on Linux (desktop reference; no physical Android device was available).

## 1. Unit and integration suite

`GODOT=<godot> ./run_tests.sh < /dev/null` — every test file under `tests/unit`, `tests/integration`.

| Run | Result |
|---|---|
| Full suite (after the audit fixes) | 131 tests, 0 failed, 351 s |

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

Passive 100-year run from Brazil. `n_issues` = 0 and no `SimDiagnostics` error at every checkpoint.

| Year | Defaults | Max inflation | Max debt/GDP | Companies active / created | Save (zstd) | Memory | Time per month |
|---|---|---|---|---|---|---|---|
| 1 | 0 | 168% VEN | 1.98 JPN | 569 / 569 | 3.0 MB | 150 MB | 0.65 s |
| 5 | 0 | 89% SDN | 1.88 JPN | 569 / 569 | 5.0 MB | 190 MB | 0.65 s |
| 10 | 0 | 166% SDN | 2.41 UKR | 568 / 569 | 5.4 MB | 193 MB | 0.81 s |
| 25 | 1 | 208% SDN | 2.49 CHN | 562 / 591 | 6.0 MB | 199 MB | 0.74 s |
| 50 | 1 | 226% SDN | 5.08 PLW (before the fix below) | 523 / 733 | 7.4 MB | 209 MB | 0.91 s |
| 100 | 2 | 247% SDN | 9.21 BRA (passive player) | 399 / 1,660 | 12.3 MB | 288 MB | 1.21 s |

* After the year-50 run, the insolvency rule was corrected so that dollarised countries are no longer exempt (`FiscalEngine.is_insolvent`).
* Up to year 50 the values are inside the acceptance limits. Between years 50 and 100 the macro model drifts into stagflation and nominal values explode (US GDP 15.9 million bn US$ at year 100): see `KNOWN_ISSUES.md` item 5b. This is a calibration limit of the pre-existing macro model, not a crash or a NaN, and it is documented rather than hidden.
* `tests/long/trace.gd` prints growth, inflation, policy rate, output gap, debt and money financing of five large economies every 5 years (used to find the year-45 drift).

## 6. Final verification of this audit

Suite 131/131, smoke pass, layout OK in nine runs, no `SCRIPT ERROR` anywhere.
