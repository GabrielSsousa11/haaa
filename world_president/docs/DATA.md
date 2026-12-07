# Dados

## Princípio

Nenhum número inventado é apresentado como oficial. Cada indicador inicial é um registro
`{v, u, src, ref, cls, q}`: valor, unidade, fonte, ano de referência, classe e qualidade (0–1).

| classe | significado |
|---|---|
| `observed` | publicado pela fonte para aquele ano |
| `estimated` | projeção da fonte (FMI WEO) ou lacuna preenchida pela mediana de países comparáveis (mesma região e grupo de renda) |
| `simulated` | parâmetro do jogo derivado de dados por regra documentada (meta de inflação, juro inicial, crescimento potencial) |
| `curated` | classificação institucional mantida pelo projeto (sistema de governo, moeda, organizações) |

O painel **País → Origem dos dados iniciais** mostra a classe e a fonte de cada valor; a tela de
seleção avisa quando um país depende muito de estimativas. Após o início, tudo evolui pela
simulação — os valores do jogo não são previsões.

## Fontes (livres)

- Banco Mundial — World Development Indicators (API pública)
- FMI — World Economic Outlook DataMapper (dívida, receita, despesa, PIB, inflação, desemprego)
- PNUD — Human Development Report 2025 (IDH)
- Natural Earth — fronteiras 1:50m (domínio público)
- Our World in Data — Energy dataset (Energy Institute, Ember, EIA; CC BY 4.0): matriz elétrica
  inicial por fonte
- Banco Mundial — Worldwide Governance Indicators (CC BY 4.0): corrupção, estado de direito e
  eficácia do governo, usados nos módulos de segurança e ministérios
- `WP-APPROX` — participações de produtores de recursos naturais **arredondadas** a partir de
  resumos públicos do USGS e da FAO (`tools/data_import/resource_reference.py`). São marcadas como
  estimativas, aparecem assim na interface e devem ser verificadas antes de qualquer uso fora do
  jogo.

### Dados setoriais (Marco 2)

Saúde, educação, indústria, energia, infraestrutura, defesa, segurança, tecnologia e meio
ambiente partem desses indicadores por regras documentadas em `scripts/sectors/sector_setup.gd`
(calibradas para que os primeiros meses reproduzam os dados de partida). Esses valores derivados
são **simulados**, não oficiais: a interface nunca os apresenta como estatística real. Nomes de
ministros, partidos, organizações internacionais criadas na partida e notícias são fictícios.

## Pipeline

```
python3 tools/data_import/fetch_sources.py     # baixa para tools/data_import/cache (não versionado)
python3 tools/data_import/build_countries.py   # gera data/countries/countries.json
python3 tools/map_processing/build_map.py      # gera data/maps/world.json (2 LODs)
python3 tools/validation/validate_data.py      # checa faixas, unidades, cobertura, coerência
python3 tools/localization/strings.py          # gera data/translations/*.json
```

195 países jogáveis: 193 membros da ONU + Palestina + Vaticano. Territórios e áreas disputadas
(p.ex. Kosovo, Taiwan, Saara Ocidental) aparecem no mapa como não jogáveis, sem posição política
do jogo sobre soberania. Classificações institucionais estão em
`tools/data_import/reference_data.py` e podem ser corrigidas ali.
