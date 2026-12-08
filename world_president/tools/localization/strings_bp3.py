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
biz.entered | Nova empresa entra no mercado: {company}. | A new company enters the market: {company}. | Una nueva empresa entra en el mercado: {company}.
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

# --- WORLD PROJECTS (section 7) ---
S.update(parse(r"""
nav.projects | Megaprojetos nacionais | National megaprojects | Megaproyectos nacionales
navdesc.projects | Projetos estruturais de vários anos: etapas, custos, riscos e benefícios | Multi-year structural projects: stages, costs, risks and benefits | Proyectos estructurales plurianuales: etapas, costos, riesgos y beneficios
nav.projects_available | Projetos disponíveis | Available projects | Proyectos disponibles
navdesc.projects_available | Megaprojetos que o país pode propor | Megaprojects the country can propose | Megaproyectos que el país puede proponer
nav.projects_active | Projetos em execução | Projects under way | Proyectos en ejecución
navdesc.projects_active | Propostos, em estudo, aguardando aprovação e em obras | Proposed, in study, awaiting approval and under construction | Propuestos, en estudio, a la espera de aprobación y en obras
nav.projects_done | Projetos concluídos | Completed projects | Proyectos concluidos
navdesc.projects_done | Em operação, com manutenção | In operation, with maintenance | En operación, con mantenimiento
nav.projects_suspended | Suspensos e cancelados | Suspended and cancelled | Suspendidos y cancelados
navdesc.projects_suspended | Obras paradas ou encerradas | Works on hold or terminated | Obras paradas o terminadas
nav.projects_budget | Orçamento comprometido | Committed budget | Presupuesto comprometido
navdesc.projects_budget | Compromissos plurianuais ainda não gastos | Multi-year commitments not yet spent | Compromisos plurianuales aún no gastados
nav.projects_timeline | Cronograma | Schedule | Cronograma
navdesc.projects_timeline | Início, etapa atual e conclusão prevista | Start, current stage and expected completion | Inicio, etapa actual y conclusión prevista
nav.projects_benefits | Benefícios | Benefits | Beneficios
navdesc.projects_benefits | Benefícios atuais e futuros de cada projeto | Current and future benefits of each project | Beneficios actuales y futuros de cada proyecto
nav.projects_energy | Independência energética | Energy independence | Independencia energética
navdesc.projects_energy | Dependência de importações, capacidade, refino e custos | Import dependency, capacity, refining and costs | Dependencia de importaciones, capacidad, refinación y costos
mega.intro | Megaprojetos levam anos: passam por estudo, aprovação e oito etapas. O progresso depende da administração, do dinheiro, dos insumos e da capacidade de execução. | Megaprojects take years: they go through study, approval and eight stages. Progress depends on administration, money, inputs and execution capacity. | Los megaproyectos llevan años: pasan por estudio, aprobación y ocho etapas. El avance depende de la administración, el dinero, los insumos y la capacidad de ejecución.
mega.running | Em execução | Under way | En ejecución
mega.of_total | de {n} no total | of {n} in total | de {n} en total
mega.committed_year | Comprometido neste ano | Committed this year | Comprometido este año
mega.not_spent | compromisso, ainda não gasto | commitment, not spent yet | compromiso, aún no gastado
mega.spent_total | Já gasto | Spent so far | Gastado hasta ahora
mega.benefit_now | Benefício atual | Current benefit | Beneficio actual
mega.awaiting_n | {n} projeto(s) aguardando sua aprovação | {n} project(s) awaiting your approval | {n} proyecto(s) a la espera de su aprobación
mega.see | Ver | View | Ver
mega.blocked_title | Obra parada nesta etapa | Works stopped at this stage | Obra parada en esta etapa
mega.blocked.funding | Falta financiamento para iniciar a etapa. Revise a fonte de recursos ou melhore a situação fiscal. | Not enough funding to start the stage. Review the source of funds or improve the fiscal position. | Falta financiamiento para iniciar la etapa. Revise la fuente de recursos o mejore la situación fiscal.
mega.blocked.inputs | Falta de insumos (aço, cimento, equipamentos ou energia). | Shortage of inputs (steel, cement, equipment or energy). | Falta de insumos (acero, cemento, equipos o energía).
mega.blocked.energy | O país não tem energia suficiente para os testes da planta. | The country lacks the energy to test the plant. | El país no tiene energía suficiente para las pruebas de la planta.
mega.blocked.licence | Licença ambiental retida: a qualidade ambiental do país está muito baixa. | Environmental licence withheld: the country's environmental quality is too low. | Licencia ambiental retenida: la calidad ambiental del país es muy baja.
mega.recent | Projetos recentes | Recent projects | Proyectos recientes
mega.note | Projetos usam a contratação existente de obras públicas; não há leilões novos. Os benefícios chegam à economia pelos sistemas de energia, indústria, saúde, educação e infraestrutura já existentes. | Projects use the existing public-works contracting; there are no new tenders. Benefits reach the economy through the existing energy, industry, health, education and infrastructure systems. | Los proyectos usan la contratación existente de obras públicas; no hay licitaciones nuevas. Los beneficios llegan a la economía por los sistemas de energía, industria, salud, educación e infraestructura ya existentes.
mega.available_intro | Custos estimados para a escala padrão no seu país. Toque para configurar, ver o orçamento e propor. | Estimated costs at the standard scale in your country. Tap to configure, see the quote and propose. | Costos estimados a escala estándar en su país. Toque para configurar, ver el presupuesto y proponer.
mega.cat.transport | Transporte e logística | Transport and logistics | Transporte y logística
mega.cat.energy | Energia | Energy | Energía
mega.cat.industry | Indústria | Industry | Industria
mega.cat.science | Ciência e tecnologia | Science and technology | Ciencia y tecnología
mega.cat.social | Desenvolvimento social | Social development | Desarrollo social
mega.unavailable | Indisponível | Unavailable | No disponible
mega.none_active | Nenhum projeto em execução. | No projects under way. | Ningún proyecto en ejecución.
mega.none_done | Nenhum projeto concluído ainda. | No completed projects yet. | Ningún proyecto concluido aún.
mega.none_suspended | Nenhum projeto suspenso ou cancelado. | No suspended or cancelled projects. | Ningún proyecto suspendido o cancelado.
mega.budget_intro | Valores públicos que os projetos aprovados devem consumir nos próximos anos. Só entram nas contas quando a obra é feita. | Public amounts the approved projects should use in the coming years. They enter the accounts only when the work is done. | Montos públicos que los proyectos aprobados deberían consumir en los próximos años. Solo entran en las cuentas cuando se hace la obra.
mega.no_commitments | Nenhum compromisso plurianual. | No multi-year commitments. | Ningún compromiso plurianual.
mega.year | Ano | Year | Año
mega.committed | Comprometido | Committed | Comprometido
mega.pct_gdp | % do PIB | % of GDP | % del PIB
mega.by_project | Por projeto | By project | Por proyecto
mega.committed_line | {total} em {years} ano(s) · {funding} | {total} over {years} year(s) · {funding} | {total} en {years} año(s) · {funding}
mega.commit_note | Compromissos são estimativas a preços de hoje: inflação, câmbio, atrasos e sobrecustos podem mudá-los. | Commitments are estimates at today's prices: inflation, exchange rate, delays and overruns can change them. | Los compromisos son estimaciones a precios de hoy: la inflación, el tipo de cambio, los retrasos y los sobrecostos pueden cambiarlos.
mega.funding.budget | Recursos orçamentários | Budget resources | Recursos presupuestarios
mega.funding.debt | Emissão de dívida | Debt issuance | Emisión de deuda
mega.funding.private | Investimento privado | Private investment | Inversión privada
mega.funding.mixed | Capital misto (50/50) | Mixed capital (50/50) | Capital mixto (50/50)
mega.funding.international | Financiamento internacional | International financing | Financiamiento internacional
mega.funding.soe | Reinvestimento de estatais | State-company reinvestment | Reinversión de empresas estatales
mega.funding_why.budget | — | — | —
mega.funding_why.debt | — | — | —
mega.funding_why.private | Investidores privados só entram se a receita do projeto pagar o capital (VPL financeiro positivo). | Private investors only join if the project's revenue pays for the capital (positive financial NPV). | Los inversores privados solo entran si los ingresos del proyecto pagan el capital (VPN financiero positivo).
mega.funding_why.mixed | Mesmo com metade do custo pago pelo governo, a receita não cobre a parte privada. | Even with half the cost paid by the government, revenue does not cover the private part. | Aun con la mitad del costo pagada por el gobierno, los ingresos no cubren la parte privada.
mega.funding_why.international | Exige participação no FMI ou no Banco Mundial. | Requires membership of the IMF or the World Bank. | Exige pertenecer al FMI o al Banco Mundial.
mega.funding_why.soe | As estatais do país não têm lucro disponível para reinvestir. | The country's state companies have no profit available to reinvest. | Las empresas estatales del país no tienen beneficios disponibles para reinvertir.
mega.timeline_line | Início: {start} · Conclusão prevista: {end} · Etapa: {stage} | Start: {start} · Expected completion: {end} · Stage: {stage} | Inicio: {start} · Conclusión prevista: {end} · Etapa: {stage}
mega.status.proposed | Proposto | Proposed | Propuesto
mega.status.study | Em estudo | In study | En estudio
mega.status.awaiting | Aguardando aprovação | Awaiting approval | A la espera de aprobación
mega.status.approved | Aprovado | Approved | Aprobado
mega.status.planning | Em planejamento | In planning | En planificación
mega.status.construction | Em construção | Under construction | En construcción
mega.status.suspended | Temporariamente suspenso | Temporarily suspended | Suspendido temporalmente
mega.status.partial | Parcialmente operacional | Partially operational | Parcialmente operativo
mega.status.done | Concluído | Completed | Concluido
mega.status.cancelled | Cancelado | Cancelled | Cancelado
mega.stage.feasibility | Estudo de viabilidade | Feasibility study | Estudio de viabilidad
mega.stage.planning | Planejamento técnico | Technical planning | Planificación técnica
mega.stage.preparation | Preparação da execução | Preparation | Preparación de la ejecución
mega.stage.initial | Construção inicial | Initial construction | Construcción inicial
mega.stage.main | Construção principal | Main construction | Construcción principal
mega.stage.systems | Instalação de sistemas | Systems installation | Instalación de sistemas
mega.stage.testing | Testes | Testing | Pruebas
mega.stage.operation | Entrada em operação | Entry into operation | Entrada en operación
mega.benefit_intro | Benefício atual: o que já opera. Benefício pleno: o esperado com o projeto completo, no uso e na eficiência de hoje. | Current benefit: what already operates. Full benefit: what is expected with the complete project, at today's use and efficiency. | Beneficio actual: lo que ya opera. Beneficio pleno: lo esperado con el proyecto completo, con el uso y la eficiencia de hoy.
mega.project | Projeto | Project | Proyecto
mega.benefit_full | Benefício pleno | Full benefit | Beneficio pleno
mega.npv_econ | VPL econômico | Economic NPV | VPN económico
mega.benefit_formula | benefício efetivo = potencial × capacidade operacional × taxa de utilização × eficiência. É uma medida de bem-estar: o efeito no PIB vem dos sistemas que recebem a capacidade, sem contar duas vezes. | effective benefit = potential × operational capacity × utilisation × efficiency. It is a welfare measure: the GDP effect comes from the systems that receive the capacity, without counting twice. | beneficio efectivo = potencial × capacidad operativa × tasa de utilización × eficiencia. Es una medida de bienestar: el efecto en el PIB viene de los sistemas que reciben la capacidad, sin contar dos veces.
mega.no_energy | Sem dados de energia para este país. | No energy data for this country. | Sin datos de energía para este país.
mega.ei_intro | Indicadores de dependência energética. Autossuficiência nem sempre é a opção mais barata: compare o custo de produzir com o de importar. | Energy dependency indicators. Self-sufficiency is not always the cheapest option: compare the cost of producing with the cost of importing. | Indicadores de dependencia energética. La autosuficiencia no siempre es la opción más barata: compare el costo de producir con el de importar.
mega.ei.elec_import | Eletricidade importada | Imported electricity | Electricidad importada
mega.ei.oil_dependency | Dependência de petróleo | Oil dependency | Dependencia de petróleo
mega.ei.gas_dependency | Dependência de gás | Gas dependency | Dependencia de gas
mega.ei.capacity | Capacidade de geração | Generation capacity | Capacidad de generación
mega.ei.refining | Capacidade de refino | Refining capacity | Capacidad de refinación
mega.ei.util | uso de {value} | {value} used | uso de {value}
mega.ei.demand | Consumo de eletricidade | Electricity consumption | Consumo de electricidad
mega.ei.stocks | Estoques de petróleo | Oil stocks | Existencias de petróleo
mega.ei.days | {n} dias de consumo | {n} days of use | {n} días de consumo
mega.ei.cost | Custo médio da energia | Average energy cost | Costo medio de la energía
mega.ei.new_cost | nova geração mais barata: {value} US$/MWh | cheapest new generation: {value} US$/MWh | nueva generación más barata: {value} US$/MWh
mega.ei.tradeoff_title | Produzir ou importar? | Produce or import? | ¿Producir o importar?
mega.ei.tradeoff_oil | Petróleo importado: US$ {import}/barril · custo típico de produção nacional: US$ {domestic}/barril. | Imported oil: US$ {import}/barrel · typical domestic production cost: US$ {domestic}/barrel. | Petróleo importado: US$ {import}/barril · costo típico de producción nacional: US$ {domestic}/barril.
mega.ei.tradeoff_note | Reduzir importações dá segurança contra choques, mas custa capital, manutenção e pode sair mais caro que comprar de fora. | Cutting imports protects against shocks, but costs capital and maintenance and can be dearer than buying abroad. | Reducir importaciones protege ante choques, pero cuesta capital y mantenimiento y puede salir más caro que comprar fuera.
mega.ei.configure | Configurar um programa de independência energética | Configure an energy-independence programme | Configurar un programa de independencia energética
mega.ei.components | Componentes do programa (pesos) | Programme components (weights) | Componentes del programa (pesos)
mega.ei.source | Fonte da nova geração | Source of new generation | Fuente de la nueva generación
mega.eic.refinery | Refinarias | Refineries | Refinerías
mega.eic.generation | Geração elétrica | Power generation | Generación eléctrica
mega.eic.storage | Armazenamento | Storage | Almacenamiento
mega.eic.transmission | Transmissão | Transmission | Transmisión
mega.eic.efficiency | Eficiência energética | Energy efficiency | Eficiencia energética
mega.eic.fuels | Produção nacional de combustíveis | Domestic fuel production | Producción nacional de combustibles
mega.expansion | ampliação | expansion | ampliación
mega.unknown | Projeto não encontrado. | Project not found. | Proyecto no encontrado.
mega.objective | Objetivo | Objective | Objetivo
mega.bk.logistics | reduzir custos logísticos | cut logistics costs | reducir costos logísticos
mega.bk.energy | aumentar a capacidade energética | raise energy capacity | aumentar la capacidad energética
mega.bk.dependency | reduzir a dependência externa | reduce external dependency | reducir la dependencia externa
mega.bk.industry | expandir a indústria | expand industry | expandir la industria
mega.bk.productivity | aumentar a produtividade | raise productivity | aumentar la productividad
mega.bk.science | desenvolvimento científico | scientific development | desarrollo científico
mega.bk.service | ampliar a capacidade de atendimento | expand service capacity | ampliar la capacidad de atención
mega.bk.skills | qualificação profissional | professional skills | cualificación profesional
mega.prereqs | Pré-requisitos | Prerequisites | Requisitos previos
mega.configure | Configuração | Configuration | Configuración
mega.scale | Escala | Scale | Escala
mega.scale_x | {value}× a escala padrão | {value}× standard scale | {value}× la escala estándar
mega.funding | Fonte de financiamento | Source of funding | Fuente de financiamiento
mega.pace | Ritmo | Pace | Ritmo
mega.pace.slow | Lento (mais barato) | Slow (cheaper) | Lento (más barato)
mega.pace.normal | Normal | Normal | Normal
mega.pace.fast | Acelerado (mais caro) | Fast (dearer) | Acelerado (más caro)
mega.maintenance | Nível de manutenção | Maintenance level | Nivel de mantenimiento
mega.propose | Propor projeto | Propose project | Proponer proyecto
mega.propose_note | Propor não gasta nada. O próximo passo é o estudo de viabilidade, que revela as condições reais da obra antes da aprovação. | Proposing costs nothing. The next step is the feasibility study, which reveals the real site conditions before approval. | Proponer no cuesta nada. El siguiente paso es el estudio de viabilidad, que revela las condiciones reales de la obra antes de la aprobación.
mega.pr.tech | Nível tecnológico de pelo menos {value} | Technology level of at least {value} | Nivel tecnológico de al menos {value}
mega.pr.component | Infraestrutura de {name} já desenvolvida | Developed {name} infrastructure | Infraestructura de {name} ya desarrollada
mega.pr.inst | Pelo menos {n} centros de pesquisa | At least {n} research centres | Al menos {n} centros de investigación
mega.pr.industry | Indústria de {name} existente | Existing {name} industry | Industria de {name} existente
mega.pr.coast | Acesso ao mar | Sea access | Acceso al mar
mega.why.unknown | Projeto desconhecido. | Unknown project. | Proyecto desconocido.
mega.why.tech | Nível tecnológico insuficiente. | Technology level too low. | Nivel tecnológico insuficiente.
mega.why.component | Falta infraestrutura de base. | Basic infrastructure missing. | Falta infraestructura de base.
mega.why.inst | Faltam centros de pesquisa. | Research centres missing. | Faltan centros de investigación.
mega.why.industry | Falta a indústria de base. | The base industry is missing. | Falta la industria de base.
mega.why.coast | O país não tem acesso ao mar. | The country has no sea access. | El país no tiene acceso al mar.
mega.why.too_many | Limite de megaprojetos simultâneos atingido. | Limit of simultaneous megaprojects reached. | Límite de megaproyectos simultáneos alcanzado.
mega.why.funding | Essa fonte de financiamento não está disponível para este projeto. | This source of funding is not available for this project. | Esta fuente de financiamiento no está disponible para este proyecto.
mega.quote | Estimativa | Estimate | Estimación
mega.cost_expected | Custo esperado | Expected cost | Costo esperado
mega.base | base: {value} | base: {value} | base: {value}
mega.public_cost | Custo público | Public cost | Costo público
mega.duration | Duração esperada | Expected duration | Duración esperada
mega.planned | planejado: {n} meses | planned: {n} months | planificado: {n} meses
mega.annual_public | Gasto público anual | Yearly public spending | Gasto público anual
mega.of_gdp_year | do PIB por ano, durante a obra | of GDP a year, during the works | del PIB por año, durante la obra
mega.construction | na construção | during construction | en la construcción
mega.maint_year | Manutenção | Maintenance | Mantenimiento
mega.delivers | O que entrega | What it delivers | Qué entrega
mega.energy_need | Precisa de cerca de {value} TWh/ano de energia para operar. | Needs about {value} TWh/year of energy to operate. | Necesita unos {value} TWh/año de energía para operar.
mega.risks | Principais riscos | Main risks | Principales riesgos
mega.delay_risk | Risco de atraso: {value} | Delay risk: {value} | Riesgo de retraso: {value}
mega.overrun_risk | Risco de sobrecusto: {value} | Overrun risk: {value} | Riesgo de sobrecosto: {value}
mega.env_impact.high | Impacto ambiental alto | High environmental impact | Impacto ambiental alto
mega.env_impact.medium | Impacto ambiental moderado | Moderate environmental impact | Impacto ambiental moderado
mega.env_impact.low | Impacto ambiental baixo | Low environmental impact | Impacto ambiental bajo
mega.evaluation | Avaliação de longo prazo | Long-term evaluation | Evaluación de largo plazo
mega.bcr | benefício/custo {value} | benefit/cost {value} | beneficio/costo {value}
mega.npv_fin | VPL financeiro (receitas do projeto) | Financial NPV (project revenues) | VPN financiero (ingresos del proyecto)
mega.npv_fiscal | VPL fiscal (Tesouro) | Fiscal NPV (Treasury) | VPN fiscal (Tesoro)
mega.payback | Retorno social em cerca de {n} anos | Social payback in about {n} years | Retorno social en unos {n} años
mega.util_eff | Utilização esperada {util} · eficiência {eff} | Expected utilisation {util} · efficiency {eff} | Utilización esperada {util} · eficiencia {eff}
mega.npv_note | VPL = soma dos benefícios líquidos descontados em {years} anos. Taxas: social {social}, financeira {fin}, do Tesouro {gov}. Nem todo projeto é lucrativo: muitos se justificam só pelo retorno econômico. | NPV = sum of discounted net benefits over {years} years. Rates: social {social}, financial {fin}, Treasury {gov}. Not every project is profitable: many are justified only by their economic return. | VPN = suma de los beneficios netos descontados en {years} años. Tasas: social {social}, financiera {fin}, del Tesoro {gov}. No todo proyecto es rentable: muchos se justifican solo por su retorno económico.
mega.fx.gw | +{value} GW de capacidade ({source}) | +{value} GW of capacity ({source}) | +{value} GW de capacidad ({source})
mega.fx.storage | +{value} GWh de armazenamento | +{value} GWh of storage | +{value} GWh de almacenamiento
mega.fx.interconnect | +{value} TWh/ano de interconexão | +{value} TWh/year of interconnection | +{value} TWh/año de interconexión
mega.fx.eff | −{value} no consumo de eletricidade | −{value} in electricity use | −{value} en el consumo de electricidad
mega.fx.comp | +{value} no estoque de infraestrutura de {name} | +{value} in the {name} infrastructure stock | +{value} en el stock de infraestructura de {name}
mega.fx.housing | {value} na qualidade da moradia | {value} in housing quality | {value} en la calidad de la vivienda
mega.fx.coverage | {value} na cobertura de saúde | {value} in health coverage | {value} en la cobertura de salud
mega.fx.facility | +{value} {name} | +{value} {name} | +{value} {name}
mega.fx.ind | +{value}/ano de capacidade em {name} | +{value}/year of capacity in {name} | +{value}/año de capacidad en {name}
mega.fac.hospital | hospitais | hospitals | hospitales
mega.fac.clinic | unidades básicas de saúde | primary care units | unidades básicas de salud
mega.fac.school | escolas | schools | escuelas
mega.fac.daycare | creches | day-care centres | guarderías
mega.fac.university | campi universitários | university campuses | campus universitarios
mega.fac.technical_institute | institutos técnicos | technical institutes | institutos técnicos
mega.fac.research_center | centros de pesquisa | research centres | centros de investigación
mega.fac.tech_park | parques tecnológicos | technology parks | parques tecnológicos
mega.fac.space_agency | capacidade da agência espacial | space agency capacity | capacidad de la agencia espacial
mega.confirm_propose | Custo esperado {cost} ({public} públicos), cerca de {months} meses e {gdp} do PIB por ano durante a obra. Nada é gasto até o estudo e a aprovação. | Expected cost {cost} ({public} public), about {months} months and {gdp} of GDP a year during the works. Nothing is spent until the study and the approval. | Costo esperado {cost} ({public} públicos), unos {months} meses y {gdp} del PIB por año durante la obra. No se gasta nada hasta el estudio y la aprobación.
mega.err.state | Ação não disponível no estado atual do projeto. | Action not available in the project's current state. | Acción no disponible en el estado actual del proyecto.
mega.err.max_scale | O projeto já está na escala máxima. | The project is already at maximum scale. | El proyecto ya está en la escala máxima.
mega.physical | Progresso físico: {value} | Physical progress: {value} | Avance físico: {value}
mega.financial | Progresso financeiro: {value} | Financial progress: {value} | Avance financiero: {value}
mega.spent | Custo realizado | Cost incurred | Costo realizado
mega.public_part | {value} públicos | {value} public | {value} públicos
mega.remaining | Custo restante | Remaining cost | Costo restante
mega.at_today_prices | a preços de hoje | at today's prices | a precios de hoy
mega.expected_end | Conclusão prevista | Expected completion | Conclusión prevista
mega.late_n | {n} meses de atraso | {n} months late | {n} meses de retraso
mega.on_time | no prazo | on schedule | en plazo
mega.current_stage | Etapa atual | Current stage | Etapa actual
mega.stage_n | etapa {n} de {of} | stage {n} of {of} | etapa {n} de {of}
mega.operational | Capacidade operacional | Operational capacity | Capacidad operativa
mega.quality | qualidade {value} | quality {value} | calidad {value}
mega.not_operating | ainda não opera | not operating yet | aún no opera
mega.stages | Etapas | Stages | Etapas
mega.benefits | Benefícios | Benefits | Beneficios
mega.when_complete | com o projeto completo | with the complete project | con el proyecto completo
mega.benefit_acc | Benefício acumulado | Accumulated benefit | Beneficio acumulado
mega.maint_level | nível {value} | level {value} | nivel {value}
mega.study_revealed | O estudo de viabilidade revisou o custo em {value}. | The feasibility study revised the cost by {value}. | El estudio de viabilidad revisó el costo en {value}.
mega.history | Histórico | History | Historial
mega.log.proposed | Proposto | Proposed | Propuesto
mega.log.study | Estudo de viabilidade encomendado | Feasibility study commissioned | Estudio de viabilidad encargado
mega.log.approved | Aprovado | Approved | Aprobado
mega.log.revised | Revisado | Revised | Revisado
mega.log.expanded | Ampliado | Expanded | Ampliado
mega.log.suspended | Suspenso | Suspended | Suspendido
mega.log.resumed | Retomado | Resumed | Reanudado
mega.log.cancelled | Cancelado | Cancelled | Cancelado
mega.overruns | Sobrecustos e atrasos registrados | Recorded overruns and delays | Sobrecostos y retrasos registrados
mega.cause.inflation | Inflação doméstica | Domestic inflation | Inflación doméstica
mega.cause.fx | Câmbio (parte importada) | Exchange rate (imported part) | Tipo de cambio (parte importada)
mega.cause.inputs | Preço relativo dos insumos | Relative input prices | Precio relativo de los insumos
mega.cause.complexity | Complexidade e gestão | Complexity and management | Complejidad y gestión
mega.cause.delay | Custos do atraso | Costs of delay | Costos del retraso
mega.cause.pace | Ritmo escolhido | Chosen pace | Ritmo elegido
mega.cause.events | Imprevistos | Unforeseen events | Imprevistos
mega.overrun_line | Mês {month}, {stage}: +{value} — {why} | Month {month}, {stage}: +{value} — {why} | Mes {month}, {stage}: +{value} — {why}
mega.delay_line | Mês {month}, {stage}: atraso — {why} | Month {month}, {stage}: delay — {why} | Mes {month}, {stage}: retraso — {why}
mega.act.study | Encomendar estudo de viabilidade | Commission feasibility study | Encargar estudio de viabilidad
mega.act.revise | Revisar | Revise | Revisar
mega.act.cancel | Cancelar projeto | Cancel project | Cancelar proyecto
mega.act.approve | Aprovar | Approve | Aprobar
mega.act.expand | Ampliar | Expand | Ampliar
mega.act.suspend | Suspender | Suspend | Suspender
mega.act.resume | Retomar | Resume | Reanudar
mega.act.maintenance | Ajustar manutenção | Adjust maintenance | Ajustar mantenimiento
mega.confirm_study | O estudo custa cerca de {cost} e leva cerca de {months} meses. Ele revela as condições reais da obra e atualiza o orçamento. | The study costs about {cost} and takes about {months} months. It reveals the real site conditions and updates the budget. | El estudio cuesta unos {cost} y lleva unos {months} meses. Revela las condiciones reales de la obra y actualiza el presupuesto.
mega.confirm_approve | Custo esperado {cost}, compromissos por {years} ano(s), cerca de {first} no primeiro ano. VPL econômico {npv}; VPL fiscal {fiscal}. Só a obra feita entra como despesa. | Expected cost {cost}, commitments over {years} year(s), about {first} in the first year. Economic NPV {npv}; fiscal NPV {fiscal}. Only work done is booked as spending. | Costo esperado {cost}, compromisos durante {years} año(s), unos {first} el primer año. VPN económico {npv}; VPN fiscal {fiscal}. Solo la obra hecha se registra como gasto.
mega.cq.cost | Custo total: {value} | Total cost: {value} | Costo total: {value}
mega.cq.public | Custo público: {value} | Public cost: {value} | Costo público: {value}
mega.cq.months | Prazo: {n} meses | Schedule: {n} months | Plazo: {n} meses
mega.cq.npv | VPL econômico: {value} | Economic NPV: {value} | VPN económico: {value}
mega.cq.fiscal | VPL fiscal: {value} | Fiscal NPV: {value} | VPN fiscal: {value}
mega.cq.penalty | Multa de desmobilização e rescisão: {value} | Demobilisation and termination penalty: {value} | Multa de desmovilización y rescisión: {value}
mega.cq.sunk | Já gasto (não volta): {value} | Already spent (not recovered): {value} | Ya gastado (no se recupera): {value}
mega.cq.new_project | Novo projeto de ampliação: cerca de {cost} e {months} meses. Passa por estudo e aprovação. | New expansion project: about {cost} and {months} months. It goes through study and approval. | Nuevo proyecto de ampliación: unos {cost} y {months} meses. Pasa por estudio y aprobación.
mega.cq_intro.cancel | Cancelar encerra a obra. O que já opera continua e precisa de manutenção. | Cancelling ends the works. What already operates stays and needs maintenance. | Cancelar termina la obra. Lo que ya opera sigue y necesita mantenimiento.
mega.cq_intro.suspend | Suspender para a obra. O canteiro tem custo mensal de guarda e espera; o que já opera continua. | Suspending stops the works. The site has a monthly cost for security and standby; what already operates continues. | Suspender detiene la obra. El sitio tiene un costo mensual de vigilancia y espera; lo que ya opera continúa.
mega.maint_note | Manutenção abaixo de 100% economiza agora, mas a capacidade se deprecia e os benefícios caem. Acima de 100% recupera capacidade perdida. | Maintenance below 100% saves money now, but capacity depreciates and benefits fall. Above 100% it recovers lost capacity. | Mantenimiento por debajo del 100% ahorra ahora, pero la capacidad se deprecia y los beneficios caen. Por encima del 100% recupera capacidad perdida.
mega.confirm_changes | Confirmar alterações | Confirm changes | Confirmar cambios
mega.expand_done_note | O projeto está concluído: ampliar cria um novo projeto de ampliação. | The project is complete: expanding creates a new expansion project. | El proyecto está concluido: ampliar crea un nuevo proyecto de ampliación.
mega.extra_scale | Ampliação | Expansion | Ampliación
news.mega_started | Começam as obras do projeto {megaproject}. | Works begin on the {megaproject} project. | Comienzan las obras del proyecto {megaproject}.
news.mega_study_done | Estudo de viabilidade de {megaproject} concluído: o projeto aguarda aprovação. | Feasibility study for {megaproject} completed: the project awaits approval. | Estudio de viabilidad de {megaproject} concluido: el proyecto espera aprobación.
news.mega_partial | {megaproject} começa a operar parcialmente. | {megaproject} starts partial operation. | {megaproject} empieza a operar parcialmente.
news.mega_done | {megaproject} concluído e em operação. | {megaproject} completed and in operation. | {megaproject} concluido y en operación.
news.mega_stage | {megaproject} entra na etapa: {mstage}. | {megaproject} enters the stage: {mstage}. | {megaproject} entra en la etapa: {mstage}.
news.mega_overrun | Sobrecusto em {megaproject}: {why}. | Cost overrun on {megaproject}: {why}. | Sobrecosto en {megaproject}: {why}.
news.mega_delay | Atraso em {megaproject}: {why}. | Delay on {megaproject}: {why}. | Retraso en {megaproject}: {why}.
mega.risk.licensing | Licenciamento ambiental | Environmental licensing | Licencia ambiental
mega.risk.land | Desapropriações | Land acquisition | Expropiaciones
mega.risk.geology | Condições geológicas | Geological conditions | Condiciones geológicas
mega.risk.inputs | Falta de insumos | Input shortages | Falta de insumos
mega.risk.equipment | Fornecimento de equipamentos | Equipment supply | Suministro de equipos
mega.risk.fx | Variação cambial | Exchange-rate swings | Variación cambiaria
mega.risk.demand | Demanda abaixo do previsto | Lower demand than expected | Demanda inferior a la prevista
mega.risk.regulation | Exigências regulatórias | Regulatory requirements | Exigencias regulatorias
mega.risk.technical | Complexidade técnica | Technical complexity | Complejidad técnica
mega.risk.opposition | Oposição pública | Public opposition | Oposición pública
mega.risk.environment | Impacto ambiental | Environmental impact | Impacto ambiental
mega.risk.drought | Secas | Droughts | Sequías
mega.risk.grid | Conexão à rede | Grid connection | Conexión a la red
mega.risk.feedstock | Matéria-prima | Feedstock | Materia prima
mega.risk.competition | Concorrência internacional | International competition | Competencia internacional
mega.risk.skills | Falta de mão de obra qualificada | Lack of skilled workers | Falta de mano de obra cualificada
mega.risk.adoption | Adoção pelas empresas | Adoption by companies | Adopción por las empresas
mega.risk.energy | Demanda de energia | Energy demand | Demanda de energía
mega.risk.budget | Pressão orçamentária | Budget pressure | Presión presupuestaria
mega.risk.staff | Contratação de profissionais | Hiring professionals | Contratación de profesionales
mega.risk.study_revision | Revisão do estudo | Study revision | Revisión del estudio
mega.risk.design_changes | Mudanças de projeto | Design changes | Cambios de diseño
mega.risk.weather | Chuvas e clima | Rain and weather | Lluvias y clima
mega.risk.labour | Greves e mão de obra | Strikes and labour | Huelgas y mano de obra
mega.risk.contractor | Problemas da construtora | Contractor problems | Problemas de la constructora
mega.risk.equipment_delivery | Atraso na entrega de equipamentos | Late equipment delivery | Retraso en la entrega de equipos
mega.risk.technical_failure | Falhas nos testes | Test failures | Fallas en las pruebas
mega.risk.ramp_up | Partida da operação | Operational ramp-up | Arranque de la operación
mega.t.rail_network | Rede ferroviária nacional | National railway network | Red ferroviaria nacional
mega.d.rail_network | Ferrovias de carga e passageiros ligando regiões produtoras a portos e cidades. Abre por trechos. | Freight and passenger railways linking producing regions to ports and cities. Opens section by section. | Ferrocarriles de carga y pasajeros que unen regiones productoras con puertos y ciudades. Se abre por tramos.
mega.t.high_speed_rail | Ferrovia de alta velocidade | High-speed railway | Ferrocarril de alta velocidad
mega.d.high_speed_rail | Linha de alta velocidade entre grandes cidades. Cara e complexa; só opera ao final. | High-speed line between large cities. Expensive and complex; operates only at the end. | Línea de alta velocidad entre grandes ciudades. Cara y compleja; solo opera al final.
mega.t.port_modernization | Modernização portuária | Port modernisation | Modernización portuaria
mega.d.port_modernization | Novos terminais, dragagem e automação para reduzir o custo de exportar. | New terminals, dredging and automation to cut the cost of exporting. | Nuevas terminales, dragado y automatización para reducir el costo de exportar.
mega.t.logistics_corridors | Corredores logísticos | Logistics corridors | Corredores logísticos
mega.d.logistics_corridors | Rodovias, trechos ferroviários e centros logísticos integrados. | Integrated roads, rail sections and logistics hubs. | Carreteras, tramos ferroviarios y centros logísticos integrados.
mega.t.airport_expansion | Expansão aeroportuária | Airport expansion | Expansión aeroportuaria
mega.d.airport_expansion | Novos terminais e pistas para carga e passageiros. | New terminals and runways for cargo and passengers. | Nuevas terminales y pistas para carga y pasajeros.
mega.t.waterway_integration | Integração hidroviária | Waterway integration | Integración fluvial
mega.d.waterway_integration | Eclusas, dragagem e terminais fluviais para transporte barato de cargas. | Locks, dredging and river terminals for cheap freight transport. | Esclusas, dragado y terminales fluviales para transporte barato de carga.
mega.t.nuclear_program | Programa nuclear energético civil | Civil nuclear energy programme | Programa nuclear energético civil
mega.d.nuclear_program | Usinas nucleares para geração firme e sem emissões. Longo, caro e exigente em regulação. | Nuclear plants for firm, emission-free generation. Long, expensive and demanding in regulation. | Centrales nucleares para generación firme y sin emisiones. Largo, caro y exigente en regulación.
mega.t.hydro_complex | Complexo hidrelétrico | Hydroelectric complex | Complejo hidroeléctrico
mega.d.hydro_complex | Grandes usinas hidrelétricas: energia barata por décadas, com impacto ambiental alto e risco de seca. | Large hydro plants: cheap power for decades, with high environmental impact and drought risk. | Grandes centrales hidroeléctricas: energía barata por décadas, con alto impacto ambiental y riesgo de sequía.
mega.t.solar_parks | Parques solares | Solar parks | Parques solares
mega.d.solar_parks | Usinas solares modulares que entram em operação aos poucos. | Modular solar plants that come into operation gradually. | Plantas solares modulares que entran en operación poco a poco.
mega.t.wind_parks | Parques eólicos | Wind parks | Parques eólicos
mega.d.wind_parks | Parques eólicos em terra e no mar, operando por etapas. | Onshore and offshore wind parks, operating in phases. | Parques eólicos en tierra y mar, operando por etapas.
mega.t.transmission_expansion | Expansão da transmissão elétrica | Power transmission expansion | Expansión de la transmisión eléctrica
mega.d.transmission_expansion | Linhas de alta tensão para levar energia de onde é gerada até onde é consumida. | High-voltage lines to carry power from where it is generated to where it is used. | Líneas de alta tensión para llevar energía de donde se genera a donde se consume.
mega.t.energy_storage | Armazenamento energético | Energy storage | Almacenamiento energético
mega.d.energy_storage | Baterias em larga escala para estabilizar a rede e aproveitar fontes renováveis. | Large-scale batteries to stabilise the grid and make the most of renewables. | Baterías a gran escala para estabilizar la red y aprovechar las renovables.
mega.t.energy_independence | Programa de independência energética | Energy-independence programme | Programa de independencia energética
mega.d.energy_independence | Programa configurável: refino, geração, armazenamento, transmissão, eficiência e combustíveis nacionais. | Configurable programme: refining, generation, storage, transmission, efficiency and domestic fuels. | Programa configurable: refinación, generación, almacenamiento, transmisión, eficiencia y combustibles nacionales.
mega.t.petrochemical_complex | Complexo petroquímico | Petrochemical complex | Complejo petroquímico
mega.d.petrochemical_complex | Plantas que transformam derivados de petróleo e gás em plásticos e químicos. | Plants that turn oil and gas products into plastics and chemicals. | Plantas que transforman derivados de petróleo y gas en plásticos y químicos.
mega.t.refinery_network | Rede nacional de refinarias | National refinery network | Red nacional de refinerías
mega.d.refinery_network | Refinarias para reduzir a importação de combustíveis. Rentabilidade depende das margens de refino. | Refineries to cut fuel imports. Profitability depends on refining margins. | Refinerías para reducir la importación de combustibles. La rentabilidad depende de los márgenes de refinación.
mega.t.automotive_hub | Polo automobilístico | Automotive hub | Polo automotriz
mega.d.automotive_hub | Montadoras e fornecedores de autopeças. | Car assembly plants and parts suppliers. | Ensambladoras y proveedores de autopartes.
mega.t.semiconductor_hub | Polo de semicondutores | Semiconductor hub | Polo de semiconductores
mega.d.semiconductor_hub | Fábricas de chips: muito caras, de alta tecnologia e com concorrência global intensa. | Chip plants: very expensive, high-tech and facing intense global competition. | Fábricas de chips: muy caras, de alta tecnología y con intensa competencia global.
mega.t.steel_complex | Complexo siderúrgico | Steel complex | Complejo siderúrgico
mega.d.steel_complex | Usinas de aço integradas. Muito intensivas em energia e minério. | Integrated steel mills. Very energy- and ore-intensive. | Acerías integradas. Muy intensivas en energía y mineral.
mega.t.pharma_industry | Indústria farmacêutica | Pharmaceutical industry | Industria farmacéutica
mega.d.pharma_industry | Fábricas de medicamentos e centros de pesquisa associados. | Medicine factories and associated research centres. | Fábricas de medicamentos y centros de investigación asociados.
mega.t.industrial_modernization | Modernização industrial | Industrial modernisation | Modernización industrial
mega.d.industrial_modernization | Máquinas, automação, conectividade e formação técnica para a indústria existente. | Machinery, automation, connectivity and technical training for existing industry. | Maquinaria, automatización, conectividad y formación técnica para la industria existente.
mega.t.space_program | Programa espacial civil | Civil space programme | Programa espacial civil
mega.d.space_program | Agência, satélites e centros de pesquisa. Retorno econômico baixo e de longo prazo. | Agency, satellites and research centres. Low, long-term economic return. | Agencia, satélites y centros de investigación. Retorno económico bajo y de largo plazo.
mega.t.research_network | Rede de centros de pesquisa | Research centre network | Red de centros de investigación
mega.d.research_network | Laboratórios e centros de pesquisa espalhados pelo país. | Laboratories and research centres across the country. | Laboratorios y centros de investigación en todo el país.
mega.t.computing_infrastructure | Infraestrutura nacional de computação | National computing infrastructure | Infraestructura nacional de computación
mega.d.computing_infrastructure | Data centers e redes de alta capacidade. Consomem muita energia. | Data centres and high-capacity networks. They use a lot of energy. | Centros de datos y redes de alta capacidad. Consumen mucha energía.
mega.t.ai_development | Desenvolvimento de inteligência artificial | Artificial intelligence development | Desarrollo de inteligencia artificial
mega.d.ai_development | Capacidade de computação, software e pesquisa em IA. | Computing capacity, software and AI research. | Capacidad de computación, software e investigación en IA.
mega.t.digital_modernization | Modernização digital | Digital modernisation | Modernización digital
mega.d.digital_modernization | Banda larga e redes móveis em todas as regiões. | Broadband and mobile networks in every region. | Banda ancha y redes móviles en todas las regiones.
mega.t.hospital_network | Rede nacional de hospitais | National hospital network | Red nacional de hospitales
mega.d.hospital_network | Hospitais regionais e unidades básicas. Manutenção e pessoal custam caro todos os anos. | Regional hospitals and primary care units. Upkeep and staff are costly every year. | Hospitales regionales y unidades básicas. El mantenimiento y el personal cuestan caro cada año.
mega.t.university_expansion | Expansão universitária | University expansion | Expansión universitaria
mega.d.university_expansion | Novos campi e vagas no ensino superior. | New campuses and university places. | Nuevos campus y plazas en la educación superior.
mega.t.sanitation_universal | Universalização do saneamento | Universal sanitation | Universalización del saneamiento
mega.d.sanitation_universal | Água tratada e esgoto para quem ainda não tem. Grande retorno em saúde. | Treated water and sewage for those without it. Large health returns. | Agua potable y alcantarillado para quienes aún no tienen. Gran retorno en salud.
mega.t.housing_program | Programa nacional de habitação | National housing programme | Programa nacional de vivienda
mega.d.housing_program | Construção de moradias populares em larga escala. | Large-scale construction of affordable homes. | Construcción de viviendas populares a gran escala.
mega.t.technical_education | Modernização da educação técnica | Technical education modernisation | Modernización de la educación técnica
mega.d.technical_education | Institutos técnicos ligados às necessidades da indústria. | Technical institutes linked to industry needs. | Institutos técnicos vinculados a las necesidades de la industria.
"""))

# --- WORLD FORECAST (section 8) ---
S.update(parse(r"""
nav.forecast | Simulador de impactos | Impact simulator | Simulador de impactos
navdesc.forecast | Teste decisões antes de aprovar: estudos salvos e comparações | Test decisions before approving: saved studies and comparisons | Pruebe decisiones antes de aprobar: estudios guardados y comparaciones
nav.forecast_result | Resultado da simulação | Simulation result | Resultado de la simulación
nav.forecast_compare | Comparar propostas | Compare proposals | Comparar propuestas
forecast.simulate | Simular impactos | Simulate impacts | Simular impactos
forecast.sim.suspend | Simular suspensão | Simulate suspension | Simular suspensión
forecast.sim.cancel | Simular cancelamento | Simulate cancellation | Simular cancelación
forecast.sim.resume | Simular retomada | Simulate resumption | Simular reanudación
forecast.intro | O simulador projeta a economia numa cópia do mundo, com e sem a sua decisão, e mostra a diferença. Nada no jogo real muda: recursos, data, aprovação e saves ficam intactos. | The simulator projects the economy on a copy of the world, with and without your decision, and shows the difference. Nothing in the real game changes: resources, date, approval and saves stay intact. | El simulador proyecta la economía en una copia del mundo, con y sin su decisión, y muestra la diferencia. Nada cambia en el juego real: recursos, fecha, aprobación y partidas quedan intactos.
forecast.where | Onde simular | Where to simulate | Dónde simular
forecast.where.budget | Impostos, gastos e teto de gastos | Taxes, spending and spending cap | Impuestos, gastos y techo de gasto
forecast.where.social_editor | Programas sociais: custo, pobreza e consumo | Social programmes: cost, poverty and consumption | Programas sociales: costo, pobreza y consumo
forecast.where.laws | Programas e reformas do governo | Government programmes and reforms | Programas y reformas del gobierno
forecast.where.projects_available | Megaprojetos e investimento público | Megaprojects and public investment | Megaproyectos e inversión pública
forecast.studies | Estudos salvos | Saved studies | Estudios guardados
forecast.no_studies | Nenhum estudo salvo. Simule uma decisão e toque em Salvar estudo. | No saved studies. Simulate a decision and tap Save study. | Ningún estudio guardado. Simule una decisión y toque Guardar estudio.
forecast.study_line | {date} · {months} meses · PIB {gdp} · dívida {debt} | {date} · {months} months · GDP {gdp} · debt {debt} | {date} · {months} meses · PIB {gdp} · deuda {debt}
forecast.delete | Excluir estudo | Delete study | Eliminar estudio
forecast.select | Comparar | Compare | Comparar
forecast.compare_n | Comparar {n} estudos | Compare {n} studies | Comparar {n} estudios
forecast.compare_hint | Marque de 2 a 3 estudos para compará-los lado a lado. | Tick 2 to 3 studies to compare them side by side. | Marque de 2 a 3 estudios para compararlos lado a lado.
forecast.free_note | O simulador é gratuito, funciona offline e não exige anúncios. | The simulator is free, works offline and requires no ads. | El simulador es gratuito, funciona sin conexión y no exige anuncios.
forecast.no_request | Abra um editor (orçamento, programas sociais, leis ou projetos) e toque em Simular impactos. | Open an editor (budget, social programmes, laws or projects) and tap Simulate impacts. | Abra un editor (presupuesto, programas sociales, leyes o proyectos) y toque Simular impactos.
forecast.decision | Decisão proposta | Proposed decision | Decisión propuesta
forecast.d.tax | {name}: {from} → {to} | {name}: {from} → {to} | {name}: {from} → {to}
forecast.d.spending | {name}: {from} → {to} do PIB | {name}: {from} → {to} of GDP | {name}: {from} → {to} del PIB
forecast.d.cap | Teto de gastos: {value} do PIB | Spending cap: {value} of GDP | Techo de gasto: {value} del PIB
forecast.d.program | Programa: {name} | Programme: {name} | Programa: {name}
forecast.d.social | {name}: {ben} beneficiários, {value} por mês (moeda local) | {name}: {ben} beneficiaries, {value} per month (local currency) | {name}: {ben} beneficiarios, {value} al mes (moneda local)
forecast.d.cb | Autonomia do Banco Central: {value} | Central bank autonomy: {value} | Autonomía del Banco Central: {value}
forecast.d.megaproject | {name} · escala {scale} · financiamento: {funding} | {name} · scale {scale} · funding: {funding} | {name} · escala {scale} · financiamiento: {funding}
forecast.d.mega_action | {action}: {name} | {action}: {name} | {action}: {name}
forecast.d.state_share | Participação do Estado em {name}: {value} | State stake in {name}: {value} | Participación del Estado en {name}: {value}
forecast.d.none | Nenhuma mudança: o resultado deve ser igual ao cenário de referência. | No change: the result should equal the reference scenario. | Ningún cambio: el resultado debe ser igual al escenario de referencia.
forecast.h | {n} meses | {n} months | {n} meses
forecast.h10 | 10 anos | 10 years | 10 años
forecast.level.quick | Rápida | Quick | Rápida
forecast.level.standard | Padrão (8 trajetórias) | Standard (8 paths) | Estándar (8 trayectorias)
forecast.level.advanced | Avançada (24 trajetórias) | Advanced (24 paths) | Avanzada (24 trayectorias)
forecast.running | Simulando… | Simulating… | Simulando…
forecast.running_note | A simulação roda em partes para não travar o jogo. Você pode cancelar a qualquer momento. | The simulation runs in parts so the game does not freeze. You can cancel at any time. | La simulación se ejecuta por partes para no bloquear el juego. Puede cancelarla en cualquier momento.
forecast.cancel_run | Cancelar simulação | Cancel simulation | Cancelar simulación
forecast.illustrative | Cenários ilustrativos (poucas amostras para percentis) | Illustrative scenarios (too few samples for percentiles) | Escenarios ilustrativos (pocas muestras para percentiles)
forecast.percentiles | Faixa de percentis 10–90 com {n} trajetórias | 10–90 percentile range from {n} paths | Rango de percentiles 10–90 con {n} trayectorias
forecast.saved_note | Estudo salvo, simulado com os dados de {date}. Simule novamente para atualizar. | Saved study, simulated with data from {date}. Simulate again to update. | Estudio guardado, simulado con datos de {date}. Simule de nuevo para actualizar.
forecast.fiscal | Custo fiscal | Fiscal cost | Costo fiscal
forecast.annual_cost | Impacto fiscal anual direto | Direct annual fiscal impact | Impacto fiscal anual directo
forecast.cost_dir.cost | custo | cost | costo
forecast.cost_dir.saving | economia | saving | ahorro
forecast.dynamic | Efeito total no saldo nominal | Total effect on the nominal balance | Efecto total en el saldo nominal
forecast.in_months | acumulado em {n} meses, já com efeitos indiretos | cumulative over {n} months, including indirect effects | acumulado en {n} meses, ya con efectos indirectos
forecast.beneficiaries | Beneficiários | Beneficiaries | Beneficiarios
forecast.direct_cost | Custo direto | Direct cost | Costo directo
forecast.admin_cost | Custo administrativo | Administrative cost | Costo administrativo
forecast.total_cost | Custo total | Total cost | Costo total
forecast.over_months | em {n} meses | over {n} months | en {n} meses
forecast.social_formula | Custo direto = beneficiários × valor mensal × meses. Custo total = direto + administrativo. Transferências não contam como produção: o efeito no PIB vem do consumo. | Direct cost = beneficiaries × monthly value × months. Total cost = direct + administrative. Transfers are not counted as production: the GDP effect comes from consumption. | Costo directo = beneficiarios × valor mensual × meses. Costo total = directo + administrativo. Las transferencias no cuentan como producción: el efecto en el PIB viene del consumo.
forecast.one_off | Valor da operação | Transaction value | Valor de la operación
forecast.debt_effect | efeito único na dívida | one-off effect on debt | efecto único en la deuda
forecast.route.congress | Precisa do Congresso. Chance estimada de aprovação: {value} | Needs Congress. Estimated approval chance: {value} | Necesita el Congreso. Probabilidad estimada de aprobación: {value}
forecast.route.decree | Pode ser aplicada por decreto neste regime. | Can be applied by decree under this regime. | Puede aplicarse por decreto en este régimen.
forecast.route.project | Segue o rito do projeto: proposta, estudo e aprovação. | Follows the project process: proposal, study and approval. | Sigue el trámite del proyecto: propuesta, estudio y aprobación.
forecast.route.executive | Decisão do Executivo, sujeita às regras de gestão existentes. | Executive decision, subject to existing management rules. | Decisión del Ejecutivo, sujeta a las reglas de gestión existentes.
forecast.vs_reference | Diferença em relação ao cenário de referência após {n} meses | Difference from the reference scenario after {n} months | Diferencia respecto al escenario de referencia tras {n} meses
forecast.metric | Indicador | Indicator | Indicador
forecast.sc.central | Central | Central | Central
forecast.sc.favorable | Favorável | Favourable | Favorable
forecast.sc.unfavorable | Desfavorável | Unfavourable | Desfavorable
forecast.range_col | Faixa | Range | Rango
forecast.units_note | % = variação percentual do nível; p.p. = diferença em pontos percentuais. Referência = mesma economia, mesmas condições, sem a decisão. | % = percentage change in the level; p.p. = difference in percentage points. Reference = same economy, same conditions, without the decision. | % = variación porcentual del nivel; p.p. = diferencia en puntos porcentuales. Referencia = misma economía, mismas condiciones, sin la decisión.
forecast.charts | Trajetória mês a mês | Month-by-month path | Trayectoria mes a mes
forecast.index100 | índice, hoje = 100 | index, today = 100 | índice, hoy = 100
forecast.without | Sem a decisão | Without the decision | Sin la decisión
forecast.with | Com a decisão | With the decision | Con la decisión
forecast.risks | Riscos | Risks | Riesgos
forecast.advisor | Análise do WORLD ADVISOR | WORLD ADVISOR analysis | Análisis de WORLD ADVISOR
forecast.method | Projeção do próprio modelo do jogo, em cenário central e choques favorável/desfavorável (demanda, petróleo, risco e confiança). Não é uma previsão garantida. | Projection by the game's own model, in a central scenario and favourable/unfavourable shocks (demand, oil, risk and confidence). It is not a guaranteed forecast. | Proyección del propio modelo del juego, en un escenario central y choques favorable/desfavorable (demanda, petróleo, riesgo y confianza). No es una previsión garantizada.
forecast.approve | Aprovar decisão | Approve decision | Aprobar decisión
forecast.adjust | Ajustar proposta | Adjust proposal | Ajustar propuesta
forecast.again | Simular novamente | Simulate again | Simular de nuevo
forecast.save | Salvar estudo | Save study | Guardar estudio
forecast.saved | Estudo salvo no simulador. | Study saved in the simulator. | Estudio guardado en el simulador.
forecast.confirm_bill | A proposta será enviada ao Congresso pelo trâmite normal. Pode ser rejeitada ou demorar. | The proposal will be sent to Congress through the normal process. It may be rejected or delayed. | La propuesta se enviará al Congreso por el trámite normal. Puede ser rechazada o demorar.
forecast.confirm_bill_decree | A medida será publicada pelo trâmite normal deste regime (decreto). | The measure will be issued through this regime's normal process (decree). | La medida se publicará por el trámite normal de este régimen (decreto).
forecast.confirm_project | O megaprojeto será proposto. Ainda precisa de estudo e aprovação antes da obra. | The megaproject will be proposed. It still needs a study and approval before construction. | El megaproyecto será propuesto. Aún necesita estudio y aprobación antes de la obra.
forecast.compare_intro | Diferenças de cada proposta em relação ao próprio cenário de referência, no cenário central. | Each proposal's difference from its own reference scenario, in the central scenario. | Diferencias de cada propuesta respecto a su propio escenario de referencia, en el escenario central.
forecast.pros | Vantagens: {list} | Advantages: {list} | Ventajas: {list}
forecast.cons | Desvantagens: {list} | Drawbacks: {list} | Desventajas: {list}
forecast.cost_line | Custo fiscal acumulado: {value} · riscos apontados: {risks} | Cumulative fiscal cost: {value} · risks flagged: {risks} | Costo fiscal acumulado: {value} · riesgos señalados: {risks}
forecast.your_choice | O simulador não escolhe por você: cada opção troca benefícios por custos e riscos diferentes. | The simulator does not choose for you: each option trades benefits for different costs and risks. | El simulador no elige por usted: cada opción cambia beneficios por costos y riesgos distintos.
forecast.m.gdp | PIB | GDP | PIB
forecast.m.inflation | Inflação | Inflation | Inflación
forecast.m.unemployment | Desemprego | Unemployment | Desempleo
forecast.m.interest | Juros | Interest rate | Tipos de interés
forecast.m.debt | Dívida / PIB | Debt / GDP | Deuda / PIB
forecast.m.primary | Saldo primário / PIB | Primary balance / GDP | Saldo primario / PIB
forecast.m.nominal | Saldo nominal / PIB | Nominal balance / GDP | Saldo nominal / PIB
forecast.m.revenue | Arrecadação | Tax revenue | Recaudación
forecast.m.private_investment | Investimento privado | Private investment | Inversión privada
forecast.m.poverty | Pobreza | Poverty | Pobreza
forecast.m.approval | Aprovação | Approval | Aprobación
forecast.m.fx | Câmbio (moeda local por US$) | Exchange rate (local per US$) | Tipo de cambio (moneda local por US$)
forecast.m.industry | Produção industrial | Industrial output | Producción industrial
forecast.m.energy_dependency | Dependência energética | Energy dependency | Dependencia energética
forecast.risk.debt | A dívida sobe {value} no cenário central. | Debt rises {value} in the central scenario. | La deuda sube {value} en el escenario central.
forecast.risk.deficit | O saldo primário piora {value}. | The primary balance worsens by {value}. | El saldo primario empeora {value}.
forecast.risk.inflation | A inflação sobe {value}. | Inflation rises {value}. | La inflación sube {value}.
forecast.risk.approval | A aprovação cai {value}. | Approval falls {value}. | La aprobación cae {value}.
forecast.risk.downside | No cenário desfavorável o PIB fica {value} em relação à referência. | In the unfavourable scenario GDP ends {value} against the reference. | En el escenario desfavorable el PIB queda {value} respecto a la referencia.
forecast.risk.energy | A dependência energética aumenta {value}. | Energy dependency increases {value}. | La dependencia energética aumenta {value}.
forecast.risk.congress | Chance de aprovação no Congresso de apenas {value}. | Only a {value} chance of passing Congress. | Probabilidad de aprobación en el Congreso de solo {value}.
forecast.risk.long | Horizonte longo: a incerteza cresce muito com o tempo. | Long horizon: uncertainty grows a lot over time. | Horizonte largo: la incertidumbre crece mucho con el tiempo.
forecast.adv.cost | Impacto fiscal direto de {value} do PIB por ano ({dir}). | Direct fiscal impact of {value} of GDP a year ({dir}). | Impacto fiscal directo de {value} del PIB al año ({dir}).
forecast.adv.gdp | No cenário central o PIB fica {value} em relação à referência após {months} meses. | In the central scenario GDP ends {value} against the reference after {months} months. | En el escenario central el PIB queda {value} respecto a la referencia tras {months} meses.
forecast.adv.investment | O investimento privado varia {value}. | Private investment changes {value}. | La inversión privada varía {value}.
forecast.adv.revenue | A arrecadação varia {value}, já considerando o efeito na atividade. | Revenue changes {value}, already counting the effect on activity. | La recaudación varía {value}, ya considerando el efecto en la actividad.
forecast.adv.interest | Os juros variam {value}. | Interest rates change {value}. | Los tipos de interés varían {value}.
forecast.adv.unemployment | O desemprego varia {value}. | Unemployment changes {value}. | El desempleo varía {value}.
forecast.adv.debt | A dívida pública varia {value} do PIB. | Public debt changes {value} of GDP. | La deuda pública varía {value} del PIB.
forecast.adv.poverty | A pobreza varia {value}. | Poverty changes {value}. | La pobreza varía {value}.
forecast.adv.approval | A aprovação do governo varia {value}. | Government approval changes {value}. | La aprobación del gobierno varía {value}.
forecast.adv.depends | O resultado muda bastante entre os cenários: depende das condições externas. | The result varies widely across scenarios: it depends on external conditions. | El resultado cambia bastante entre escenarios: depende de las condiciones externas.
forecast.adv.not_guaranteed | Estas são projeções, não garantias. O resultado real pode ser melhor ou pior. | These are projections, not guarantees. The real outcome may be better or worse. | Son proyecciones, no garantías. El resultado real puede ser mejor o peor.
"""))

# --- WORLD CABINET (section 9) ---
S.update(parse(r"""
nav.wcabinet | Gabinete presidencial | Presidential cabinet | Gabinete presidencial
navdesc.wcabinet | Ministros, propostas, reuniões, metas e avaliações | Ministers, proposals, meetings, goals and evaluations | Ministros, propuestas, reuniones, metas y evaluaciones
nav.cabinet_ministers | Ministros | Ministers | Ministros
navdesc.cabinet_ministers | Cartões com competência, desempenho e confiança | Cards with competence, performance and trust | Tarjetas con competencia, desempeño y confianza
nav.cabinet_proposals | Propostas pendentes | Pending proposals | Propuestas pendientes
navdesc.cabinet_proposals | Problemas que os ministros identificaram e as medidas sugeridas | Problems ministers found and the measures they suggest | Problemas que los ministros detectaron y las medidas sugeridas
nav.cabinet_meetings | Reuniões | Meetings | Reuniones
navdesc.cabinet_meetings | Reuniões econômicas, fiscais, de infraestrutura, desenvolvimento, emergência e metas | Economic, fiscal, infrastructure, development, emergency and goal meetings | Reuniones económicas, fiscales, de infraestructura, desarrollo, emergencia y metas
nav.cabinet_goals | Metas ministeriais | Ministerial goals | Metas ministeriales
navdesc.cabinet_goals | Metas de cada ministro, com prazo, orçamento e risco | Each minister's goals, with deadline, budget and risk | Metas de cada ministro, con plazo, presupuesto y riesgo
nav.cabinet_evaluations | Avaliações | Evaluations | Evaluaciones
navdesc.cabinet_evaluations | Avaliação trimestral por resultados e uso de recursos | Quarterly evaluation by results and use of resources | Evaluación trimestral por resultados y uso de recursos
nav.cabinet_appointments | Histórico de nomeações | Appointment history | Historial de nombramientos
navdesc.cabinet_appointments | Quem ocupou cada ministério e por quê | Who held each ministry and why | Quién ocupó cada ministerio y por qué
cab.intro | Os ministros são personagens fictícios. Eles analisam problemas e apresentam propostas; você decide. Não há piloto automático: nada muda sem a sua aprovação e o trâmite normal. | Ministers are fictional characters. They analyse problems and present proposals; you decide. There is no autopilot: nothing changes without your approval and the normal process. | Los ministros son personajes ficticios. Analizan problemas y presentan propuestas; usted decide. No hay piloto automático: nada cambia sin su aprobación y el trámite normal.
cab.limits_note | Ministros só executam o orçamento autorizado da própria área. Impostos, leis, conflitos, dívida extraordinária, novos programas sociais, privatizações, política monetária, tratados estratégicos e megaprojetos dependem sempre de você e das instituições. | Ministers only execute their area's authorised budget. Taxes, laws, conflicts, extraordinary debt, new social programmes, privatisations, monetary policy, strategic treaties and megaprojects always depend on you and the institutions. | Los ministros solo ejecutan el presupuesto autorizado de su área. Impuestos, leyes, conflictos, deuda extraordinaria, nuevos programas sociales, privatizaciones, política monetaria, tratados estratégicos y megaproyectos dependen siempre de usted y de las instituciones.
cab.avg_efficiency | Eficiência média | Average efficiency | Eficiencia media
cab.avg_performance | Desempenho médio | Average performance | Desempeño medio
cab.pending_props | Propostas pendentes | Pending proposals | Propuestas pendientes
cab.crises | Ministros insatisfeitos | Dissatisfied ministers | Ministros insatisfechos
cab.recent | Acontecimentos recentes no gabinete | Recent cabinet events | Hechos recientes en el gabinete
cab.office | Ministro(a) — {area} | Minister — {area} | Ministro(a) — {area}
cab.interim | Interino | Interim | Interino
cab.interim_desc | Ocupa o cargo após uma renúncia, com competência reduzida, até você nomear um titular. | Holds the office after a resignation, with reduced competence, until you appoint a permanent minister. | Ocupa el cargo tras una renuncia, con competencia reducida, hasta que usted nombre a un titular.
cab.unhappy | Insatisfeito | Dissatisfied | Insatisfecho
cab.performance | Desempenho | Performance | Desempeño
cab.trust | Confiança | Trust | Confianza
cab.pending | Propostas | Proposals | Propuestas
cab.table | Tabela de ministérios | Ministries table | Tabla de ministerios
cab.table_desc | Visão compacta com lealdade e risco de escândalo | Compact view with loyalty and scandal risk | Vista compacta con lealtad y riesgo de escándalo
cab.proposals_intro | Cada proposta traz o problema, as evidências e as medidas. Aprovar envia a medida ao trâmite normal (Congresso, decreto ou estudo de projeto). | Each proposal shows the problem, the evidence and the measures. Approving sends the measure through the normal process (Congress, decree or project study). | Cada propuesta muestra el problema, las evidencias y las medidas. Aprobar envía la medida al trámite normal (Congreso, decreto o estudio de proyecto).
cab.no_proposals | Nenhuma proposta pendente. | No pending proposals. | Ninguna propuesta pendiente.
cab.decided | Decididas recentemente | Recently decided | Decididas recientemente
cab.cost_year | {value}/ano | {value}/year | {value}/año
cab.no_direct_cost | sem custo direto | no direct cost | sin costo directo
cab.priority.1 | Prioridade baixa | Low priority | Prioridad baja
cab.priority.2 | Prioridade média | Medium priority | Prioridad media
cab.priority.3 | Prioridade alta | High priority | Prioridad alta
cab.pstatus.pending | Pendente | Pending | Pendiente
cab.pstatus.postponed | Adiada | Postponed | Aplazada
cab.pstatus.revision | Em revisão | Under revision | En revisión
cab.pstatus.submitted | Aprovada e encaminhada | Approved and sent on | Aprobada y enviada
cab.pstatus.rejected | Recusada | Rejected | Rechazada
cab.pstatus.expired | Expirada sem resposta | Expired without answer | Vencida sin respuesta
cab.meetings_intro | Cada ministro apresenta uma posição baseada nos dados. As posições podem divergir; a escolha é sua e tem consequências na confiança e na satisfação dos ministros. | Each minister presents a position based on the data. Positions may differ; the choice is yours and affects the ministers' trust and satisfaction. | Cada ministro presenta una posición basada en los datos. Las posiciones pueden diferir; la elección es suya y afecta la confianza y satisfacción de los ministros.
cab.meet.economic | Reunião econômica | Economic meeting | Reunión económica
cab.meet.fiscal | Reunião fiscal | Fiscal meeting | Reunión fiscal
cab.meet.infrastructure | Reunião de infraestrutura | Infrastructure meeting | Reunión de infraestructura
cab.meet.development | Reunião de desenvolvimento | Development meeting | Reunión de desarrollo
cab.meet.emergency | Reunião de emergência | Emergency meeting | Reunión de emergencia
cab.meet.goals | Reunião de avaliação de metas | Goal review meeting | Reunión de evaluación de metas
cab.meet.individual | Reunião individual | One-to-one meeting | Reunión individual
cab.meet.desc.economic | Fazenda, Indústria e Relações Exteriores: crescimento, preços, emprego e investimento. | Finance, Industry and Foreign Affairs: growth, prices, jobs and investment. | Hacienda, Industria y Relaciones Exteriores: crecimiento, precios, empleo e inversión.
cab.meet.desc.fiscal | Fazenda e os ministérios que mais gastam: saldo, dívida e prioridades do orçamento. | Finance and the biggest spenders: balance, debt and budget priorities. | Hacienda y los ministerios que más gastan: saldo, deuda y prioridades del presupuesto.
cab.meet.desc.infrastructure | Infraestrutura, Energia e Fazenda: obras, logística e energia. | Infrastructure, Energy and Finance: works, logistics and energy. | Infraestructura, Energía y Hacienda: obras, logística y energía.
cab.meet.desc.development | Indústria, Ciência, Educação e Social: produção, pesquisa, educação e pobreza. | Industry, Science, Education and Social: output, research, education and poverty. | Industria, Ciencia, Educación y Social: producción, investigación, educación y pobreza.
cab.meet.desc.emergency | Só pode ser convocada durante uma emergência real (energia, dívida, inflação, recessão ou epidemia). | Can only be called during a real emergency (energy, debt, inflation, recession or epidemic). | Solo puede convocarse durante una emergencia real (energía, deuda, inflación, recesión o epidemia).
cab.meet.desc.goals | Ministros com metas em andamento apresentam a situação de cada uma. | Ministers with goals under way report on each one. | Los ministros con metas en curso presentan la situación de cada una.
cab.meet.available | Emergência | Emergency | Emergencia
cab.meet.no_emergency | Não há emergência no momento. | There is no emergency right now. | No hay emergencia en este momento.
cab.meet.no_goals | Nenhum ministro tem metas em andamento. | No minister has goals under way. | Ningún ministro tiene metas en curso.
cab.meet.recent | Reunião recente: disponível novamente em {days} dias. | Recent meeting: available again in {days} days. | Reunión reciente: disponible de nuevo en {days} días.
cab.past_meetings | Reuniões anteriores | Past meetings | Reuniones anteriores
cab.no_meetings | Nenhuma reunião realizada. | No meetings held. | Ninguna reunión realizada.
cab.meet.no_choice | Nenhuma decisão. | No decision. | Ninguna decisión.
cab.meet.chose | Seguiu a posição de {area}. | Followed {area}'s position. | Siguió la posición de {area}.
cab.meet.follow | Seguir a proposta de {area} | Follow {area}'s proposal | Seguir la propuesta de {area}
cab.meet.no_decision | Encerrar sem decisão | Close without a decision | Cerrar sin decisión
cab.meet.note | A opção escolhida vira uma proposta pendente: ainda precisa ser aprovada e seguir o trâmite normal. Quem teve a posição seguida ganha confiança; quem pedia outra coisa fica um pouco menos satisfeito. | The chosen option becomes a pending proposal: it still has to be approved and go through the normal process. The minister whose position was followed gains trust; those who asked for something else become slightly less satisfied. | La opción elegida se convierte en una propuesta pendiente: aún debe aprobarse y seguir el trámite normal. Quien vio su posición seguida gana confianza; quienes pedían otra cosa quedan algo menos satisfechos.
cab.meet.individual_intro | Uma conversa individual por ministro a cada 60 dias. | One individual conversation per minister every 60 days. | Una conversación individual por ministro cada 60 días.
cab.meet.opt.confidence | Expressar confiança | Express confidence | Expresar confianza
cab.meet.opt.demand_results | Cobrar resultados | Demand results | Exigir resultados
cab.meet.opt.review_goals | Rever metas atrasadas | Review late goals | Revisar metas atrasadas
cab.meet.opt_desc.confidence | Mais confiança e satisfação do ministro. | More trust and satisfaction for the minister. | Más confianza y satisfacción del ministro.
cab.meet.opt_desc.demand_results | Mais alinhamento com o governo, menos satisfação. | Closer alignment with the government, less satisfaction. | Más alineación con el gobierno, menos satisfacción.
cab.meet.opt_desc.review_goals | Marca as metas em risco do ministro para revisão. | Flags the minister's goals at risk for revision. | Marca las metas en riesgo del ministro para revisión.
cab.briefing | Situação | Briefing | Situación
cab.positions | Posições dos ministros | Ministers' positions | Posiciones de los ministros
cab.decision | Sua decisão | Your decision | Su decisión
cab.conflict | Diverge da Fazenda | Disagrees with Finance | Discrepa de Hacienda
cab.stance.restrain | Recomenda limitar gastos e preservar as contas públicas. | Recommends limiting spending and protecting public finances. | Recomienda limitar el gasto y preservar las cuentas públicas.
cab.stance.stimulus | Recomenda ampliar investimentos para recuperar o crescimento. | Recommends more investment to restore growth. | Recomienda ampliar las inversiones para recuperar el crecimiento.
cab.stance.steady | Considera a área estável e não pede novas medidas agora. | Considers the area stable and asks for no new measures now. | Considera el área estable y no pide nuevas medidas ahora.
cab.stance.expand | Pede mais recursos ou investimento para a área. | Asks for more resources or investment for the area. | Pide más recursos o inversión para el área.
cab.stance.act | Recomenda uma ação do governo na área. | Recommends a government action in the area. | Recomienda una acción del gobierno en el área.
cab.stance_on | Problema: {problem}. | Problem: {problem}. | Problema: {problem}.
cab.emerg.energy | Emergência energética | Energy emergency | Emergencia energética
cab.emerg.debt | Crise da dívida | Debt crisis | Crisis de deuda
cab.emerg.inflation | Inflação descontrolada | Runaway inflation | Inflación descontrolada
cab.emerg.recession | Recessão | Recession | Recesión
cab.emerg.epidemic | Epidemia | Epidemic | Epidemia
cab.goals_intro | Metas definidas para os ministros. O responsável é avaliado pelo progresso, e metas em risco podem gerar pedidos de recursos ou de revisão. | Goals set for ministers. The person in charge is judged by progress, and goals at risk can lead to requests for resources or revision. | Metas definidas para los ministros. El responsable es evaluado por el progreso, y las metas en riesgo pueden generar pedidos de recursos o revisión.
cab.no_goals | Nenhuma meta ministerial. | No ministerial goals. | Ninguna meta ministerial.
cab.no_goals_minister | Este ministro não tem metas. | This minister has no goals. | Este ministro no tiene metas.
cab.new_goal | Nova meta | New goal | Nueva meta
cab.choose_minister | Para qual ministro? | For which minister? | ¿Para qué ministro?
cab.eval_intro | A cada trimestre, cada ministro é avaliado por metas, resultados por unidade de recurso, qualidade dos serviços, eficiência, capacidade de resposta e respeito às restrições. | Every quarter each minister is evaluated on goals, results per unit of resource, quality of services, efficiency, responsiveness and respect for limits. | Cada trimestre, cada ministro es evaluado por metas, resultados por unidad de recurso, calidad de los servicios, eficiencia, capacidad de respuesta y respeto a las restricciones.
cab.no_evals | A primeira avaliação sai no fim do trimestre. | The first evaluation comes at the end of the quarter. | La primera evaluación sale al final del trimestre.
cab.score | Nota | Score | Nota
cab.change | Variação | Change | Variación
cab.eval_method | Gastar todo o orçamento não aumenta a nota: o resultado é dividido pelos recursos usados. Avaliação interna do jogo. | Spending the whole budget does not raise the score: results are divided by the resources used. In-game evaluation. | Gastar todo el presupuesto no aumenta la nota: el resultado se divide por los recursos usados. Evaluación interna del juego.
cab.part.goals | Metas | Goals | Metas
cab.part.results | Resultados por recurso | Results per resource | Resultados por recurso
cab.part.quality | Qualidade dos serviços | Quality of services | Calidad de los servicios
cab.part.efficiency | Eficiência administrativa | Administrative efficiency | Eficiencia administrativa
cab.part.response | Capacidade de resposta | Responsiveness | Capacidad de respuesta
cab.part.constraints | Respeito às restrições | Respect for limits | Respeto a las restricciones
cab.no_appointments | Nenhuma nomeação registrada desde o início do registro. | No appointments recorded since recording began. | Ningún nombramiento registrado desde el inicio del registro.
cab.appointed | {name} assumiu {area} (antes: {previous}). | {name} took over {area} (before: {previous}). | {name} asumió {area} (antes: {previous}).
cab.reason.player | Nomeação do presidente | Appointed by the president | Nombramiento del presidente
cab.reason.ai | Nomeação do governo | Government appointment | Nombramiento del gobierno
cab.reason.interim | Interino após renúncia | Interim after a resignation | Interino tras una renuncia
cab.no_minister | Ministério sem titular. | Ministry without a minister. | Ministerio sin titular.
cab.months_in_office | {n} meses no cargo | {n} months in office | {n} meses en el cargo
cab.profile | Perfil | Profile | Perfil
cab.attr.competence | Competência técnica | Technical competence | Competencia técnica
cab.attr.experience | Experiência administrativa | Administrative experience | Experiencia administrativa
cab.attr.execution | Capacidade de execução | Execution capacity | Capacidad de ejecución
cab.attr.planning | Capacidade de planejamento | Planning capacity | Capacidad de planificación
cab.attr.negotiation | Negociação | Negotiation | Negociación
cab.attr.integrity | Integridade | Integrity | Integridad
cab.attr.support | Apoio político | Political support | Apoyo político
cab.attr.loyalty | Alinhamento com o governo | Alignment with the government | Alineación con el gobierno
cab.attr.popularity | Popularidade | Popularity | Popularidad
cab.attr.trust | Confiança presidencial | Presidential trust | Confianza presidencial
cab.attr.satisfaction | Satisfação no cargo | Job satisfaction | Satisfacción en el cargo
cab.attr.risk_tolerance | Tolerância ao risco | Risk tolerance | Tolerancia al riesgo
cab.priorities | Prioridades: {list} | Priorities: {list} | Prioridades: {list}
cab.pri.growth | crescimento | growth | crecimiento
cab.pri.fiscal_stability | estabilidade fiscal | fiscal stability | estabilidad fiscal
cab.pri.low_inflation | inflação baixa | low inflation | inflación baja
cab.pri.energy_security | segurança energética | energy security | seguridad energética
cab.pri.industrial_development | desenvolvimento industrial | industrial development | desarrollo industrial
cab.pri.poverty_reduction | redução da pobreza | poverty reduction | reducción de la pobreza
cab.pri.national_security | segurança nacional | national security | seguridad nacional
cab.competences | Competências: {list} | Competences: {list} | Competencias: {list}
cab.skill.fiscal_policy | política fiscal | fiscal policy | política fiscal
cab.skill.revenue | arrecadação | revenue | recaudación
cab.skill.debt | dívida | debt | deuda
cab.skill.budget | orçamento | budget | presupuesto
cab.skill.growth | crescimento econômico | economic growth | crecimiento económico
cab.skill.hospital_coverage | cobertura hospitalar | hospital coverage | cobertura hospitalaria
cab.skill.queues | filas | waiting lists | listas de espera
cab.skill.medicines | medicamentos | medicines | medicamentos
cab.skill.care | atendimento | care | atención
cab.skill.prevention | prevenção | prevention | prevención
cab.skill.schooling | escolaridade | schooling | escolaridad
cab.skill.dropout | evasão | dropout | deserción
cab.skill.training | qualificação | training | capacitación
cab.skill.school_infrastructure | infraestrutura educacional | school infrastructure | infraestructura educativa
cab.skill.works | obras | works | obras
cab.skill.logistics | logística | logistics | logística
cab.skill.maintenance | manutenção | maintenance | mantenimiento
cab.skill.execution | capacidade de execução | execution capacity | capacidad de ejecución
cab.skill.production | produção | production | producción
cab.skill.private_investment | investimentos privados | private investment | inversión privada
cab.skill.competitiveness | competitividade | competitiveness | competitividad
cab.skill.supply_chains | cadeias produtivas | supply chains | cadenas productivas
cab.skill.trade | comércio internacional | international trade | comercio internacional
cab.skill.treaties | tratados | treaties | tratados
cab.skill.relations | relações diplomáticas | diplomatic relations | relaciones diplomáticas
cab.skill.generation | geração | generation | generación
cab.skill.grid | rede elétrica | power grid | red eléctrica
cab.skill.energy_security | segurança energética | energy security | seguridad energética
cab.skill.poverty | pobreza | poverty | pobreza
cab.skill.transfers | transferências | transfers | transferencias
cab.skill.housing | habitação | housing | vivienda
cab.skill.research | pesquisa | research | investigación
cab.skill.innovation | inovação | innovation | innovación
cab.skill.universities | universidades | universities | universidades
cab.skill.emissions | emissões | emissions | emisiones
cab.skill.forests | florestas | forests | bosques
cab.skill.water | água | water | agua
cab.skill.crime | criminalidade | crime | criminalidad
cab.skill.courts | justiça | courts | justicia
cab.skill.police | polícia | police | policía
cab.skill.readiness | prontidão | readiness | preparación
cab.skill.equipment | equipamentos | equipment | equipos
cab.skill.borders | fronteiras | borders | fronteras
cab.efficiency | Eficiência ministerial | Ministerial efficiency | Eficiencia ministerial
cab.efficiency_value | Eficiência {value} (multiplicador da área: {mult}) | Efficiency {value} (area multiplier: {mult}) | Eficiencia {value} (multiplicador del área: {mult})
cab.factor | Fator | Factor | Factor
cab.value | Valor | Value | Valor
cab.factor.competence | Competência | Competence | Competencia
cab.factor.experience | Experiência | Experience | Experiencia
cab.factor.resources | Recursos | Resources | Recursos
cab.factor.stability | Estabilidade | Stability | Estabilidad
cab.factor.coordination | Coordenação | Coordination | Coordinación
cab.efficiency_note | Eficiência = competência × experiência × recursos × estabilidade × coordenação, com fatores normalizados e limitados (máximo 100%). Afeta execução, prazos, qualidade e planejamento da área. Desperdício estimado: {waste}/ano. | Efficiency = competence × experience × resources × stability × coordination, with normalised, bounded factors (100% at most). It affects the area's execution, deadlines, quality and planning. Estimated waste: {waste}/year. | Eficiencia = competencia × experiencia × recursos × estabilidad × coordinación, con factores normalizados y acotados (máximo 100%). Afecta la ejecución, los plazos, la calidad y la planificación del área. Desperdicio estimado: {waste}/año.
cab.indicators | Indicadores da área | Area indicators | Indicadores del área
cab.goals | Metas | Goals | Metas
cab.proposals | Propostas | Proposals | Propuestas
cab.history | Notas anteriores: {list} | Previous scores: {list} | Notas anteriores: {list}
cab.actions | Ações | Actions | Acciones
cab.call_meeting | Convocar reunião | Call a meeting | Convocar reunión
cab.adjust_goals | Ajustar metas | Adjust goals | Ajustar metas
cab.replace | Substituir ministro | Replace minister | Sustituir ministro
cab.replace_note | Candidatos fictícios. Trocar um ministro popular custa um pouco de aprovação e estabilidade. | Fictional candidates. Replacing a popular minister costs some approval and stability. | Candidatos ficticios. Cambiar a un ministro popular cuesta algo de aprobación y estabilidad.
cab.replace_confirm | Nomear {name}? | Appoint {name}? | ¿Nombrar a {name}?
cab.done | Feito. | Done. | Hecho.
cab.err_state | Esta ação não está disponível agora. | This action is not available now. | Esta acción no está disponible ahora.
cab.err_revisions | Esta proposta já foi revisada o máximo de vezes. | This proposal has already been revised the maximum number of times. | Esta propuesta ya fue revisada el máximo de veces.
cab.err_fixed | O orçamento desta proposta não pode ser ajustado. | This proposal's budget cannot be adjusted. | El presupuesto de esta propuesta no se puede ajustar.
cab.no_proposal | Proposta não encontrada. | Proposal not found. | Propuesta no encontrada.
cab.from_meeting | Da reunião | From a meeting | De la reunión
cab.by | {name} — {area} | {name} — {area} | {name} — {area}
cab.open_minister | Abrir perfil do ministro | Open the minister's profile | Abrir el perfil del ministro
cab.problem | Problema identificado | Problem found | Problema identificado
cab.objective | Objetivo | Objective | Objetivo
cab.measures | Medidas sugeridas | Suggested measures | Medidas sugeridas
cab.measure.advice | Ação diplomática: abrir {screen} para negociar acordos. O ministro não assina tratados sozinho. | Diplomatic action: open {screen} to negotiate agreements. The minister does not sign treaties alone. | Acción diplomática: abrir {screen} para negociar acuerdos. El ministro no firma tratados solo.
cab.cost | Custo fiscal | Fiscal cost | Costo fiscal
cab.saving_year | economia por ano | saving per year | ahorro al año
cab.time | Prazo | Time | Plazo
cab.time_note | até os efeitos aparecerem | until effects show | hasta que aparezcan los efectos
cab.uncertainty | Incerteza da estimativa | Estimate uncertainty | Incertidumbre de la estimación
cab.uncertainty_note | depende do planejamento do ministro | depends on the minister's planning | depende de la planificación del ministro
cab.route.congress | Precisa de aprovação do Congresso. | Needs approval by Congress. | Necesita aprobación del Congreso.
cab.route.decree | Pode ser editada por decreto neste regime. | Can be issued by decree under this regime. | Puede emitirse por decreto en este régimen.
cab.route.project | Vira proposta de megaprojeto: ainda precisa de estudo e aprovação. | Becomes a megaproject proposal: it still needs a study and approval. | Se convierte en propuesta de megaproyecto: aún necesita estudio y aprobación.
cab.route.screen | Ação a ser feita por você na tela correspondente. | An action you take on the matching screen. | Una acción que usted hace en la pantalla correspondiente.
cab.impacts | Impactos esperados | Expected impacts | Impactos esperados
cab.impacts_note | Direção esperada segundo o ministro. Use Solicitar simulação para medir com o WORLD FORECAST. | Expected direction according to the minister. Use Request simulation to measure it with WORLD FORECAST. | Dirección esperada según el ministro. Use Solicitar simulación para medirlo con WORLD FORECAST.
cab.in_revision | O ministro devolverá uma versão revisada em {date}. | The minister will return a revised version on {date}. | El ministro devolverá una versión revisada el {date}.
cab.postponed_until | Adiada até {date}. | Postponed until {date}. | Aplazada hasta el {date}.
cab.adjust_budget | Ajustar orçamento | Adjust budget | Ajustar presupuesto
cab.approve | Aprovar | Approve | Aprobar
cab.simulate | Solicitar simulação | Request simulation | Solicitar simulación
cab.revise | Solicitar revisão | Request revision | Solicitar revisión
cab.postpone | Adiar decisão | Postpone decision | Aplazar decisión
cab.reject | Recusar | Reject | Rechazar
cab.reject_confirm | O ministro ficará menos satisfeito e só voltará ao tema daqui a alguns meses. | The minister will be less satisfied and will only raise the subject again in a few months. | El ministro quedará menos satisfecho y solo volverá al tema dentro de algunos meses.
cab.approve_confirm.congress | A medida será enviada ao Congresso como projeto de lei. | The measure will be sent to Congress as a bill. | La medida se enviará al Congreso como proyecto de ley.
cab.approve_confirm.decree | A medida será publicada por decreto, como permite este regime. | The measure will be issued by decree, as this regime allows. | La medida se publicará por decreto, como permite este régimen.
cab.approve_confirm.project | O megaprojeto será proposto. Estudo e aprovação continuam necessários. | The megaproject will be proposed. A study and approval are still needed. | El megaproyecto será propuesto. Siguen siendo necesarios el estudio y la aprobación.
cab.approve_confirm.screen | Você será levado à tela onde a ação é feita. | You will be taken to the screen where the action is taken. | Será llevado a la pantalla donde se realiza la acción.
cab.bill_title | {problem} — proposta de {area} | {problem} — proposal from {area} | {problem} — propuesta de {area}
cab.risk.services | Cortes podem piorar serviços públicos. | Cuts may worsen public services. | Los recortes pueden empeorar los servicios públicos.
cab.risk.growth | Pode reduzir o crescimento no curto prazo. | May reduce growth in the short term. | Puede reducir el crecimiento a corto plazo.
cab.risk.rigidity | Um teto de gastos reduz a margem para emergências. | A spending cap reduces room for emergencies. | Un techo de gasto reduce el margen para emergencias.
cab.risk.overrun | Risco de sobrecusto. | Risk of cost overrun. | Riesgo de sobrecosto.
cab.risk.delay | Risco de atraso nas obras. | Risk of construction delays. | Riesgo de retrasos en las obras.
cab.risk.competition | Concorrência internacional pode reduzir o retorno. | International competition may reduce returns. | La competencia internacional puede reducir el retorno.
cab.risk.prices | Preços de energia e insumos podem mudar. | Energy and input prices may change. | Los precios de la energía y los insumos pueden cambiar.
cab.risk.cost | Aumenta o gasto público. | Raises public spending. | Aumenta el gasto público.
cab.risk.slow | Resultados demoram a aparecer. | Results take time to show. | Los resultados tardan en aparecer.
cab.risk.inflation | Pode pressionar a inflação. | May push up inflation. | Puede presionar la inflación.
cab.risk.retaliation | Negociações podem falhar ou gerar retaliação. | Negotiations may fail or lead to retaliation. | Las negociaciones pueden fracasar o provocar represalias.
cab.risk.debt | Aumenta o déficit e a dívida. | Raises the deficit and debt. | Aumenta el déficit y la deuda.
cab.ev.transport | Índice de transporte | Transport index | Índice de transporte
cab.ev.ports | Índice de portos e comércio | Ports and trade index | Índice de puertos y comercio
cab.ev.industry_vs_start | Produção industrial ante o início | Industrial output vs the start | Producción industrial frente al inicio
cab.ev.shortage | Falta de energia | Power shortage | Falta de energía
cab.ev.dependency | Dependência energética | Energy dependency | Dependencia energética
cab.ev.queue | Índice de filas na saúde | Health waiting-list index | Índice de listas de espera en salud
cab.ev.coverage | Cobertura de saúde | Health coverage | Cobertura de salud
cab.ev.dropout | Evasão escolar | School dropout | Deserción escolar
cab.ev.edu_quality | Qualidade da educação | Education quality | Calidad de la educación
cab.ev.eligible | Pessoas elegíveis | Eligible people | Personas elegibles
cab.ev.rnd | Investimento em P&D | R&D spending | Inversión en I+D
cab.ev.emissions_vs_start | Emissões ante o início | Emissions vs the start | Emisiones frente al inicio
cab.ev.crime_vs_start | Criminalidade ante o início | Crime vs the start | Criminalidad frente al inicio
cab.ev.power_vs_start | Poder militar ante o início | Military power vs the start | Poder militar frente al inicio
cab.ev.market_access | Acesso a mercados | Market access | Acceso a mercados
cab.ev.epidemic | Epidemia | Epidemic | Epidemia
cab.prob.deficit | Déficit primário elevado | High primary deficit | Déficit primario elevado
cab.prob.debt_high | Dívida pública alta | High public debt | Deuda pública alta
cab.prob.infra_gap | Gargalos de logística | Logistics bottlenecks | Cuellos de botella logísticos
cab.prob.industry_weak | Produção industrial em queda | Falling industrial output | Producción industrial en caída
cab.prob.energy_gap | Insegurança energética | Energy insecurity | Inseguridad energética
cab.prob.health_queue | Filas e cobertura na saúde | Health waiting lists and coverage | Listas de espera y cobertura en salud
cab.prob.education_weak | Evasão e qualidade da educação | Dropout and education quality | Deserción y calidad de la educación
cab.prob.poverty | Pobreza elevada | High poverty | Pobreza elevada
cab.prob.research_low | Pouco investimento em pesquisa | Low research spending | Poca inversión en investigación
cab.prob.emissions_up | Emissões em alta | Rising emissions | Emisiones en alza
cab.prob.crime_up | Criminalidade em alta | Rising crime | Criminalidad en alza
cab.prob.readiness_low | Prontidão militar em queda | Falling military readiness | Preparación militar en caída
cab.prob.trade_access | Acesso a mercados externos | Access to foreign markets | Acceso a mercados externos
cab.prob.stimulus | Crescimento fraco | Weak growth | Crecimiento débil
cab.probdesc.deficit | As despesas primárias superam as receitas além do que os mercados aceitam com tranquilidade. | Primary spending exceeds revenue beyond what markets comfortably accept. | El gasto primario supera los ingresos más allá de lo que los mercados aceptan con tranquilidad.
cab.probdesc.debt_high | A dívida se aproxima do nível que pressiona os juros do país. | Debt is nearing the level that pushes up the country's interest rates. | La deuda se acerca al nivel que presiona los tipos de interés del país.
cab.probdesc.infra_gap | A capacidade de transporte ou de portos está abaixo do necessário. | Transport or port capacity is below what is needed. | La capacidad de transporte o de puertos está por debajo de lo necesario.
cab.probdesc.industry_weak | A indústria produz menos do que no início do período. | Industry produces less than at the start of the period. | La industria produce menos que al inicio del período.
cab.probdesc.energy_gap | Falta energia ou o país depende muito de importações de energia. | Power is short or the country depends heavily on energy imports. | Falta energía o el país depende mucho de importaciones de energía.
cab.probdesc.health_queue | A demanda por atendimento supera a capacidade da rede de saúde. | Demand for care exceeds the health network's capacity. | La demanda de atención supera la capacidad de la red de salud.
cab.probdesc.education_weak | Muitos alunos abandonam a escola ou a qualidade do ensino caiu. | Many pupils drop out or teaching quality has fallen. | Muchos alumnos abandonan la escuela o la calidad de la enseñanza bajó.
cab.probdesc.poverty | Uma parcela grande da população vive abaixo da linha de pobreza. | A large share of the population lives below the poverty line. | Una parte grande de la población vive bajo la línea de pobreza.
cab.probdesc.research_low | O investimento em pesquisa e desenvolvimento é baixo para o nível do país. | Research and development spending is low for the country's level. | La inversión en investigación y desarrollo es baja para el nivel del país.
cab.probdesc.emissions_up | As emissões cresceram em relação ao início do período. | Emissions have grown since the start of the period. | Las emisiones crecieron respecto al inicio del período.
cab.probdesc.crime_up | A criminalidade subiu em relação ao início do período. | Crime has risen since the start of the period. | La criminalidad subió respecto al inicio del período.
cab.probdesc.readiness_low | O poder militar caiu em relação ao início do período. | Military power has fallen since the start of the period. | El poder militar cayó respecto al inicio del período.
cab.probdesc.trade_access | Barreiras comerciais limitam as exportações do país. | Trade barriers limit the country's exports. | Las barreras comerciales limitan las exportaciones del país.
cab.obj.deficit | Reduzir o déficit primário com cortes em administração e subsídios. | Reduce the primary deficit with cuts to administration and subsidies. | Reducir el déficit primario con recortes en administración y subsidios.
cab.obj.debt_high | Estabilizar a dívida com um teto para as despesas primárias. | Stabilise debt with a cap on primary spending. | Estabilizar la deuda con un techo para el gasto primario.
cab.obj.infra_gap | Ampliar a capacidade logística do país. | Expand the country's logistics capacity. | Ampliar la capacidad logística del país.
cab.obj.industry_weak | Recuperar a produção e atrair investimento industrial. | Restore output and attract industrial investment. | Recuperar la producción y atraer inversión industrial.
cab.obj.energy_gap | Aumentar a oferta de energia e reduzir a dependência externa. | Increase energy supply and reduce foreign dependency. | Aumentar la oferta de energía y reducir la dependencia externa.
cab.obj.health_queue | Reduzir filas e ampliar a cobertura de saúde. | Shorten waiting lists and widen health coverage. | Reducir listas de espera y ampliar la cobertura de salud.
cab.obj.education_weak | Reduzir a evasão e melhorar a qualidade do ensino. | Reduce dropout and improve teaching quality. | Reducir la deserción y mejorar la calidad de la enseñanza.
cab.obj.poverty | Reduzir a pobreza com uma transferência de renda focalizada. | Reduce poverty with a targeted cash transfer. | Reducir la pobreza con una transferencia de ingresos focalizada.
cab.obj.research_low | Elevar o investimento em ciência e tecnologia. | Raise science and technology spending. | Elevar la inversión en ciencia y tecnología.
cab.obj.emissions_up | Conter o aumento das emissões. | Curb the rise in emissions. | Contener el aumento de las emisiones.
cab.obj.crime_up | Reduzir a criminalidade. | Reduce crime. | Reducir la criminalidad.
cab.obj.readiness_low | Recuperar a prontidão das forças armadas. | Restore the armed forces' readiness. | Recuperar la preparación de las fuerzas armadas.
cab.obj.trade_access | Abrir mercados para as exportações. | Open markets for exports. | Abrir mercados para las exportaciones.
cab.obj.stimulus | Recuperar o crescimento com investimento público. | Restore growth with public investment. | Recuperar el crecimiento con inversión pública.
cab.cause.budget_cuts | cortes no orçamento da pasta | budget cuts to the ministry | recortes en el presupuesto de la cartera
cab.cause.proposals_rejected | propostas recusadas | rejected proposals | propuestas rechazadas
cab.cause.goals_failing | metas fracassando | goals failing | metas fracasando
cab.cause.low_satisfaction | insatisfação prolongada | prolonged dissatisfaction | insatisfacción prolongada
cab.cause.scandal | escândalo | scandal | escándalo
cab.cause.low_support | apoio político baixo | low political support | apoyo político bajo
cab.cause.budget_below_reference | orçamento abaixo do da nomeação | budget below the level at appointment | presupuesto por debajo del de su nombramiento
cab.cause.goal_late | meta atrasada | late goal | meta atrasada
cab.cause.quarter | fim do trimestre | end of quarter | fin del trimestre
cab.cause.proposal_rejected | proposta recusada | rejected proposal | propuesta rechazada
cab.event.support_lost | {area}: o ministro perdeu apoio político. | {area}: the minister lost political support. | {area}: el ministro perdió apoyo político.
cab.event.resigned | {area}: {name} renunciou ({cause}). Um interino assumiu. | {area}: {name} resigned ({cause}). An interim minister took over. | {area}: {name} renunció ({cause}). Asumió un interino.
cab.event.request_resources | {area}: o ministro pede mais recursos ({cause}). | {area}: the minister asks for more resources ({cause}). | {area}: el ministro pide más recursos ({cause}).
cab.event.request_revision | {area}: o ministro pede revisão de uma meta atrasada. | {area}: the minister asks to revise a late goal. | {area}: el ministro pide revisar una meta atrasada.
cab.event.evaluation | Avaliação trimestral dos ministros concluída. | Quarterly evaluation of ministers completed. | Evaluación trimestral de los ministros concluida.
cab.event.disagreed | {area}: o ministro discordou da decisão ({cause}). | {area}: the minister disagreed with the decision ({cause}). | {area}: el ministro discrepó de la decisión ({cause}).
cab.event.proposal_created | {area}: nova proposta apresentada. | {area}: new proposal presented. | {area}: nueva propuesta presentada.
cab.event.proposal_revised | {area}: proposta revisada devolvida. | {area}: revised proposal returned. | {area}: propuesta revisada devuelta.
cab.event.goal_achieved | Meta cumprida. | Goal achieved. | Meta cumplida.
cab.event.goal_partial | Meta parcialmente cumprida. | Goal partly achieved. | Meta cumplida parcialmente.
cab.event.goal_failed | Meta não cumprida. | Goal not achieved. | Meta no cumplida.
cab.event.goal_at_risk | Meta em risco. | Goal at risk. | Meta en riesgo.
news.cab_support_lost | Ministro de {area} perde apoio político. | {area} minister loses political support. | Ministro de {area} pierde apoyo político.
news.cab_resigned | {name} renuncia ao ministério de {area}. | {name} resigns as {area} minister. | {name} renuncia al ministerio de {area}.
news.cab_request_resources | Ministério de {area} pede mais recursos. | {area} ministry asks for more resources. | Ministerio de {area} pide más recursos.
news.cab_request_revision | Ministério de {area} pede revisão de meta. | {area} ministry asks to revise a goal. | Ministerio de {area} pide revisión de meta.
news.cab_evaluation | Gabinete passa por avaliação trimestral. | Cabinet goes through its quarterly evaluation. | El gabinete pasa por su evaluación trimestral.
news.cab_proposal_created | Ministério de {area} apresenta proposta ao presidente. | {area} ministry presents a proposal to the president. | Ministerio de {area} presenta una propuesta al presidente.
news.cab_proposal_revised | Ministério de {area} devolve proposta revisada. | {area} ministry returns a revised proposal. | Ministerio de {area} devuelve una propuesta revisada.
news.cab_goal_achieved | Governo cumpre meta. | Government meets a goal. | El gobierno cumple una meta.
news.cab_goal_partial | Governo cumpre meta parcialmente. | Government partly meets a goal. | El gobierno cumple parcialmente una meta.
news.cab_goal_failed | Governo não cumpre meta. | Government misses a goal. | El gobierno no cumple una meta.
news.cab_goal_at_risk | Meta do governo entra em risco. | A government goal is at risk. | Una meta del gobierno entra en riesgo.
"""))

# --- Goals (WORLD CABINET 9.6 and WORLD AGENDA 10.4-10.9) ---
S.update(parse(r"""
goal.title | Meta | Goal | Meta
goal.new | Nova meta | New goal | Nueva meta
goal.none | Meta não encontrada. | Goal not found. | Meta no encontrada.
goal.owner_president | Presidência | Presidency | Presidencia
goal.responsible | Responsável: {name} ({area}) | In charge: {name} ({area}) | Responsable: {name} ({area})
goal.responsible_president | Responsável: Presidência | In charge: Presidency | Responsable: Presidencia
goal.card_line | {owner} · agora {now} · meta {target} · {left} meses | {owner} · now {now} · target {target} · {left} months | {owner} · ahora {now} · meta {target} · {left} meses
goal.card_line_maintain | {owner} · limite {bound} · {ok}/{total} meses dentro | {owner} · limit {bound} · {ok}/{total} months within | {owner} · límite {bound} · {ok}/{total} meses dentro
goal.public_promise | Promessa pública | Public promise | Promesa pública
goal.st.not_started | Não iniciada | Not started | No iniciada
goal.st.in_progress | Em andamento | In progress | En curso
goal.st.on_track | No prazo | On track | En plazo
goal.st.at_risk | Em risco | At risk | En riesgo
goal.st.late | Atrasada | Behind | Atrasada
goal.st.achieved | Cumprida | Achieved | Cumplida
goal.st.partial | Parcialmente cumprida | Partly achieved | Cumplida parcialmente
goal.st.failed | Não cumprida | Not achieved | No cumplida
goal.st.revised | Revisada | Revised | Revisada
goal.diff.conservative | Conservadora | Conservative | Conservadora
goal.diff.moderate | Moderada | Moderate | Moderada
goal.diff.ambitious | Ambiciosa | Ambitious | Ambiciosa
goal.diff.extreme | Extremamente ambiciosa | Extremely ambitious | Extremadamente ambiciosa
goal.diffdesc.conservative | Mudança pequena para o prazo. Fácil de cumprir, mas pesa menos na avaliação do plano. | Small change for the time given. Easy to meet, but weighs less in the plan's evaluation. | Cambio pequeño para el plazo. Fácil de cumplir, pero pesa menos en la evaluación del plan.
goal.diffdesc.moderate | Mudança plausível no prazo com políticas consistentes. | A plausible change in the time given with consistent policies. | Cambio plausible en el plazo con políticas consistentes.
goal.diffdesc.ambitious | Exige mais do que a variação histórica típica: precisará de várias medidas e de condições favoráveis. | Requires more than the typical historical change: it will need several measures and favourable conditions. | Exige más que la variación histórica típica: necesitará varias medidas y condiciones favorables.
goal.diffdesc.extreme | Muito acima do que países costumam alcançar nesse prazo. Possível, mas improvável. | Far beyond what countries usually achieve in this time. Possible, but unlikely. | Muy por encima de lo que los países suelen lograr en ese plazo. Posible, pero improbable.
goal.prio.1 | Prioridade baixa | Low priority | Prioridad baja
goal.prio.2 | Prioridade média | Medium priority | Prioridad media
goal.prio.3 | Prioridade alta | High priority | Prioridad alta
goal.kind.change | Meta de mudança | Change goal | Meta de cambio
goal.kind.maintain | Meta de manutenção | Maintenance goal | Meta de mantenimiento
goal.cat.economy | Economia | Economy | Economía
goal.cat.fiscal | Responsabilidade fiscal | Fiscal responsibility | Responsabilidad fiscal
goal.cat.society | Sociedade | Society | Sociedad
goal.cat.industry | Indústria | Industry | Industria
goal.cat.infrastructure | Infraestrutura | Infrastructure | Infraestructura
goal.cat.diplomacy | Diplomacia | Diplomacy | Diplomacia
goal.cat.technology | Tecnologia | Technology | Tecnología
goal.cat.politics | Política e segurança | Politics and security | Política y seguridad
goal.initial | Valor inicial | Start value | Valor inicial
goal.target | Meta | Target | Meta
goal.current | Atual | Current | Actual
goal.risk | Risco de descumprimento | Risk of missing it | Riesgo de incumplimiento
goal.progress | Progresso {value} | Progress {value} | Progreso {value}
goal.exceeded | Meta superada: progresso interno de {value}. | Target exceeded: internal progress {value}. | Meta superada: progreso interno de {value}.
goal.worse | O indicador está pior do que no início. | The indicator is worse than at the start. | El indicador está peor que al inicio.
goal.level_note | Valores em índice: início = 100. | Values as an index: start = 100. | Valores en índice: inicio = 100.
goal.deadline | Prazo: {date} ({left} meses restantes) | Deadline: {date} ({left} months left) | Plazo: {date} ({left} meses restantes)
goal.bound_below | Manter abaixo de | Keep below | Mantener por debajo de
goal.bound_above | Manter acima de | Keep above | Mantener por encima de
goal.compliance | Conformidade | Compliance | Conformidad
goal.months_ok | {ok} de {total} meses dentro do limite | {ok} of {total} months within the limit | {ok} de {total} meses dentro del límite
goal.budget | Orçamento autorizado: {value} do PIB por ano ({usd}) | Authorised budget: {value} of GDP a year ({usd}) | Presupuesto autorizado: {value} del PIB al año ({usd})
goal.budget_title | Orçamento autorizado (% do PIB/ano) | Authorised budget (% of GDP/year) | Presupuesto autorizado (% del PIB/año)
goal.budget_note | O orçamento autorizado é o limite dentro do qual o ministro executa. Mudanças no orçamento ainda passam pela lei orçamentária. | The authorised budget is the limit within which the minister executes. Budget changes still go through the budget law. | El presupuesto autorizado es el límite dentro del cual el ministro ejecuta. Los cambios de presupuesto siguen pasando por la ley presupuestaria.
goal.justification | Justificativa | Justification | Justificación
goal.justification_ph | Justificativa (recomendada) | Justification (recommended) | Justificación (recomendada)
goal.title_ph | Título da meta (opcional) | Goal title (optional) | Título de la meta (opcional)
goal.revisions | Revisões | Revisions | Revisiones
goal.original | Promessa original: {target} até {date} | Original promise: {target} by {date} | Promesa original: {target} hasta {date}
goal.revision_line | {date}: meta {from} → {to}, prazo {deadline}. Motivo: {why} | {date}: target {from} → {to}, deadline {deadline}. Reason: {why} | {date}: meta {from} → {to}, plazo {deadline}. Motivo: {why}
goal.no_reason | sem justificativa | no justification | sin justificación
goal.revise | Revisar meta | Revise goal | Revisar meta
goal.revise_note | A meta original continua registrada. Revisões frequentes ou sem justificativa reduzem a credibilidade, sobretudo em promessas públicas. | The original goal stays on record. Frequent or unjustified revisions reduce credibility, especially for public promises. | La meta original queda registrada. Las revisiones frecuentes o sin justificación reducen la credibilidad, sobre todo en promesas públicas.
goal.revised | Meta revisada. | Goal revised. | Meta revisada.
goal.extra_months | Alterar prazo (meses) | Change deadline (months) | Cambiar plazo (meses)
goal.revision_requested | Revisão solicitada | Revision requested | Revisión solicitada
goal.revision_requested_desc | O responsável pediu para rever esta meta. Revise ou mantenha. | The person in charge asked to review this goal. Revise it or keep it. | El responsable pidió revisar esta meta. Revísela o manténgala.
goal.editor_intro_president | Escolha um indicador, a meta e o prazo. O simulador mostra se a meta é viável antes de você criá-la. | Choose an indicator, the target and the deadline. The simulator shows whether the goal is feasible before you create it. | Elija un indicador, la meta y el plazo. El simulador muestra si la meta es viable antes de crearla.
goal.editor_intro_minister | Meta para o ministério de {area}: o ministro será avaliado por ela. | Goal for the {area} ministry: the minister will be evaluated on it. | Meta para el ministerio de {area}: el ministro será evaluado por ella.
goal.today | Hoje: {value} | Today: {value} | Hoy: {value}
goal.target_change | Meta: variação em relação a hoje | Target: change from today | Meta: variación respecto a hoy
goal.months | Prazo | Deadline | Plazo
goal.maintain_note_below | Conta a parcela de meses em que o indicador fica abaixo do limite. | Counts the share of months in which the indicator stays below the limit. | Cuenta la parte de meses en que el indicador queda por debajo del límite.
goal.maintain_note_above | Conta a parcela de meses em que o indicador fica acima do limite. | Counts the share of months in which the indicator stays above the limit. | Cuenta la parte de meses en que el indicador queda por encima del límite.
goal.promise_check | Marcar como promessa pública | Mark as a public promise | Marcar como promesa pública
goal.promise_note | Promessas afetam credibilidade, aprovação e eleições. O peso depende da importância, do prazo, do progresso, de choques externos e da transparência nas revisões. | Promises affect credibility, approval and elections. The weight depends on importance, deadline, progress, external shocks and transparency in revisions. | Las promesas afectan la credibilidad, la aprobación y las elecciones. El peso depende de la importancia, el plazo, el progreso, los choques externos y la transparencia en las revisiones.
goal.feasibility | Viabilidade | Feasibility | Viabilidad
goal.likely | Prazo provável no ritmo histórico: cerca de {n} meses. | Likely time at the historical pace: about {n} months. | Plazo probable al ritmo histórico: cerca de {n} meses.
goal.resources | Recursos e dependências: {levers}. | Resources and dependencies: {levers}. | Recursos y dependencias: {levers}.
goal.baseline | WORLD FORECAST: sem novas decisões, o indicador iria para {value} em {n} meses. | WORLD FORECAST: with no new decisions, the indicator would reach {value} in {n} months. | WORLD FORECAST: sin nuevas decisiones, el indicador llegaría a {value} en {n} meses.
goal.estimate_forecast | Estimar com o WORLD FORECAST | Estimate with WORLD FORECAST | Estimar con WORLD FORECAST
goal.feas_note | Metas difíceis são permitidas; a classificação é só um alerta. Estimativa interna do jogo. | Difficult goals are allowed; the rating is only a warning. In-game estimate. | Se permiten metas difíciles; la clasificación es solo una alerta. Estimación interna del juego.
goal.warn.wrong_way | A meta está na direção de piora do indicador. | The target points in the direction where the indicator gets worse. | La meta apunta en la dirección en que el indicador empeora.
goal.warn.extreme | Meta muito acima do histórico: alto risco de não cumprimento. | Target far beyond history: high risk of missing it. | Meta muy por encima del histórico: alto riesgo de incumplimiento.
goal.conflict.debt_social | Reduzir a dívida e ampliar serviços sociais ao mesmo tempo pode exigir mais arrecadação ou crescimento. | Cutting debt while expanding social services may require more revenue or growth. | Reducir la deuda y ampliar los servicios sociales a la vez puede exigir más recaudación o crecimiento.
goal.conflict.inflation_growth | Derrubar a inflação rapidamente tende a frear o crescimento no curto prazo. | Bringing inflation down quickly tends to slow growth in the short term. | Bajar la inflación rápidamente tiende a frenar el crecimiento a corto plazo.
goal.conflict.primary_investment | Melhorar o saldo primário e ampliar investimento público competem pelos mesmos recursos. | Improving the primary balance and expanding public investment compete for the same resources. | Mejorar el saldo primario y ampliar la inversión pública compiten por los mismos recursos.
goal.conflict.emissions_industry | Reduzir emissões e ampliar a produção industrial exige mudar a matriz energética. | Cutting emissions while expanding industrial output requires changing the energy mix. | Reducir emisiones y ampliar la producción industrial exige cambiar la matriz energética.
goal.create | Criar meta | Create goal | Crear meta
goal.created | Meta criada. | Goal created. | Meta creada.
goal.err_indicator | Indicador desconhecido. | Unknown indicator. | Indicador desconocido.
goal.err_no_data | Sem dados para este indicador neste país. | No data for this indicator in this country. | Sin datos para este indicador en este país.
goal.err_too_many | Muitas metas abertas. Conclua ou revise algumas antes. | Too many open goals. Close or revise some first. | Demasiadas metas abiertas. Concluya o revise algunas antes.
goal.err_closed | Esta meta já foi encerrada. | This goal is already closed. | Esta meta ya fue cerrada.
goal.lever.economy | política fiscal, orçamento e o Banco Central (autônomo) | fiscal policy, the budget and the (independent) central bank | política fiscal, presupuesto y el Banco Central (autónomo)
goal.lever.health | orçamento da saúde, rede de hospitais e programas | the health budget, hospital network and programmes | presupuesto de salud, red de hospitales y programas
goal.lever.education | orçamento da educação, escolas e universidades | the education budget, schools and universities | presupuesto de educación, escuelas y universidades
goal.lever.infrastructure | investimento em infraestrutura e megaprojetos | infrastructure investment and megaprojects | inversión en infraestructura y megaproyectos
goal.lever.industry | incentivos, investimento estrangeiro e megaprojetos industriais | incentives, foreign investment and industrial megaprojects | incentivos, inversión extranjera y megaproyectos industriales
goal.lever.foreign | acordos comerciais e diplomacia | trade agreements and diplomacy | acuerdos comerciales y diplomacia
goal.lever.energy | usinas, transmissão e o programa de independência energética | power plants, transmission and the energy independence programme | centrales, transmisión y el programa de independencia energética
goal.lever.social | programas sociais e habitação | social programmes and housing | programas sociales y vivienda
goal.lever.science | orçamento de ciência, centros de pesquisa e universidades | the science budget, research centres and universities | presupuesto de ciencia, centros de investigación y universidades
goal.lever.environment | políticas ambientais e matriz energética | environmental policies and the energy mix | políticas ambientales y matriz energética
goal.lever.justice | orçamento de segurança e ações de segurança pública | the security budget and public security actions | presupuesto de seguridad y acciones de seguridad pública
goal.lever.defense | orçamento de defesa e modernização | the defence budget and modernisation | presupuesto de defensa y modernización
goal.lever.politics | resultados gerais do governo | the government's overall results | resultados generales del gobierno
indic.growth | Crescimento do PIB | GDP growth | Crecimiento del PIB
indic.inflation | Inflação | Inflation | Inflación
indic.unemployment | Desemprego | Unemployment | Desempleo
indic.private_investment | Investimento (% do PIB) | Investment (% of GDP) | Inversión (% del PIB)
indic.productivity | Produtividade do trabalho | Labour productivity | Productividad del trabajo
indic.debt | Dívida pública / PIB | Public debt / GDP | Deuda pública / PIB
indic.primary | Resultado primário / PIB | Primary balance / GDP | Resultado primario / PIB
indic.nominal | Resultado nominal / PIB | Nominal balance / GDP | Resultado nominal / PIB
indic.spending_efficiency | Eficiência do gasto | Spending efficiency | Eficiencia del gasto
indic.poverty | Pobreza | Poverty | Pobreza
indic.inequality | Desigualdade (Gini) | Inequality (Gini) | Desigualdad (Gini)
indic.education_quality | Qualidade da educação | Education quality | Calidad de la educación
indic.dropout | Evasão escolar | School dropout | Deserción escolar
indic.health_coverage | Cobertura de saúde | Health coverage | Cobertura de salud
indic.health_queue | Filas na saúde | Health waiting lists | Listas de espera en salud
indic.housing | Qualidade da habitação | Housing quality | Calidad de la vivienda
indic.industry_output | Produção industrial | Industrial output | Producción industrial
indic.industry_capacity | Capacidade produtiva | Productive capacity | Capacidad productiva
indic.exports | Exportações (volume) | Exports (volume) | Exportaciones (volumen)
indic.fdi | Investimentos estrangeiros aceitos | Foreign investments accepted | Inversiones extranjeras aceptadas
indic.transport | Ferrovias e transporte | Railways and transport | Ferrocarriles y transporte
indic.energy_capacity | Capacidade de energia | Energy capacity | Capacidad de energía
indic.hospitals | Hospitais | Hospitals | Hospitales
indic.ports | Portos e comércio | Ports and trade | Puertos y comercio
indic.sanitation | Saneamento | Sanitation | Saneamiento
indic.energy_dependency | Dependência energética | Energy dependency | Dependencia energética
indic.treaties | Acordos e tratados | Agreements and treaties | Acuerdos y tratados
indic.market_access | Acesso a mercados | Market access | Acceso a mercados
indic.organizations | Organizações internacionais | International organisations | Organizaciones internacionales
indic.research | Pesquisa (P&D / PIB) | Research (R&D / GDP) | Investigación (I+D / PIB)
indic.tech_level | Nível tecnológico | Technology level | Nivel tecnológico
indic.science_capacity | Instituições científicas | Scientific institutions | Instituciones científicas
indic.approval | Aprovação | Approval | Aprobación
indic.crime | Criminalidade | Crime | Criminalidad
indic.emissions | Emissões | Emissions | Emisiones
indic.military_power | Poder militar | Military power | Poder militar
indic.interest | Juros | Interest rates | Tipos de interés
"""))

S.update(parse(r"""
cab.prio_s.1 | Baixa | Low | Baja
cab.prio_s.2 | Média | Medium | Media
cab.prio_s.3 | Alta | High | Alta
"""))

# --- WORLD AGENDA (section 10) ---------------------------------------------------------------
S.update(parse(r"""
nav.agenda | Plano de governo | Government plan | Plan de gobierno
navdesc.agenda | Metas do mandato, promessas e avaliação | Term goals, promises and evaluation | Metas del mandato, promesas y evaluación
nav.agenda_new | Criar plano de governo | Create government plan | Crear plan de gobierno
nav.agenda_plan | Plano de governo | Government plan | Plan de gobierno
navdesc.agenda_plan | Metas do plano atual e avisos de incompatibilidade | Goals of the current plan and incompatibility warnings | Metas del plan actual y avisos de incompatibilidad
nav.agenda_promises | Promessas eleitorais | Electoral promises | Promesas electorales
navdesc.agenda_promises | Compromissos públicos e credibilidade | Public commitments and credibility | Compromisos públicos y credibilidad
nav.agenda_economic | Metas econômicas | Economic goals | Metas económicas
navdesc.agenda_economic | Economia, contas públicas, indústria, infraestrutura, tecnologia e diplomacia | Economy, public finances, industry, infrastructure, technology and diplomacy | Economía, cuentas públicas, industria, infraestructura, tecnología y diplomacia
nav.agenda_social | Metas sociais | Social goals | Metas sociales
navdesc.agenda_social | Pobreza, saúde, educação, desigualdade, segurança | Poverty, health, education, inequality, security | Pobreza, salud, educación, desigualdad, seguridad
nav.agenda_ministerial | Metas ministeriais | Ministerial goals | Metas ministeriales
navdesc.agenda_ministerial | Metas atribuídas a cada ministro | Goals assigned to each minister | Metas asignadas a cada ministro
nav.agenda_history | Histórico | History | Historial
navdesc.agenda_history | Metas encerradas, planos e revisões | Closed goals, plans and revisions | Metas cerradas, planes y revisiones
nav.agenda_evaluation | Avaliação do mandato | Term evaluation | Evaluación del mandato
navdesc.agenda_evaluation | Desempenho ponderado do plano e mandatos anteriores | Weighted plan performance and previous terms | Desempeño ponderado del plan y mandatos anteriores
agenda.intro | Defina o que o governo pretende entregar neste mandato. O plano é opcional; metas difíceis são permitidas, com aviso. | Set what the government intends to deliver this term. The plan is optional; hard goals are allowed, with a warning. | Defina lo que el gobierno pretende entregar en este mandato. El plan es opcional; se permiten metas difíciles, con aviso.
agenda.new_term_title | Novo mandato: deseja criar um plano de governo? | New term: create a government plan? | Nuevo mandato: ¿crear un plan de gobierno?
agenda.new_term_text | Escolha um modelo e ajuste as metas, ou pule esta etapa. Você pode criar metas a qualquer momento. | Pick a template and adjust the goals, or skip this step. You can create goals at any time. | Elija un modelo y ajuste las metas, u omita este paso. Puede crear metas en cualquier momento.
agenda.create_plan | Criar plano | Create plan | Crear plan
agenda.skip | Pular | Skip | Omitir
agenda.plan_score | Desempenho do plano | Plan performance | Desempeño del plan
agenda.credibility | Credibilidade | Credibility | Credibilidad
agenda.plan_goals | Metas do plano | Plan goals | Metas del plan
agenda.achieved_of | cumpridas / total | met / total | cumplidas / total
agenda.at_risk | Metas em risco | Goals at risk | Metas en riesgo
agenda.risk_title | {n} meta(s) em risco ou atrasada(s) | {n} goal(s) at risk or behind | {n} meta(s) en riesgo o atrasada(s)
agenda.note | O desempenho do plano é a média ponderada das metas, com cada categoria contando igualmente: muitas metas fáceis numa só área não elevam a nota. | Plan performance is the weighted average of the goals, with each category counting equally: many easy goals in one area do not raise the score. | El desempeño del plan es la media ponderada de las metas, con cada categoría contando igual: muchas metas fáciles en un área no elevan la nota.
agenda.no_plan_text | Não há plano neste mandato. | There is no plan this term. | No hay plan en este mandato.
agenda.plan_of | Modelo: {template} · criado em {date} | Template: {template} · created on {date} | Modelo: {template} · creado el {date}
agenda.no_plan_goals | O plano não tem metas. | The plan has no goals. | El plan no tiene metas.
agenda.other_goals | Outras metas da Presidência | Other presidential goals | Otras metas de la Presidencia
agenda.no_goals | Nenhuma meta nesta seção. | No goals in this section. | Ninguna meta en esta sección.
agenda.add_goal | Nova meta | New goal | Nueva meta
agenda.promises_intro | Metas marcadas como promessa pública afetam a credibilidade quando terminam: cumprir aumenta, descumprir reduz — menos quando houve choque externo verificável ou o orçamento autorizado foi executado. | Goals marked as a public promise affect credibility when they end: keeping them raises it, breaking them lowers it — less when there was a verifiable external shock or the authorised budget was spent. | Las metas marcadas como promesa pública afectan la credibilidad al terminar: cumplirlas la eleva, incumplirlas la reduce — menos cuando hubo un choque externo verificable o se ejecutó el presupuesto autorizado.
agenda.approval_effect | Efeito atual na aprovação: {value} | Current effect on approval: {value} | Efecto actual en la aprobación: {value}
agenda.no_promises | Nenhuma promessa registrada. Marque "promessa pública" ao criar uma meta. | No promises recorded. Tick "public promise" when creating a goal. | Ninguna promesa registrada. Marque "promesa pública" al crear una meta.
agenda.campaign_note | Promessas de campanha (tela Política) continuam a ser avaliadas pelo sistema eleitoral. | Campaign promises (Politics screen) are still assessed by the electoral system. | Las promesas de campaña (pantalla Política) siguen siendo evaluadas por el sistema electoral.
agenda.group_intro.economic | Crescimento, inflação, emprego, contas públicas, indústria, infraestrutura, tecnologia e diplomacia. | Growth, inflation, jobs, public finances, industry, infrastructure, technology and diplomacy. | Crecimiento, inflación, empleo, cuentas públicas, industria, infraestructura, tecnología y diplomacia.
agenda.group_intro.social | Pobreza, desigualdade, saúde, educação, moradia, segurança e aprovação. | Poverty, inequality, health, education, housing, security and approval. | Pobreza, desigualdad, salud, educación, vivienda, seguridad y aprobación.
agenda.closed | Encerradas | Closed | Cerradas
agenda.to_cabinet | Criar e acompanhar metas no Gabinete | Create and follow goals in the Cabinet | Crear y seguir metas en el Gabinete
agenda.history_intro | Metas encerradas (com a meta original preservada), revisões e planos anteriores. | Closed goals (with the original goal kept), revisions and previous plans. | Metas cerradas (con la meta original preservada), revisiones y planes anteriores.
agenda.no_history | Nenhuma meta encerrada ainda. | No closed goals yet. | Ninguna meta cerrada aún.
agenda.revisions | Revisões | Revisions | Revisiones
agenda.revision_line | {date} — {goal}: {from} → {to}. Motivo: {why} | {date} — {goal}: {from} → {to}. Reason: {why} | {date} — {goal}: {from} → {to}. Motivo: {why}
agenda.no_reason | sem justificativa | no justification | sin justificación
agenda.plans | Planos | Plans | Planes
agenda.plan_line | Mandato {term}: {template}, {n} metas ({date}) | Term {term}: {template}, {n} goals ({date}) | Mandato {term}: {template}, {n} metas ({date})
agenda.eval_intro | Avaliação ponderada das metas do mandato atual (10.10). | Weighted evaluation of the current term's goals (10.10). | Evaluación ponderada de las metas del mandato actual (10.10).
agenda.by_category | Por categoria | By category | Por categoría
agenda.eval_formula | desempenho = Σ(peso × desempenho) / Σpesos em cada categoria; depois média das categorias. Peso = prioridade × dificuldade. Metas abertas contam o progresso em relação ao tempo decorrido. | performance = Σ(weight × performance) / Σweights in each category; then the average of the categories. Weight = priority × difficulty. Open goals count progress relative to the time elapsed. | desempeño = Σ(peso × desempeño) / Σpesos en cada categoría; luego la media de las categorías. Peso = prioridad × dificultad. Las metas abiertas cuentan el progreso respecto al tiempo transcurrido.
agenda.past_terms | Mandatos anteriores | Previous terms | Mandatos anteriores
agenda.no_terms | Nenhum mandato encerrado nesta partida. | No term ended in this match yet. | Ningún mandato cerrado en esta partida.
agenda.term_n | Mandato {n} ({from} – {to}) | Term {n} ({from} – {to}) | Mandato {n} ({from} – {to})
agenda.term_score | Desempenho do plano: {score} · Encerramento: {reason} | Plan performance: {score} · End: {reason} | Desempeño del plan: {score} · Cierre: {reason}
agenda.term_promises | Promessas: {kept} cumpridas, {partial} parciais, {broken} descumpridas | Promises: {kept} kept, {partial} partial, {broken} broken | Promesas: {kept} cumplidas, {partial} parciales, {broken} incumplidas
agenda.term_cred | Credibilidade ao fim: {value} | Credibility at the end: {value} | Credibilidad al final: {value}
agenda.reason.election_won | reeleição | re-election | reelección
agenda.reason.election_lost | derrota eleitoral | electoral defeat | derrota electoral
agenda.reason.term_limit | limite de mandatos | term limit | límite de mandatos
agenda.reason.impeached | impeachment | impeachment | destitución
agenda.reason.regime_collapse | queda do regime | regime collapse | caída del régimen
agenda.reason.cycle | revisão quadrienal | four-year review | revisión cuatrienal
agenda.err_has_plan | Já existe um plano neste mandato. | There is already a plan this term. | Ya existe un plan en este mandato.
agenda.new_intro | Escolha um modelo. As metas propostas têm esforço moderado para os {months} meses restantes; ajuste ou remova qualquer uma. | Pick a template. The proposed goals have moderate effort for the remaining {months} months; adjust or remove any of them. | Elija un modelo. Las metas propuestas tienen esfuerzo moderado para los {months} meses restantes; ajuste o quite cualquiera.
agenda.change_template | Trocar modelo | Change template | Cambiar modelo
agenda.edit_hint | Ajuste o alvo de cada meta; a classificação de viabilidade é recalculada. Nada é bloqueado. | Adjust each goal's target; the feasibility class is recalculated. Nothing is blocked. | Ajuste el objetivo de cada meta; la clasificación de viabilidad se recalcula. Nada se bloquea.
agenda.draft_line | Hoje {now} → meta {target} em {months} meses | Today {now} → target {target} in {months} months | Hoy {now} → meta {target} en {months} meses
agenda.draft_line_maintain | Manter dentro de {bound} por {months} meses | Keep within {bound} for {months} months | Mantener dentro de {bound} durante {months} meses
agenda.include | Incluir no plano | Include in the plan | Incluir en el plan
agenda.confirm_plan | Confirmar plano | Confirm plan | Confirmar plan
agenda.term_closed | Mandato encerrado. Desempenho do plano: {score}. | Term ended. Plan performance: {score}. | Mandato cerrado. Desempeño del plan: {score}.
agenda.t.growth | Crescimento e emprego | Growth and jobs | Crecimiento y empleo
agenda.t.growth.desc | Crescer, reduzir desemprego e atrair investimento, com inflação sob controle | Grow, cut unemployment and attract investment, with inflation under control | Crecer, reducir el desempleo y atraer inversión, con la inflación bajo control
agenda.t.fiscal | Responsabilidade fiscal | Fiscal responsibility | Responsabilidad fiscal
agenda.t.fiscal.desc | Melhorar o saldo primário, estabilizar a dívida e gastar melhor | Improve the primary balance, stabilise debt and spend better | Mejorar el saldo primario, estabilizar la deuda y gastar mejor
agenda.t.social | Desenvolvimento social | Social development | Desarrollo social
agenda.t.social.desc | Reduzir pobreza e desigualdade, ampliar saúde e educação | Cut poverty and inequality, expand health and education | Reducir pobreza y desigualdad, ampliar salud y educación
agenda.t.infrastructure | Infraestrutura | Infrastructure | Infraestructura
agenda.t.infrastructure.desc | Transporte, energia, saneamento e portos | Transport, energy, sanitation and ports | Transporte, energía, saneamiento y puertos
agenda.t.industry | Indústria e comércio | Industry and trade | Industria y comercio
agenda.t.industry.desc | Produção industrial, exportações, investimento estrangeiro e pesquisa | Industrial output, exports, foreign investment and research | Producción industrial, exportaciones, inversión extranjera e investigación
agenda.t.sustainable | Desenvolvimento sustentável | Sustainable development | Desarrollo sostenible
agenda.t.sustainable.desc | Menos emissões e dependência energética, com crescimento | Fewer emissions and less energy dependency, with growth | Menos emisiones y dependencia energética, con crecimiento
agenda.t.balanced | Equilibrado | Balanced | Equilibrado
agenda.t.balanced.desc | Um pouco de cada área | A bit of each area | Un poco de cada área
goal.conflict_title | Metas que podem se contrariar | Goals that may pull against each other | Metas que pueden contradecirse
factor.agenda | Plano de governo | Government plan | Plan de gobierno
news.cab_promise_achieved | Governo cumpre promessa pública. | Government keeps a public promise. | El gobierno cumple una promesa pública.
news.cab_promise_partial | Governo cumpre promessa em parte. | Government partly keeps a promise. | El gobierno cumple en parte una promesa.
news.cab_promise_failed | Governo descumpre promessa pública. | Government breaks a public promise. | El gobierno incumple una promesa pública.
news.cab_term_closed | Fim do ciclo de governo; plano avaliado em {score}. | End of the government cycle; plan rated {score}. | Fin del ciclo de gobierno; plan evaluado en {score}.
cab.event.promise_achieved | Promessa cumprida | Promise kept | Promesa cumplida
cab.event.promise_partial | Promessa cumprida em parte | Promise partly kept | Promesa cumplida en parte
cab.event.promise_failed | Promessa descumprida | Promise broken | Promesa incumplida
cab.event.term_closed | Ciclo de governo encerrado | Government cycle ended | Ciclo de gobierno cerrado
advisor.agenda_no_plan | Novo mandato sem plano de governo | New term without a government plan | Nuevo mandato sin plan de gobierno
advisor.agenda_no_plan.hint | Um plano é opcional, mas ajuda a acompanhar as entregas do mandato. | A plan is optional but helps follow what the term delivers. | Un plan es opcional, pero ayuda a seguir las entregas del mandato.
advisor.agenda_no_plan.action | Abrir o plano de governo e escolher um modelo, ou pular. | Open the government plan and pick a template, or skip. | Abrir el plan de gobierno y elegir un modelo, u omitir.
advisor.goal_at_risk | Meta em risco: {goal} (risco {value}) | Goal at risk: {goal} (risk {value}) | Meta en riesgo: {goal} (riesgo {value})
advisor.goal_late | Meta atrasada: {goal} (risco {value}) | Goal behind schedule: {goal} (risk {value}) | Meta atrasada: {goal} (riesgo {value})
advisor.promise_at_risk | Promessa pública em risco: {goal} (risco {value}) | Public promise at risk: {goal} (risk {value}) | Promesa pública en riesgo: {goal} (riesgo {value})
advisor.goal_at_risk.consequence | Uma meta não cumprida reduz o desempenho do plano. | A missed goal lowers plan performance. | Una meta incumplida reduce el desempeño del plan.
advisor.goal_late.consequence | Uma meta não cumprida reduz o desempenho do plano. | A missed goal lowers plan performance. | Una meta incumplida reduce el desempeño del plan.
advisor.promise_at_risk.consequence | Descumprir uma promessa reduz a credibilidade e a aprovação. | Breaking a promise lowers credibility and approval. | Incumplir una promesa reduce la credibilidad y la aprobación.
advisor.goal_at_risk.action | Rever recursos e políticas da área, ou revisar a meta com justificativa. | Review the area's resources and policies, or revise the goal with a justification. | Revisar recursos y políticas del área, o revisar la meta con justificación.
advisor.goal_late.action | Rever recursos e políticas da área, ou revisar a meta com justificativa. | Review the area's resources and policies, or revise the goal with a justification. | Revisar recursos y políticas del área, o revisar la meta con justificación.
advisor.promise_at_risk.action | Priorizar a área ou explicar publicamente uma revisão (revisões justificadas custam menos). | Prioritise the area or publicly explain a revision (justified revisions cost less). | Priorizar el área o explicar públicamente una revisión (las revisiones justificadas cuestan menos).
advisor.cause.goal_progress | Progresso atual: {value} | Current progress: {value} | Progreso actual: {value}
advisor.cause.goal_elapsed | Prazo decorrido: {value} | Time elapsed: {value} | Plazo transcurrido: {value}
advisor.cause.goal_shock | Choque externo médio no período: {value} | Average external shock in the period: {value} | Choque externo medio en el período: {value}
advisor.goal_revision_requested | {area} pede revisão da meta: {goal} | {area} asks to revise the goal: {goal} | {area} pide revisar la meta: {goal}
advisor.goal_revision_requested.hint | A meta está atrasada há mais da metade do prazo. | The goal has been behind for over half of its period. | La meta lleva atrasada más de la mitad del plazo.
advisor.goal_revision_requested.action | Revisar a meta (com justificativa) ou manter e reforçar recursos. | Revise the goal (with a justification) or keep it and add resources. | Revisar la meta (con justificación) o mantenerla y reforzar recursos.
advisor.proposals_urgent | {value} proposta(s) ministerial(is) de alta prioridade aguardam decisão | {value} high-priority ministerial proposal(s) await a decision | {value} propuesta(s) ministerial(es) de alta prioridad esperan decisión
advisor.proposals_urgent.hint | Os ministros identificaram problemas graves com evidências. | Ministers identified serious problems with evidence. | Los ministros identificaron problemas graves con evidencias.
advisor.proposals_urgent.action | Abrir as propostas: aprovar, simular, revisar, adiar ou rejeitar. | Open the proposals: approve, simulate, revise, postpone or reject. | Abrir las propuestas: aprobar, simular, revisar, aplazar o rechazar.
advisor.market_fall | Bolsa em queda: {value} abaixo do pico | Stock market falling: {value} below its peak | Bolsa en caída: {value} bajo su máximo
advisor.market_fall.consequence | Empresas adiam investimentos e o crédito encarece. | Companies delay investment and credit gets dearer. | Las empresas aplazan inversiones y el crédito se encarece.
advisor.market_fall.action | Ver o mercado; a confiança depende de política fiscal e monetária críveis (o governo não controla preços de ações). | See the market; confidence depends on credible fiscal and monetary policy (the government does not control share prices). | Ver el mercado; la confianza depende de una política fiscal y monetaria creíble (el gobierno no controla precios de acciones).
advisor.cause.market_drawdown | queda desde o pico {value} | fall from the peak {value} | caída desde el máximo {value}
advisor.cause.risk_premium | prêmio de risco soberano {value} | sovereign risk premium {value} | prima de riesgo soberano {value}
advisor.cause.global_stress | estresse financeiro global {value} | global financial stress {value} | estrés financiero global {value}
advisor.company_distress | {value} empresa(s) em dificuldade, como {company} | {value} company(ies) in distress, such as {company} | {value} empresa(s) en dificultades, como {company}
advisor.company_distress.consequence | Atrasos podem virar demissões ou falência. | Arrears may turn into layoffs or bankruptcy. | Los atrasos pueden convertirse en despidos o quiebra.
advisor.company_distress.action | Abrir a empresa: avaliar demanda, crédito e incentivos; resgates têm custo fiscal. | Open the company: check demand, credit and incentives; rescues have a fiscal cost. | Abrir la empresa: evaluar demanda, crédito e incentivos; los rescates tienen costo fiscal.
advisor.cause.company_arrears | atrasos sobre a receita {value} | arrears over revenue {value} | atrasos sobre ingresos {value}
advisor.cause.company_distress_level | nível de dificuldade {value} | distress level {value} | nivel de dificultad {value}
advisor.fdi_expiring | Proposta de investimento de {company} expira em breve | Investment proposal from {company} expires soon | La propuesta de inversión de {company} vence pronto
advisor.fdi_expiring.action | Abrir a proposta: aceitar, contrapropor ou recusar. | Open the proposal: accept, counter or reject. | Abrir la propuesta: aceptar, contraofertar o rechazar.
advisor.mega_overrun | Megaprojeto acima do custo: {project} ({value}) | Megaproject over budget: {project} ({value}) | Megaproyecto por encima del costo: {project} ({value})
advisor.mega_delayed | Megaprojeto atrasado: {project} ({value}) | Megaproject behind schedule: {project} ({value}) | Megaproyecto atrasado: {project} ({value})
advisor.mega_overrun.consequence | O custo extra pesa no orçamento e adia os benefícios. | Extra cost weighs on the budget and delays benefits. | El costo extra pesa en el presupuesto y retrasa los beneficios.
advisor.mega_delayed.consequence | Benefícios chegam mais tarde e o custo sobe com o atraso. | Benefits arrive later and cost rises with the delay. | Los beneficios llegan más tarde y el costo sube con el retraso.
advisor.mega_overrun.action | Abrir o projeto: revisar escopo, ritmo ou financiamento. | Open the project: revise scope, pace or financing. | Abrir el proyecto: revisar alcance, ritmo o financiamiento.
advisor.mega_delayed.action | Abrir o projeto: revisar escopo, ritmo ou financiamento. | Open the project: revise scope, pace or financing. | Abrir el proyecto: revisar alcance, ritmo o financiamiento.
advisor.cause.mega_late | atraso sobre o prazo {value} | delay over the schedule {value} | retraso sobre el plazo {value}
advisor.cause.mega_overrun | custo extra sobre o orçamento {value} | extra cost over the budget {value} | costo extra sobre el presupuesto {value}
biz.news_fdi_accepted | Governo aprova investimento de {company}: {invest} e {jobs} empregos diretos previstos. | Government approves {company}'s investment: {invest} and {jobs} direct jobs planned. | El gobierno aprueba la inversión de {company}: {invest} y {jobs} empleos directos previstos.
news.cab_appointed | {name} assume o ministério: {area}. | {name} takes over the ministry: {area}. | {name} asume el ministerio: {area}.
"""))

# --- WORLD LEGACY (section 11) ---------------------------------------------------------------
S.update(parse(r"""
nav.legacy | Meu legado | My legacy | Mi legado
navdesc.legacy | Avaliação histórica dos seus mandatos | Historical evaluation of your terms | Evaluación histórica de sus mandatos
nav.legacy_terms | Mandatos anteriores | Previous terms | Mandatos anteriores
navdesc.legacy_terms | Mandatos desta partida e galeria local | Terms of this match and the local gallery | Mandatos de esta partida y galería local
nav.legacy_achievements | Conquistas presidenciais | Presidential achievements | Logros presidenciales
navdesc.legacy_achievements | Resultados sustentados com critérios objetivos | Sustained results with objective criteria | Resultados sostenidos con criterios objetivos
nav.legacy_compare | Comparação de governos | Compare governments | Comparación de gobiernos
navdesc.legacy_compare | Dois mandatos lado a lado, por dimensão | Two terms side by side, by dimension | Dos mandatos lado a lado, por dimensión
nav.legacy_report | Relatório histórico | Historical report | Informe histórico
navdesc.legacy_report | Indicadores antes e depois de cada mandato | Indicators before and after each term | Indicadores antes y después de cada mandato
legacy.term_screen | Fim do mandato | End of term | Fin del mandato
legacy.intro | Seu legado é avaliado por resultados, sustentabilidade e condições iniciais, em comparação com países semelhantes e com o mundo. | Your legacy is judged by results, sustainability and starting conditions, compared with similar countries and the world. | Su legado se evalúa por resultados, sostenibilidad y condiciones iniciales, comparado con países similares y con el mundo.
legacy.current_term | Mandato atual | Current term | Mandato actual
legacy.if_ended_today | Se terminasse hoje · {months} meses desde {from} | If it ended today · {months} months since {from} | Si terminara hoy · {months} meses desde {from}
legacy.of_100 | de 100 · avaliação interna do jogo | out of 100 · internal game rating | de 100 · evaluación interna del juego
legacy.internal_note | Classificação interna do jogo, calculada pela simulação. Não é metodologia científica de avaliação de governos reais. | Internal game rating computed by the simulation. It is not a scientific method for evaluating real governments. | Clasificación interna del juego, calculada por la simulación. No es una metodología científica de evaluación de gobiernos reales.
legacy.limited_title | Avaliação a partir da atualização | Evaluation from the update | Evaluación desde la actualización
legacy.limited_text | Esta partida é anterior ao WORLD LEGACY. A avaliação começa na data da atualização; nenhum resultado anterior foi inventado. | This match predates WORLD LEGACY. The evaluation starts on the update date; no earlier results were invented. | Esta partida es anterior a WORLD LEGACY. La evaluación empieza en la fecha de la actualización; no se inventó ningún resultado anterior.
legacy.limited_short | avaliação parcial | partial evaluation | evaluación parcial
legacy.context_title | Contexto | Context | Contexto
legacy.ctx_growth | Crescimento anual: seu país {mine}; países comparáveis {peers}; mundo {world}. | Annual growth: your country {mine}; comparable countries {peers}; world {world}. | Crecimiento anual: su país {mine}; países comparables {peers}; mundo {world}.
legacy.ctx_note | Crescer junto com um boom mundial vale pouco; manter crescimento numa recessão mundial vale mais. | Growing along with a world boom is worth little; holding up growth in a world recession is worth more. | Crecer junto con un auge mundial vale poco; mantener el crecimiento en una recesión mundial vale más.
legacy.method | Cada indicador: melhoria = direção × (final − inicial) / escala plausível do período, limitada (tanh). Indicadores mensais usam a média do mandato junto com o valor final. Pesos: economia 20%, fiscal 15%, social 20%, infraestrutura 10%, indústria e tecnologia 10%, diplomacia 10%, segurança 5%, instituições 5%, metas 5%. | Each indicator: improvement = direction × (final − initial) / plausible scale for the period, bounded (tanh). Monthly indicators use the term average together with the final value. Weights: economy 20%, fiscal 15%, social 20%, infrastructure 10%, industry and technology 10%, diplomacy 10%, security 5%, institutions 5%, goals 5%. | Cada indicador: mejora = dirección × (final − inicial) / escala plausible del período, limitada (tanh). Los indicadores mensuales usan la media del mandato junto con el valor final. Pesos: economía 20%, fiscal 15%, social 20%, infraestructura 10%, industria y tecnología 10%, diplomacia 10%, seguridad 5%, instituciones 5%, metas 5%.
legacy.dim.economy | Economia | Economy | Economía
legacy.dim.fiscal | Responsabilidade fiscal | Fiscal responsibility | Responsabilidad fiscal
legacy.dim.social | Desenvolvimento social | Social development | Desarrollo social
legacy.dim.infrastructure | Infraestrutura | Infrastructure | Infraestructura
legacy.dim.industry_tech | Indústria e tecnologia | Industry and technology | Industria y tecnología
legacy.dim.diplomacy | Diplomacia | Diplomacy | Diplomacia
legacy.dim.security | Segurança | Security | Seguridad
legacy.dim.institutional | Qualidade institucional | Institutional quality | Calidad institucional
legacy.dim.goals | Cumprimento de metas | Goal fulfilment | Cumplimiento de metas
legacy.band.exceptional | Legado excepcional | Exceptional legacy | Legado excepcional
legacy.band.high | Governo de alto desempenho | High-performing government | Gobierno de alto desempeño
legacy.band.successful | Governo bem-sucedido | Successful government | Gobierno exitoso
legacy.band.moderate | Governo de desempenho moderado | Moderately performing government | Gobierno de desempeño moderado
legacy.band.struggling | Governo com dificuldades | Struggling government | Gobierno con dificultades
legacy.band.low | Governo de baixo desempenho | Low-performing government | Gobierno de bajo desempeño
legacy.band.crisis | Governo em crise | Government in crisis | Gobierno en crisis
legacy.term_title | Mandato {n} — {country} | Term {n} — {country} | Mandato {n} — {country}
legacy.sandbox | sandbox | sandbox | sandbox
legacy.with_advantages | com vantagens de modo | with mode advantages | con ventajas de modo
legacy.terms_intro | Cada mandato encerrado gera um registro que nunca é reescrito. A reeleição inicia um novo registro. | Each finished term produces a record that is never rewritten. Re-election starts a new record. | Cada mandato cerrado genera un registro que nunca se reescribe. La reelección inicia un nuevo registro.
legacy.no_terms | Nenhum mandato encerrado nesta partida. | No term has ended in this match. | Ningún mandato cerrado en esta partida.
legacy.gallery | Galeria presidencial | Presidential gallery | Galería presidencial
legacy.realistic_only | Somente partidas realistas | Realistic matches only | Solo partidas realistas
legacy.gallery_empty | A galeria está vazia. | The gallery is empty. | La galería está vacía.
legacy.gallery_note | A galeria fica salva neste aparelho e reúne mandatos de todas as partidas. Partidas sandbox e opções que facilitam o jogo são identificadas. O jogo não tem vantagens pagas. | The gallery is stored on this device and gathers terms from all matches. Sandbox matches and options that make the game easier are flagged. The game has no paid advantages. | La galería se guarda en este dispositivo y reúne mandatos de todas las partidas. Se identifican las partidas sandbox y las opciones que facilitan el juego. El juego no tiene ventajas pagadas.
legacy.ach_intro | Cada conquista exige critérios objetivos mantidos sem interrupção por um período mínimo, a partir do início do mandato. Resultados temporários não contam. | Each achievement requires objective criteria held without interruption for a minimum period, from the start of the term. Temporary results do not count. | Cada logro exige criterios objetivos mantenidos sin interrupción durante un período mínimo, desde el inicio del mandato. Los resultados temporales no cuentan.
legacy.ach_on | Obtida em {date} (mandato {term}) | Obtained on {date} (term {term}) | Obtenido el {date} (mandato {term})
legacy.ach_streak | Condição mantida há {n} de {need} meses | Condition held for {n} of {need} months | Condición mantenida {n} de {need} meses
legacy.ach.energy_independence | Independência energética | Energy independence | Independencia energética
legacy.ach.energy_independence.desc | Dependência energética de no máximo 5% por 12 meses seguidos, partindo de mais de 15%. Mínimo de 12 meses de mandato. | Energy dependency at most 5% for 12 months in a row, starting above 15%. At least 12 months in office. | Dependencia energética de como máximo 5% durante 12 meses seguidos, partiendo de más del 15%. Mínimo 12 meses de mandato.
legacy.ach.rapid_industrialization | Industrialização acelerada | Rapid industrialisation | Industrialización acelerada
legacy.ach.rapid_industrialization.desc | Produção industrial 20% acima do início do mandato por 12 meses seguidos. Mínimo de 24 meses de mandato. | Industrial output 20% above the start of the term for 12 months in a row. At least 24 months in office. | Producción industrial 20% por encima del inicio del mandato durante 12 meses seguidos. Mínimo 24 meses de mandato.
legacy.ach.economic_stability | Estabilidade econômica | Economic stability | Estabilidad económica
legacy.ach.economic_stability.desc | Inflação a até 1,5 p.p. da meta, crescimento positivo e desemprego sem alta acima de 1 p.p., por 24 meses seguidos. | Inflation within 1.5 p.p. of target, positive growth and unemployment not up by more than 1 p.p., for 24 months in a row. | Inflación a menos de 1,5 p.p. de la meta, crecimiento positivo y desempleo sin subir más de 1 p.p., durante 24 meses seguidos.
legacy.ach.sustainable_debt_reduction | Redução sustentável da dívida | Sustainable debt reduction | Reducción sostenible de la deuda
legacy.ach.sustainable_debt_reduction.desc | Dívida 8 p.p. do PIB abaixo do início (que era acima de 30%), com saldo primário médio não negativo, por 12 meses seguidos. Mínimo de 24 meses. | Debt 8 p.p. of GDP below the start (which was above 30%), with a non-negative average primary balance, for 12 months in a row. At least 24 months. | Deuda 8 p.p. del PIB por debajo del inicio (que superaba el 30%), con saldo primario medio no negativo, durante 12 meses seguidos. Mínimo 24 meses.
legacy.ach.poverty_reduction | Redução da pobreza | Poverty reduction | Reducción de la pobreza
legacy.ach.poverty_reduction.desc | Pobreza 25% menor que no início do mandato por 12 meses seguidos. Mínimo de 18 meses. | Poverty 25% lower than at the start of the term for 12 months in a row. At least 18 months. | Pobreza 25% menor que al inicio del mandato durante 12 meses seguidos. Mínimo 18 meses.
legacy.ach.infrastructure_expansion | Expansão da infraestrutura | Infrastructure expansion | Expansión de la infraestructura
legacy.ach.infrastructure_expansion.desc | Pelo menos 2 megaprojetos concluídos no mandato e transporte 5% melhor, por 6 meses seguidos. | At least 2 megaprojects completed in the term and transport 5% better, for 6 months in a row. | Al menos 2 megaproyectos concluidos en el mandato y transporte 5% mejor, durante 6 meses seguidos.
legacy.ach.private_investment_growth | Crescimento do investimento privado | Private investment growth | Crecimiento de la inversión privada
legacy.ach.private_investment_growth.desc | Taxa de investimento 2 p.p. do PIB acima do início por 12 meses seguidos. Mínimo de 18 meses. | Investment rate 2 p.p. of GDP above the start for 12 months in a row. At least 18 months. | Tasa de inversión 2 p.p. del PIB por encima del inicio durante 12 meses seguidos. Mínimo 18 meses.
legacy.ach.technology_leadership | Liderança tecnológica | Technological leadership | Liderazgo tecnológico
legacy.ach.technology_leadership.desc | Entre os 10% mais avançados do mundo em tecnologia, e acima do início do mandato, por 12 meses seguidos. | Among the top 10% of the world in technology, and above the start of the term, for 12 months in a row. | Entre el 10% más avanzado del mundo en tecnología, y por encima del inicio del mandato, durante 12 meses seguidos.
legacy.ach.plan_fulfilment | Cumprimento do plano de governo | Government plan fulfilled | Cumplimiento del plan de gobierno
legacy.ach.plan_fulfilment.desc | Pelo menos 75% das metas de um plano com 4 ou mais metas cumpridas. Mínimo de 12 meses. | At least 75% of the goals of a plan with 4 or more goals met. At least 12 months. | Al menos el 75% de las metas de un plan con 4 o más metas cumplidas. Mínimo 12 meses.
legacy.ach.economic_recovery | Recuperação econômica | Economic recovery | Recuperación económica
legacy.ach.economic_recovery.desc | Depois de uma recessão no mandato, crescimento de 2% ou mais com PIB acima do nível anterior, por 12 meses seguidos. | After a recession in the term, growth of 2% or more with GDP above its earlier level, for 12 months in a row. | Tras una recesión en el mandato, crecimiento del 2% o más con PIB por encima del nivel anterior, durante 12 meses seguidos.
legacy.ach.efficient_management | Gestão eficiente | Efficient management | Gestión eficiente
legacy.ach.efficient_management.desc | Desempenho médio do gabinete de 65/100 ou mais sem aumentar a despesa pública acima de 2 p.p. do PIB, por 12 meses seguidos. | Average cabinet performance of 65/100 or more without raising public spending by over 2 p.p. of GDP, for 12 months in a row. | Desempeño medio del gabinete de 65/100 o más sin aumentar el gasto público más de 2 p.p. del PIB, durante 12 meses seguidos.
legacy.ach.sustainable_development | Desenvolvimento sustentável | Sustainable development | Desarrollo sostenible
legacy.ach.sustainable_development.desc | Emissões 10% abaixo do início com crescimento médio de 1,5% ou mais, por 12 meses seguidos. Mínimo de 24 meses. | Emissions 10% below the start with average growth of 1.5% or more, for 12 months in a row. At least 24 months. | Emisiones 10% por debajo del inicio con crecimiento medio del 1,5% o más, durante 12 meses seguidos. Mínimo 24 meses.
legacy.compare_intro | Compare dois mandatos desta partida, da galeria ou o mandato atual. | Compare two terms from this match, the gallery or the current term. | Compare dos mandatos de esta partida, de la galería o el mandato actual.
legacy.compare_empty | Escolha dois mandatos. | Choose two terms. | Elija dos mandatos.
legacy.mixed_modes | Um dos mandatos é de uma partida sandbox; a comparação não é equivalente. | One of the terms is from a sandbox match; the comparison is not like for like. | Uno de los mandatos es de una partida sandbox; la comparación no es equivalente.
legacy.total | Pontuação geral | Overall score | Puntuación general
legacy.diff | Diferença {value} | Difference {value} | Diferencia {value}
legacy.report_intro | Resumo de cada mandato desta partida, com indicadores no início e no fim. | Summary of each term of this match, with indicators at the start and the end. | Resumen de cada mandato de esta partida, con indicadores al inicio y al final.
legacy.report_line | {from} – {to} ({months} meses). Encerramento: {reason}. Pontuação {score}/100: {band}. | {from} – {to} ({months} months). End: {reason}. Score {score}/100: {band}. | {from} – {to} ({months} meses). Cierre: {reason}. Puntuación {score}/100: {band}.
legacy.report_ach | Conquistas: {list} | Achievements: {list} | Logros: {list}
legacy.before_after | Antes e depois | Before and after | Antes y después
legacy.sandbox_title | Partida sandbox ou com opções que facilitam o jogo | Sandbox match or with options that make the game easier | Partida sandbox o con opciones que facilitan el juego
legacy.adv.extra_reserves_usd_bn | Reservas extras no início | Extra reserves at the start | Reservas extra al inicio
legacy.adv.instant_construction | Construção instantânea | Instant construction | Construcción instantánea
legacy.adv.no_budget_limits | Sem limites orçamentários | No budget limits | Sin límites presupuestarios
legacy.adv.no_random_events | Sem eventos aleatórios | No random events | Sin eventos aleatorios
legacy.adv.no_elections | Sem eleições | No elections | Sin elecciones
legacy.plan_score | Plano de governo | Government plan | Plan de gobierno
legacy.promises_kept | Promessas cumpridas | Promises kept | Promesas cumplidas
legacy.projects_done | Projetos concluídos | Projects completed | Proyectos concluidos
legacy.investments | Investimentos atraídos | Investments attracted | Inversiones atraídas
legacy.highlights | Principais conquistas | Main achievements | Principales logros
legacy.difficulties | Principais dificuldades | Main difficulties | Principales dificultades
legacy.crises_months | {n} meses de crise | {n} months of crisis | {n} meses de crisis
legacy.projects_list | Megaprojetos concluídos: {list} | Megaprojects completed: {list} | Megaproyectos concluidos: {list}
legacy.term_closed | Mandato {index} encerrado: {score} — {band}. | Term {index} ended: {score} — {band}. | Mandato {index} cerrado: {score} — {band}.
news.legacy_achievement | Conquista presidencial: {id}. | Presidential achievement: {id}. | Logro presidencial: {id}.
select.unlimited_terms | Mandatos infinitos | Unlimited terms | Mandatos infinitos
select.unlimited_terms_desc | Você pode se candidatar quantas vezes quiser. As eleições continuam acontecendo: perder uma delas ainda encerra o governo conforme o modo. | You can run for re-election as many times as you like. Elections still happen: losing one still ends the government according to the mode. | Puedes presentarte a la reelección cuantas veces quieras. Las elecciones siguen celebrándose: perder una aún pone fin al gobierno según el modo.
"""))
