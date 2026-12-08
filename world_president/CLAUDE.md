# WORLD PRESIDENT — working notes

Godot 4.3, typed GDScript (warnings are errors). Android-first portrait UI. pt-BR, en and es. Fully offline.

## Rules (from the master prompt)

- Never restart the project. Don't rewrite systems that already work without a reason.
- Don't remove features to make the work easier.
- BEYOND POWER covers only its 7 systems: BUSINESS, MARKET, PROJECTS, FORECAST, CABINET, AGENDA and LEGACY. Everything else is out of scope (see `docs/expansions/BEYOND_POWER.md`).
- No paid APIs, external servers, permanent connection, paid generative AI, or real-time financial data.
- Real companies: public 2026 data only. Don't invent crimes or misconduct for them. No proprietary logos, and no implied sponsorship.
- The player never sets share prices directly. There is no presidential autopilot, and no button that automates the whole country.
- To change an existing formula, write down the reason, run regression tests and document it in the "Formulas changed" table of `docs/expansions/BEYOND_POWER.md`. Never rewrite the history of a match.
- Monetisation stays as it is: no purchases, no forced ads, free themes.
- Compound annual rates become monthly as `(1+r)^(1/12)−1`, never `r/12` (`BusinessEngine.monthly_rate`).
- New per-country or world state is created lazily, and saves must keep loading (`SaveService.migrate`, `docs/DATABASE_SCHEMA.md`).

## Layout

- `scripts/simulation`: world state, monthly loop (`SimulationRunner`), advisor, news.
- `scripts/economy`: macro model. Its coefficients are in `ModelParams`.
- `scripts/business`: companies, FDI, stock market.
- `scripts/projects`: megaprojects.
- `scripts/forecast`: the isolated impact simulator.
- `scripts/cabinet`, `scripts/agenda`, `scripts/legacy`: government systems.
- `scripts/core`: `GameManager`, `EventBus`, `DomainEvents`.
- `scripts/persistence/save_service.gd`: ZSTD + SHA-256 envelope and step-by-step migration.
- `scripts/ui`: shell (`Routes`, `ShellPage`), components, pages.
- Strings live in `tools/localization/strings*.py` as `key | pt | en | es` lines. Run `python3 tools/localization/strings.py` to regenerate `data/translations/*.json`.

## Commands

- Tests: `GODOT=<godot> ./run_tests.sh [filter] < /dev/null`. The full suite takes about 6 minutes.
- Smoke: `godot --headless --path . res://tests/smoke/smoke.tscn`.
- Layout check:
  ```
  xvfb-run -a godot --rendering-method gl_compatibility --resolution 412x915 --path . res://tests/smoke/screenshot.tscn -- <dir> [only_check] [1.5|ui=extra_large]
  ```
  Run it at 412x915, 360x780 and 915x412. Expect `LAYOUT_OK`, `SCROLL_OK` and `SCREENS_OK`.
- Stress (run from the project folder, one at a time; they share the autosave file):
  - `res://tests/stress/load_all.tscn`: loads every script, scene, resource and JSON file. Expect `LOADALL ... bad=0`.
  - `res://tests/stress/sweep.tscn -- <days> <from> <to>`: plays every country in every game mode. Expect no `ERROR`/`SCRIPT ERROR` line.
  - `res://tests/stress/monkey.tscn -- <seed> <steps> <ISO3> <mode|menu>`: presses buttons, options and sliders at random in the real UI. Expect `MONKEY_DONE`.
  - `WP_LOCALE=en|es|pt_BR` selects the language of the layout check, which also prints `MISSING_KEYS 0`.
- Long runs: `godot --headless --path <copy of the project> --script res://tests/long/long_run.gd -- <years> <ISO3> <out.json>`. Always run them from a copy, because editing scripts mid-run breaks it.

## Documentation (update at the end of each phase)

`docs/PROGRESS.md`, `docs/ARCHITECTURE.md`, `docs/DATABASE_SCHEMA.md`, `docs/ECONOMY_MODEL.md` (and `ECONOMIC_MODEL.md` for the macro model), `docs/TEST_REPORT.md`, `docs/KNOWN_ISSUES.md`, `docs/expansions/BEYOND_POWER*.md`.

Record the phase, the files changed, the tests run and their results, the known issues and the next task.

## Status

BEYOND POWER F0–F10 are done. Next: a UI pass for the size presets above 100% (`KNOWN_ISSUES.md`), then phase 10 (regression, Android device tests, balancing).
