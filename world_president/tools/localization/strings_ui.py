"""Milestone 2 UI strings: navigation, dashboard, settings, modes, tutorial,
glossary and encyclopedia. Format: key | pt_BR | en | es"""
from table import parse

S = parse(r"""
# --- navigation (section 34) ---
navcat.government | Governo | Government | Gobierno
navcat.economy | Economia | Economy | Economía
navcat.society | Sociedade | Society | Sociedad
navcat.world | Mundo | World | Mundo
navcat.analysis | Análise | Analysis | Análisis
navcat.system | Sistema | System | Sistema
nav.home | Início | Home | Inicio
nav.cabinet | Gabinete | Cabinet | Gabinete
nav.map | Mapa mundial | World map | Mapa mundial
nav.economy | Economia | Economy | Economía
nav.budget | Orçamento | Budget | Presupuesto
nav.central_bank | Banco Central | Central Bank | Banco Central
nav.politics | Política | Politics | Política
nav.ministries | Ministérios | Ministries | Ministerios
nav.laws | Leis e projetos | Laws and bills | Leyes y proyectos
nav.society | Sociedade | Society | Sociedad
nav.health | Saúde | Health | Salud
nav.education | Educação | Education | Educación
nav.industry | Indústria | Industry | Industria
nav.resources | Recursos | Resources | Recursos
nav.energy | Energia | Energy | Energía
nav.infrastructure | Infraestrutura | Infrastructure | Infraestructura
nav.trade | Comércio | Trade | Comercio
nav.diplomacy | Diplomacia | Diplomacy | Diplomacia
nav.defense | Defesa | Defence | Defensa
nav.security | Segurança | Security | Seguridad
nav.intelligence | Inteligência | Intelligence | Inteligencia
nav.technology | Tecnologia | Technology | Tecnología
nav.environment | Meio ambiente | Environment | Medio ambiente
nav.news | WORLD NEWS | WORLD NEWS | WORLD NEWS
nav.world | Panorama mundial | World overview | Panorama mundial
nav.rankings | Rankings | Rankings | Rankings
nav.reports | Relatórios | Reports | Informes
nav.diagnostics | Diagnóstico | Diagnostics | Diagnóstico
nav.settings | Configurações | Settings | Ajustes
nav.help | Tutorial e ajuda | Tutorial and help | Tutorial y ayuda
navdesc.home | Mapa e decisões do gabinete | Map and cabinet decisions | Mapa y decisiones del gabinete
navdesc.cabinet | Decisões pendentes, conselheiro e mandato | Pending decisions, advisor and term | Decisiones pendientes, asesor y mandato
navdesc.map | Mapa com camadas e dados por país | Map with layers and country data | Mapa con capas y datos por país
navdesc.economy | PIB, emprego, inflação e projeções | GDP, jobs, inflation and projections | PIB, empleo, inflación y proyecciones
navdesc.budget | Impostos, gastos, déficit e dívida | Taxes, spending, deficit and debt | Impuestos, gasto, déficit y deuda
navdesc.central_bank | Juros, câmbio e reservas | Interest rates, exchange rate and reserves | Tasas de interés, tipo de cambio y reservas
navdesc.politics | Aprovação, pesquisas, eleições, campanha e coalizão | Approval, polls, elections, campaign and coalition | Aprobación, encuestas, elecciones, campaña y coalición
navdesc.ministries | Ministros, competência, lealdade e riscos | Ministers, competence, loyalty and risks | Ministros, competencia, lealtad y riesgos
navdesc.laws | Projetos de lei no parlamento | Bills in parliament | Proyectos de ley en el parlamento
navdesc.society | Segmentos sociais e programas sociais | Social groups and social programmes | Segmentos sociales y programas sociales
navdesc.health | Hospitais, profissionais, vacinação e filas | Hospitals, staff, vaccination and waiting lists | Hospitales, personal, vacunación y listas de espera
navdesc.education | Escolas, professores, evasão e pesquisa | Schools, teachers, dropout and research | Escuelas, docentes, abandono e investigación
navdesc.industry | Setores industriais, insumos e capacidade | Industrial sectors, inputs and capacity | Sectores industriales, insumos y capacidad
navdesc.resources | Produção, reservas, estoques e preços | Production, reserves, stocks and prices | Producción, reservas, existencias y precios
navdesc.energy | Matriz energética, capacidade e tarifas | Energy mix, capacity and tariffs | Matriz energética, capacidad y tarifas
navdesc.infrastructure | Obras, custos, prazos e manutenção | Projects, costs, deadlines and maintenance | Obras, costos, plazos y mantenimiento
navdesc.trade | Parceiros, tarifas, preços mundiais e embargos | Partners, tariffs, world prices and embargoes | Socios, aranceles, precios mundiales y embargos
navdesc.diplomacy | Relações, tratados, organizações e sanções | Relations, treaties, organisations and sanctions | Relaciones, tratados, organizaciones y sanciones
navdesc.defense | Forças armadas abstratas, prontidão e conflitos | Abstract armed forces, readiness and conflicts | Fuerzas armadas abstractas, preparación y conflictos
navdesc.security | Crime, polícia, justiça e corrupção | Crime, police, justice and corruption | Delito, policía, justicia y corrupción
navdesc.intelligence | Estimativas sobre outros países e ameaças | Estimates about other countries and threats | Estimaciones sobre otros países y amenazas
navdesc.technology | Árvore tecnológica e instituições de pesquisa | Technology tree and research institutions | Árbol tecnológico e instituciones de investigación
navdesc.environment | Emissões, clima, desastres e políticas | Emissions, climate, disasters and policies | Emisiones, clima, desastres y políticas
navdesc.news | Notícias fictícias da partida, com busca | Fictional news from the match, searchable | Noticias ficticias de la partida, con búsqueda
navdesc.world | Eventos e indicadores globais | Global events and indicators | Eventos e indicadores globales
navdesc.rankings | Classificações e comparação de até 5 países | Rankings and comparison of up to 5 countries | Clasificaciones y comparación de hasta 5 países
navdesc.reports | Relatórios setoriais com gráficos históricos | Sector reports with history charts | Informes sectoriales con gráficos históricos
navdesc.diagnostics | Desempenho da simulação e erros | Simulation performance and errors | Rendimiento de la simulación y errores
navdesc.settings | Temas, acessibilidade, idioma e salvamento | Themes, accessibility, language and saving | Temas, accesibilidad, idioma y guardado
navdesc.help | Tutorial, glossário e enciclopédia | Tutorial, glossary and encyclopaedia | Tutorial, glosario y enciclopedia
# --- dashboard ---
dash.alerts | Alertas: decisões pendentes e avisos do conselheiro | Alerts: pending decisions and advisor warnings | Alertas: decisiones pendientes y avisos del asesor
dash.balance | Saldo | Fiscal room | Margen
dash.gdp | PIB | GDP | PIB
dash.rate | Juros | Rate | Tasa
dash.kpi_tip | Seta: variação desde o mês anterior (verde = melhora). Toque para abrir a área. | Arrow: change since last month (green = better). Tap to open the area. | Flecha: variación desde el mes anterior (verde = mejora). Toque para abrir el área.
dash.search_features | Buscar funções… | Search features… | Buscar funciones…
dash.speed | Velocidade do tempo | Time speed | Velocidad del tiempo
menu.free_note | Todos os países, temas e modos são gratuitos. Sem anúncios forçados, sem assinatura obrigatória. | All countries, themes and modes are free. No forced ads, no mandatory subscription. | Todos los países, temas y modos son gratuitos. Sin anuncios forzados ni suscripción obligatoria.
common.yes | Sim | Yes | Sí
common.no | Não | No | No
common.done | Concluir | Finish | Terminar
common.empty | Nada aqui ainda. | Nothing here yet. | Nada aquí todavía.
common.error | Erro | Error | Error
common.accepted | Aceito | Accepted | Aceptado
common.refused | Recusado | Refused | Rechazado
common.cost | Custo: {value} | Cost: {value} | Costo: {value}
# --- settings / themes (section 35) ---
settings.free_note | Todos os temas e opções são gratuitos. As mudanças são salvas neste aparelho. | Every theme and option is free. Changes are saved on this device. | Todos los temas y opciones son gratuitos. Los cambios se guardan en este dispositivo.
settings.theme | Tema | Theme | Tema
settings.accessibility | Acessibilidade | Accessibility | Accesibilidad
settings.text_size | Tamanho do texto | Text size | Tamaño del texto
settings.high_contrast | Alto contraste | High contrast | Alto contraste
settings.colorblind | Modo daltônico (azul/laranja em vez de verde/vermelho) | Colour-blind mode (blue/orange instead of green/red) | Modo daltónico (azul/naranja en lugar de verde/rojo)
settings.reduced_motion | Reduzir animações | Reduce motion | Reducir animaciones
settings.large_touch | Alvos de toque maiores | Larger touch targets | Objetivos táctiles más grandes
settings.haptics | Vibração ao tocar (opcional) | Vibration on touch (optional) | Vibración al tocar (opcional)
settings.tips | Dicas contextuais | Contextual tips | Consejos contextuales
theme.presidential_dark | Presidencial Escuro | Presidential Dark | Presidencial Oscuro
theme.executive_blue | Azul Executivo | Executive Blue | Azul Ejecutivo
theme.classic_light | Clássico Claro | Classic Light | Clásico Claro
theme.military_green | Verde Militar | Military Green | Verde Militar
theme.royal_gold | Ouro Real | Royal Gold | Oro Real
theme.midnight_black | Preto Meia-noite | Midnight Black | Negro Medianoche
# --- game modes (section 33) ---
mode.title | Modo | Mode | Modo
mode.realista | Realista | Realistic | Realista
mode.realista.desc | Instituições, orçamento, eleições e regras fiscais completas. Derrota, impeachment ou colapso encerram a partida. | Full institutions, budget, elections and fiscal rules. Defeat, impeachment or collapse ends the match. | Instituciones, presupuesto, elecciones y reglas fiscales completas. La derrota, la destitución o el colapso terminan la partida.
mode.sandbox | Sandbox | Sandbox | Sandbox
mode.sandbox.desc | Experimentação livre: recursos e restrições configuráveis. A partida continua após uma derrota. | Free experimentation: configurable resources and restrictions. The match continues after a defeat. | Experimentación libre: recursos y restricciones configurables. La partida continúa tras una derrota.
mode.vitalicio | Presidente Vitalício | Lifetime President | Presidente Vitalicio
mode.vitalicio.desc | Regra fictícia do cenário: mandatos ilimitados. As consequências econômicas e sociais continuam valendo. | Fictional scenario rule: unlimited terms. Economic and social consequences still apply. | Regla ficticia del escenario: mandatos ilimitados. Las consecuencias económicas y sociales siguen vigentes.
mode.desafios | Desafios | Challenges | Desafíos
mode.desafios.desc | Partida realista com uma meta mensurável e prazo. | A realistic match with a measurable goal and a deadline. | Partida realista con una meta medible y un plazo.
mode.observador | Observador | Observer | Observador
mode.observador.desc | A WORLD AI governa todos os países, inclusive o escolhido. Você acompanha e compara. | The WORLD AI governs every country, including the chosen one. You watch and compare. | La WORLD AI gobierna todos los países, incluido el elegido. Usted observa y compara.
sandbox.instant_construction | Construção instantânea | Instant construction | Construcción instantánea
sandbox.elections | Eleições | Elections | Elecciones
sandbox.random_events | Eventos aleatórios | Random events | Eventos aleatorios
sandbox.budget_limits | Limites orçamentários | Budget limits | Límites presupuestarios
sandbox.extra_reserves_usd_bn | Reservas extras: | Extra reserves: | Reservas extra:
challenge.recession | Recuperar uma economia em recessão | Recover an economy in recession | Recuperar una economía en recesión
challenge.hyperinflation | Controlar a hiperinflação | Tame hyperinflation | Controlar la hiperinflación
challenge.debt | Reduzir a dívida pública | Reduce public debt | Reducir la deuda pública
challenge.industrialize | Industrializar o país | Industrialise the country | Industrializar el país
challenge.energy_independence | Alcançar independência energética | Achieve energy independence | Lograr la independencia energética
challenge.poverty | Reduzir a pobreza | Reduce poverty | Reducir la pobreza
challenge.economic_power | Tornar-se uma potência econômica | Become an economic power | Convertirse en una potencia económica
challenge.title | Desafio: {name} | Challenge: {name} | Desafío: {name}
challenge.deadline | Prazo: {date} · Situação: {status} | Deadline: {date} · Status: {status} | Plazo: {date} · Estado: {status}
challenge.status.active | em andamento | in progress | en curso
challenge.status.won | concluído | achieved | logrado
challenge.status.failed | não alcançado | not achieved | no logrado
challenge.challenge_won | Desafio cumprido em {country}! | Challenge achieved in {country}! | ¡Desafío logrado en {country}!
challenge.challenge_failed | O prazo do desafio terminou sem atingir a meta. | The challenge deadline passed without reaching the goal. | El plazo del desafío terminó sin alcanzar la meta.
goal.growth_yoy | Crescimento anual | Annual growth | Crecimiento anual
goal.unemployment_drop | Queda do desemprego | Fall in unemployment | Caída del desempleo
goal.inflation | Inflação | Inflation | Inflación
goal.debt_drop | Queda da dívida (% PIB) | Fall in debt (% GDP) | Caída de la deuda (% PIB)
goal.industry_index | Índice industrial | Industry index | Índice industrial
goal.energy_imports_share | Parcela de energia importada | Share of imported energy | Proporción de energía importada
goal.energy_shortage | Déficit de energia | Energy shortage | Déficit de energía
goal.poverty_drop_rel | Redução relativa da pobreza | Relative fall in poverty | Reducción relativa de la pobreza
goal.gdp_rank | Posição no ranking de PIB | GDP ranking position | Posición en el ranking de PIB
# --- help / tutorial (section 37) ---
help.intro | Aprenda no seu ritmo. Cada capítulo abre a tela que explica. | Learn at your own pace. Each chapter opens the screen it explains. | Aprenda a su ritmo. Cada capítulo abre la pantalla que explica.
help.tutorial | Tutorial | Tutorial | Tutorial
help.glossary | Glossário | Glossary | Glosario
help.encyclopedia | Enciclopédia | Encyclopaedia | Enciclopedia
tut.chapter_n | Capítulo {n} de {total} | Chapter {n} of {total} | Capítulo {n} de {total}
tut.progress | Capítulos concluídos: {done} de {total} | Chapters completed: {done} of {total} | Capítulos completados: {done} de {total}
tut.resume | Continuar de onde parei | Resume where I left off | Continuar donde lo dejé
tut.restart | Recomeçar | Start over | Empezar de nuevo
tut.skip | Pular o tutorial ao iniciar | Skip the tutorial at start | Omitir el tutorial al iniciar
tut.open_screen | Abrir a tela | Open the screen | Abrir la pantalla
tut.next | Próximo | Next | Siguiente
tut.previous | Anterior | Previous | Anterior
tut.back_to_list | Lista de capítulos | Chapter list | Lista de capítulos
tut.country.title | Escolha do país | Choosing a country | Elección del país
tut.country.text | Cada país começa com dados públicos reais (ano de referência indicado). Países com inflação alta, dívida grande ou desemprego elevado são mais difíceis. Toque no mapa para ver qualquer país. | Each country starts from real public data (reference year shown). Countries with high inflation, large debt or high unemployment are harder. Tap the map to view any country. | Cada país parte de datos públicos reales (año de referencia indicado). Los países con inflación alta, deuda grande o desempleo elevado son más difíciles. Toque el mapa para ver cualquier país.
tut.dashboard.title | O painel | The dashboard | El panel
tut.dashboard.text | A barra superior mostra data, aprovação, saldo fiscal disponível, PIB, inflação, juros, desemprego, dívida e crescimento. As setas indicam a variação desde o mês anterior. O menu à esquerda agrupa as 25 áreas de governo; use a busca para achar uma função. | The top bar shows date, approval, available fiscal room, GDP, inflation, interest rate, unemployment, debt and growth. Arrows show the change since last month. The left menu groups the 25 government areas; use search to find a feature. | La barra superior muestra fecha, aprobación, margen fiscal disponible, PIB, inflación, tasa de interés, desempleo, deuda y crecimiento. Las flechas indican la variación desde el mes anterior. El menú izquierdo agrupa las 25 áreas de gobierno; use la búsqueda para encontrar una función.
tut.economy.title | Economia | Economy | Economía
tut.economy.text | O PIB cresce com consumo, investimento, gastos públicos e exportações líquidas. Decisões têm defasagem: uma mudança hoje pode levar meses para aparecer. Use a projeção para ver o efeito esperado antes de decidir. | GDP grows with consumption, investment, public spending and net exports. Decisions have lags: a change today may take months to show. Use the projection to see the expected effect before deciding. | El PIB crece con consumo, inversión, gasto público y exportaciones netas. Las decisiones tienen rezago: un cambio hoy puede tardar meses en notarse. Use la proyección para ver el efecto esperado antes de decidir.
tut.budget.title | Orçamento | Budget | Presupuesto
tut.budget.text | Receitas vêm dos impostos; gastos incluem áreas sociais, investimento e juros da dívida. O déficit vira dívida. Se o déficit passar do que os mercados aceitam, o prêmio de risco e os juros sobem. | Revenue comes from taxes; spending includes social areas, investment and interest on debt. The deficit becomes debt. If the deficit exceeds what markets accept, the risk premium and interest rates rise. | Los ingresos vienen de los impuestos; el gasto incluye áreas sociales, inversión e intereses de la deuda. El déficit se convierte en deuda. Si el déficit supera lo que los mercados aceptan, suben la prima de riesgo y las tasas.
tut.inflation.title | Inflação e juros | Inflation and interest | Inflación y tasas
tut.inflation.text | O Banco Central sobe os juros para frear a inflação e baixa para estimular a economia. Juros altos encarecem o crédito e a dívida. Pressionar um banco central independente reduz sua credibilidade. | The central bank raises rates to curb inflation and cuts them to stimulate the economy. High rates make credit and debt more expensive. Pressuring an independent central bank lowers its credibility. | El banco central sube las tasas para frenar la inflación y las baja para estimular la economía. Tasas altas encarecen el crédito y la deuda. Presionar a un banco central independiente reduce su credibilidad.
tut.taxes.title | Impostos | Taxes | Impuestos
tut.taxes.text | Mudar impostos exige aprovação do parlamento na maioria dos sistemas. Aumentos elevam a receita, mas reduzem consumo, investimento e aprovação; o efeito depende de quem paga. | Changing taxes requires parliament's approval in most systems. Increases raise revenue but reduce consumption, investment and approval; the effect depends on who pays. | Cambiar impuestos requiere aprobación del parlamento en la mayoría de los sistemas. Las subidas aumentan la recaudación pero reducen consumo, inversión y aprobación; el efecto depende de quién paga.
tut.social.title | Programas sociais | Social programmes | Programas sociales
tut.social.text | Defina público, renda máxima, valor mensal, duração e financiamento. O custo anual é beneficiários × valor mensal × meses + custo administrativo. Nunca há mais beneficiários do que pessoas elegíveis. | Set the target group, income ceiling, monthly value, duration and funding. Annual cost is beneficiaries × monthly value × months + administration. There are never more beneficiaries than eligible people. | Defina público, ingreso máximo, valor mensual, duración y financiamiento. El costo anual es beneficiarios × valor mensual × meses + administración. Nunca hay más beneficiarios que personas elegibles.
tut.industry.title | Indústria | Industry | Industria
tut.industry.text | A produção depende de capacidade, utilização, eficiência, insumos, energia e mão de obra. Falta de insumo ou de energia limita a produção mesmo com fábricas prontas. | Output depends on capacity, utilisation, efficiency, inputs, energy and labour. A lack of inputs or energy limits output even with factories ready. | La producción depende de capacidad, utilización, eficiencia, insumos, energía y mano de obra. La falta de insumos o energía limita la producción aunque haya fábricas listas.
tut.trade.title | Comércio | Trade | Comercio
tut.trade.text | Preços mundiais variam com oferta e demanda. Tarifas protegem setores, mas encarecem importações e podem gerar retaliação. Embargos cortam comércio e pioram relações. | World prices move with supply and demand. Tariffs protect sectors but make imports dearer and may trigger retaliation. Embargoes cut trade and worsen relations. | Los precios mundiales varían con la oferta y la demanda. Los aranceles protegen sectores, pero encarecen importaciones y pueden provocar represalias. Los embargos cortan el comercio y empeoran las relaciones.
tut.diplomacy.title | Diplomacia | Diplomacy | Diplomacia
tut.diplomacy.text | Relações vão de −100 a +100. Visitas, acordos e ajuda melhoram; sanções e rompimentos pioram. Outros países aceitam ou recusam propostas conforme interesses próprios. | Relations range from −100 to +100. Visits, agreements and aid improve them; sanctions and breaks worsen them. Other countries accept or refuse proposals according to their own interests. | Las relaciones van de −100 a +100. Visitas, acuerdos y ayuda las mejoran; sanciones y rupturas las empeoran. Otros países aceptan o rechazan propuestas según sus propios intereses.
tut.politics.title | Política | Politics | Política
tut.politics.text | A aprovação reage a inflação, emprego, renda, serviços, segurança, corrupção e promessas, de forma gradual. Perto das eleições, faça campanha, cumpra promessas e busque coalizões. | Approval responds gradually to inflation, jobs, income, services, security, corruption and promises. Near elections, campaign, keep promises and seek coalitions. | La aprobación responde gradualmente a inflación, empleo, ingresos, servicios, seguridad, corrupción y promesas. Cerca de las elecciones, haga campaña, cumpla promesas y busque coaliciones.
tut.defense.title | Defesa | Defence | Defensa
tut.defense.text | A defesa é abstrata: pessoal, equipamento, prontidão e logística. Mobilizar custa caro e afeta a economia. Conflitos são raros e seguem regras claras; não há violência gráfica. | Defence is abstract: personnel, equipment, readiness and logistics. Mobilising is expensive and affects the economy. Conflicts are rare and follow clear rules; there is no graphic violence. | La defensa es abstracta: personal, equipo, preparación y logística. Movilizar es caro y afecta la economía. Los conflictos son raros y siguen reglas claras; no hay violencia gráfica.
tut.world_ai.title | WORLD AI | WORLD AI | WORLD AI
tut.world_ai.text | Os outros 194 países são governados por uma IA local baseada em regras, sem internet. Ela segue as mesmas regras que você, tem personalidade e memória, e não cria guerras artificiais. Acompanhe suas ações no WORLD NEWS. | The other 194 countries are run by a local rule-based AI, with no internet. It follows the same rules as you, has personality and memory, and does not start artificial wars. Follow its actions in WORLD NEWS. | Los otros 194 países los gobierna una IA local basada en reglas, sin internet. Sigue las mismas reglas que usted, tiene personalidad y memoria, y no crea guerras artificiales. Siga sus acciones en WORLD NEWS.
# --- glossary ---
glossary.gdp.title | PIB | GDP | PIB
glossary.gdp.text | Produto Interno Bruto: valor de tudo o que o país produz em um ano. | Gross Domestic Product: the value of everything a country produces in a year. | Producto Interno Bruto: valor de todo lo que el país produce en un año.
glossary.gdp_pc.title | PIB per capita | GDP per capita | PIB per cápita
glossary.gdp_pc.text | PIB dividido pela população. Indica a renda média, mas não a distribuição. | GDP divided by population. It shows average income, not how it is distributed. | PIB dividido por la población. Indica el ingreso medio, no su distribución.
glossary.inflation.title | Inflação | Inflation | Inflación
glossary.inflation.text | Aumento geral dos preços em 12 meses. Inflação alta corrói salários e poupança. | General rise in prices over 12 months. High inflation erodes wages and savings. | Aumento general de los precios en 12 meses. La inflación alta erosiona salarios y ahorros.
glossary.interest.title | Taxa de juros | Interest rate | Tasa de interés
glossary.interest.text | Preço do dinheiro emprestado. A taxa básica é definida pelo Banco Central. | The price of borrowed money. The policy rate is set by the central bank. | Precio del dinero prestado. La tasa de referencia la fija el banco central.
glossary.unemployment.title | Desemprego | Unemployment | Desempleo
glossary.unemployment.text | Parcela da força de trabalho que procura emprego e não encontra. | Share of the labour force that is looking for work but cannot find it. | Proporción de la fuerza laboral que busca empleo y no lo encuentra.
glossary.debt.title | Dívida pública | Public debt | Deuda pública
glossary.debt.text | Total devido pelo governo, geralmente medido em % do PIB. | Total owed by the government, usually measured as % of GDP. | Total adeudado por el gobierno, normalmente medido en % del PIB.
glossary.deficit.title | Déficit | Deficit | Déficit
glossary.deficit.text | Quando o governo gasta mais do que arrecada no ano. Déficit primário exclui os juros. | When the government spends more than it collects in a year. The primary deficit excludes interest. | Cuando el gobierno gasta más de lo que recauda en el año. El déficit primario excluye los intereses.
glossary.reserves.title | Reservas internacionais | International reserves | Reservas internacionales
glossary.reserves.text | Moeda estrangeira guardada pelo Banco Central para pagar importações e conter crises cambiais. | Foreign currency held by the central bank to pay for imports and contain currency crises. | Moneda extranjera guardada por el banco central para pagar importaciones y contener crisis cambiarias.
glossary.fx.title | Câmbio | Exchange rate | Tipo de cambio
glossary.fx.text | Quanto vale a moeda nacional frente ao dólar. Desvalorização encarece importados e ajuda exportadores. | What the national currency is worth against the dollar. Depreciation makes imports dearer and helps exporters. | Cuánto vale la moneda nacional frente al dólar. La depreciación encarece las importaciones y ayuda a los exportadores.
glossary.hdi.title | IDH | HDI | IDH
glossary.hdi.text | Índice de Desenvolvimento Humano (0 a 1): combina saúde, educação e renda. | Human Development Index (0 to 1): combines health, education and income. | Índice de Desarrollo Humano (0 a 1): combina salud, educación e ingreso.
glossary.gini.title | Gini | Gini | Gini
glossary.gini.text | Mede a desigualdade de renda: 0 é igualdade total, 1 é desigualdade máxima. | Measures income inequality: 0 is full equality, 1 is maximum inequality. | Mide la desigualdad del ingreso: 0 es igualdad total, 1 es desigualdad máxima.
glossary.approval.title | Aprovação | Approval | Aprobación
glossary.approval.text | Parcela da população que aprova o governo, estimada por pesquisas com margem de erro. | Share of the population approving of the government, estimated by polls with a margin of error. | Proporción de la población que aprueba al gobierno, estimada por encuestas con margen de error.
glossary.elasticity.title | Elasticidade | Elasticity | Elasticidad
glossary.elasticity.text | Quanto uma quantidade reage a uma variação de preço. Baixa elasticidade = preços oscilam mais. | How much a quantity reacts to a change in price. Low elasticity = prices swing more. | Cuánto reacciona una cantidad a una variación de precio. Baja elasticidad = los precios oscilan más.
glossary.capacity.title | Capacidade instalada | Installed capacity | Capacidad instalada
glossary.capacity.text | Produção máxima possível com as fábricas e equipamentos existentes. | Maximum possible output with existing plants and equipment. | Producción máxima posible con las fábricas y equipos existentes.
glossary.utilization.title | Utilização | Utilisation | Utilización
glossary.utilization.text | Parcela da capacidade efetivamente usada. Perto de 100% indica gargalo. | Share of capacity actually used. Close to 100% signals a bottleneck. | Proporción de la capacidad efectivamente usada. Cerca del 100% indica un cuello de botella.
glossary.tariff.title | Tarifa de importação | Import tariff | Arancel de importación
glossary.tariff.text | Imposto sobre produtos importados. Protege a produção local, mas encarece o consumo. | Tax on imported goods. It protects local production but raises consumer prices. | Impuesto sobre productos importados. Protege la producción local, pero encarece el consumo.
glossary.sanction.title | Sanção | Sanction | Sanción
glossary.sanction.text | Restrição econômica imposta a outro país, como limitar comércio ou finanças. | Economic restriction imposed on another country, such as limiting trade or finance. | Restricción económica impuesta a otro país, como limitar el comercio o las finanzas.
glossary.emissions.title | Emissões | Emissions | Emisiones
glossary.emissions.text | Gases de efeito estufa lançados na atmosfera, medidos em toneladas de CO₂ equivalente. | Greenhouse gases released into the atmosphere, measured in tonnes of CO₂ equivalent. | Gases de efecto invernadero liberados a la atmósfera, medidos en toneladas de CO₂ equivalente.
# --- encyclopaedia ---
ency.policy_lag.title | Defasagem das políticas | Policy lags | Rezago de las políticas
ency.policy_lag.text | Juros afetam a inflação em cerca de 6 a 18 meses; obras levam anos; educação leva uma geração. O jogo mostra projeções para que você decida antes de ver o resultado. | Interest rates affect inflation in roughly 6 to 18 months; construction takes years; education takes a generation. The game shows projections so you can decide before seeing the result. | Las tasas afectan la inflación en unos 6 a 18 meses; las obras tardan años; la educación, una generación. El juego muestra proyecciones para decidir antes de ver el resultado.
ency.monetary.title | Política monetária | Monetary policy | Política monetaria
ency.monetary.text | O Banco Central ajusta a taxa de juros conforme inflação e atividade. Países com câmbio fixo ou moeda estrangeira têm pouca autonomia monetária. | The central bank adjusts the interest rate to inflation and activity. Countries with a fixed peg or a foreign currency have little monetary autonomy. | El banco central ajusta la tasa de interés según la inflación y la actividad. Los países con tipo de cambio fijo o moneda extranjera tienen poca autonomía monetaria.
ency.fiscal.title | Política fiscal | Fiscal policy | Política fiscal
ency.fiscal.text | Impostos e gastos públicos. Gastar mais estimula a economia no curto prazo, mas aumenta a dívida; o mercado cobra juros maiores quando a dívida parece insustentável. | Taxes and public spending. More spending stimulates the economy in the short run but increases debt; markets charge higher interest when debt looks unsustainable. | Impuestos y gasto público. Gastar más estimula la economía a corto plazo, pero aumenta la deuda; el mercado cobra tasas más altas cuando la deuda parece insostenible.
ency.social_programs.title | Programas sociais | Social programmes | Programas sociales
ency.social_programs.text | Transferências de renda, previdência, bolsas, merenda e habitação. O efeito sobre pobreza e aprovação depende do público atendido, do valor e da qualidade da gestão. | Cash transfers, pensions, grants, school meals and housing. The effect on poverty and approval depends on who is reached, the amount and the quality of administration. | Transferencias de ingreso, pensiones, becas, comedores escolares y vivienda. El efecto sobre la pobreza y la aprobación depende del público, el valor y la calidad de la gestión.
ency.industry_chain.title | Cadeias produtivas | Supply chains | Cadenas productivas
ency.industry_chain.text | Cada indústria usa insumos de outras e de recursos naturais. Um choque em um elo (por exemplo, falta de chips) se espalha pela cadeia. | Each industry uses inputs from others and from natural resources. A shock in one link (for example, a chip shortage) spreads along the chain. | Cada industria usa insumos de otras y de recursos naturales. Un choque en un eslabón (por ejemplo, escasez de chips) se propaga por la cadena.
ency.energy_mix.title | Matriz energética | Energy mix | Matriz energética
ency.energy_mix.text | Combinação de fontes de eletricidade. Fontes fósseis emitem mais; hidrelétricas dependem de chuva; solar e eólica variam com o clima; nuclear exige longo prazo. | The combination of electricity sources. Fossil sources emit more; hydro depends on rainfall; solar and wind vary with weather; nuclear takes a long time to build. | La combinación de fuentes de electricidad. Las fósiles emiten más; la hidroeléctrica depende de la lluvia; la solar y la eólica varían con el clima; la nuclear requiere largo plazo.
ency.elections.title | Eleições | Elections | Elecciones
ency.elections.text | Em sistemas com eleições, o voto depende da aprovação, da campanha, dos debates, das promessas e das coalizões. Alguns sistemas têm segundo turno e limite de mandatos. | In systems with elections, the vote depends on approval, campaign, debates, promises and coalitions. Some systems have run-offs and term limits. | En sistemas con elecciones, el voto depende de la aprobación, la campaña, los debates, las promesas y las coaliciones. Algunos sistemas tienen segunda vuelta y límite de mandatos.
ency.ai.title | Como a WORLD AI decide | How the WORLD AI decides | Cómo decide la WORLD AI
ency.ai.text | Cada país avalia suas necessidades (inflação, emprego, dívida, energia, segurança…), estima utilidade, custo e risco de cada ação possível e escolhe as melhores conforme sua personalidade. Ela roda inteiramente no aparelho. | Each country assesses its needs (inflation, jobs, debt, energy, security…), estimates the utility, cost and risk of every possible action and picks the best according to its personality. It runs entirely on the device. | Cada país evalúa sus necesidades (inflación, empleo, deuda, energía, seguridad…), estima utilidad, costo y riesgo de cada acción posible y elige las mejores según su personalidad. Funciona íntegramente en el dispositivo.
ency.events.title | Eventos | Events | Eventos
ency.events.text | Crises e oportunidades surgem com probabilidade ligada às condições do país (por exemplo, seca é mais provável com estresse hídrico). Muitas permitem escolher uma resposta com custo e efeito. | Crises and opportunities appear with a probability tied to the country's conditions (for example, drought is more likely under water stress). Many let you choose a response with a cost and an effect. | Las crisis y oportunidades surgen con una probabilidad ligada a las condiciones del país (por ejemplo, la sequía es más probable con estrés hídrico). Muchas permiten elegir una respuesta con costo y efecto.
ency.data.title | De onde vêm os números | Where the numbers come from | De dónde vienen los números
ency.data.text | Os valores iniciais vêm de fontes públicas (Banco Mundial, FMI, PNUD, OWID e outras) e são marcados como observados ou estimados. Tudo o que acontece depois é simulado e não é previsão oficial. | Starting values come from public sources (World Bank, IMF, UNDP, OWID and others) and are flagged as observed or estimated. Everything that happens afterwards is simulated and is not an official forecast. | Los valores iniciales vienen de fuentes públicas (Banco Mundial, FMI, PNUD, OWID y otras) y se marcan como observados o estimados. Todo lo que ocurre después es simulado y no es una previsión oficial.
# --- diagnostics (section 28) ---
diag.intro | Tempo gasto por fase da simulação neste aparelho. | Time spent per simulation phase on this device. | Tiempo por fase de la simulación en este dispositivo.
diag.memory | Memória | Memory | Memoria
diag.bottleneck | Fase mais lenta | Slowest phase | Fase más lenta
diag.fps | Quadros por segundo | Frames per second | Cuadros por segundo
diag.phase | Fase | Phase | Fase
diag.calls | Chamadas | Calls | Llamadas
diag.avg_ms | Média (ms) | Average (ms) | Media (ms)
diag.max_ms | Máximo (ms) | Maximum (ms) | Máximo (ms)
diag.counters | Contadores | Counters | Contadores
diag.errors | Erros | Errors | Errores
diag.no_errors | Nenhum erro registrado. | No errors recorded. | Ningún error registrado.
""")
