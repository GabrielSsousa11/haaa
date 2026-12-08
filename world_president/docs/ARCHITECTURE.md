# Arquitetura

World President é um projeto Godot 4.3 (GDScript tipado), 100% offline. A regra central:
**nenhuma fórmula na interface** — a UI lê o estado e envia comandos ao `GameManager`;
toda a lógica vive em serviços testáveis sem cena.

## Camadas

```
scripts/
  core/          EventBus (autoload), GameManager (autoload), SimRng, SimCalendar
  simulation/    CountryState, WorldState, CountryRepository, SimulationRunner,
                 PopulationEngine, EventManager, ProjectionService
  economy/       ModelParams, EconomyEngine, MonetaryEngine, FiscalEngine, TradeEngine
  politics/      PoliticalEngine, PolicyService, LegislativeEngine
  sectors/       SectorCatalog, SectorSetup, SectorRunner e um motor por área (sociedade,
                 saúde/educação, recursos/mercado, indústria, energia, infraestrutura,
                 defesa, segurança, tecnologia, meio ambiente, ministérios)
  world_ai/      WorldAIManager (fiscal), WorldAI (IA de utilidade com personalidades)
  persistence/   SaveService
  localization/  LocalizationManager (autoload "Loc")
  simulation/    (+) ActionService, ProceduralEvents, NewsService, AdvisorService,
                 ReportService, GameModes
  ui/            UiKit, UiSettings, MapView, MapLayers, LineChart, panels/, dialogs/, screens/
```

Autoloads são só três (globais de verdade): `EventBus`, `Loc`, `GameManager`.
Todos os motores são classes estáticas ou `RefCounted` que recebem o estado por parâmetro,
o que permite rodá-los em testes `--script` (sem autoloads) e no `ProjectionService`
(que clona o país e simula cenários alternativos).

## Tempo e determinismo

- `GameManager` acumula tempo real × velocidade (pausado, 1, 2, 5, 10, 20 dias/s) e avança
  no máximo 6 dias por frame: a simulação independe da taxa de quadros.
- `SimulationRunner.advance_day` dispara os ciclos diário, semanal, mensal, trimestral e anual
  (`SimCalendar`, dia 0 = 1º jan 2026).
- Toda aleatoriedade vem de `SimRng` (semente da partida, estado salvo no save).
  Os testes verificam que duas execuções com a mesma semente — e uma execução que salva e
  recarrega no meio — produzem bytes idênticos.

## Persistência (decisão: arquivos, não SQLite)

SQLite exigiria uma GDExtension nativa por plataforma (Android arm64 incluído), aumentando
risco de build e manutenção. O estado do jogo é um grafo pequeno (< 1 MB) sempre carregado
inteiro, então não há ganho de consultas. Decisão: arquivo binário próprio, em
`SaveService`:

- envelope: assinatura `WPSAVE`, versão de schema, SHA-256 do corpo, metadados JSON,
  corpo `var_to_bytes` (sem objetos) comprimido com ZSTD;
- escrita atômica: grava `.tmp`, relê e verifica o hash, gira backups `.bak1`/`.bak2` e só então
  renomeia — um save válido nunca é sobrescrito antes de o novo ser verificado;
- carga com recuperação automática a partir dos backups;
- `migrate()` por versão de schema; slots, autosave trimestral, exportar/importar.

## Mapa

`MapView` desenha todos os países como um único `ArrayMesh` triangulado com cores por vértice
(duas LODs, troca pelo zoom), fronteiras num mesh de linhas, índice espacial em grade para o
toque, rótulos com prevenção de sobreposição e marcadores para microestados.
`MapLayers` define as 17 camadas e legendas; nenhuma camada calcula economia.

## Localização

`tools/localization/strings.py` é a fonte única de textos (pt-BR, en, es) e gera
`data/translations/*.json`. `Loc.t(chave, args)` com fallback para inglês; formatação de
números, moedas, datas e unidades por idioma. Novo idioma = nova coluna + entrada em `LOCALES`.

## Testes

`./run_tests.sh` (variável `GODOT` aponta para o binário) roda o runner próprio
(`tests/run_tests.gd`, sem dependências): unidade (fórmulas, calendário, Taylor, dívida, Laffer,
palavras-chave, whitelist de eventos, localização), integração (saves, corrupção, backups,
migração) e simulação (determinismo, 195 países por 20 anos sem NaN/explosões, cenários de
política). `tests/smoke/smoke.tscn` roda o jogo completo com autoloads;
`tests/smoke/screenshot.tscn` gera capturas de tela das telas principais.

## Marco 2: ações, IA, eventos e interface

- **ActionService** é a única porta de entrada das ações setoriais. O jogador (via
  `GameManager.act`) e a WORLD AI chamam exatamente as mesmas funções, com as mesmas regras de
  custo e limite de endividamento (3% do PIB por ação).
- **WorldAI**: para cada país, avalia 9 necessidades, gera candidatos, calcula
  `utilidade = Σ benefício × peso × necessidade × confiança − custo − risco`, aplica cooldowns,
  contradições e memória, e executa no máximo 2 ações por avaliação. Países distantes do
  jogador são avaliados com menos frequência (níveis de detalhe mensal / 3 / 6 meses).
- **Agendamento**: os setores rodam em lotes distribuídos nos dias 1–28 de cada mês; no fim do
  mês rodam eventos, boletim de mercado, política/eleições, desafios e o passo mundial.
- **Interface**: `dashboard.gd` tem barra superior (bandeira, data, indicadores com tendência,
  alertas, notícias, velocidade), menu lateral com 25 áreas em 6 categorias e busca global de
  funções. Cada área é um `GamePanel` criado sob demanda. Temas e acessibilidade ficam em
  `UiSettings` (salvos em `user://settings.cfg`).
- **Diagnóstico**: `SimDiagnostics` mede tempo por fase; o painel Diagnóstico mostra o gargalo.

## Presidential Experience 2.0 (interface)

The overhaul only changed `scripts/ui/`. The simulation, the WORLD AI, the data and the saves are unchanged.

- **Shell**: `screens/dashboard.gd` holds the header (flag, name, date, speed, pause), the page area and `BottomNavigation` (Início, Mapa, Notícias, Assessor, Mais).
  - It keeps a back stack, with Android back and Esc.
  - Pages are kept in an LRU cache of 14, so scroll position and filters survive navigation.
  - `open_screen(id)` accepts the old IDs.
- **Routes** (`shell/routes.gd`): the single table of routes, departments (8), indicators, Mais items, editors and global search.
- **Pages** (`pages/*`): extend `ShellPage`, which builds once and then refreshes in place.
  - `PanelPage` wraps the existing `GamePanel`s, so no functionality was lost.
- **Presenters**: `Indicators` and `AdvisorPresenter` format and group data that already exists. They contain no economic formulas.
  - `AdvisorPresenter` only reads the advisor's output.
- **Components** (`components/*`): MetricCard, DepartmentCard, NavigationCard, SectionHeader, StatusBadge, ProgressMeter, AlertCard, EconomicChart, ResponsiveTable, PolicyStepper, ActionSheet, ConfirmSheet, PageHeader, CountrySelector and BottomNavigation.
- **Tokens and accessibility**: `UiSettings` holds the size scale (90–150% via `content_scale_factor`), the logical screen per orientation, contrast, colour-blind mode, reduced motion, haptics, favourites and recents.
  - `UiKit` applies them through the theme with the Inter font.
- **Tests**: `tests/smoke/screenshot.gd` opens every route and reports overflowing controls. `tests/smoke/smoke.gd` navigates the whole shell.

## BEYOND POWER (7 systems)

Details: `docs/expansions/BEYOND_POWER.md`. Schema: `docs/DATABASE_SCHEMA.md`. Units and consistency rules: `docs/ECONOMY_MODEL.md`.

- **Layers.** The systems sit between the macro model and the UI:
  - `scripts/business`: companies, FDI, market;
  - `scripts/projects`: megaprojects;
  - `scripts/forecast`: simulation on copies;
  - `scripts/cabinet`, `scripts/agenda`, `scripts/legacy`.
  They are static engines over plain `Dictionary` state, saved with the match. Their state is created lazily.
- **Order.** They are called from `SimulationRunner` in a fixed order ("Monthly processing order" in BEYOND_POWER.md). Feedback into the macro model goes through existing, bounded channels with a one-month lag.
- **Domain events.** `scripts/core/domain_events.gd` holds a queue for the live match only. `GameManager` publishes it as `EventBus.domain_event`. The simulation never calls the UI.
- **Terms.** `scripts/legacy/term_service.gd` is the single end-of-term path. AGENDA grades the term, LEGACY writes the record (never rewritten), then the domain event is published.
- **Isolation.** FORECAST works on `WorldState.from_dict(to_dict())` copies with their own RNG streams. Copies emit no domain events and never touch the live match (integration scenario 7).
- **UI.** The new systems live inside the existing departments: Economia (market, forecast), Governo (cabinet, agenda), Indústria (business), Infraestrutura (megaprojects) and Mais (legacy). Each has detail pages reached by progressive navigation. No new main department was added.
