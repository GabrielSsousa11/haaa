# Data schema (saves and local files)

The game does not use SQLite. The whole match is one `Dictionary`
(`WorldState.to_dict()`), serialised with `var_to_bytes` and stored in a ZSTD
envelope with a SHA-256 checksum (`SaveService`). See `ARCHITECTURE.md` ("Persistência")
for the reason.

## Schema versions

| Version | Introduced by | Migration step (`SaveService.migrate`) |
|---|---|---|
| 0 | pre-release | Adds `relation_deltas` |
| 1 | Marco 1 | Sets `globals.needs_sector_init`. Sectors are rebuilt from the country database on load (`CountryRepository.ensure_sectors`). |
| 2 | Marco 2 / UX2 | — |
| 3 | BEYOND POWER (F10) | Records `globals.bp3_migrated_from = 2`. No simulated value is rewritten; the new systems start lazily on first use. |

### Load procedure

`load_slot`:

1. Reads the main file. If it is corrupt, reads `.bak1` and then `.bak2`. The checksum is verified before decoding, and objects are never decoded.
2. If the file's schema is older than the current one, the file is copied once, byte for byte, to `<slot>.pre_v<N>` before anything else. This keeps a copy readable by the older version.
3. Migrates one version at a time. A save from a newer version is refused (`newer_version`).
4. Validates the result (`SaveService.validate`): there are countries, the player's country exists, the date is not negative and `globals` is a dictionary. On failure nothing is loaded and the original files stay untouched.

`delete_slot` also removes the `.pre_v*` copies.

## Top level (`WorldState.to_dict`)

| Key | Content |
|---|---|
| `schema_version` | int (3) |
| `day_index` | days since 01/01/2026 |
| `player_id`, `seed_value`, `rng` | player, seed, state of the main RNG |
| `world` | world variables: `oil_price_index`, `risk_aversion`, `trade_tension`, `interest_rate`, ... |
| `union_rates`, `relation_deltas`, `active_world_events`, `bills`, `news`, `next_bill_id`, `game_over_reason`, `stats` | pre-expansion state |
| `globals` | world-level systems (below) |
| `countries` | `{ISO3: CountryState.to_dict()}` |

## `globals` (world level)

| Key | System | Created |
|---|---|---|
| `market` | commodity market (pre-existing) | new game / sector init |
| `mode`, `options`, `challenge` | game mode | new game |
| `biz` | WORLD BUSINESS: `companies` {id: company}, `order`, `proposals`, `incentives`, `contracts`, `next_proposal`, aggregated history | first use (`BusinessEngine.ensure`) |
| `fin` | WORLD MARKET: `assets`, `indices` (value, peak, daily/weekly/monthly history), `events`, `flows` | with `biz` |
| `legacy_weights` | optional LEGACY weights (renormalised) | only if changed |
| `bp3_migrated_from` | marks a save migrated from schema 2 | migration |

## `CountryState.sectors` (per country)

| Key | System | Created |
|---|---|---|
| `industry`, `energy`, `resources`, `infra`, `ministers`, ... | pre-existing sectors | sector init |
| `mega` | WORLD PROJECTS: `projects` {id: project}, `order`, `next` | the first megaproject proposed |
| `cabinet` | WORLD CABINET: proposals, meetings, appointments, evaluations, cooldowns, events | first cabinet step |
| `agenda` | WORLD AGENDA / goals: `goals`, `order`, `plans`, `credibility`, `events` | first plan or goal |
| `legacy` | WORLD LEGACY: `current` (term snapshot, `limited` flag), `terms` (closed records, never rewritten), `achievements`, `streaks` | first monthly step of the player |

Countries that never use a system have no key for it, which keeps saves small.

## Local files outside the match

| File | Content |
|---|---|
| `user://saves/<slot>.sav` (+ `.bak1`, `.bak2`, `.pre_vN`) | matches |
| `user://forecast_studies.json` | saved WORLD FORECAST studies; they do not belong to any match |
| `user://legacy_gallery.json` | presidential gallery across matches (max 60, deduplicated by seed, country and start day) |
| `user://settings.cfg` | language, theme, accessibility |

## Sizes (long run, 195 countries, 569 companies)

| Year | Raw `var_to_bytes` | ZSTD file |
|---|---|---|
| 1 | ~17 MB | ~3.0 MB |
| 5 | ~25 MB | ~5.0 MB |
| 10+ | ~26 MB | ~5.2–6 MB (history is bounded and aggregated) |
