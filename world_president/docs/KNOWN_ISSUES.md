# Known issues and limitations

Last updated: BEYOND POWER F10 + code audit (12/2026).

## Simulation

| # | Issue | Impact | Free alternative / plan |
|---|---|---|---|
| 1 | Countries whose real 2026 data already show very high inflation (Venezuela, Sudan, Zimbabwe) stay in high inflation (100–250% a year) during long runs. | Realistic for their starting point, but it is not a sign of recovery. | Recovery needs policy: an AI stabilisation plan for those countries is not modelled. |
| 2 | Captive-central-bank countries now default when debt passes 2.5× GDP or the deficit exceeds the seigniorage cap (F10 fix). The AI then restructures with a fixed 30% haircut. | Debt cycles of about 1.7→2.5× GDP for Sudan and Venezuela over decades. | A negotiated haircut that depends on the debt level. |
| 3 | AI governments do not start megaprojects. They do run cabinets, replace interim ministers through the same action as the player, and their companies and markets follow the same engines. | Megaprojects are a player tool; AI countries invest only through the existing infrastructure projects. | A WORLD AI candidate "megaproject" using `MegaprojectEngine.quote`. |
| 4 | Companies created lazily in a migrated (schema 2) save start from the 2026 calibration and adjust to the country's current economy over the following months. | The first months of company data in an old save are approximate. | Documented in the migration note; the macro model is not affected. |
| 5 | **World slides into stagnation and deflation over decades (pre-existing macro calibration).** After 20–30 years without player action, the median output gap reaches −4% to −7%. Many countries sit at the −3% inflation floor and the world rate stays at its 0.5% floor (a deflation spiral at the lower bound), and debt/GDP drifts up. The same diagnostic on the pre-expansion checkpoint (`checkpoint-pre-bp3`) gives worse figures: 83 countries in deflation at year 30 and US debt at 3.4× GDP, against 53 and 1.8× with BEYOND POWER. | Matters only for very long matches (20+ years). | Phase 10 balancing: anchoring of inflation expectations at the lower bound, AI fiscal stimulus at the lower bound, and mean reversion of the output gap. It is not changed here, because the macro formulas need a decision and regression. |
| 5b | **Resolved in the F10 audit — very long matches (50–100 years).** The passive 100-year run showed stagflation and a nominal explosion after year 45 (US GDP 15.9 million bn US$, US inflation 12%, own-country debt 9×). Causes and fixes: non-renewable oil ran out with no substitution (new long-run substitution stock, `docs/ECONOMY_MODEL.md` item 5); a defaulted debt kept compounding (creditors now force a restructuring above 5× GDP, item 4); dollarised and euro-area countries had no insolvency limit (item 2). Result at year 100: US GDP 124 thousand bn US$, US inflation 3.8%, Japan 0.4%, max inflation 244% (Sudan, a 2026 high-inflation start), max debt 4.7× (Germany, euro limit 5×). Save 9.6 MB, 262 MB of memory, 0.9 s per month. What remains of the slow stagnation is item 5. Second economy pass (QE at the rate floor, premium-loop fix, AI gas build): US GDP at year 100 rose to 790 thousand bn US$ (inflation 1.8%), Germany 1.1%, Japan 4.0%, max debt 4.2× (Vatican-sized outlier), no issues; but China still deflates (−3.2%, gap about −10%) and the US debt reached 3.2× (issuer exempt). The remaining drag is the world oil scarcity and energy shortage of importers (many are islands with no weight in GDP). | — | See `docs/TEST_REPORT.md` section 5. |
| 6 | The simulation is a game model, not a forecast. | — | Shown in FORECAST, the news disclaimer and the docs. |

## Performance (desktop reference, headless)

- About 0.7–0.9 s for each simulated month of all 195 countries during long runs, i.e. about 25–30 ms per in-game day.
- The game spreads the sector work across the month, so no frame computes all countries at once.
- Memory stays at about 150–200 MB.
- Save files: about 3 MB in year 1, and about 5–6 MB once the bounded histories fill up.
- No physical Android device was available in this environment. Android performance was not measured on hardware: the APK builds and the layout is checked at phone resolutions. Testing on a mid-range phone is still pending.

## Interface

- **Interface size presets above 100% overflow on narrow phones (pre-existing, since UX2).**
  - Each preset shrinks the logical canvas: 420 px at 100%, 365 px at 115%, 323 px at 130%, 280 px at 150%.
  - The pages were only designed and checked at 420 logical px. The 360x780 check renders at the same logical width, so it does not test this.
  - Measured with `screenshot.tscn -- <dir> only_check ui=<preset>` at 412x915:

    | Preset | Pages with horizontal overflow (of ~118) |
    |---|---|
    | 115% | 12 |
    | 130% | 72 |
    | 150% | 118 |

  - Text scale 150% (`... only_check 1.5`) overflows on 36 pages. Scale checks never write the player's settings (`UiSettings.persist = false`).
  - Causes: single-line labels (`Label` without autowrap) and fixed rows (`HBoxContainer` and grids) spread over many pages. There is no single shared component behind it.
  - Plan: a dedicated UI pass. Wrap labels by default in `UiKit.label` (with expand flags in rows), stack rows vertically below 360 px, then run the checks at `ui=extra_large` and text 1.5 in CI.
  - Nothing is cut at 100%: `LAYOUT_OK` at 412x915, 360x780 and 915x412.
- The section 21 component names map onto existing or new components. See `expansions/BEYOND_POWER.md` ("Design system mapping").

## Tooling

- Long runs (`tests/long/long_run.gd`) are outside the regular suite because they take 15–30 minutes. Run them from a copy of the project: editing scripts while one runs breaks it.
