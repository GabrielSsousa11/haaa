"""WORLD PRESIDENT 3.0 — BEYOND POWER strings (WORLD BUSINESS, WORLD MARKET).
Format: key | pt_BR | en | es"""
from table import parse

S = parse(r"""
# --- navigation ---
nav.business | Empresas e investimentos | Companies and investment | Empresas e inversiones
navdesc.business | Maiores empresas, investimento privado, IDE e estatais | Largest companies, private investment, FDI and state companies | Mayores empresas, inversión privada, IED y estatales
nav.business_companies | Empresas | Companies | Empresas
navdesc.business_companies | Lista com busca e filtros | List with search and filters | Lista con búsqueda y filtros
nav.business_proposals | Propostas de investimento | Investment proposals | Propuestas de inversión
navdesc.business_proposals | Negocie investimentos, incentivos e resgates | Negotiate investments, incentives and rescues | Negocie inversiones, incentivos y rescates
nav.business_soe | Empresas estatais | State companies | Empresas estatales
navdesc.business_soe | Participações do Estado e decisões de gestão | State holdings and management decisions | Participaciones del Estado y decisiones de gestión
nav.business_sectors | Setores empresariais | Business sectors | Sectores empresariales
navdesc.business_sectors | Empresas, receita e atratividade por setor | Companies, revenue and attractiveness by sector | Empresas, ingresos y atractivo por sector
nav.business_history | Histórico empresarial | Business history | Historial empresarial
navdesc.business_history | Decisões do governo e notícias de empresas | Government decisions and company news | Decisiones del gobierno y noticias de empresas
nav.market | Bolsa e mercado financeiro | Stock market | Bolsa y mercado financiero
navdesc.market | Índices simulados, ações e eventos financeiros | Simulated indices, shares and financial events | Índices simulados, acciones y eventos financieros
# --- hub ---
biz.intro | Empresas reais e fictícias reagem à economia do país: demanda, juros, câmbio, energia e políticas. Elas investem, contratam e demitem por conta própria. | Real and fictional companies react to the country's economy: demand, rates, exchange rate, energy and policies. They invest, hire and lay off on their own. | Empresas reales y ficticias reaccionan a la economía del país: demanda, tipos, tipo de cambio, energía y políticas. Invierten, contratan y despiden por su cuenta.
biz.companies | Empresas | Companies | Empresas
biz.company | Empresa | Company | Empresa
biz.country | País | Country | País
biz.sector | Setor | Sector | Sector
biz.state_n | {n} com controle estatal | {n} state-controlled | {n} con control estatal
biz.revenue_total | Receita das empresas | Company revenue | Ingresos de las empresas
biz.revenue | Receita | Revenue | Ingresos
biz.net_income | Lucro líquido | Net income | Beneficio neto
biz.employees | Empregados | Employees | Empleados
biz.private_investment | Investimento privado | Private investment | Inversión privada
biz.per_year | por ano | per year | por año
biz.attractiveness | Atratividade para investimento | Investment attractiveness | Atractivo para la inversión
biz.tap_details | Toque para ver os componentes | Tap to see the components | Toque para ver los componentes
biz.va_share | Valor adicionado / PIB | Value added / GDP | Valor añadido / PIB
biz.va_note | Visão das empresas; não é somado ao PIB | Company view; not added to GDP | Vista de las empresas; no se suma al PIB
biz.proposals_open | {n} proposta(s) de investimento aguardando resposta | {n} investment proposal(s) awaiting an answer | {n} propuesta(s) de inversión esperando respuesta
biz.see_proposals | Ver propostas | See proposals | Ver propuestas
biz.largest | Maiores empresas do país | Largest companies of the country | Mayores empresas del país
biz.see_all | Ver todas | See all | Ver todas
biz.none | Nenhuma empresa encontrada. | No company found. | Ninguna empresa encontrada.
biz.fdi_running | Investimento estrangeiro em obras | Foreign investment under construction | Inversión extranjera en obras
biz.months_left | faltam {n} meses | {n} months left | faltan {n} meses
biz.no_plants | Nenhuma fábrica de empresa em construção no país. | No company plant under construction in the country. | Ninguna fábrica de empresa en construcción en el país.
biz.disclaimer | Empresas reais aparecem apenas como agentes econômicos simulados, sem logotipos e sem qualquer associação ou patrocínio. Valores iniciais são estimativas aproximadas de relatórios públicos; tudo o que acontece depois de 2026 é simulação. | Real companies appear only as simulated economic agents, without logos and without any association or sponsorship. Starting values are approximate estimates from public reports; everything after 2026 is simulation. | Las empresas reales aparecen solo como agentes económicos simulados, sin logotipos y sin asociación ni patrocinio. Los valores iniciales son estimaciones aproximadas de informes públicos; todo lo posterior a 2026 es simulación.
biz.attr_formula | Atratividade = 100 × Σ(peso × indicador). Os pesos mudam por setor: indústria intensiva em energia valoriza energia barata; tecnologia valoriza educação e infraestrutura. | Attractiveness = 100 × Σ(weight × indicator). Weights change by sector: energy-intensive industry values cheap energy; technology values education and infrastructure. | Atractivo = 100 × Σ(peso × indicador). Los pesos cambian por sector: la industria intensiva en energía valora la energía barata; la tecnología valora la educación y la infraestructura.
biz.attr_note | Cortar impostos é só um dos 12 componentes: não garante investimento. | Cutting taxes is only one of 12 components: it does not guarantee investment. | Bajar impuestos es solo uno de los 12 componentes: no garantiza inversión.
# --- attractiveness components ---
bizattr.macro | Estabilidade macroeconômica | Macroeconomic stability | Estabilidad macroeconómica
bizattr.market | Tamanho do mercado | Market size | Tamaño del mercado
bizattr.legal | Segurança jurídica | Legal certainty | Seguridad jurídica
bizattr.infra | Infraestrutura | Infrastructure | Infraestructura
bizattr.skills | Mão de obra qualificada | Skilled labour | Mano de obra cualificada
bizattr.energy | Energia (custo e oferta) | Energy (cost and supply) | Energía (costo y oferta)
bizattr.logistics | Logística | Logistics | Logística
bizattr.tax | Carga tributária | Tax burden | Carga tributaria
bizattr.credit | Crédito | Credit | Crédito
bizattr.politics | Estabilidade política | Political stability | Estabilidad política
bizattr.access | Acesso a mercados | Market access | Acceso a mercados
bizattr.productivity | Produtividade | Productivity | Productividad
# --- sectors ---
bizsector.agriculture | Agricultura | Agriculture | Agricultura
bizsector.livestock | Pecuária | Livestock | Ganadería
bizsector.mining | Mineração | Mining | Minería
bizsector.oil_gas | Petróleo e gás | Oil and gas | Petróleo y gas
bizsector.energy | Energia elétrica | Electric power | Energía eléctrica
bizsector.steel | Siderurgia | Steel | Siderurgia
bizsector.construction | Construção | Construction | Construcción
bizsector.automotive | Automotivo | Automotive | Automotriz
bizsector.aerospace | Aeroespacial | Aerospace | Aeroespacial
bizsector.technology | Tecnologia | Technology | Tecnología
bizsector.semiconductors | Semicondutores | Semiconductors | Semiconductores
bizsector.telecom | Telecomunicações | Telecommunications | Telecomunicaciones
bizsector.pharma | Farmacêutico | Pharmaceuticals | Farmacéutico
bizsector.health | Saúde | Health care | Salud
bizsector.food | Alimentos | Food | Alimentos
bizsector.beverages | Bebidas | Beverages | Bebidas
bizsector.retail | Varejo | Retail | Comercio minorista
bizsector.ecommerce | Comércio eletrônico | E-commerce | Comercio electrónico
bizsector.logistics | Logística | Logistics | Logística
bizsector.transport | Transporte | Transport | Transporte
bizsector.financial_services | Serviços financeiros | Financial services | Servicios financieros
bizsector.banks | Bancos | Banks | Bancos
bizsector.insurance | Seguros | Insurance | Seguros
bizsector.chemicals | Química | Chemicals | Química
bizsector.consumer_goods | Bens de consumo | Consumer goods | Bienes de consumo
# --- company identity ---
biz.own.private | Privada | Private | Privada
biz.own.mixed | Economia mista | Mixed ownership | Economía mixta
biz.own.state | Estatal | State-owned | Estatal
biz.own.cooperative | Cooperativa | Cooperative | Cooperativa
biz.own.multinational | Multinacional | Multinational | Multinacional
biz.state_share | Estado: {value} | State: {value} | Estado: {value}
biz.status.active | Ativa | Active | Activa
biz.status.restructuring | Em reestruturação | Restructuring | En reestructuración
biz.status.bankrupt | Falida | Bankrupt | En quiebra
biz.kind_real | Empresa real · dados estimados | Real company · estimated data | Empresa real · datos estimados
biz.kind_fictional | Empresa fictícia | Fictional company | Empresa ficticia
biz.listed | Listada | Listed | Cotizada
biz.scenario_notice | Cenário simulado: a situação desta empresa no jogo é hipotética e não representa a empresa real. | Simulated scenario: this company's situation in the game is hypothetical and does not represent the real company. | Escenario simulado: la situación de esta empresa en el juego es hipotética y no representa a la empresa real.
biz.simulated_tag | (cenário simulado) | (simulated scenario) | (escenario simulado)
biz.statements | Demonstrações simplificadas | Simplified statements | Estados simplificados
biz.utilization | Uso da capacidade | Capacity utilisation | Uso de la capacidad
biz.assets | Ativos | Assets | Activos
biz.capital_ratio | Índice de capital | Capital ratio | Ratio de capital
biz.cash | Caixa | Cash | Caja
biz.debt | Dívida | Debt | Deuda
biz.equity | Patrimônio líquido | Equity | Patrimonio neto
biz.value_added | Valor adicionado | Value added | Valor añadido
biz.distress | Risco financeiro | Financial distress | Riesgo financiero
biz.distress_note | liquidez, alavancagem, cobertura, caixa | liquidity, leverage, coverage, cash | liquidez, apalancamiento, cobertura, caja
biz.operations | Operações | Operations | Operaciones
biz.drv_gdp | demanda geral | general demand | demanda general
biz.plant_line | Fábrica em construção em {country}: {invest}, faltam {n} meses | Plant under construction in {country}: {invest}, {n} months left | Fábrica en construcción en {country}: {invest}, faltan {n} meses
biz.decisions | Últimas decisões da empresa | Latest company decisions | Últimas decisiones de la empresa
biz.no_decisions | A empresa ainda não tomou decisões estratégicas. | The company has not made strategic decisions yet. | La empresa aún no ha tomado decisiones estratégicas.
biz.why | Por que a empresa decide assim? | Why does the company decide this way? | ¿Por qué decide así la empresa?
biz.utility_formula | Utilidade = retorno + oportunidade + benefício estratégico − custo de capital − risco financeiro − risco político − risco operacional. Opções sem financiamento são descartadas. | Utility = return + opportunity + strategic benefit − cost of capital − financial risk − political risk − operational risk. Options that cannot be financed are discarded. | Utilidad = retorno + oportunidad + beneficio estratégico − costo de capital − riesgo financiero − riesgo político − riesgo operativo. Las opciones sin financiación se descartan.
biz.utility | utilidade | utility | utilidad
biz.parts | retorno {r} · oportunidade {o} · estratégia {s} · capital −{c} · financeiro −{f} · político −{p} · operacional −{op} | return {r} · opportunity {o} · strategy {s} · capital −{c} · financial −{f} · political −{p} · operational −{op} | retorno {r} · oportunidad {o} · estrategia {s} · capital −{c} · financiero −{f} · político −{p} · operativo −{op}
biz.data_source | Fonte dos dados | Data source | Fuente de los datos
biz.notice_real | Valores iniciais aproximados do exercício {fy}, classificação {cls}, qualidade {q}. Não são cotações nem dados oficiais em tempo real. | Approximate starting values from fiscal year {fy}, classification {cls}, quality {q}. They are not quotes or official real-time data. | Valores iniciales aproximados del ejercicio {fy}, clasificación {cls}, calidad {q}. No son cotizaciones ni datos oficiales en tiempo real.
biz.notice_fictional | Empresa fictícia gerada pelo jogo, dimensionada pelo tamanho simulado do setor no país. | Fictional company generated by the game, sized by the simulated size of the sector in the country. | Empresa ficticia generada por el juego, dimensionada por el tamaño simulado del sector en el país.
biz.cls.observada | observada | observed | observada
biz.cls.estimada | estimada | estimated | estimada
biz.cls.simulada | simulada | simulated | simulada
biz.source_line | Fonte: {src}. Unidade: {unit}. | Source: {src}. Unit: {unit}. | Fuente: {src}. Unidad: {unit}.
biz.no_affiliation | Sem afiliação, endosso ou patrocínio da empresa. | No affiliation, endorsement or sponsorship by the company. | Sin afiliación, respaldo ni patrocinio de la empresa.
# --- company options (Utility AI) ---
bizopt.maintain | Manter operações | Maintain operations | Mantener operaciones
bizopt.expand | Ampliar capacidade | Expand capacity | Ampliar capacidad
bizopt.reduce | Reduzir investimentos | Reduce investment | Reducir inversiones
bizopt.hire | Contratar | Hire | Contratar
bizopt.layoff | Demitir | Lay off | Despedir
bizopt.invest_tech | Investir em tecnologia | Invest in technology | Invertir en tecnología
bizopt.automate | Automatizar | Automate | Automatizar
bizopt.open_plant | Abrir fábrica | Open a plant | Abrir fábrica
bizopt.close_facility | Fechar unidade | Close a facility | Cerrar unidad
bizopt.request_incentives | Pedir incentivos | Request incentives | Pedir incentivos
bizopt.enter_market | Entrar em mercado | Enter a market | Entrar en un mercado
bizopt.transfer_production | Transferir produção | Move production | Trasladar producción
bizopt.seek_financing | Buscar financiamento | Seek financing | Buscar financiación
bizopt.deleverage | Reduzir dívida | Reduce debt | Reducir deuda
# --- list ---
biz.list_intro | Toque numa empresa para ver dados, decisões e ações. ★ = empresa real (dados estimados). | Tap a company to see data, decisions and actions. ★ = real company (estimated data). | Toque una empresa para ver datos, decisiones y acciones. ★ = empresa real (datos estimados).
biz.soe_intro | Empresas com participação do Estado. O lucro distribuído entra na receita pública só pela parte do Estado (sem dupla contagem). | Companies with state holdings. Distributed profit enters public revenue only for the state's share (no double counting). | Empresas con participación del Estado. El beneficio distribuido entra en los ingresos públicos solo por la parte del Estado (sin doble conteo).
biz.search | Buscar empresa, setor ou país | Search company, sector or country | Buscar empresa, sector o país
biz.scope.mine | Sede no país | Headquartered here | Sede en el país
biz.scope.operating | Operam no país | Operating here | Operan en el país
biz.scope.world | Mundo | World | Mundo
biz.filter.all | Todas | All | Todas
biz.filter.real | Reais | Real | Reales
biz.filter.fictional | Fictícias | Fictional | Ficticias
biz.filter.listed | Listadas | Listed | Cotizadas
biz.filter.state | Com o Estado | With the state | Con el Estado
biz.all_sectors | Todos os setores | All sectors | Todos los sectores
biz.count | {n} empresas | {n} companies | {n} empresas
biz.state_col | Estado | State | Estado
biz.star_note | ★ empresa real com dados iniciais estimados; eventos futuros são simulados. | ★ real company with estimated starting data; future events are simulated. | ★ empresa real con datos iniciales estimados; los eventos futuros son simulados.
# --- state company actions ---
biz.state_actions | Ações do governo | Government actions | Acciones del gobierno
biz.state_actions_note | Aportes e compras de ações aumentam a dívida pública; vendas a reduzem. O mercado e a empresa reagem às decisões. | Capital injections and share purchases raise public debt; sales reduce it. The market and the company react to the decisions. | Aportes y compras de acciones aumentan la deuda pública; las ventas la reducen. El mercado y la empresa reaccionan a las decisiones.
biz.inject | Aportar capital ({amount}) | Inject capital ({amount}) | Aportar capital ({amount})
biz.inject_desc | Novo capital pago pelo Tesouro; a participação do Estado aumenta proporcionalmente. | New capital paid by the Treasury; the state's share rises proportionally. | Nuevo capital pagado por el Tesoro; la participación del Estado sube proporcionalmente.
biz.payout_up | Distribuir mais dividendos ({value} do lucro) | Pay more dividends ({value} of profit) | Repartir más dividendos ({value} del beneficio)
biz.payout_desc | Mais receita pública agora, menos caixa para a empresa investir. | More public revenue now, less cash for the company to invest. | Más ingresos públicos ahora, menos caja para que la empresa invierta.
biz.payout_down | Reinvestir mais lucro (dividendos {value}) | Reinvest more profit (dividends {value}) | Reinvertir más beneficio (dividendos {value})
biz.reinvest_desc | Menos receita pública agora, mais caixa para a empresa. | Less public revenue now, more cash for the company. | Menos ingresos públicos ahora, más caja para la empresa.
biz.goal_social | Definir meta social (preços menores) | Set a social goal (lower prices) | Definir meta social (precios menores)
biz.goal_profit | Definir meta de lucro | Set a profit goal | Definir meta de beneficio
biz.goal_desc | Metas sociais reduzem preços e margens; metas de lucro aumentam dividendos. | Social goals cut prices and margins; profit goals raise dividends. | Las metas sociales reducen precios y márgenes; las de beneficio aumentan los dividendos.
biz.modernize | Modernizar ({amount}) | Modernise ({amount}) | Modernizar ({amount})
biz.modernize_desc | Paga pela empresa (caixa ou dívida); aumenta a produtividade. | Paid by the company (cash or debt); raises productivity. | Pagado por la empresa (caja o deuda); aumenta la productividad.
biz.expand_soe | Ampliar ({amount}) | Expand ({amount}) | Ampliar ({amount})
biz.expand_desc | Paga pela empresa (caixa ou dívida); aumenta a capacidade com o tempo. | Paid by the company (cash or debt); raises capacity over time. | Pagado por la empresa (caja o deuda); aumenta la capacidad con el tiempo.
biz.privatize | Privatizar (Estado fica com {value}) | Privatise (state keeps {value}) | Privatizar (el Estado se queda con {value})
biz.privatize_desc | Venda a preço de mercado: cerca de {amount} reduzem a dívida pública. | Sale at market price: about {amount} reduce public debt. | Venta a precio de mercado: unos {amount} reducen la deuda pública.
biz.nationalize | Assumir o controle (51%) | Take control (51%) | Tomar el control (51%)
biz.nationalize_desc | Compra com prêmio de 15%: cerca de {amount} aumentam a dívida pública. | Purchase with a 15% premium: about {amount} raise public debt. | Compra con prima del 15%: unos {amount} aumentan la deuda pública.
biz.confirm | Confirmar | Confirm | Confirmar
biz.done | Decisão aplicada. | Decision applied. | Decisión aplicada.
biz.err_generic | Não foi possível aplicar a decisão. | The decision could not be applied. | No se pudo aplicar la decisión.
biz.err_no_funds | A empresa não tem caixa nem capacidade de endividamento para isso. | The company has neither cash nor borrowing capacity for this. | La empresa no tiene caja ni capacidad de endeudamiento para esto.
biz.fiscal_effect | Efeito fiscal: {amount}. | Fiscal effect: {amount}. | Efecto fiscal: {amount}.
biz.player_action | {text} | {text} | {text}
# --- proposals ---
biz.proposal_title | Proposta de investimento | Investment proposal | Propuesta de inversión
biz.proposals_intro | Empresas propõem investimentos conforme a atratividade do país. Toda proposta pode ser aceita, rejeitada ou negociada; a empresa pode desistir. | Companies propose investments according to the country's attractiveness. Every proposal can be accepted, rejected or negotiated; the company may walk away. | Las empresas proponen inversiones según el atractivo del país. Toda propuesta se puede aceptar, rechazar o negociar; la empresa puede retirarse.
biz.open_proposals | Aguardando resposta | Awaiting an answer | Esperando respuesta
biz.no_proposals | Nenhuma proposta no momento. | No proposals at the moment. | Ninguna propuesta por ahora.
biz.contracts | Contratos de investimento | Investment contracts | Contratos de inversión
biz.contract.running | em acompanhamento | being monitored | en seguimiento
biz.contract.fulfilled | metas cumpridas | targets met | metas cumplidas
biz.contract.breached | metas descumpridas (incentivo cancelado) | targets missed (incentive cancelled) | metas incumplidas (incentivo cancelado)
biz.check_in | verificação em {n} meses | check in {n} months | verificación en {n} meses
biz.closed_proposals | Encerradas | Closed | Cerradas
biz.pkind.fdi | Nova fábrica | New plant | Nueva fábrica
biz.pkind.incentive | Pedido de incentivo | Incentive request | Pedido de incentivo
biz.pkind.rescue | Pedido de resgate | Rescue request | Pedido de rescate
biz.pstatus.open | aberta | open | abierta
biz.pstatus.accepted | aceita | accepted | aceptada
biz.pstatus.rejected | rejeitada | rejected | rechazada
biz.pstatus.withdrawn | empresa desistiu | company withdrew | la empresa desistió
biz.pstatus.expired | expirada | expired | expirada
biz.days_left | {n} dias | {n} days | {n} días
biz.fdi_summary | {invest} · {jobs} empregos diretos · origem {country} · pede isenção de {holiday} por {years} anos | {invest} · {jobs} direct jobs · from {country} · asks {holiday} tax exemption for {years} years | {invest} · {jobs} empleos directos · origen {country} · pide exención de {holiday} por {years} años
biz.incentive_summary | Subsídio de {rate} da produção · custo de {cost} por ano | Subsidy of {rate} of output · cost of {cost} per year | Subsidio del {rate} de la producción · costo de {cost} al año
biz.rescue_summary | Aporte de {amount} · {jobs} empregos em risco | Injection of {amount} · {jobs} jobs at risk | Aporte de {amount} · {jobs} empleos en riesgo
biz.proposal_sim_notice | Proposta simulada: não é um anúncio da empresa real. | Simulated proposal: not an announcement by the real company. | Propuesta simulada: no es un anuncio de la empresa real.
biz.incentive_detail | A empresa pede subsídio de {rate} da produção do setor {industry}. Custo estimado: {cost} por ano. | The company asks for a subsidy of {rate} of the output of {industry}. Estimated cost: {cost} per year. | La empresa pide un subsidio del {rate} de la producción de {industry}. Costo estimado: {cost} al año.
biz.rescue_detail | Estatal em crise pede aporte de {amount}. Sem ele, pode falir e cortar {jobs} empregos. O aporte aumenta a dívida pública. | A state company in crisis asks for {amount}. Without it, it may go bankrupt and cut {jobs} jobs. The injection raises public debt. | Una estatal en crisis pide un aporte de {amount}. Sin él, puede quebrar y recortar {jobs} empleos. El aporte aumenta la deuda pública.
biz.invest_value | Investimento | Investment | Inversión
biz.build_time | Prazo de obra | Construction time | Plazo de obra
biz.jobs_direct | Empregos diretos | Direct jobs | Empleos directos
biz.jobs_indirect | Empregos indiretos | Indirect jobs | Empleos indirectos
biz.estimate | estimativa | estimate | estimación
biz.capacity | Capacidade adicionada | Added capacity | Capacidad añadida
biz.energy_need | Energia necessária | Energy needed | Energía necesaria
biz.twh | TWh/ano | TWh/yr | TWh/año
biz.logistics | Necessidade logística | Logistics needs | Necesidad logística
biz.level.low | baixa | low | baja
biz.level.medium | média | medium | media
biz.level.high | alta | high | alta
biz.public_infra | Infraestrutura pública | Public infrastructure | Infraestructura pública
biz.asked | A empresa pede: isenção de {holiday} do imposto de renda corporativo por {years} anos. | The company asks: {holiday} corporate income tax exemption for {years} years. | La empresa pide: exención del {holiday} del impuesto de sociedades por {years} años.
biz.risks | Riscos | Risks | Riesgos
biz.risk.energy | Oferta de energia insuficiente | Insufficient energy supply | Oferta de energía insuficiente
biz.risk.logistics | Logística deficiente | Poor logistics | Logística deficiente
biz.risk.company_finances | Finanças da empresa frágeis | Fragile company finances | Finanzas de la empresa frágiles
biz.risk.politics | Instabilidade política | Political instability | Inestabilidad política
biz.risk.imports | Dependência de insumos importados | Dependence on imported inputs | Dependencia de insumos importados
biz.your_terms | Suas condições | Your terms | Sus condiciones
biz.tax_holiday | Isenção do imposto corporativo | Corporate tax exemption | Exención del impuesto de sociedades
biz.years | Duração do incentivo | Incentive duration | Duración del incentivo
biz.n_years | {n} anos | {n} years | {n} años
biz.n_months | {n} meses | {n} months | {n} meses
biz.jobs_target | Meta de empregos | Job target | Meta de empleos
biz.invest_target | Meta de investimento | Investment target | Meta de inversión
biz.tech_transfer | Exigir transferência de tecnologia | Require technology transfer | Exigir transferencia de tecnología
biz.p_accept | Chance de a empresa aceitar: {value} | Chance the company accepts: {value} | Probabilidad de que la empresa acepte: {value}
biz.accept_terms | Aceitar a proposta | Accept the proposal | Aceptar la propuesta
biz.send_counter | Enviar contraproposta | Send counter-proposal | Enviar contrapropuesta
biz.ask_revision | Pedir revisão | Ask for revision | Pedir revisión
biz.reject | Rejeitar | Reject | Rechazar
biz.accept | Aceitar | Accept | Aceptar
biz.negotiation | Negociação | Negotiation | Negociación
biz.answer.accept | governo aceitou | government accepted | el gobierno aceptó
biz.answer.reject | governo rejeitou | government rejected | el gobierno rechazó
biz.answer.counter | governo enviou contraproposta | government sent a counter-proposal | el gobierno envió contrapropuesta
biz.answer.revise | governo pediu revisão | government asked for revision | el gobierno pidió revisión
biz.fiscal_eval | Avaliação fiscal (VPL) | Fiscal evaluation (NPV) | Evaluación fiscal (VPN)
biz.npv_with | VPL fiscal com o acordo | Fiscal NPV with the deal | VPN fiscal con el acuerdo
biz.npv_without | VPL sem incentivo | NPV without incentive | VPN sin incentivo
biz.deadweight | {value} aconteceria mesmo sem incentivo | {value} would happen anyway | {value} ocurriría igual sin incentivo
biz.npv_incremental | Ganho fiscal do incentivo | Fiscal gain of the incentive | Ganancia fiscal del incentivo
biz.good_deal | o incentivo compensa | the incentive pays off | el incentivo compensa
biz.bad_deal | o incentivo custa mais do que traz | the incentive costs more than it brings | el incentivo cuesta más de lo que aporta
biz.renuncia | Renúncia fiscal | Tax expenditure | Renuncia fiscal
biz.npv_formula | VPL = Σ fluxo fiscal incremental / (1 + {rate})^t em 15 anos: arrecadação extra − renúncia − infraestrutura − manutenção − administração − risco de descumprimento. O cenário sem incentivo considera o investimento que viria de qualquer forma. | NPV = Σ incremental fiscal flow / (1 + {rate})^t over 15 years: extra revenue − tax expenditure − infrastructure − maintenance − administration − risk of non-compliance. The no-incentive scenario counts the investment that would come anyway. | VPN = Σ flujo fiscal incremental / (1 + {rate})^t en 15 años: recaudación extra − renuncia − infraestructura − mantenimiento − administración − riesgo de incumplimiento. El escenario sin incentivo considera la inversión que vendría de todos modos.
biz.result.accepted | Acordo fechado com {company}. | Deal closed with {company}. | Acuerdo cerrado con {company}.
biz.result.rejected | Proposta de {company} rejeitada. | Proposal from {company} rejected. | Propuesta de {company} rechazada.
biz.result.withdrawn | {company} desistiu do investimento. | {company} withdrew the investment. | {company} desistió de la inversión.
biz.result.refused_counter | {company} recusou a contraproposta, mas segue negociando. | {company} refused the counter-proposal but keeps negotiating. | {company} rechazó la contrapropuesta, pero sigue negociando.
biz.result.revised | {company} revisou a proposta e pede menos incentivo. | {company} revised the proposal and asks for less incentive. | {company} revisó la propuesta y pide menos incentivo.
biz.result.kept | {company} manteve as condições. | {company} kept its terms. | {company} mantuvo sus condiciones.
biz.result.error | Não foi possível responder à proposta. | The proposal could not be answered. | No se pudo responder a la propuesta.
# --- sectors / history ---
biz.sectors_intro | Empresas com sede no país, por setor, e a atratividade do país para cada setor. | Companies headquartered in the country, by sector, and the country's attractiveness for each sector. | Empresas con sede en el país, por sector, y el atractivo del país para cada sector.
biz.gov_actions | Decisões do governo | Government decisions | Decisiones del gobierno
biz.no_actions | Nenhuma decisão sobre empresas até agora. | No decisions about companies so far. | Ninguna decisión sobre empresas hasta ahora.
biz.recent_news | Notícias de empresas | Company news | Noticias de empresas
biz.no_news | Nenhuma notícia de empresas ainda. | No company news yet. | Aún no hay noticias de empresas.
biz.act.inject | aporte de capital | capital injection | aporte de capital
biz.act.payout | nova política de dividendos | new dividend policy | nueva política de dividendos
biz.act.goal_profit | meta de lucro | profit goal | meta de beneficio
biz.act.goal_social | meta social | social goal | meta social
biz.act.modernize | modernização | modernisation | modernización
biz.act.expand | ampliação | expansion | ampliación
biz.act.nationalize | estatização | nationalisation | nacionalización
biz.act.privatize | privatização | privatisation | privatización
# --- news ---
biz.proposal_fdi | {company} propõe investir {invest} numa fábrica, com {jobs} empregos diretos. | {company} proposes investing {invest} in a plant, with {jobs} direct jobs. | {company} propone invertir {invest} en una fábrica, con {jobs} empleos directos.
biz.proposal_incentive | {company} pede incentivo ao governo. | {company} asks the government for an incentive. | {company} pide un incentivo al gobierno.
biz.proposal_rescue | {company} pede resgate ao governo. | {company} asks the government for a rescue. | {company} pide un rescate al gobierno.
biz.contract_fulfilled | {company} cumpriu as metas do contrato de investimento. | {company} met the targets of its investment contract. | {company} cumplió las metas del contrato de inversión.
biz.contract_breached | {company} descumpriu as metas; incentivo cancelado e {recovered} recuperados. | {company} missed its targets; incentive cancelled and {recovered} recovered. | {company} incumplió las metas; incentivo cancelado y {recovered} recuperados.
biz.expand | {company} anuncia ampliação da capacidade. | {company} announces a capacity expansion. | {company} anuncia una ampliación de capacidad.
biz.automation | {company} investe em automação. | {company} invests in automation. | {company} invierte en automatización.
biz.enter_market | {company} começa a operar em {target}. | {company} starts operating in {target}. | {company} empieza a operar en {target}.
biz.layoffs | {company} demite {jobs} trabalhadores. | {company} lays off {jobs} workers. | {company} despide a {jobs} trabajadores.
biz.closure | {company} fecha unidade em {target}: {jobs} empregos perdidos. | {company} closes a facility in {target}: {jobs} jobs lost. | {company} cierra una unidad en {target}: {jobs} empleos perdidos.
biz.restructuring | {company} entra em reestruturação financeira. | {company} enters financial restructuring. | {company} entra en reestructuración financiera.
biz.recapitalized | {company} recebe {amount} de novos investidores. | {company} receives {amount} from new investors. | {company} recibe {amount} de nuevos inversores.
biz.recovered | {company} sai da reestruturação. | {company} leaves restructuring. | {company} sale de la reestructuración.
biz.bankrupt | {company} vai à falência. | {company} goes bankrupt. | {company} quiebra.
# --- market ---
market.intro | Índices e preços simulados a partir de lucros, juros, risco e confiança. Não são cotações reais. | Indices and prices simulated from earnings, rates, risk and confidence. They are not real quotes. | Índices y precios simulados a partir de beneficios, tipos, riesgo y confianza. No son cotizaciones reales.
market.index_country | Índice {country} (simulado) | {country} index (simulated) | Índice {country} (simulado)
market.index_world | Índice Global (simulado) | Global Index (simulated) | Índice Global (simulado)
market.no_exchange | O país não tem bolsa relevante no jogo. | The country has no relevant exchange in the game. | El país no tiene bolsa relevante en el juego.
market.fin_confidence | Indicador de confiança financeira: {value}/100 | Financial confidence indicator: {value}/100 | Indicador de confianza financiera: {value}/100
market.none | Nenhum índice disponível. | No index available. | Ningún índice disponible.
market.in_week | na semana | this week | en la semana
market.in_year | em 12 meses | over 12 months | en 12 meses
market.year_change | Variação em 12 meses | 12-month change | Variación en 12 meses
market.total_return | Retorno total | Total return | Retorno total
market.tr_note | com dividendos reinvestidos | dividends reinvested | con dividendos reinvertidos
market.valuation | Preço / valor fundamental | Price / fundamental value | Precio / valor fundamental
market.valuation_note | acima de 1,4 indica bolha | above 1.4 signals a bubble | por encima de 1,4 indica burbuja
market.state.normal | Mercado normal | Normal market | Mercado normal
market.state.correction | Em correção | In correction | En corrección
market.state.crash | Após queda forte | After a sharp fall | Tras una fuerte caída
market.ref_note | Inspirado em {ref}, mas calculado pelo jogo: não reproduz o índice real. | Inspired by {ref}, but computed by the game: it does not reproduce the real index. | Inspirado en {ref}, pero calculado por el juego: no reproduce el índice real.
market.movers | Maiores altas e baixas da semana | Biggest moves of the week | Mayores subidas y bajadas de la semana
market.events | Eventos financeiros | Financial events | Eventos financieros
market.no_events | Nenhum evento relevante. | No relevant events. | Ningún evento relevante.
market.ev.crash | Queda forte | Crash | Caída fuerte
market.ev.correction | Correção | Correction | Corrección
market.ev.bear | Mercado em baixa | Bear market | Mercado bajista
market.ev.recovery | Recuperação | Recovery | Recuperación
market.ev.bubble | Sinal de bolha | Bubble warning | Señal de burbuja
market.ev.capital_flight | Fuga de capitais | Capital flight | Fuga de capitales
market.ev.fx_shock | Choque cambial | Currency shock | Choque cambiario
market.listed | Empresas listadas | Listed companies | Empresas cotizadas
market.shares | Ações (simuladas) | Shares (simulated) | Acciones (simuladas)
market.delisted | Ações retiradas de negociação. | Shares delisted. | Acciones retiradas de cotización.
market.price | Preço (base 100) | Price (base 100) | Precio (base 100)
market.price_note | 100 = valor no início de 2026 | 100 = value at the start of 2026 | 100 = valor a inicios de 2026
market.mcap | Valor de mercado | Market value | Valor de mercado
market.pe | Preço / lucro | Price / earnings | Precio / beneficio
market.dy | Dividendos / preço | Dividend yield | Rentabilidad por dividendo
market.pb | Preço / patrimônio | Price / book | Precio / valor contable
market.fundamental | Valor fundamental | Fundamental value | Valor fundamental
market.fund_note | fluxo de caixa descontado | discounted cash flow | flujo de caja descontado
market.splits | Desdobramentos de ações: {n} | Stock splits: {n} | Desdoblamientos de acciones: {n}
market.disclaimer | O jogador não define preços de ações: eles reagem às políticas pela economia, com defasagem e efeito moderado. | The player does not set share prices: they react to policies through the economy, with a lag and a moderate effect. | El jugador no fija precios de acciones: reaccionan a las políticas a través de la economía, con retraso y efecto moderado.
market.crash | {index} despenca {change}% na semana. | {index} plunges {change}% in a week. | {index} se desploma {change}% en la semana.
market.correction | {index} entra em correção: {drawdown}% abaixo do pico. | {index} enters a correction: {drawdown}% below its peak. | {index} entra en corrección: {drawdown}% por debajo del máximo.
market.bear | {index} entra em mercado de baixa ({drawdown}% abaixo do pico). | {index} enters a bear market ({drawdown}% below its peak). | {index} entra en mercado bajista ({drawdown}% por debajo del máximo).
market.recovery | {index} se recupera e volta para perto do pico. | {index} recovers and nears its peak. | {index} se recupera y vuelve cerca del máximo.
market.bubble | Analistas veem sinais de bolha no {index}. | Analysts see bubble signs in the {index}. | Analistas ven señales de burbuja en el {index}.
market.capital_flight | Fuga de capitais derruba o {index}. | Capital flight drags the {index} down. | La fuga de capitales hunde el {index}.
market.fx_shock | Choque cambial abala o {index}. | A currency shock rattles the {index}. | Un choque cambiario sacude el {index}.
""")

# --- WORLD MARKET interface (6.10) ---
S.update(parse(r"""
nav.market_international | Mercados internacionais | International markets | Mercados internacionales
navdesc.market_international | Todos os índices simulados do mundo | Every simulated index in the world | Todos los índices simulados del mundo
nav.market_listed | Empresas listadas | Listed companies | Empresas cotizadas
navdesc.market_listed | Preço, variação, valor de mercado e múltiplos | Price, change, market value and multiples | Precio, variación, valor de mercado y múltiplos
nav.market_sectors | Desempenho por setor | Performance by sector | Desempeño por sector
navdesc.market_sectors | Variação ponderada por valor de mercado | Market-value-weighted change | Variación ponderada por valor de mercado
nav.market_movers | Maiores altas e baixas | Top gainers and losers | Mayores subidas y bajadas
navdesc.market_movers | Do dia, da semana ou do mês | Of the day, week or month | Del día, la semana o el mes
nav.market_flows | Fluxo de capitais | Capital flows | Flujo de capitales
navdesc.market_flows | Fluxos de carteira, investimento estrangeiro, risco e reservas | Portfolio flows, foreign investment, risk and reserves | Flujos de cartera, inversión extranjera, riesgo y reservas
nav.market_history | Histórico do mercado | Market history | Historial del mercado
navdesc.market_history | Retornos anuais e eventos financeiros | Yearly returns and financial events | Retornos anuales y eventos financieros
market.range.7d | 7D | 7D | 7D
market.range.30d | 30D | 30D | 30D
market.range.3m | 3M | 3M | 3M
market.range.6m | 6M | 6M | 6M
market.range.1y | 1A | 1Y | 1A
market.range.5y | 5A | 5Y | 5A
market.range.all | Tudo | All | Todo
market.range_long.7d | em 7 dias | in 7 days | en 7 días
market.range_long.30d | em 30 dias | in 30 days | en 30 días
market.range_long.3m | em 3 meses | in 3 months | en 3 meses
market.range_long.6m | em 6 meses | in 6 months | en 6 meses
market.range_long.1y | em 1 ano | in 1 year | en 1 año
market.range_long.5y | em 5 anos | in 5 years | en 5 años
market.range_long.all | desde o início da partida | since the start of the match | desde el inicio de la partida
market.chart_caption | {change} {range} · valores simulados | {change} {range} · simulated values | {change} {range} · valores simulados
market.simulated_badge | Preços simulados após o início da partida | Prices simulated after the start of the match | Precios simulados tras el inicio de la partida
market.today | hoje | today | hoy
market.week_change | Variação na semana | Change this week | Variación en la semana
market.members | Empresas no índice | Companies in the index | Empresas en el índice
market.cap_weighted | ponderado por valor de mercado | market-value weighted | ponderado por valor de mercado
market.advisor | Análise do WORLD ADVISOR | WORLD ADVISOR analysis | Análisis del WORLD ADVISOR
market.advisor_more | Ver análise completa | See full analysis | Ver análisis completo
market.an.no_index | O país não tem bolsa relevante no jogo; a confiança empresarial ({value}/100) faz esse papel. | The country has no relevant exchange in the game; business confidence ({value}/100) plays that role. | El país no tiene bolsa relevante en el juego; la confianza empresarial ({value}/100) cumple esa función.
market.an.trend | Índice {r3} em 3 meses e {r1y} em 12 meses. | Index {r3} over 3 months and {r1y} over 12 months. | Índice {r3} en 3 meses y {r1y} en 12 meses.
market.an.overvalued | Preços {value}× o valor fundamental: risco de correção. | Prices at {value}× fundamental value: correction risk. | Precios a {value}× el valor fundamental: riesgo de corrección.
market.an.undervalued | Preços {value}× o valor fundamental: ações baratas em relação aos lucros. | Prices at {value}× fundamental value: shares cheap relative to earnings. | Precios a {value}× el valor fundamental: acciones baratas respecto a los beneficios.
market.an.fair | Preços próximos do valor fundamental ({value}×). | Prices close to fundamental value ({value}×). | Precios cercanos al valor fundamental ({value}×).
market.an.risk_up | Risco-país {value} acima do início do mandato: pesa nas ações e encarece o crédito. Credibilidade fiscal reduz esse prêmio. | Country risk {value} above the start of the term: it weighs on shares and makes credit dearer. Fiscal credibility lowers this premium. | Riesgo país {value} por encima del inicio del mandato: pesa en las acciones y encarece el crédito. La credibilidad fiscal reduce esta prima.
market.an.risk_down | Risco-país {value} em relação ao início: ajuda as ações e o crédito. | Country risk {value} versus the start: it helps shares and credit. | Riesgo país {value} respecto al inicio: ayuda a las acciones y al crédito.
market.an.rates_high | Juro real de {value}: desconta mais os lucros futuros e segura o mercado. A decisão é do Banco Central. | Real interest rate of {value}: it discounts future earnings more and holds the market back. The decision belongs to the central bank. | Tipo real de {value}: descuenta más los beneficios futuros y frena el mercado. La decisión es del Banco Central.
market.an.rates_low | Juro real de {value}: favorece ações, com risco de inflação. | Real interest rate of {value}: it favours shares, with inflation risk. | Tipo real de {value}: favorece las acciones, con riesgo de inflación.
market.an.debt | Dívida pública de {value} do PIB acima do que o mercado tolera. | Public debt at {value} of GDP above what markets tolerate. | Deuda pública de {value} del PIB por encima de lo que el mercado tolera.
market.an.confidence_low | Confiança empresarial baixa ({value}/100): investidores mais cautelosos. | Low business confidence ({value}/100): investors more cautious. | Confianza empresarial baja ({value}/100): inversores más cautelosos.
market.an.confidence_high | Confiança empresarial alta ({value}/100) sustenta o mercado. | High business confidence ({value}/100) supports the market. | La confianza empresarial alta ({value}/100) sostiene el mercado.
market.an.instability | A instabilidade política aumentou: o mercado cobra mais risco. | Political instability rose: the market prices more risk. | La inestabilidad política aumentó: el mercado exige más riesgo.
market.an.flows | Fluxo de carteira estimado no último mês: {value} (anualizado). | Estimated portfolio flow last month: {value} (annualised). | Flujo de cartera estimado el último mes: {value} (anualizado).
market.an.channel | Efeito do mercado na confiança: {value} (com defasagem de um mês, limite de ±5 p.p.). | Market effect on confidence: {value} (one-month lag, limit ±5 pp). | Efecto del mercado en la confianza: {value} (con un mes de retraso, límite de ±5 p.p.).
market.an.note | O governo influencia o mercado só por políticas: credibilidade fiscal, estabilidade, reformas, infraestrutura e acordos. Não é possível mudar preços diretamente. | The government influences the market only through policy: fiscal credibility, stability, reforms, infrastructure and trade deals. Prices cannot be changed directly. | El gobierno influye en el mercado solo con políticas: credibilidad fiscal, estabilidad, reformas, infraestructura y acuerdos. No es posible cambiar los precios directamente.
market.intl_intro | Índices simulados dos países com mercado relevante no jogo. Toque para ver detalhes. | Simulated indices of the countries with a relevant market in the game. Tap for details. | Índices simulados de los países con mercado relevante en el juego. Toque para ver detalles.
market.index | Índice | Index | Índice
market.points | pontos | points | puntos
market.state_col | Situação | Status | Situación
market.sectors_intro | Variação dos setores ponderada pelo valor de mercado das empresas listadas. | Sector change weighted by the market value of listed companies. | Variación de los sectores ponderada por el valor de mercado de las empresas cotizadas.
market.in_month | no mês | this month | en el mes
market.period.day | Hoje | Today | Hoy
market.period.week | Semana | Week | Semana
market.period.month | Mês | Month | Mes
market.gainers | Maiores altas | Top gainers | Mayores subidas
market.losers | Maiores baixas | Top losers | Mayores bajadas
market.flows_intro | Indicadores de capital estrangeiro do país. Os fluxos de carteira são estimativas da simulação a partir do mercado e do risco-país. | Foreign capital indicators of the country. Portfolio flows are simulation estimates from the market and country risk. | Indicadores de capital extranjero del país. Los flujos de cartera son estimaciones de la simulación a partir del mercado y el riesgo país.
market.portfolio_flows | Fluxo de carteira | Portfolio flows | Flujo de cartera
market.fdi_flows | Investimento estrangeiro em obras | Foreign investment under construction | Inversión extranjera en obras
market.annualised | anualizado | annualised | anualizado
market.risk_premium | Risco-país | Country risk | Riesgo país
market.current_account | Conta corrente | Current account | Cuenta corriente
market.fx | Câmbio (por US$) | Exchange rate (per US$) | Tipo de cambio (por US$)
market.flows_note | O fluxo de carteira é um indicador: o balanço de pagamentos do país continua sendo calculado pelo motor de comércio existente. | Portfolio flow is an indicator: the country's balance of payments is still computed by the existing trade engine. | El flujo de cartera es un indicador: la balanza de pagos del país sigue calculándose con el motor de comercio existente.
market.yearly | Retorno por ano | Return by year | Retorno por año
market.partial | parcial | partial | parcial
market.ev.rally | Forte alta | Strong rally | Fuerte subida
market.ev.inflows | Entrada de capitais | Capital inflows | Entrada de capitales
market.ev.confidence_crisis | Crise de confiança | Confidence crisis | Crisis de confianza
market.ev.sector_crisis | Crise setorial | Sector crisis | Crisis sectorial
market.rally | {index} renova máxima, com forte alta em 12 meses. | {index} hits a new high after a strong 12-month rally. | {index} marca un máximo tras una fuerte subida en 12 meses.
market.inflows | Investidores estrangeiros voltam ao {index}. | Foreign investors return to the {index}. | Los inversores extranjeros vuelven al {index}.
market.confidence_crisis | Crise de confiança derruba o {index}. | A confidence crisis drags the {index} down. | Una crisis de confianza hunde el {index}.
market.sector_crisis | Crise no setor de {sector} pesa sobre o {index}. | A crisis in {sector} weighs on the {index}. | Una crisis en el sector de {sector} pesa sobre el {index}.
"""))
