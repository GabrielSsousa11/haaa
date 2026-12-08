# PROGRESS — Presidential Experience 2.0 (UI/UX overhaul)

This file tracks the interface overhaul. It only changes the presentation layer.
The simulation engines, WORLD AI, data, save format, formulas and the free,
no-ads model stay unchanged.

Git checkpoint before the overhaul: tag `checkpoint-pre-ux2` (commit 095001c).

## F1 — Audit (done)

What the interface looked like before the overhaul:

| Area | Problem found |
|---|---|
| Reference resolution | Designed for 1600×900 landscape. On a phone, text and buttons became about 40% of their intended size. |
| Navigation | A permanent side bar with 30 items in 6 groups took about 230 px of width. There was no back stack and no Android back handling. |
| Top bar | 8 indicators in one row, which scrolled sideways on phones. The speed buttons were 6 small toggles. |
| Panels | Fixed-width rows overflowed at 420 px wide: the budget had 190+160+150 px rows; the overview and projection views had 3-column grids; the mandate table had 4 columns. As a workaround, horizontal scrolling was turned on. |
| Dialogs | Save and settings dialogs had a 620–640 px minimum width. The main menu had a 520 px side panel. |
| Updates | Every simulated month rebuilt the whole visible panel. |
| Country choice | Long drop-down lists of 194 countries. |
| Colour | Some states used colour only, for example the green/red value text. |

## F2 — Design system (done)

- `scripts/ui/ui_tokens.gd` holds the tokens:
  - Text sizes: display 30, page 24, card 19, body 17, secondary 15, minimum 14.
  - Metrics: main 32, secondary 23.
  - Touch: 48 minimum, 56 buttons, 64 primary.
  - Spacing: gaps 10, padding 16, radius 14.
  - Motion: 120–250 ms.
  - UI size presets.
- Font: Inter (SIL OFL), stored in `assets/fonts`.
- The palette is the one from the brief. It is applied to the six existing themes, which are all free.
- `UiKit` is the central theme resource and helpers. Its old API is kept.
- Components live in `scripts/ui/components`:
  - Cards and navigation: TapCard, MetricCard, DepartmentCard, NavigationCard, AlertCard.
  - Status and headers: StatusBadge, SectionHeader, PageHeader, ProgressMeter.
  - Data and editing: ResponsiveTable (cards on phones), PolicyStepper (slider with −/+ and typed entry), EconomicChart (legend, periods, touch tooltip).
  - Overlays and selection: ActionSheet, ConfirmSheet (holds the clock while open), BottomNavigation, CountrySelector (searchable, with flags).
  - Icons: UiIcon, vector icons drawn in code with no image files.
- Money is formatted with `Loc.money()`, for example "US$ 2,32 tri", "R$ 850 bi" or "42,5 mi". The exact value is shown on tap. Rounding is for display only.

## F3/F4 — Shell, cabinet and departments (done)

- `scenes/dashboard` is now the shell (`dashboard.gd`):
  - Top bar: flag, country, date, big pause/continue and speed buttons, settings.
  - Page header: back, title, favourite, global search.
  - Bottom navigation: Início, Mapa, Notícias, Assessor (with alert badge), Mais.
- Pages are cached (LRU, 14 pages), so scroll positions and filters survive navigation.
- Back works the same everywhere: header button, Android back and Esc. From the cabinet it asks before leaving to the menu.
- Theme, language and size changes reload only the interface, keeping the match and the current page.
- Simulation updates refresh only the visible page. The cabinet changes values in place.
- Cabinet (`HomePage`):
  - Approval card with popularity bar, trend and up to 3 alerts.
  - 7 indicator cards: GDP, growth, inflation, unemployment, debt, policy rate, primary balance. Each opens its detail page.
  - 8 department cards with alert badges.
  - Favourites and recent pages.
- Departments (`Routes.DEPARTMENTS`) are Economia, Governo, Sociedade, Indústria e Comércio, Diplomacia, Defesa e Segurança, Infraestrutura, and Tecnologia e Desenvolvimento.
  - Each page shows indicators with world rank, the advisor's alerts for that department, and large cards to every existing screen.
  - All 28 former screens stay reachable.
- Indicator pages (`MetricPage`) show:
  - Current value (tap for the exact value) and target or expectations.
  - History chart with 1y / 3y / all.
  - A 12-month outlook without new measures (`ProjectionService.baseline`, read-only and run on a clone).
  - Causes measured by the advisor, typical effects, the suggested action, and a button to the right screen.
- Existing panels run inside the shell through `PanelPage`, an adapter that does not change their logic.
- `GamePanel` changes:
  - Page margins added and horizontal scroll turned off.
  - Grids are limited to 2 columns on phones.
  - No duplicate title.
- Rows that used to overflow now wrap. The budget uses PolicyStepper cards. Country pickers use CountrySelector.
- Important decisions ask for confirmation (budget, saves, leaving the match), and time is held while the question is open.
- The optional auto-pause when opening decision editors is on by default and can be turned off in Settings.

## F5/F6 — Editors, map, news, advisor, more (done)

Done:

- Fullscreen map:
  - Controls: search, layers sheet (all layers), zoom ± and centre, legend toggle, back to cabinet.
  - Country bottom sheet: flag, population, GDP, relation, government, stability, details, diplomacy.
- WORLD ADVISOR page:
  - Groups: Críticas / Importantes / Oportunidades / Informativas, with filter chips.
  - Each item shows causes, related indicators, consequence, suggested action, and buttons to the screen and department.
  - `AdvisorPresenter` is an adapter: the advisor rules are unchanged. Opportunities and informational items are plain facts read from the state.
- Mais: Rankings, Relatórios, Histórico (mandate comparison and decision log), Conquistas (new read-only `AchievementService`, stored in `globals`), Tutorial, Loja (states that everything is free), Temas, Configurações, Salvamento, Diagnóstico and Menu principal.
- Save slots are cards (`SaveList`), with confirmation before overwriting, loading over a match, or deleting.

- Dedicated editors:
  - **Social programme** (`SocialEditorPanel`, route `social_editor`). Its sections are programme, beneficiaries and rules, monthly value, and cost. The cost section shows monthly, annual, administration and % of GDP. It also covers funding and projected impacts (24-month `GameManager.project`). It ends with confirm and discard.
  - **Laws**: classification, cost and duration with large steppers, funding source, impact preview, then confirm before proposing.
  - **Central bank**: the rate stepper shows "current → new" and asks for confirmation. Autonomy proposals are confirmed too.
  - Cancelling a social programme or a law now asks for confirmation.
- Editors pause time while open if "Pausar ao editar" is on. Confirmations always pause and restore the previous speed.
- Tables turn into cards when the columns don't fit, and cells wrap.

Still optional: news filters as chips (today a filter option).

## F7/F8 — Accessibility, main menu, tests (done)

Done:

- UI size presets: Compacto 90%, Padrão 100%, Confortável 115%, Grande 130%, Extra grande 150%.
- The existing options remain: high contrast, colour-blind palette, reduced motion, larger touch targets and haptics.
- Trend states use an arrow icon as well as colour.
- Automated layout check (`tests/smoke/screenshot.gd`): every page is opened at 412×915, and any visible control past the screen edge is reported. All game pages pass.
- Smoke test updated for the shell: visits every route, follows the back stack home, then budget and law submission, 430 days, save/load.

- Responsive main menu:
  - Portrait: map on top, menu card below it.
  - Landscape: side panel.
- Orientation handling: the logical screen is 420×860 in portrait and 860×420 in landscape, so text keeps its size when the phone is rotated. Content is centred at 760 px max.
- Layout check passes (`LAYOUT_OK`) at 412×915, 360×780, 915×412 and 1280×800.
- 56 unit/integration tests pass, smoke passes.
- Old saves load: they get migration plus achievements in `globals`.

## Known limitations

- Validated on desktop renderers at phone resolutions (xvfb). Real-device checks are still needed for safe areas (notches), the on-screen keyboard and the feel of haptics.
- The 12-month outlook is the simulation's own central path without shocks. It is labelled as not being a forecast.

## Fix — scroll stutter (after UX2)

Reported: scrolling stuttered and froze on the phone.

Measured on desktop (a phone is several times slower):

| Step | Before | After |
|---|---|---|
| Autosave, every 3 months, main thread | ~800 ms | ~110 ms |
| Month end | ~100 ms | ~100 ms |
| Normal day | ~9 ms | ~9 ms |

Changes (the simulation results did not change):

- The autosave copies the state on the main thread and does the encoding, compression and writing on a worker thread. Loading, manual saving, going back to the menu and closing the app all wait for a save in progress to finish. The game saves through a temporary file that is renamed when complete, so no save is ever half-written.
- The clock pauses while a finger is on the screen and for 450 ms after it lifts, so the scroll can keep gliding. The simulation then catches up, so no heavy day lands in the middle of a gesture.
- Each frame spends at most 8 ms on simulation. Only the pace changes: no day is skipped.
- Pages are rebuilt only once the scrolling has stopped.
- The scroll starts after 10 px of movement instead of 24.

## Fix — touch scrolling blocked on many pages

Reported: on many tabs the screen could not be scrolled and looked cut off, so data was out of reach.

**Cause.** On a touch screen a page only scrolls if the finger's press reaches its ScrollContainer. In Godot these controls block the press by default:
- cards (`PanelContainer`), progress bars, separators and colour blocks;
- buttons and checkboxes created outside `UiKit`;
- dropdowns, which also opened on press;
- text fields and sliders.

On desktop the mouse wheel worked, so the earlier tests didn't catch it.

**Fix.**
- `UiSettings._touch_scroll_friendly` is hooked on `SceneTree.node_added`. Every blocking control inside a scroll area switches to PASS: it still receives its taps, and the drag also reaches the page.
- Dropdowns open on release.
- `SliderTouchGuard`: a horizontal drag moves the slider and a vertical drag scrolls the page.
- `FieldTouchGuard`: a drag on a text field scrolls the page, and a tap focuses the field and opens the keyboard. The field is only focusable after a real tap, because Godot would otherwise focus it as soon as a scroll started on it.
- Safe area: the app runs in immersive full screen, so the shell and the main menu now keep clear of the notch, camera cut-out and gesture bar (`UiSettings.safe_insets`).
- In the main menu, landscape is now detected from the 860 × 420 logical screen.

**Regression test.** `tests/smoke/screenshot.gd` turns on touch emulation and drags a finger at 30%, 50% and 70% of every page.

| Situation | Result |
|---|---|
| Before the fix | 11 of 42 pages failed |
| After the fix, 412×915 | 42/42 |
| After the fix, 360×780 | 43/43 |
| After the fix, 915×412 | 52/52 |

It also checks that:
- a tap opens a dropdown;
- a scroll never opens one;
- a horizontal drag moves a slider;
- a tap focuses a text field.

## WORLD PRESIDENT 3.0 — Beyond Power (WORLD BUSINESS and WORLD MARKET)

The details are in `docs/expansions/BEYOND_POWER*.md`.

**What was added**
- 569 companies: 50 real ones, with estimated data and the source recorded, plus fictional companies in every country.
- Simplified financial statements, with a balance sheet that always balances.
- Utility AI for company decisions.
- An investment attractiveness index from 0 to 100, weighted by sector.
- FDI proposals with negotiation and a fiscal NPV that accounts for additionality.
- Management of state companies, and distress and bankruptcy.
- Simulated indices for 60 countries plus a global index.

**Where to find it**
- The "Empresas e investimentos" pages are in the Industry department.
- The "Bolsa e mercado financeiro" page is in the Economy department.

**Changes to existing formulas.** Both terms below default to 0 and have tests.
- `FiscalEngine.revenue_ratio` gains the term `business_revenue_ratio`.
- `EconomyEngine.step_confidence` gains the term `market_confidence_adj`.

**Saves.** Old saves start the companies and the market when they are loaded. Their history is not changed.

**Tests.** 73/73.

### BEYOND POWER F4 — WORLD MARKET interface (6.10)
- Daily prices on trading days; 7D/30D/3M/6M/1Y/5Y/All charts.
- Seven market sub-pages: international, listed, sectors, gainers/losers, capital flows, history.
- WORLD ADVISOR market analysis; "simulated prices" badge on every page.
- New events: rally, inflows, confidence crisis, sector crisis.
- Market lowers or raises companies' financing cost (bounded, lagged).
- Tests: 75/75.

### BEYOND POWER F5 — WORLD PROJECTS (section 7)
- 30 megaprojects in 5 categories; life cycle with study, approval and 8 stages.
- Progress and cost formulas of 7.5 and 7.6, six funding sources, and multi-year commitments that are not booked as spending.
- Benefits go through the existing energy, industry, health, education and infrastructure channels, in proportion to operational capital.
- Maintenance and depreciation; economic, financial and fiscal NPV.
- Configurable energy-independence programme with indicators.
- Infrastructure department pages: available, under way, done, suspended, committed budget, schedule, benefits, energy independence.
- Template editor with a quote, and a project page with approve, revise, expand, suspend, resume and cancel. Consequences are shown before confirming.
- Tests: 11 new (test_projects).

### BEYOND POWER F6 — WORLD FORECAST (section 8)
- Impact simulator that runs on a copy of the world: the real game is never changed.
- With/without pairs on the same seeds in central, favourable and unfavourable scenarios. Percentiles are shown only with ≥ 20 paths, otherwise the scenarios are labelled illustrative.
- Horizons 3–48 months, plus 10 years at the advanced level; 14 metrics in % or p.p.
- Fiscal cost (direct, dynamic, social block 8.8), institutional route, risks, and the WORLD ADVISOR explanation.
- Background jobs with real progress, cancellation, a queue limit and a cache. The UI never blocks.
- "Simular impactos" in the budget, laws, social programme, megaproject, project and state-company pages.
- Result page with Approve (through the normal institutions), Adjust, Simulate again, Save study and Cancel. Saved studies; comparison of up to 3 proposals.
- Tests: 7 new (test_forecast), 93/93 in total.

### BEYOND POWER F7 — WORLD CABINET (section 9)
- Full minister profiles (deterministic, fictional), competences per area and strict limits: ministers never decide taxes, laws, debt, programmes, privatisations, monetary policy, treaties or megaprojects.
- Proposals with problem, evidence, impacts, risks, cost, deadline and route; approve (institutions), simulate (FORECAST), revise, postpone, reject, adjust budget.
- Cabinet meetings (6 types + individual) with positions and conflicts.
- Ministerial goals with progress, feasibility, risk and revisions (shared with AGENDA).
- Bounded efficiency formula (documented, regression-tested), crises with verifiable causes and cooldowns, quarterly evaluation per unit of resource.
- Government → Gabinete presidencial with the 7 sections of 9.11 and minister, proposal, meeting and goal pages.
- Tests: 13 new (test_cabinet).

### BEYOND POWER F8 — WORLD AGENDA (section 10)
- Optional government plan at a new game and at each term, from 7 editable templates (moderate targets), or skip.
- Increase, decrease and maintenance goals with the 10.5/10.6 formulas, feasibility classes, incompatibility warnings, revisions that keep the original.
- Public promises move credibility (reduced by verifiable shocks and effort) and a bounded approval factor (documented formula change).
- Term evaluation weighted by category; terms closed by elections are recorded and never rewritten.
- Government → Plano de governo with the 7 sections of 10.11; ADVISOR alerts for goals, promises, revision requests and urgent proposals.
- Tests: 7 new (test_agenda).

### BEYOND POWER F9 — WORLD LEGACY (section 11)
- Term snapshot (never overwritten; old saves start a flagged partial record), 9 weighted dimensions with bounded normalisation, comparison with similar countries and the world, term averages against end-of-term sprees.
- Bands as internal game ratings; 12 presidential achievements with criteria, prerequisites, minimum period, sustained streaks and dates.
- Local presidential gallery (realistic vs sandbox, mode advantages flagged); single end-of-term path (TermService) that preserves the whole match.
- Mais → Meu legado, Mandatos anteriores, Conquistas presidenciais, Comparação de governos, Relatório histórico; automatic end-of-term screen.
- Tests: 8 new (test_legacy).


### BEYOND POWER F10 — integration and full code audit (sections 12–31)

* **Integration:** monthly processing order, domain events, advisor alerts, news, WORLD AI, save migration (schema 3), compound monthly rates, firm entry, long-run fixes (hyperinflation, unbounded debt, permanent defaults).
* **Audit (12/2026):** every script, scene, resource and JSON loads; every route renders in three languages and three resolutions without overflow or missing keys; every country plays in every game mode; random UI use found no error. Fixed: Spanish overflow on the capital-flows page (chart legend), empty minister name in cabinet news (`ministry.` key), division by zero in charts with a single point, a stale dashboard reload in the same frame, a frozen simulation clock after a lost touch release, insolvency rule that exempted dollarised countries, non-atomic writes of the legacy gallery and forecast studies (`AtomicFile`), two unused locals.
* **Tools added:** `tests/stress/` (`load_all`, `sweep`, `monkey`) and `WP_LOCALE` for the layout check.
* **Known issues:** `docs/KNOWN_ISSUES.md` (size presets above 100%, stagflation after year 45, Android performance not measured on hardware).
* **Next task:** UI pass for presets above 100%, then phase 10 balancing (regression, device tests).

### Long-run balance and unlimited terms (post-audit)

* **Very long matches fixed.** Oil substitution stock (`ResourceMarket.substitution_after`), forced restructuring of runaway defaulted debt, insolvency limits for dollarised and euro-area countries. A passive 100-year run now ends with US inflation 3.8% and US GDP 124 thousand bn US$ (before: 12% and 15.9 million). See `docs/ECONOMY_MODEL.md` items 2, 4 and 5 and `docs/KNOWN_ISSUES.md` 5b.
* **Unlimited terms option at the country selection.** A switch under the game mode (every mode except observer and lifetime president) removes the term limit of the player's government (`GameModes.has_unlimited_terms`, option `unlimited_terms`). Elections still happen, unlike the lifetime-president mode. Strings `select.unlimited_terms*`.

* **Economy pass 2.** Quantitative easing at the rate floor, premium/deficit loop fix, AI builds firm gas when reserves are thin and stops consolidating in a slump (commit c86aca4). Passive 100-year run: no issues, but China keeps a deflationary slump and the US debt is higher (3.2×). See `docs/KNOWN_ISSUES.md` 5b and `docs/expansions/BEYOND_POWER.md`.
