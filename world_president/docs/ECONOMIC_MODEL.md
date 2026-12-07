# Modelo econômico (simplificado)

Modelo de jogo inspirado em macroeconomia padrão. **Não é previsão.** Coeficientes em
`scripts/economy/model_params.gd`, sobrescrevíveis por `data/scenarios/model_params.json`.
Passo mensal por país, nesta ordem: política monetária → confiança → comércio → investimento →
potencial → produto → inflação → emprego → fiscal → população.

## Produto
- Hiato do produto converge a um alvo formado por impulso monetário (juro real vs. neutro, com
  defasagem ~10 meses), impulso fiscal (multiplicador que cai com dívida alta e economia aberta),
  confiança, exportações líquidas e choques.
- Acima de +3% de hiato, gargalos: só 35% do excesso de demanda vira produto (o resto vira preço).
- Potencial cresce com investimento, capital humano e infraestrutura (retornos decrescentes),
  menos arrasto de instabilidade.

## Preços
- Phillips com inércia: π converge para mistura de expectativas e inflação passada + inclinação ×
  hiato + repasse cambial. Expectativas adaptativas ancoradas pela credibilidade do banco central.
- Emissão para financiar déficit gera inflação adicional.

## Emprego
- Lei de Okun na forma de hiato; histerese eleva o desemprego estrutural após recessões longas.

## Banco central
- Regra de Taylor adaptada: `i* = r_n + π_e + a·min(π−meta, 6pp) + b·hiato`, passos de 25 bp,
  suavização. Com independência ≥ 0,4 o jogador **não** define juros; pode mudar a autonomia
  por lei (Legislativo). Uniões monetárias seguem a âncora (euro, CFA, Caribe Oriental).

## Fiscal e dívida
- Receitas por base tributária com elasticidade e efeito tipo Laffer:
  `base ∝ ((1−t)/(1−t₀))^e`. Gastos por função com estabilizadores automáticos.
- `dívida_{t+1} = dívida_t + juros − resultado primário + ajustes patrimoniais`
  (privatização reduz dívida, não é receita primária).
- Juros: parte doméstica paga juro básico + prêmio de prazo + parte do prêmio de risco.
  Prêmio de risco cresce com dívida e déficit acima da tolerância que o mercado já precificava,
  com desconto para moedas de reserva. Calote e reestruturação possíveis.

## Setor externo
- Câmbio real reverte à paridade, com carry, reprecificação de risco, intervenções e crises.
- Exportações dependem da demanda mundial e do câmbio real; importações da demanda doméstica,
  câmbio e tarifas. Reservas absorvem a diferença da conta corrente.

## Política
- Aprovação semanal reage a desemprego, inflação (vs. referência adaptativa), crescimento,
  carga tributária e gasto social. Eleições, impeachment e colapso de regime conforme o sistema
  de governo do país. Probabilidade de aprovação de leis = sigmoide do apoio legislativo,
  popularidade e magnitude da medida.

## Projeções
`ProjectionService` clona o país e simula 24 meses com e sem a medida (3 sementes), mostrando
diferença central e faixa provável (mínimo ±25%), custo fiscal e chance de aprovação.

## Setores (Marco 2)

Cada módulo de `scripts/sectors/` guarda seu estado em `CountryState.sectors` e só altera o
modelo macro por meio de canais explícitos (oferta, preços, custos fiscais, aprovação).

- **Programas sociais** (`SocietyEngine`): `custo_anual = beneficiários × valor_mensal × meses
  + custo_administrativo`; beneficiários ≤ elegíveis (idade, renda, região e segmento). Ex.:
  5 milhões × R$ 200 × 12 = R$ 12 bilhões + administração.
- **Indústria** (`IndustryEngine.effective_output`): `produção = capacidade × utilização ×
  eficiência × min(insumos, energia, mão de obra)`, cada fator limitado a [0, 1].
- **Preço mundial** (`ResourceMarket.target_price`):
  `alvo = referência × (demanda/oferta)^(1/elasticidade)`, com a razão limitada para oferta ou
  demanda nulas; o preço caminha gradualmente até o alvo. A capacidade cresce com a tendência da
  demanda e com o sinal de preço.
- **Energia**: geração por fonte limitada por capacidade, combustível e clima (seca reduz
  hidrelétrica); déficit → racionamento/apagão, que reduz a produção industrial.
- **Infraestrutura**: custo, prazo, risco de atraso e de estouro dependem da eficiência
  administrativa; obras concluídas geram manutenção anual.
- **Aprovação** (`ElectionEngine.smooth`): `aprovação_nova = anterior × persistência +
  alvo × (1 − persistência)`; o alvo soma fatores de inflação, emprego, renda, saúde, educação,
  segurança, corrupção, crescimento, impostos, promessas, crises e liberdades.
- **Eventos** (`ProceduralEvents`): probabilidade mensal = base × multiplicadores ligados ao
  estado do país (ex.: seca × estresse hídrico); respostas têm custo e mitigação.
