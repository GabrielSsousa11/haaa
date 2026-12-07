"""Milestone 2 game strings: events, responses, advisor, WORLD AI, politics,
news, cabinet, reports and rankings. Format: key | pt_BR | en | es"""
from table import parse

S = parse(r"""
# --- procedural events v2 (section 30) ---
event.currency_run.title | Corrida contra a moeda | Run on the currency | Corrida contra la moneda
event.currency_run.desc | Investidores trocam a moeda local por dólares e as reservas caem rapidamente. | Investors swap the local currency for dollars and reserves fall fast. | Los inversores cambian la moneda local por dólares y las reservas caen rápidamente.
event.coalition_crisis.title | Crise na coalizão | Coalition crisis | Crisis en la coalición
event.coalition_crisis.desc | Partidos aliados ameaçam deixar a base do governo. | Allied parties threaten to leave the governing coalition. | Partidos aliados amenazan con abandonar la base del gobierno.
event.coup_attempt.title | Tentativa de golpe | Coup attempt | Intento de golpe
event.coup_attempt.desc | Um grupo tenta tomar o poder à força; as instituições estão sob pressão. | A group tries to seize power by force; institutions are under pressure. | Un grupo intenta tomar el poder por la fuerza; las instituciones están bajo presión.
event.food_riots.title | Protestos pela comida | Food riots | Protestas por la comida
event.food_riots.desc | A alta dos alimentos leva multidões às ruas. | Rising food prices bring crowds onto the streets. | El alza de los alimentos lleva multitudes a las calles.
event.migration_wave.title | Onda migratória | Migration wave | Ola migratoria
event.migration_wave.desc | Um grande fluxo de pessoas chega pelas fronteiras e pressiona os serviços públicos. | A large flow of people arrives across the borders and strains public services. | Un gran flujo de personas llega por las fronteras y presiona los servicios públicos.
event.epidemic_outbreak.title | Surto epidêmico | Epidemic outbreak | Brote epidémico
event.epidemic_outbreak.desc | Uma doença infecciosa se espalha e lota hospitais. | An infectious disease spreads and fills hospitals. | Una enfermedad infecciosa se propaga y llena los hospitales.
event.medicine_shortage.title | Falta de medicamentos | Medicine shortage | Escasez de medicamentos
event.medicine_shortage.desc | Problemas de abastecimento esvaziam farmácias e hospitais. | Supply problems empty pharmacies and hospitals. | Problemas de abastecimiento vacían farmacias y hospitales.
event.flood.title | Enchentes | Floods | Inundaciones
event.flood.desc | Chuvas extremas inundam cidades e destroem estradas. | Extreme rainfall floods cities and destroys roads. | Lluvias extremas inundan ciudades y destruyen carreteras.
event.earthquake.title | Terremoto | Earthquake | Terremoto
event.earthquake.desc | Um forte tremor danifica edifícios e infraestrutura. | A strong quake damages buildings and infrastructure. | Un fuerte sismo daña edificios e infraestructura.
event.heat_wave.title | Onda de calor | Heat wave | Ola de calor
event.heat_wave.desc | Temperaturas extremas elevam o consumo de energia e afetam a saúde. | Extreme temperatures raise energy demand and affect health. | Temperaturas extremas elevan el consumo de energía y afectan la salud.
event.refinery_fire.title | Incêndio em refinaria | Refinery fire | Incendio en refinería
event.refinery_fire.desc | Um incêndio paralisa parte da capacidade de refino. | A fire halts part of the refining capacity. | Un incendio paraliza parte de la capacidad de refinación.
event.plant_outage.title | Pane em usina | Power plant outage | Avería en central
event.plant_outage.desc | Uma grande usina sai do ar e reduz a oferta de energia. | A large power plant goes offline and cuts electricity supply. | Una gran central queda fuera de servicio y reduce la oferta eléctrica.
event.oil_supply_disruption.title | Interrupção no petróleo | Oil supply disruption | Interrupción del petróleo
event.oil_supply_disruption.desc | Um grande produtor reduz a oferta e o preço mundial sobe. | A major producer cuts supply and the world price rises. | Un gran productor reduce la oferta y el precio mundial sube.
event.gas_supply_cut.title | Corte de gás | Gas supply cut | Corte de gas
event.gas_supply_cut.desc | Fornecedores reduzem as entregas de gás natural. | Suppliers reduce natural gas deliveries. | Los proveedores reducen las entregas de gas natural.
event.organized_crime_wave.title | Onda do crime organizado | Organised crime wave | Ola de crimen organizado
event.organized_crime_wave.desc | Facções ampliam sua atuação e a violência cresce. | Criminal groups expand their reach and violence grows. | Grupos criminales amplían su actuación y crece la violencia.
event.terror_attack.title | Atentado | Attack | Atentado
event.terror_attack.desc | Um atentado abala o país e exige resposta das forças de segurança. | An attack shakes the country and demands a response from security forces. | Un atentado sacude el país y exige una respuesta de las fuerzas de seguridad.
event.chip_shortage.title | Escassez de chips | Chip shortage | Escasez de chips
event.chip_shortage.desc | Falta de semicondutores trava a produção de eletrônicos e veículos. | A semiconductor shortage stalls electronics and vehicle production. | La falta de semiconductores frena la producción de electrónica y vehículos.
event.border_incident.title | Incidente de fronteira | Border incident | Incidente fronterizo
event.border_incident.desc | Um incidente na fronteira eleva a tensão com um vizinho. | An incident on the border raises tension with a neighbour. | Un incidente en la frontera eleva la tensión con un vecino.
# --- responses ---
response.none | Não intervir | Do not intervene | No intervenir
response.bank_rescue | Resgatar bancos | Rescue banks | Rescatar bancos
response.deposit_guarantee | Garantir depósitos | Guarantee deposits | Garantizar depósitos
response.mortgage_relief | Alívio aos mutuários | Mortgage relief | Alivio hipotecario
response.capital_controls | Controle de capitais | Capital controls | Control de capitales
response.imf_request | Pedir apoio financeiro internacional | Request international financial support | Pedir apoyo financiero internacional
response.independent_inquiry | Investigação independente | Independent inquiry | Investigación independiente
response.deny | Negar as acusações | Deny the allegations | Negar las acusaciones
response.cabinet_reshuffle | Reforma ministerial | Cabinet reshuffle | Reforma ministerial
response.concessions | Fazer concessões | Make concessions | Hacer concesiones
response.loyalist_mobilization | Mobilizar forças leais | Mobilise loyal forces | Movilizar fuerzas leales
response.negotiate_transition | Negociar transição | Negotiate a transition | Negociar una transición
response.wage_deal | Acordo salarial | Wage deal | Acuerdo salarial
response.hard_line | Linha dura | Hard line | Línea dura
response.dialogue | Abrir diálogo | Open dialogue | Abrir diálogo
response.social_package | Pacote social | Social package | Paquete social
response.food_subsidy | Subsídio aos alimentos | Food subsidy | Subsidio a los alimentos
response.reception_program | Programa de acolhimento | Reception programme | Programa de acogida
response.close_borders | Fechar fronteiras | Close borders | Cerrar fronteras
response.vaccination_campaign | Campanha de vacinação | Vaccination campaign | Campaña de vacunación
response.lockdown | Restrições de circulação | Movement restrictions | Restricciones de circulación
response.emergency_import | Importação emergencial | Emergency import | Importación de emergencia
response.water_rationing | Racionar água | Ration water | Racionar agua
response.farm_aid | Ajuda aos agricultores | Aid to farmers | Ayuda a los agricultores
response.emergency_relief | Socorro emergencial | Emergency relief | Socorro de emergencia
response.reconstruction | Reconstrução | Reconstruction | Reconstrucción
response.cooling_centers | Abrigos climatizados | Cooling centres | Refugios climatizados
response.fuel_imports | Importar combustível | Import fuel | Importar combustible
response.emergency_generation | Geração emergencial | Emergency generation | Generación de emergencia
response.incident_response | Resposta a incidentes | Incident response | Respuesta a incidentes
response.task_force | Força-tarefa | Task force | Fuerza de tarea
response.security_reinforcement | Reforço da segurança | Security reinforcement | Refuerzo de la seguridad
response.diplomatic_protest | Protesto diplomático | Diplomatic protest | Protesta diplomática
response.mediation_request | Pedir mediação | Request mediation | Pedir mediación
# --- cabinet / advisor (sections 29, 36) ---
cabinet.intro | Decisões que aguardam você, recomendações do conselheiro e comparação com o início do mandato. | Decisions awaiting you, advisor recommendations and comparison with the start of the term. | Decisiones pendientes, recomendaciones del asesor y comparación con el inicio del mandato.
cabinet.decisions | Decisões pendentes | Pending decisions | Decisiones pendientes
cabinet.intensity | (intensidade {value}, mais {months} meses) | (intensity {value}, {months} more months) | (intensidad {value}, {months} meses más)
cabinet.response_tip | Custo estimado {cost} · reduz o impacto em {mitigation} | Estimated cost {cost} · reduces the impact by {mitigation} | Costo estimado {cost} · reduce el impacto en {mitigation}
cabinet.mandate | Início do mandato × agora | Start of term vs now | Inicio del mandato vs ahora
cabinet.start | Início | Start | Inicio
cabinet.now | Agora | Now | Ahora
cabinet.change | Variação | Change | Variación
advisor.title | Conselheiro | Advisor | Asesor
advisor.all_good | Nenhum problema grave identificado neste momento. | No serious problems identified right now. | Ningún problema grave identificado por ahora.
advisor.open | Abrir {screen} | Open {screen} | Abrir {screen}
advisor.inflation_high | Inflação alta: {value} | High inflation: {value} | Inflación alta: {value}
advisor.unemployment_high | Desemprego elevado: {value} | High unemployment: {value} | Desempleo elevado: {value}
advisor.debt_pressure | Pressão da dívida: {value} do PIB | Debt pressure: {value} of GDP | Presión de la deuda: {value} del PIB
advisor.energy_tight | Energia insuficiente: déficit de {value} | Insufficient energy: {value} shortfall | Energía insuficiente: déficit de {value}
advisor.industry_inputs | Indústria limitada por insumos: {item} | Industry limited by inputs: {item} | Industria limitada por insumos: {item}
advisor.food_insecurity | Insegurança alimentar: {value} da população afetada | Food insecurity: {value} of the population affected | Inseguridad alimentaria: {value} de la población afectada
advisor.segment_unhappy | Insatisfação em um grupo social: {item} | Discontent in a social group: {item} | Descontento en un grupo social: {item}
advisor.epidemic | Pressão epidêmica: {value} | Epidemic pressure: {value} | Presión epidémica: {value}
advisor.crime_high | Criminalidade alta: {value} | High crime: {value} | Delincuencia alta: {value}
advisor.import_price | Importação cara: {item} | Costly import: {item} | Importación cara: {item}
advisor.events_pending | Há decisões aguardando resposta | Decisions are awaiting your response | Hay decisiones pendientes de respuesta
advisor.approval_low | Aprovação baixa: {value} | Low approval: {value} | Aprobación baja: {value}
advisor.cause.inflation | inflação atual {value} | current inflation {value} | inflación actual {value}
advisor.cause.expectations | expectativas de inflação em {value} | inflation expectations at {value} | expectativas de inflación en {value}
advisor.cause.loose_policy | juros reais baixos ({value}) | low real interest rate ({value}) | tasa real baja ({value})
advisor.cause.tight_policy | juros reais altos ({value}) | high real interest rate ({value}) | tasa real alta ({value})
advisor.cause.depreciation | desvalorização da moeda ({value}) | currency depreciation ({value}) | depreciación de la moneda ({value})
advisor.cause.money_financing | emissão de moeda para financiar o governo ({value}) | money printing to fund the government ({value}) | emisión monetaria para financiar al gobierno ({value})
advisor.cause.overheating | economia superaquecida (hiato {value}) | overheating economy (gap {value}) | economía sobrecalentada (brecha {value})
advisor.cause.weak_demand | demanda fraca (hiato {value}) | weak demand (gap {value}) | demanda débil (brecha {value})
advisor.cause.oil_price | petróleo mais caro ({value}) | dearer oil ({value}) | petróleo más caro ({value})
advisor.cause.food_prices | alimentos mais caros ({value}) | dearer food ({value}) | alimentos más caros ({value})
advisor.cause.low_confidence | confiança empresarial baixa ({value}) | low business confidence ({value}) | confianza empresarial baja ({value})
advisor.cause.industry_down | queda da produção industrial ({value}) | fall in industrial output ({value}) | caída de la producción industrial ({value})
advisor.cause.unemployment | desemprego em {value} | unemployment at {value} | desempleo en {value}
advisor.cause.primary_deficit | déficit primário de {value} do PIB | primary deficit of {value} of GDP | déficit primario de {value} del PIB
advisor.cause.interest_burden | juros consomem {value} da receita | interest takes {value} of revenue | los intereses consumen {value} de los ingresos
advisor.cause.fx_debt | {value} da dívida em moeda estrangeira | {value} of debt in foreign currency | {value} de la deuda en moneda extranjera
advisor.cause.debt_above_tolerance | dívida acima do que o mercado tolera ({value}) | debt above what markets tolerate ({value}) | deuda por encima de lo que el mercado tolera ({value})
advisor.cause.sector_programs | programas setoriais custam {value} do PIB | sector programmes cost {value} of GDP | programas sectoriales cuestan {value} del PIB
advisor.cause.energy_shortage | falta de energia ({value}) | energy shortfall ({value}) | falta de energía ({value})
advisor.cause.no_new_capacity | nenhuma usina em construção | no power plants under construction | ninguna central en construcción
advisor.cause.drought_hydro | seca reduz a geração hidrelétrica ({value}) | drought cuts hydro output ({value}) | la sequía reduce la generación hidroeléctrica ({value})
advisor.cause.drought | seca ({value}) | drought ({value}) | sequía ({value})
advisor.cause.low_tariff | tarifa de energia abaixo do custo (índice {value}) | energy tariff below cost (index {value}) | tarifa eléctrica por debajo del costo (índice {value})
advisor.cause.fuel_natural_gas | oferta de gás natural em {value} | natural gas availability at {value} | disponibilidad de gas natural en {value}
advisor.cause.fuel_coal | oferta de carvão em {value} | coal availability at {value} | disponibilidad de carbón en {value}
advisor.cause.fuel_oil | oferta de petróleo em {value} | oil availability at {value} | disponibilidad de petróleo en {value}
advisor.cause.fuel_uranium | oferta de urânio em {value} | uranium availability at {value} | disponibilidad de uranio en {value}
advisor.cause.input_resource | falta de {item} (disponível {value}) | shortage of {item} ({value} available) | falta de {item} (disponible {value})
advisor.cause.input_industry | falta de {item} (disponível {value}) | shortage of {item} ({value} available) | falta de {item} (disponible {value})
advisor.cause.poverty | pobreza em {value} | poverty at {value} | pobreza en {value}
advisor.cause.hospital_queues | filas nos hospitais ({value}) | hospital waiting lists ({value}) | listas de espera hospitalarias ({value})
advisor.cause.low_vaccination | cobertura vacinal de {value} | vaccination coverage of {value} | cobertura de vacunación de {value}
advisor.cause.medicine_shortage | medicamentos disponíveis: {value} | medicines available: {value} | medicamentos disponibles: {value}
advisor.cause.weak_police | capacidade policial baixa ({value}) | low police capacity ({value}) | capacidad policial baja ({value})
advisor.cause.organized_crime | crime organizado em {value} | organised crime at {value} | crimen organizado en {value}
advisor.cause.corruption | corrupção em {value} | corruption at {value} | corrupción en {value}
advisor.cause.protests | protestos em {value} | protests at {value} | protestas en {value}
advisor.cause.import_dependence | dependência de importação ({value}) | import dependence ({value}) | dependencia de importaciones ({value})
# --- WORLD AI actions (section 27) ---
ai.action.infra.start | iniciou uma grande obra de infraestrutura | started a major infrastructure project | inició una gran obra de infraestructura
ai.action.infra.cancel | cancelou uma obra | cancelled a project | canceló una obra
ai.action.energy.tariff | reajustou as tarifas de energia | adjusted energy tariffs | reajustó las tarifas eléctricas
ai.action.energy.rationing | decretou racionamento de energia | ordered energy rationing | decretó racionamiento eléctrico
ai.action.energy.retire | desativou usinas antigas | retired old power plants | desactivó centrales antiguas
ai.action.industry.modernize | lançou um plano de modernização industrial | launched an industrial modernisation plan | lanzó un plan de modernización industrial
ai.action.industry.incentive | concedeu incentivos à indústria | granted incentives to industry | concedió incentivos a la industria
ai.action.industry.decommission | fechou capacidade industrial | closed industrial capacity | cerró capacidad industrial
ai.action.industry.state_share | mudou a participação estatal na indústria | changed the state's share in industry | cambió la participación estatal en la industria
ai.action.resource.stock | reforçou estoques estratégicos | built up strategic stocks | reforzó las existencias estratégicas
ai.action.resource.emergency | liberou estoques de emergência | released emergency stocks | liberó existencias de emergencia
ai.action.resource.quota | impôs cota de exportação | imposed an export quota | impuso una cuota de exportación
ai.action.dip.act | tomou uma iniciativa diplomática | took a diplomatic initiative | tomó una iniciativa diplomática
ai.action.dip.tariff | alterou tarifas comerciais | changed trade tariffs | modificó aranceles comerciales
ai.action.org.join | entrou em uma organização internacional | joined an international organisation | ingresó en una organización internacional
ai.action.org.leave | deixou uma organização internacional | left an international organisation | abandonó una organización internacional
ai.action.org.create | fundou uma organização internacional | founded an international organisation | fundó una organización internacional
ai.action.mil.recruit | ampliou o efetivo militar | expanded military personnel | amplió el personal militar
ai.action.mil.exercise | realizou exercícios militares | held military exercises | realizó ejercicios militares
ai.action.mil.modernize | modernizou as forças armadas | modernised its armed forces | modernizó sus fuerzas armadas
ai.action.mil.acquire | adquiriu equipamento militar | acquired military equipment | adquirió equipo militar
ai.action.mil.mobilize | mudou o nível de mobilização | changed its mobilisation level | cambió su nivel de movilización
ai.action.mil.peace_mission | enviou uma missão de paz | sent a peacekeeping mission | envió una misión de paz
ai.action.mil.conflict | entrou em conflito armado | entered an armed conflict | entró en un conflicto armado
ai.action.sec.action | lançou um programa de segurança | launched a security programme | lanzó un programa de seguridad
ai.action.tech.research | priorizou uma nova pesquisa tecnológica | prioritised new technology research | priorizó una nueva investigación tecnológica
ai.action.tech.institution | ampliou instituições de pesquisa | expanded research institutions | amplió instituciones de investigación
ai.action.env.policy | mudou sua política ambiental | changed its environmental policy | cambió su política ambiental
ai.action.minister.appoint | trocou um ministro | replaced a minister | cambió un ministro
act.err_budget | Sem espaço fiscal para esta ação. | No fiscal room for this action. | Sin margen fiscal para esta acción.
act.err_country | País inválido. | Invalid country. | País no válido.
act.err_industry | Indústria inválida ou sem capacidade. | Invalid industry or no capacity. | Industria no válida o sin capacidad.
act.err_resource | Recurso inválido. | Invalid resource. | Recurso no válido.
act.err_unknown | Ação desconhecida. | Unknown action. | Acción desconocida.
# --- politics / elections (section 32) ---
pol.intro | A aprovação muda aos poucos: nova = anterior × persistência + alvo × (1 − persistência). | Approval changes gradually: new = previous × persistence + target × (1 − persistence). | La aprobación cambia poco a poco: nueva = anterior × persistencia + objetivo × (1 − persistencia).
pol.formula | Fatores que empurram a aprovação (pontos percentuais em relação ao início): | Factors pushing approval (percentage points relative to the start): | Factores que empujan la aprobación (puntos porcentuales respecto al inicio):
pol.mode | Modo de jogo | Game mode | Modo de juego
pol.terms | Mandatos cumpridos / limite | Terms served / limit | Mandatos cumplidos / límite
pol.polls | Pesquisas | Polls | Encuestas
pol.poll_chart | Intenção de voto no governo | Vote intention for the government | Intención de voto por el gobierno
pol.poll_line | Última pesquisa: {share} para o governo, margem ±{margin}, {sample} entrevistas (fictícia) | Latest poll: {share} for the government, margin ±{margin}, {sample} interviews (fictional) | Última encuesta: {share} para el gobierno, margen ±{margin}, {sample} entrevistas (ficticia)
pol.last_result | Última eleição ({round}º turno): {result} · comparecimento {turnout} | Last election (round {round}): {result} · turnout {turnout} | Última elección ({round}ª vuelta): {result} · participación {turnout}
pol.you | Governo | Government | Gobierno
pol.campaign | Campanha (ações restantes: {n}) | Campaign (actions left: {n}) | Campaña (acciones restantes: {n})
pol.promises | Promessas de campanha | Campaign promises | Promesas de campaña
pol.promise_balance | Saldo de promessas: {value} (cumpridas menos quebradas) | Promise balance: {value} (kept minus broken) | Saldo de promesas: {value} (cumplidas menos incumplidas)
pol.coalition | Coalizão | Coalition | Coalición
pol.gov_party | Partido do governo: {seats} das cadeiras | Governing party: {seats} of seats | Partido de gobierno: {seats} de los escaños
pol.invite | Convidar | Invite | Invitar
campaign.rally | Comício | Rally | Mitin
campaign.ads | Propaganda | Advertising | Publicidad
campaign.door_to_door | Porta a porta | Door to door | Puerta a puerta
campaign.debate_prep | Preparar debate | Debate preparation | Preparar debate
promise.lower_inflation | Reduzir a inflação | Lower inflation | Reducir la inflación
promise.create_jobs | Criar empregos | Create jobs | Crear empleo
promise.no_tax_increase | Não aumentar impostos | No tax increases | No subir impuestos
promise.fight_corruption | Combater a corrupção | Fight corruption | Combatir la corrupción
promise.reduce_poverty | Reduzir a pobreza | Reduce poverty | Reducir la pobreza
promise.grow_economy | Fazer a economia crescer | Grow the economy | Hacer crecer la economía
factor.base | Base | Baseline | Base
factor.inflation | Inflação | Inflation | Inflación
factor.employment | Emprego | Employment | Empleo
factor.income | Renda | Income | Ingreso
factor.health | Saúde | Health | Salud
factor.education | Educação | Education | Educación
factor.security | Segurança | Security | Seguridad
factor.corruption | Corrupção | Corruption | Corrupción
factor.growth | Crescimento | Growth | Crecimiento
factor.taxes | Impostos | Taxes | Impuestos
factor.promises | Promessas | Promises | Promesas
factor.crises | Crises | Crises | Crisis
factor.freedoms | Liberdades | Freedoms | Libertades
factor.social | Programas sociais | Social programmes | Programas sociales
factor.events | Eventos | Events | Eventos
factor.default | Calote | Default | Impago
factor.protests | Protestos | Protests | Protestas
factor.honeymoon | Lua de mel | Honeymoon | Luna de miel
elec.err_action | Ação de campanha inválida. | Invalid campaign action. | Acción de campaña no válida.
elec.err_not_campaign | A campanha só começa 12 meses antes da eleição. | The campaign only starts 12 months before the election. | La campaña solo empieza 12 meses antes de la elección.
elec.err_no_funds | Limite de ações de campanha atingido. | Campaign action limit reached. | Límite de acciones de campaña alcanzado.
elec.err_party | Partido inválido ou já na coalizão. | Invalid party or already in the coalition. | Partido no válido o ya en la coalición.
elec.err_promise | Promessa inválida. | Invalid promise. | Promesa no válida.
elec.err_promised | Você já fez essa promessa. | You already made that promise. | Ya hizo esa promesa.
politics.campaign_started | A campanha eleitoral começou em {country}. | The election campaign has started in {country}. | Comenzó la campaña electoral en {country}.
politics.debate | Debate na TV: desempenho do governo eleva sua intenção de voto para {share}. | TV debate: the government's performance lifts its vote intention to {share}. | Debate televisivo: el desempeño del gobierno eleva su intención de voto a {share}.
politics.runoff | Nenhum candidato alcançou maioria; haverá segundo turno. | No candidate won a majority; there will be a run-off. | Ningún candidato obtuvo mayoría; habrá segunda vuelta.
politics.term_limit | Limite de mandatos atingido: o governo deixa o poder. | Term limit reached: the government leaves office. | Límite de mandatos alcanzado: el gobierno deja el poder.
politics.foreign_term_limit | {country}: o governo deixa o poder por limite de mandatos. | {country}: the government leaves office due to term limits. | {country}: el gobierno deja el poder por límite de mandatos.
politics.continue_after_election_lost | Você perdeu a eleição, mas pelas regras deste modo continua no comando. | You lost the election, but under this mode's rules you remain in charge. | Perdió la elección, pero según las reglas de este modo sigue al mando.
politics.continue_after_impeached | Você sofreu impeachment, mas pelas regras deste modo continua no comando. | You were impeached, but under this mode's rules you remain in charge. | Fue destituido, pero según las reglas de este modo sigue al mando.
politics.continue_after_regime_collapse | O regime ruiu, mas pelas regras deste modo você continua no comando. | The regime collapsed, but under this mode's rules you remain in charge. | El régimen colapsó, pero según las reglas de este modo sigue al mando.
politics.continue_after_term_limit | Limite de mandatos atingido, mas pelas regras deste modo você continua. | Term limit reached, but under this mode's rules you continue. | Límite de mandatos alcanzado, pero según las reglas de este modo continúa.
gameover.term_limit | Você cumpriu o número máximo de mandatos. | You served the maximum number of terms. | Cumplió el número máximo de mandatos.
# --- news (section 31) ---
news.disclaimer | Notícias fictícias geradas pelos acontecimentos da partida. Não representam fatos reais. | Fictional news generated by events in the match. They do not represent real facts. | Noticias ficticias generadas por los sucesos de la partida. No representan hechos reales.
news.search | Buscar notícias… | Search news… | Buscar noticias…
news.only_mine | Só meu país | My country only | Solo mi país
news.period.-1 | Todo o período | All time | Todo el período
news.period.30 | Últimos 30 dias | Last 30 days | Últimos 30 días
news.period.90 | Últimos 3 meses | Last 3 months | Últimos 3 meses
news.period.365 | Último ano | Last year | Último año
news.cat.all | Todas as categorias | All categories | Todas las categorías
news.cat.economy | Economia | Economy | Economía
news.cat.politics | Política | Politics | Política
news.cat.society | Sociedade | Society | Sociedad
news.cat.health | Saúde | Health | Salud
news.cat.environment | Meio ambiente | Environment | Medio ambiente
news.cat.energy | Energia | Energy | Energía
news.cat.markets | Mercados | Markets | Mercados
news.cat.security | Segurança | Security | Seguridad
news.cat.international | Internacional | International | Internacional
news.cat.technology | Tecnologia | Technology | Tecnología
news.intensity | (intensidade {value}) | (intensity {value}) | (intensidad {value})
news.event_ended | Fim dos efeitos: {event} | Effects over: {event} | Fin de los efectos: {event}
news.ai_action | {country} {action}. | {country} {action}. | {country} {action}.
news.blackout | Apagão em {country}: a oferta de energia não cobriu a demanda. | Blackout in {country}: power supply did not cover demand. | Apagón en {country}: la oferta eléctrica no cubrió la demanda.
news.discovery | Nova jazida de {resource} descoberta em {country}. | New {resource} deposit discovered in {country}. | Nuevo yacimiento de {resource} descubierto en {country}.
news.project_done | Obra concluída em {country}: {type}. | Project completed in {country}: {type}. | Obra terminada en {country}: {type}.
news.tech_done | {country} concluiu a pesquisa: {tech}. | {country} completed research: {tech}. | {country} completó la investigación: {tech}.
news.minister_scandal | Escândalo atinge o ministério: {area}. | Scandal hits the ministry: {area}. | Escándalo golpea al ministerio: {area}.
news.minister_crisis | Crise no ministério: {area}. | Crisis at the ministry: {area}. | Crisis en el ministerio: {area}.
news.ceasefire | Cessar-fogo entre {country} e {other}. | Ceasefire between {country} and {other}. | Alto el fuego entre {country} y {other}.
# --- reports and rankings (section 36) ---
report.intro | Relatórios do seu país com histórico. Valores simulados a partir de dados iniciais públicos. | Reports on your country with history. Values simulated from public starting data. | Informes de su país con historial. Valores simulados a partir de datos iniciales públicos.
report.economic | Econômico | Economic | Económico
report.fiscal | Fiscal | Fiscal | Fiscal
report.social | Social | Social | Social
report.industrial | Industrial | Industrial | Industrial
report.trade | Comercial | Trade | Comercial
report.diplomatic | Diplomático | Diplomatic | Diplomático
report.military | Militar | Military | Militar
report.environmental | Ambiental | Environmental | Ambiental
report.ministerial | Ministerial | Ministerial | Ministerial
report.no_series | Sem histórico para este relatório ainda. | No history for this report yet. | Aún no hay historial para este informe.
report.indicator | Indicador | Indicator | Indicador
range.30d | 30 dias | 30 days | 30 días
range.3m | 3 meses | 3 months | 3 meses
range.6m | 6 meses | 6 months | 6 meses
range.1y | 1 ano | 1 year | 1 año
range.5y | 5 anos | 5 years | 5 años
range.all | Tudo | All | Todo
series.approval | Aprovação | Approval | Aprobación
series.inflation | Inflação | Inflation | Inflación
series.unemployment | Desemprego | Unemployment | Desempleo
series.growth | Crescimento | Growth | Crecimiento
series.debt | Dívida/PIB | Debt/GDP | Deuda/PIB
series.policy_rate | Taxa básica de juros | Policy rate | Tasa de referencia
series.primary_balance | Resultado primário | Primary balance | Resultado primario
series.fx | Câmbio (índice) | Exchange rate (index) | Tipo de cambio (índice)
report.row.gdp | PIB | GDP | PIB
report.row.gdp_per_capita | PIB per capita | GDP per capita | PIB per cápita
report.row.growth | Crescimento | Growth | Crecimiento
report.row.inflation | Inflação | Inflation | Inflación
report.row.unemployment | Desemprego | Unemployment | Desempleo
report.row.policy_rate | Taxa básica | Policy rate | Tasa de referencia
report.row.output_gap | Hiato do produto | Output gap | Brecha del producto
report.row.investment | Investimento (% PIB) | Investment (% GDP) | Inversión (% PIB)
report.row.confidence | Confiança empresarial | Business confidence | Confianza empresarial
report.row.revenue | Receita (% PIB) | Revenue (% GDP) | Ingresos (% PIB)
report.row.expenditure | Despesa (% PIB) | Spending (% GDP) | Gasto (% PIB)
report.row.primary_balance | Resultado primário (% PIB) | Primary balance (% GDP) | Resultado primario (% PIB)
report.row.nominal_balance | Resultado nominal (% PIB) | Overall balance (% GDP) | Resultado nominal (% PIB)
report.row.debt | Dívida (% PIB) | Debt (% GDP) | Deuda (% PIB)
report.row.interest | Juros da dívida (% PIB) | Interest on debt (% GDP) | Intereses de la deuda (% PIB)
report.row.risk_premium | Prêmio de risco | Risk premium | Prima de riesgo
report.row.available_balance | Saldo fiscal disponível | Available fiscal room | Margen fiscal disponible
report.row.sector_spending | Programas setoriais (% PIB) | Sector programmes (% GDP) | Programas sectoriales (% PIB)
report.row.poverty | Pobreza | Poverty | Pobreza
report.row.gini | Gini | Gini | Gini
report.row.hdi | IDH | HDI | IDH
report.row.life_expectancy | Expectativa de vida | Life expectancy | Esperanza de vida
report.row.literacy | Alfabetização | Literacy | Alfabetización
report.row.health_coverage | Cobertura de saúde | Health coverage | Cobertura de salud
report.row.education_quality | Qualidade da educação | Education quality | Calidad educativa
report.row.food_security | Segurança alimentar | Food security | Seguridad alimentaria
report.row.housing_quality | Qualidade da moradia | Housing quality | Calidad de la vivienda
report.row.satisfaction | Satisfação média | Average satisfaction | Satisfacción media
report.row.programs | Programas sociais ativos | Active social programmes | Programas sociales activos
report.row.approval | Aprovação | Approval | Aprobación
report.row.industry_index | Índice industrial | Industry index | Índice industrial
report.row.industry_output | Produção industrial | Industrial output | Producción industrial
report.row.industry_constrained | Setor mais limitado | Most constrained sector | Sector más limitado
report.row.energy_shortage | Déficit de energia | Energy shortage | Déficit de energía
report.row.renewable_share | Parcela renovável | Renewable share | Proporción renovable
report.row.tech_level | Nível tecnológico | Technology level | Nivel tecnológico
report.row.exports | Exportações | Exports | Exportaciones
report.row.imports | Importações | Imports | Importaciones
report.row.current_account | Conta corrente (% PIB) | Current account (% GDP) | Cuenta corriente (% PIB)
report.row.reserves | Reservas | Reserves | Reservas
report.row.commodity_balance | Saldo de commodities | Commodity balance | Saldo de materias primas
report.row.market_access | Acesso a mercados | Market access | Acceso a mercados
report.row.influence | Influência | Influence | Influencia
report.row.treaties | Tratados | Treaties | Tratados
report.row.organizations | Organizações | Organisations | Organizaciones
report.row.sanctions_received | Sanções recebidas | Sanctions received | Sanciones recibidas
report.row.power | Capacidade militar | Military capacity | Capacidad militar
report.row.military_budget | Orçamento militar (% PIB) | Military budget (% GDP) | Presupuesto militar (% PIB)
report.row.mobilized | Mobilização | Mobilisation | Movilización
report.row.threat | Nível de ameaça | Threat level | Nivel de amenaza
report.row.conflicts | Conflitos ativos | Active conflicts | Conflictos activos
report.row.emissions | Emissões | Emissions | Emisiones
report.row.pm25 | Poluição do ar (PM2,5) | Air pollution (PM2.5) | Contaminación del aire (PM2,5)
report.row.forest | Cobertura florestal | Forest cover | Cobertura forestal
report.row.water_stress | Estresse hídrico | Water stress | Estrés hídrico
report.row.temp_anomaly | Anomalia de temperatura | Temperature anomaly | Anomalía de temperatura
rank.intro | Classificações entre os 195 países, calculadas a partir do estado atual da simulação. | Rankings among the 195 countries, computed from the current simulation state. | Clasificaciones entre los 195 países, calculadas a partir del estado actual de la simulación.
rank.your_position | Seu país: {rank}º de {total} | Your country: #{rank} of {total} | Su país: {rank}º de {total}
rank.country | País | Country | País
rank.click_to_compare | Toque em um país para adicioná-lo à comparação. | Tap a country to add it to the comparison. | Toque un país para añadirlo a la comparación.
rank.compare | Comparação ({n} de {max}) | Comparison ({n} of {max}) | Comparación ({n} de {max})
rank.gdp_per_capita | PIB per capita | GDP per capita | PIB per cápita
rank.exports | Exportações | Exports | Exportaciones
rank.reserves | Reservas | Reserves | Reservas
rank.industry | Capacidade industrial | Industrial capacity | Capacidad industrial
rank.technology | Tecnologia | Technology | Tecnología
rank.influence | Influência diplomática | Diplomatic influence | Influencia diplomática
rank.quality_of_life | Qualidade de vida | Quality of life | Calidad de vida
rank.sustainability | Sustentabilidade | Sustainability | Sostenibilidad
""")
