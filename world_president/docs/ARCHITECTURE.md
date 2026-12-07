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
  world_ai/      WorldAIManager
  persistence/   SaveService
  localization/  LocalizationManager (autoload "Loc")
  ui/            UiKit, MapView, MapLayers, LineChart, panels/, dialogs/, screens/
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
