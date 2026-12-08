# Beyond Power — progress

## Initial state (audit, 08/12/2026)

- Checkpoint: tag `checkpoint-pre-bp3` (commit `ce02d15`).
- The project has no `CLAUDE.md`. Its rules live in `docs/ARCHITECTURE.md`, `docs/PROGRESS.md` and `docs/ECONOMIC_MODEL.md`.

| Area | What exists |
|---|---|
| Persistence | `SaveService`: ZSTD binary envelope with SHA-256, backup rotation and migration (`SCHEMA_VERSION = 2`); state in `WorldState.to_dict()`. There is no SQLite. The background autosave from the last update is in place. |
| Economic services | `EconomyEngine` (gap, confidence, investment, Okun), `FiscalEngine`, `MonetaryEngine`, `TradeEngine`. |
| Sectors | `SectorRunner`: industry with 50 chains and capacity in USD bn/yr, resources with world prices, energy, infrastructure (factory projects with public, PPP or foreign funding), society, technology and others. |
| Events | `EventBus` (signals), `ProceduralEvents` (events v2), `NewsService` (WORLD NEWS), `AdvisorService` (WORLD ADVISOR). |
| WORLD AI | `WorldAI`, `ActionService`. |
| Navigation | `Routes` (8 departments), `ShellPage` / `PanelPage`, `dashboard.gd` (stack, LRU). |
| Components | `MetricCard`, `NavigationCard`, `TapCard`, `EconomicChart`, `ResponsiveTable`, `PolicyStepper`, `ConfirmSheet`, `ActionSheet`, `StatusBadge` and others. |
| Tests | 56 unit and integration tests, all passing at `ce02d15`. Also a smoke test (430 days, save/load), plus layout and touch-drag checks over 42 pages. |

## Phases

- [x] F0 — audit, checkpoint, documents
- [x] F1 — WORLD BUSINESS (data, financial engine, labour, BusinessDecisionEngine, attractiveness, FDI, state-owned companies, distress)
- [x] F2 — WORLD MARKET (shares, indices, fundamental value, events, macro effects)
- [x] F3 — interface, tests, persistence, APK
- [x] F4 — 6.10 Interface of WORLD MARKET
- [x] F5 — WORLD PROJECTS (section 7)
- [x] F6 — WORLD FORECAST (section 8)
- [x] F7 — WORLD CABINET (section 9)
- [x] F8 — WORLD AGENDA (section 10)
- [x] F9 — WORLD LEGACY (section 11)
- [ ] F10 — integration (sections 12–20)

## Result of F1–F3

- 569 companies: 50 real plus fictional companies in every country. 302 are listed, and there are 60 national indices plus the global index.
- Two simulated years with Brazil: no balance-sheet gap; prices positive; indices between 1,000 and 1,250 after 2 years; about 2 FDI proposals per year for the player (more with higher attractiveness).
- Cost: the monthly business step is about 30 ms on desktop; decisions run on day 15. A month day takes about 100 ms (it was about 95 ms before).
- Tests: 73/73 (17 new). Smoke passes. Layout and scroll checks pass on 49, 50 and 60 pages at 412x915, 360x780 and 915x412.
