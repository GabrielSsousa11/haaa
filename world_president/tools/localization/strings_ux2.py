"""Presidential Experience 2.0 strings (shell, cabinet, departments, indicator
pages, map, advisor, more, achievements). Format: key | pt_BR | en | es"""
from table import parse

S = parse(r"""
# --- common ---
common.cancel | Cancelar | Cancel | Cancelar
common.show_more | Mostrar mais ({n}) | Show more ({n}) | Mostrar más ({n})
common.sort_by | Ordenar por | Sort by | Ordenar por
common.sort_direction | Inverter ordem | Reverse order | Invertir orden
common.tap_to_type | Toque para digitar um valor exato | Tap to type an exact value | Toque para escribir un valor exacto
common.decrease | Diminuir | Decrease | Disminuir
common.increase | Aumentar | Increase | Aumentar
common.choose_country | Escolher país | Choose country | Elegir país
common.refine_search | Digite para refinar a busca… | Type to refine the search… | Escriba para refinar la búsqueda…
unit.tri_short | tri | tn | bill.
unit.bi_short | bi | bn | mil M
unit.mi_short | mi | M | M
chart.range_12 | 1 ano | 1 year | 1 año
chart.range_36 | 3 anos | 3 years | 3 años
chart.range_0 | Tudo | All | Todo
chart.target | Meta {value} | Target {value} | Meta {value}
# --- bottom navigation ---
tab.home | Início | Home | Inicio
tab.map | Mapa | Map | Mapa
tab.news | Notícias | News | Noticias
tab.advisor | Assessor | Advisor | Asesor
tab.more | Mais | More | Más
# --- shell ---
shell.pause | Pausar | Pause | Pausar
shell.play | Continuar | Continue | Continuar
shell.paused | Pausado | Paused | Pausado
shell.search | Buscar funções | Search features | Buscar funciones
shell.no_results | Nada encontrado. | Nothing found. | No se encontró nada.
shell.favorite | Adicionar aos favoritos | Add to favourites | Añadir a favoritos
shell.unfavorite | Remover dos favoritos | Remove from favourites | Quitar de favoritos
shell.fav_added | Adicionado aos favoritos do gabinete. | Added to the cabinet favourites. | Añadido a los favoritos del gabinete.
shell.fav_removed | Removido dos favoritos. | Removed from favourites. | Quitado de favoritos.
shell.auto_paused | Tempo pausado enquanto você decide. | Time paused while you decide. | Tiempo en pausa mientras decide.
shell.leave | Sair para o menu | Leave to menu | Salir al menú
shell.leave_text | A partida continua salva no salvamento automático mais recente. Salve antes se quiser guardar o progresso atual. | The match remains in the latest autosave. Save first if you want to keep the current progress. | La partida queda en el autoguardado más reciente. Guarde antes si quiere conservar el progreso actual.
# --- cabinet (home) ---
home.approval | Aprovação do governo | Government approval | Aprobación del gobierno
home.popularity | Popularidade | Popularity | Popularidad
home.trend_up | Em alta: {value} no último mês | Rising: {value} in the last month | En alza: {value} en el último mes
home.trend_down | Em queda: {value} no último mês | Falling: {value} in the last month | En baja: {value} en el último mes
home.trend_flat | Estável no último mês | Stable in the last month | Estable en el último mes
home.decisions_pending | {n} decisão(ões) aguardando você | {n} decision(s) waiting for you | {n} decisión(es) esperándole
home.decide_now | Decidir agora | Decide now | Decidir ahora
home.all_alerts | Ver todos os alertas | See all alerts | Ver todas las alertas
home.indicators | Indicadores | Indicators | Indicadores
home.departments | Departamentos | Departments | Departamentos
home.favorites | Favoritos | Favourites | Favoritos
home.recent | Recentes | Recent | Recientes
# --- departments ---
dept.economy | Economia | Economy | Economía
dept.government | Governo | Government | Gobierno
dept.society | Sociedade | Society | Sociedad
dept.industry | Indústria e Comércio | Industry and Trade | Industria y Comercio
dept.diplomacy | Diplomacia | Diplomacy | Diplomacia
dept.defense | Defesa e Segurança | Defence and Security | Defensa y Seguridad
dept.infra | Infraestrutura | Infrastructure | Infraestructura
dept.tech | Tecnologia e Desenvolvimento | Technology and Development | Tecnología y Desarrollo
deptdesc.economy | Panorama econômico, orçamento, impostos, dívida, Banco Central e relatórios. | Economic overview, budget, taxes, debt, central bank and reports. | Panorama económico, presupuesto, impuestos, deuda, banco central e informes.
deptdesc.government | Gabinete, decisões pendentes, política, eleições, ministérios e leis. | Cabinet, pending decisions, politics, elections, ministries and laws. | Gabinete, decisiones pendientes, política, elecciones, ministerios y leyes.
deptdesc.society | Programas sociais, saúde, educação, pobreza e emprego. | Social programmes, health, education, poverty and jobs. | Programas sociales, salud, educación, pobreza y empleo.
deptdesc.industry | Indústria, comércio exterior e recursos naturais. | Industry, foreign trade and natural resources. | Industria, comercio exterior y recursos naturales.
deptdesc.diplomacy | Relações internacionais, países do mundo e rankings. | International relations, world countries and rankings. | Relaciones internacionales, países del mundo y rankings.
deptdesc.defense | Forças armadas, segurança pública e inteligência. | Armed forces, public security and intelligence. | Fuerzas armadas, seguridad pública e inteligencia.
deptdesc.infra | Obras públicas, transporte, saneamento e energia. | Public works, transport, sanitation and energy. | Obras públicas, transporte, saneamiento y energía.
deptdesc.tech | Pesquisa, inovação, tecnologia e meio ambiente. | Research, innovation, technology and the environment. | Investigación, innovación, tecnología y medio ambiente.
dept.rank | {rank}º de {total} | #{rank} of {total} | {rank}º de {total}
dept.target | Meta: {value} | Target: {value} | Meta: {value}
dept.fiscal_room | Espaço fiscal disponível | Available fiscal room | Espacio fiscal disponible
dept.legislative_support | Apoio no Legislativo | Legislative support | Apoyo legislativo
dept.next_election | Próxima eleição | Next election | Próxima elección
dept.months | em {n} meses | in {n} months | en {n} meses
dept.pending_decisions | Decisões pendentes | Pending decisions | Decisiones pendientes
dept.poverty | Pobreza | Poverty | Pobreza
dept.life_expectancy | Expectativa de vida | Life expectancy | Esperanza de vida
dept.industry_index | Produção industrial (início = 100) | Industrial output (start = 100) | Producción industrial (inicio = 100)
dept.exports | Exportações | Exports | Exportaciones
dept.reserves | Reservas internacionais | International reserves | Reservas internacionales
dept.influence | Influência internacional | International influence | Influencia internacional
dept.partners | Parceiros diplomáticos | Diplomatic partners | Socios diplomáticos
dept.military | Poder militar | Military power | Poder militar
dept.crime | Criminalidade | Crime | Criminalidad
dept.reserve_margin | Margem de reserva elétrica | Power reserve margin | Margen de reserva eléctrica
dept.renewables | Energia renovável | Renewable energy | Energía renovable
dept.projects | Obras em andamento | Projects under way | Obras en curso
dept.tech_level | Nível tecnológico | Technology level | Nivel tecnológico
dept.sustainability | Sustentabilidade | Sustainability | Sostenibilidad
dept.no_alerts | Nenhum alerta neste departamento. | No alerts in this department. | Sin alertas en este departamento.
dept.areas | Áreas do departamento | Department areas | Áreas del departamento
# --- indicators ---
metric.approval | Aprovação | Approval | Aprobación
metric.gdp | PIB | GDP | PIB
metric.growth | Crescimento (12 meses) | Growth (12 months) | Crecimiento (12 meses)
metric.inflation | Inflação (12 meses) | Inflation (12 months) | Inflación (12 meses)
metric.unemployment | Desemprego | Unemployment | Desempleo
metric.debt | Dívida pública (% PIB) | Public debt (% GDP) | Deuda pública (% PIB)
metric.policy_rate | Taxa de juros básica | Policy rate | Tasa de interés oficial
metric.balance | Saldo primário (% PIB) | Primary balance (% GDP) | Saldo primario (% PIB)
metric.vs_last_month | {value} vs. mês anterior | {value} vs. last month | {value} vs. mes anterior
metric.target | Meta | Target | Meta
metric.expected | Expectativa | Expectations | Expectativas
metric.history | Histórico | History | Historial
metric.projection | Projeção sem novas medidas | Outlook without new measures | Proyección sin nuevas medidas
metric.calc_projection | Calcular projeção para 12 meses | Calculate 12-month outlook | Calcular proyección a 12 meses
metric.now | Hoje | Today | Hoy
metric.in_12m | Em 12 meses | In 12 months | En 12 meses
metric.projection_note | Cenário central da própria simulação, sem choques aleatórios e sem novas decisões. Não é previsão oficial. | Central path of the simulation itself, without random shocks or new decisions. Not an official forecast. | Escenario central de la propia simulación, sin choques aleatorios ni nuevas decisiones. No es un pronóstico oficial.
metric.causes | Causas identificadas | Identified causes | Causas identificadas
metric.no_pressure | O WORLD ADVISOR não identifica pressão relevante neste indicador agora. | WORLD ADVISOR finds no relevant pressure on this indicator right now. | WORLD ADVISOR no identifica presión relevante en este indicador ahora.
metric.effects | Efeitos típicos | Typical effects | Efectos típicos
metric.rounding_note | Valor exato da simulação. Nas telas, os números são arredondados apenas para exibição. | Exact simulation value. On screens, numbers are rounded for display only. | Valor exacto de la simulación. En pantalla, los números se redondean solo para mostrarlos.
metricdesc.approval | Parcela da população que aprova o governo. | Share of the population approving of the government. | Proporción de la población que aprueba el gobierno.
metricdesc.gdp | Valor anual de tudo o que o país produz, em dólares correntes. | Annual value of everything the country produces, in current dollars. | Valor anual de todo lo que produce el país, en dólares corrientes.
metricdesc.growth | Variação do PIB real nos últimos 12 meses. | Change in real GDP over the last 12 months. | Variación del PIB real en los últimos 12 meses.
metricdesc.inflation | Alta dos preços ao consumidor nos últimos 12 meses. | Rise in consumer prices over the last 12 months. | Alza de los precios al consumidor en los últimos 12 meses.
metricdesc.unemployment | Parcela da força de trabalho sem emprego. | Share of the labour force without a job. | Proporción de la fuerza laboral sin empleo.
metricdesc.debt | Dívida bruta do governo em relação ao PIB. | Gross government debt relative to GDP. | Deuda bruta del gobierno en relación con el PIB.
metricdesc.policy_rate | Taxa definida pelo Banco Central para controlar a inflação. | Rate set by the central bank to control inflation. | Tasa fijada por el banco central para controlar la inflación.
metricdesc.balance | Receitas menos despesas do governo, sem contar juros da dívida. | Government revenue minus spending, excluding interest on debt. | Ingresos menos gastos del gobierno, sin contar intereses de la deuda.
metricfx.approval | Aprovação alta facilita aprovar leis e vencer eleições; aprovação baixa aumenta protestos e o risco de perder o cargo. | High approval makes laws and elections easier; low approval raises protests and the risk of losing office. | Una aprobación alta facilita aprobar leyes y ganar elecciones; una baja aumenta las protestas y el riesgo de perder el cargo.
metricfx.gdp | Um PIB maior amplia a arrecadação e o peso internacional do país. | A larger GDP raises tax revenue and the country's international weight. | Un PIB mayor amplía la recaudación y el peso internacional del país.
metricfx.growth | Crescimento gera empregos e receita; crescimento acima do potencial pode pressionar a inflação. | Growth creates jobs and revenue; growth above potential can push up inflation. | El crecimiento genera empleo e ingresos; por encima del potencial puede presionar la inflación.
metricfx.inflation | Inflação alta corrói salários, reduz a aprovação e leva o Banco Central a subir juros. | High inflation erodes wages, lowers approval and leads the central bank to raise rates. | Una inflación alta erosiona salarios, reduce la aprobación y lleva al banco central a subir tasas.
metricfx.unemployment | Desemprego alto reduz renda, consumo e aprovação, e aumenta gastos sociais. | High unemployment cuts income, consumption and approval, and raises social spending. | Un desempleo alto reduce ingresos, consumo y aprobación, y aumenta el gasto social.
metricfx.debt | Dívida alta eleva o prêmio de risco e os juros pagos, reduzindo o espaço para gastar. | High debt raises the risk premium and interest costs, reducing room to spend. | Una deuda alta eleva la prima de riesgo y los intereses, reduciendo el margen para gastar.
metricfx.policy_rate | Juros altos esfriam a inflação mas freiam crédito, investimento e crescimento. | High rates cool inflation but slow credit, investment and growth. | Tasas altas enfrían la inflación pero frenan crédito, inversión y crecimiento.
metricfx.balance | Déficits seguidos aumentam a dívida; superávits a reduzem, mas exigem cortes ou impostos. | Repeated deficits increase debt; surpluses reduce it but require cuts or taxes. | Déficits seguidos aumentan la deuda; los superávits la reducen pero exigen recortes o impuestos.
# --- map ---
map.country | País | Country | País
map.back_cabinet | Voltar ao gabinete | Back to cabinet | Volver al gabinete
map.layers | Camadas do mapa | Map layers | Capas del mapa
map.zoom_in | Aproximar | Zoom in | Acercar
map.zoom_out | Afastar | Zoom out | Alejar
map.center | Centralizar no meu país | Centre on my country | Centrar en mi país
map.legend | Mostrar/ocultar legenda | Show/hide legend | Mostrar/ocultar leyenda
map.relation | Relação | Relation | Relación
map.rel_good | boa | good | buena
map.rel_neutral | neutra | neutral | neutral
map.rel_bad | tensa | tense | tensa
map.stability | Estabilidade política | Political stability | Estabilidad política
map.details | Ver detalhes | See details | Ver detalles
# --- advisor ---
advgroup.all | Todos | All | Todos
advgroup.critical | Críticas | Critical | Críticas
advgroup.important | Importantes | Important | Importantes
advgroup.opportunity | Oportunidades | Opportunities | Oportunidades
advgroup.info | Informativas | Informational | Informativas
advgroup.empty_critical | Nenhum problema crítico. | No critical problems. | Ningún problema crítico.
advgroup.empty_important | Nenhum ponto importante pendente. | No important issues pending. | Ningún punto importante pendiente.
advgroup.empty_opportunity | Nenhuma oportunidade clara no momento. | No clear opportunity right now. | Ninguna oportunidad clara por ahora.
advgroup.empty_info | Sem informações adicionais. | No additional information. | Sin información adicional.
advisor.consequence | Consequência se nada for feito | Consequence if nothing is done | Consecuencia si no se hace nada
advisor.recommendation | Ação sugerida | Suggested action | Acción sugerida
advisor.open_dept | Ir para {dept} | Go to {dept} | Ir a {dept}
advisor.method_note | O WORLD ADVISOR usa regras fixas sobre os números da simulação; não usa IA externa nem internet. | WORLD ADVISOR uses fixed rules on the simulation's numbers; no external AI or internet. | WORLD ADVISOR usa reglas fijas sobre los números de la simulación; sin IA externa ni internet.
advisor.inflation_high.consequence | Perda de poder de compra, queda da aprovação e juros mais altos. | Loss of purchasing power, falling approval and higher rates. | Pérdida de poder adquisitivo, caída de la aprobación y tasas más altas.
advisor.inflation_high.action | Conter gastos, rever subsídios ou apoiar a alta de juros do Banco Central. | Restrain spending, review subsidies or support the central bank's rate rise. | Contener el gasto, revisar subsidios o apoyar la suba de tasas del banco central.
advisor.unemployment_high.consequence | Menos renda e consumo, mais gastos sociais e queda da aprovação. | Less income and consumption, more social spending and lower approval. | Menos ingresos y consumo, más gasto social y menor aprobación.
advisor.unemployment_high.action | Investir em obras e qualificação ou estimular setores com capacidade ociosa. | Invest in works and training or stimulate sectors with idle capacity. | Invertir en obras y capacitación o estimular sectores con capacidad ociosa.
advisor.debt_pressure.consequence | Juros mais altos, risco de crise da dívida e menos espaço no orçamento. | Higher rates, risk of a debt crisis and less room in the budget. | Tasas más altas, riesgo de crisis de deuda y menos margen presupuestario.
advisor.debt_pressure.action | Reduzir o déficit primário com cortes graduais ou aumento de receita. | Reduce the primary deficit through gradual cuts or higher revenue. | Reducir el déficit primario con recortes graduales o más ingresos.
advisor.energy_tight.consequence | Apagões, indústria parada e pressão sobre preços. | Blackouts, idle industry and price pressure. | Apagones, industria parada y presión sobre precios.
advisor.energy_tight.action | Construir geração e transmissão ou importar energia. | Build generation and transmission or import power. | Construir generación y transmisión o importar energía.
advisor.industry_inputs.consequence | Queda da produção industrial e das exportações. | Falling industrial output and exports. | Caída de la producción industrial y de las exportaciones.
advisor.industry_inputs.action | Garantir insumos via comércio, recursos ou estoques estratégicos. | Secure inputs through trade, resources or strategic stocks. | Asegurar insumos mediante comercio, recursos o reservas estratégicas.
advisor.food_insecurity.consequence | Fome, protestos e queda da saúde da população. | Hunger, protests and worse public health. | Hambre, protestas y peor salud de la población.
advisor.food_insecurity.action | Ampliar programas sociais ou a oferta de alimentos. | Expand social programmes or the food supply. | Ampliar programas sociales o la oferta de alimentos.
advisor.segment_unhappy.consequence | Protestos e perda de apoio desse grupo nas eleições. | Protests and loss of this group's support at elections. | Protestas y pérdida del apoyo de este grupo en las elecciones.
advisor.segment_unhappy.action | Rever as medidas que afetam esse grupo ou negociar com ele. | Review the measures affecting this group or negotiate with it. | Revisar las medidas que afectan a este grupo o negociar con él.
advisor.epidemic.consequence | Mortes, sobrecarga dos hospitais e queda da produção. | Deaths, overloaded hospitals and lower output. | Muertes, hospitales saturados y menor producción.
advisor.epidemic.action | Reforçar o orçamento da saúde e a vacinação. | Strengthen the health budget and vaccination. | Reforzar el presupuesto de salud y la vacunación.
advisor.crime_high.consequence | Insegurança, queda da aprovação e menos investimento. | Insecurity, lower approval and less investment. | Inseguridad, menor aprobación y menos inversión.
advisor.crime_high.action | Investir em segurança pública e em programas sociais preventivos. | Invest in public security and preventive social programmes. | Invertir en seguridad pública y programas sociales preventivos.
advisor.import_price.consequence | Inflação importada e déficit externo maior. | Imported inflation and a larger external deficit. | Inflación importada y mayor déficit externo.
advisor.import_price.action | Diversificar fornecedores ou estimular a produção local. | Diversify suppliers or stimulate local production. | Diversificar proveedores o estimular la producción local.
advisor.events_pending.consequence | Sem resposta, o evento segue causando danos. | Without a response, the event keeps causing damage. | Sin respuesta, el evento sigue causando daños.
advisor.events_pending.action | Escolher uma resposta no gabinete. | Choose a response in the cabinet. | Elegir una respuesta en el gabinete.
advisor.approval_low.consequence | Dificuldade para aprovar leis e risco de perder a eleição ou o cargo. | Difficulty passing laws and risk of losing the election or office. | Dificultad para aprobar leyes y riesgo de perder la elección o el cargo.
advisor.approval_low.action | Priorizar inflação, emprego e serviços públicos; evitar medidas impopulares agora. | Prioritise inflation, jobs and public services; avoid unpopular measures now. | Priorizar inflación, empleo y servicios públicos; evitar medidas impopulares ahora.
advfact.fiscal_room | Espaço fiscal: até {value} antes de ultrapassar o déficit que o mercado aceita. | Fiscal room: up to {value} before exceeding the deficit markets accept. | Espacio fiscal: hasta {value} antes de superar el déficit que el mercado acepta.
advfact.fiscal_room.action | Use com cuidado em investimentos com retorno, como infraestrutura e educação. | Use it carefully on investments with returns, such as infrastructure and education. | Úselo con cuidado en inversiones con retorno, como infraestructura y educación.
advfact.rate_room | Inflação de {value}, abaixo da meta de {target}, com desemprego acima do natural. | Inflation at {value}, below the {target} target, with unemployment above its natural level. | Inflación de {value}, por debajo de la meta de {target}, con desempleo sobre el natural.
advfact.rate_room.action | Há espaço para reduzir os juros e estimular o emprego. | There is room to cut rates and support jobs. | Hay margen para bajar tasas y estimular el empleo.
advfact.political_capital | Aprovação de {value}: momento favorável no Legislativo. | Approval at {value}: a favourable moment in the legislature. | Aprobación de {value}: momento favorable en el Legislativo.
advfact.political_capital.action | Bom momento para propor reformas difíceis. | A good moment to propose difficult reforms. | Buen momento para proponer reformas difíciles.
advfact.election | Próxima eleição em {months} meses. | Next election in {months} months. | Próxima elección en {months} meses.
advfact.projects | {n} obra(s) em andamento. | {n} project(s) under way. | {n} obra(s) en curso.
advfact.challenge | Desafio “{name}” até {date}. | Challenge “{name}” until {date}. | Desafío “{name}” hasta {date}.
# --- more ---
nav.history | Histórico | History | Historial
nav.achievements | Conquistas | Achievements | Logros
nav.store | Loja | Store | Tienda
nav.themes | Temas | Themes | Temas
nav.save | Salvamento | Saving | Guardado
nav.main_menu | Menu principal | Main menu | Menú principal
nav.country | País | Country | País
navdesc.history | Comparação com o início do mandato e decisões tomadas | Comparison with the start of the term and decisions taken | Comparación con el inicio del mandato y decisiones tomadas
navdesc.achievements | Marcos alcançados nesta partida | Milestones reached in this match | Hitos alcanzados en esta partida
navdesc.store | Tudo no jogo é gratuito | Everything in the game is free | Todo en el juego es gratuito
navdesc.themes | Aparência do jogo (todos gratuitos) | Game appearance (all free) | Apariencia del juego (todos gratuitos)
navdesc.save | Salvar, carregar e exportar partidas | Save, load and export matches | Guardar, cargar y exportar partidas
navdesc.main_menu | Sair da partida atual | Leave the current match | Salir de la partida actual
more.free_note | Sem anúncios e sem compras: todo o conteúdo é gratuito. | No ads and no purchases: all content is free. | Sin anuncios ni compras: todo el contenido es gratuito.
store.all_free | Tudo é gratuito | Everything is free | Todo es gratuito
store.note | Não há itens pagos nem anúncios. Todos os temas e modos já estão liberados. | There are no paid items or ads. All themes and modes are already unlocked. | No hay artículos de pago ni anuncios. Todos los temas y modos ya están desbloqueados.
store.free | Grátis | Free | Gratis
themes.note | Trocar o tema não reinicia a partida. | Changing the theme does not restart the match. | Cambiar el tema no reinicia la partida.
history.at_start | No início: {value} | At start: {value} | Al inicio: {value}
history.decisions | Decisões do governo | Government decisions | Decisiones del gobierno
history.empty | Nenhuma decisão registrada ainda. | No decisions recorded yet. | Ninguna decisión registrada todavía.
save.overwrite_title | Substituir salvamento? | Overwrite save? | ¿Reemplazar guardado?
save.overwrite_text | O conteúdo deste espaço será substituído pela partida atual. | This slot's content will be replaced by the current match. | El contenido de este espacio será reemplazado por la partida actual.
save.load_confirm | O progresso não salvo da partida atual será perdido. | Unsaved progress of the current match will be lost. | Se perderá el progreso no guardado de la partida actual.
save.delete_confirm | Este salvamento será apagado definitivamente. | This save will be deleted permanently. | Este guardado se eliminará definitivamente.
# --- achievements ---
ach.progress | {n} de {total} conquistas | {n} of {total} achievements | {n} de {total} logros
ach.unlocked_on | Conquistada em {date} | Unlocked on {date} | Obtenido el {date}
ach.first_month | Primeiro mês | First month | Primer mes
ach.first_month.desc | Complete o primeiro mês de governo. | Complete your first month in office. | Complete el primer mes de gobierno.
ach.first_year | Primeiro ano | First year | Primer año
ach.first_year.desc | Complete um ano de governo. | Complete one year in office. | Complete un año de gobierno.
ach.full_term | Mandato completo | Full term | Mandato completo
ach.full_term.desc | Governe por um mandato inteiro. | Govern for a full term. | Gobierne durante un mandato completo.
ach.approval_60 | Governo popular | Popular government | Gobierno popular
ach.approval_60.desc | Alcance 60% de aprovação. | Reach 60% approval. | Alcance 60% de aprobación.
ach.inflation_on_target | Inflação na meta | Inflation on target | Inflación en la meta
ach.inflation_on_target.desc | Após 6 meses, mantenha a inflação a até 1 p.p. da meta. | After 6 months, keep inflation within 1 pp of the target. | Tras 6 meses, mantenga la inflación a 1 p.p. de la meta.
ach.growth_3 | Economia em expansão | Growing economy | Economía en expansión
ach.growth_3.desc | Após um ano, cresça 3% ou mais em 12 meses. | After a year, grow 3% or more over 12 months. | Tras un año, crezca 3% o más en 12 meses.
ach.low_unemployment | Pleno emprego | Full employment | Pleno empleo
ach.low_unemployment.desc | Leve o desemprego ao nível natural da economia. | Bring unemployment down to its natural level. | Lleve el desempleo a su nivel natural.
ach.debt_down | Contas em ordem | Sound finances | Cuentas en orden
ach.debt_down.desc | Reduza a dívida em 5 p.p. do PIB desde o início do mandato. | Cut debt by 5 pp of GDP since the start of the term. | Reduzca la deuda 5 p.p. del PIB desde el inicio del mandato.
ach.hdi_up | Desenvolvimento humano | Human development | Desarrollo humano
ach.hdi_up.desc | Aumente o IDH em 0,01 desde o início do mandato. | Raise HDI by 0.01 since the start of the term. | Aumente el IDH en 0,01 desde el inicio del mandato.
ach.active_government | Governo ativo | Active government | Gobierno activo
ach.active_government.desc | Tome 10 decisões de governo. | Take 10 government decisions. | Tome 10 decisiones de gobierno.
ach.builder | Construtor | Builder | Constructor
ach.builder.desc | Tenha uma obra pública em andamento. | Have a public works project under way. | Tenga una obra pública en curso.
# --- settings ---
settings.ui_size | Tamanho da interface | Interface size | Tamaño de la interfaz
settings.pause_on_editors | Pausar o tempo ao abrir editores de decisões | Pause time when opening decision editors | Pausar el tiempo al abrir editores de decisiones
uisize.compact | Compacto | Compact | Compacto
uisize.default | Padrão | Default | Estándar
uisize.comfortable | Confortável | Comfortable | Cómodo
uisize.large | Grande | Large | Grande
uisize.extra_large | Extra grande | Extra large | Extra grande
""")

S.update(parse(r"""
home.title | Gabinete presidencial | Presidential cabinet | Gabinete presidencial
editor.confirm_text | A proposta será enviada com os valores escolhidos. O tempo fica pausado enquanto você confirma. | The proposal will be sent with the chosen values. Time stays paused while you confirm. | La propuesta se enviará con los valores elegidos. El tiempo queda en pausa mientras confirma.
"""))

S.update(parse(r"""
metric.stable | Estável vs. mês anterior | Stable vs. last month | Estable vs. mes anterior
"""))

S.update(parse(r"""
nav.social_editor | Novo programa social | New social programme | Nuevo programa social
navdesc.social_editor | Beneficiários, valor, custo, financiamento e impactos | Beneficiaries, value, cost, funding and impacts | Beneficiarios, valor, costo, financiamiento e impactos
society.editor_intro | Defina quem recebe, quanto recebe e como será pago. O custo é recalculado a cada ajuste. | Define who receives, how much and how it is paid for. The cost is recalculated with every change. | Defina quién recibe, cuánto y cómo se paga. El costo se recalcula con cada ajuste.
society.section_program | Programa | Programme | Programa
society.section_beneficiaries | Beneficiários e regras | Beneficiaries and rules | Beneficiarios y reglas
society.section_value | Valor do benefício | Benefit value | Valor del beneficio
society.section_cost | Custo | Cost | Costo
society.section_funding | Financiamento | Funding | Financiamiento
society.section_impact | Impactos projetados | Projected impacts | Impactos proyectados
society.eligible_now | Pessoas elegíveis com as regras atuais: {n} | People eligible under the current rules: {n} | Personas elegibles con las reglas actuales: {n}
society.cost_monthly | Custo mensal | Monthly cost | Costo mensual
society.cost_annual | Custo anual | Annual cost | Costo anual
society.cost_admin | Custo administrativo (anual) | Administrative cost (annual) | Costo administrativo (anual)
society.cost_gdp | Custo anual / PIB | Annual cost / GDP | Costo anual / PIB
editor.preview_impact | Ver impacto projetado | Preview projected impact | Ver impacto proyectado
editor.discard | Descartar alterações | Discard changes | Descartar cambios
cb.confirm_rate | Pedir ao Banco Central juros de {value}. O efeito sobre a inflação leva meses. | Ask the central bank for a {value} rate. The effect on inflation takes months. | Pedir al banco central una tasa de {value}. El efecto sobre la inflación tarda meses.
"""))
