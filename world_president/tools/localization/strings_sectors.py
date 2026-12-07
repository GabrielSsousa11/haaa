"""Milestone 2 sector strings (sections 15-26). Format: key | pt_BR | en | es"""
from table import parse

S = parse(r"""
# --- society (section 15) ---
society.intro | População por segmento e programas sociais. Toda mudança passa pelo parlamento quando exigido. | Population by group and social programmes. Every change goes through parliament where required. | Población por segmento y programas sociales. Todo cambio pasa por el parlamento cuando se exige.
society.births | Natalidade | Birth rate | Natalidad
society.deaths | Mortalidade | Death rate | Mortalidad
society.migration | Migração líquida | Net migration | Migración neta
society.schooling | Anos de estudo | Years of schooling | Años de escolaridad
society.segments | Segmentos sociais | Social groups | Segmentos sociales
society.segment | Segmento | Group | Segmento
society.size | Pessoas | People | Personas
society.satisfaction | Satisfação | Satisfaction | Satisfacción
society.programs | Programas em vigor | Active programmes | Programas vigentes
society.no_programs | Nenhum programa social criado ainda. | No social programme created yet. | Aún no se ha creado ningún programa social.
society.program_line | {ben} beneficiários · {value} {currency}/mês · custo anual {cost} bi {currency} ({gdp} do PIB) · {months} meses em vigor | {ben} beneficiaries · {value} {currency}/month · annual cost {cost} bn {currency} ({gdp} of GDP) · {months} months running | {ben} beneficiarios · {value} {currency}/mes · costo anual {cost} mil M {currency} ({gdp} del PIB) · {months} meses vigente
society.cancel_program | Propor encerramento | Propose ending | Proponer cierre
society.cancel_title | Encerramento de programa social | Ending a social programme | Cierre de programa social
society.new_program | Criar programa social | Create a social programme | Crear programa social
society.name | Nome do programa | Programme name | Nombre del programa
society.type | Tipo | Type | Tipo
society.region | Região | Region | Región
society.age_min | Idade mínima | Minimum age | Edad mínima
society.age_max | Idade máxima | Maximum age | Edad máxima
society.beneficiaries | Beneficiários desejados | Target beneficiaries | Beneficiarios deseados
society.monthly_value | Valor mensal ({currency}) | Monthly value ({currency}) | Valor mensual ({currency})
society.months | Pagamentos por ano | Payments per year | Pagos por año
society.n_months | {n} meses | {n} months | {n} meses
society.duration | Duração | Duration | Duración
society.permanent | Permanente | Permanent | Permanente
society.conditionality | Condicionalidade | Conditionality | Condicionalidad
society.funding | Financiamento | Funding | Financiamiento
society.indexation | Reajuste | Indexation | Reajuste
society.income_max | Renda máxima | Income ceiling | Ingreso máximo
society.preview | Elegíveis: {eligible} pessoas · Custo direto {direct} bi {currency} + administração {admin} bi = {total} bi {currency} por ano ({gdp} do PIB) | Eligible: {eligible} people · Direct cost {direct} bn {currency} + administration {admin} bn = {total} bn {currency} per year ({gdp} of GDP) | Elegibles: {eligible} personas · Costo directo {direct} mil M {currency} + administración {admin} mil M = {total} mil M {currency} al año ({gdp} del PIB)
society.submit | Enviar ao parlamento | Send to parliament | Enviar al parlamento
segment.children | Crianças | Children | Niños
segment.youth | Jovens | Young people | Jóvenes
segment.adults | Adultos | Adults | Adultos
segment.elderly | Idosos | Elderly | Mayores
segment.students | Estudantes | Students | Estudiantes
segment.workers | Trabalhadores | Workers | Trabajadores
segment.unemployed | Desempregados | Unemployed | Desempleados
segment.retirees | Aposentados | Retirees | Jubilados
segment.poor | Pobres | Poor | Pobres
segment.lower | Classe baixa | Lower class | Clase baja
segment.middle | Classe média | Middle class | Clase media
segment.upper | Classe média alta | Upper middle class | Clase media alta
segment.rich | Ricos | Rich | Ricos
segment.urban | População urbana | Urban population | Población urbana
segment.rural | População rural | Rural population | Población rural
social.type.cash_transfer | Transferência de renda | Cash transfer | Transferencia de ingreso
social.type.unemployment_insurance | Seguro-desemprego | Unemployment insurance | Seguro de desempleo
social.type.pension | Aposentadoria/pensão | Pension | Jubilación/pensión
social.type.student_grant | Bolsa de estudos | Student grant | Beca de estudios
social.type.school_meals | Alimentação escolar | School meals | Alimentación escolar
social.type.popular_housing | Habitação popular | Social housing | Vivienda social
social.type.preventive_health | Saúde preventiva | Preventive health | Salud preventiva
social.type.job_training | Qualificação profissional | Job training | Capacitación laboral
social.type.child_benefit | Auxílio por criança | Child benefit | Asignación por hijo
cond.none | Sem condição | No condition | Sin condición
cond.school_attendance | Frequência escolar | School attendance | Asistencia escolar
cond.health_checkups | Acompanhamento de saúde | Health check-ups | Controles de salud
cond.job_search | Busca de emprego | Job search | Búsqueda de empleo
cond.community_work | Trabalho comunitário | Community work | Trabajo comunitario
income.poor | Até a linha de pobreza | Up to the poverty line | Hasta la línea de pobreza
income.lower | Até renda baixa | Up to low income | Hasta ingreso bajo
income.middle | Até renda média | Up to middle income | Hasta ingreso medio
income.all | Qualquer renda | Any income | Cualquier ingreso
region.all | Todo o país | Whole country | Todo el país
region.urban | Áreas urbanas | Urban areas | Áreas urbanas
region.rural | Áreas rurais | Rural areas | Áreas rurales
index.none | Sem reajuste | No indexation | Sin reajuste
index.inflation | Pela inflação | By inflation | Por inflación
index.wages | Pelos salários | By wages | Por salarios
funding.debt | Dívida | Borrowing | Deuda
# --- health / education (section 16) ---
health.intro | Rede de saúde, profissionais, filas e epidemias. O orçamento da saúde é definido na tela Orçamento. | Health network, staff, waiting lists and epidemics. The health budget is set on the Budget screen. | Red de salud, personal, listas de espera y epidemias. El presupuesto de salud se define en la pantalla Presupuesto.
health.spending | Gasto em saúde | Health spending | Gasto en salud
health.hospitals | Hospitais | Hospitals | Hospitales
health.clinics | Postos de saúde | Clinics | Centros de salud
health.beds | Leitos por mil hab. | Beds per 1,000 people | Camas por mil hab.
health.doctors | Médicos por mil hab. | Doctors per 1,000 people | Médicos por mil hab.
health.nurses | Enfermeiros por mil hab. | Nurses per 1,000 people | Enfermeros por mil hab.
health.vaccination | Cobertura vacinal | Vaccination coverage | Cobertura de vacunación
health.medicines | Disponibilidade de medicamentos | Medicine availability | Disponibilidad de medicamentos
health.queue | Fila de espera (meses) | Waiting list (months) | Lista de espera (meses)
health.quality | Qualidade do atendimento | Quality of care | Calidad de la atención
health.epidemic | Pressão epidêmica | Epidemic pressure | Presión epidémica
health.budget_hint | Para contratar profissionais, aumente o gasto em saúde no Orçamento; o efeito aparece ao longo de meses. | To hire staff, raise health spending in the Budget; the effect appears over months. | Para contratar personal, aumente el gasto en salud en el Presupuesto; el efecto aparece a lo largo de meses.
health.build | Construir unidades de saúde | Build health facilities | Construir unidades de salud
education.intro | Escolas, professores, evasão e pesquisa. Resultados da educação aparecem em anos. | Schools, teachers, dropout and research. Education results appear over years. | Escuelas, docentes, abandono e investigación. Los resultados de la educación aparecen en años.
education.spending | Gasto em educação | Education spending | Gasto en educación
education.schools | Escolas | Schools | Escuelas
education.daycare | Creches | Day-care centres | Guarderías
education.technical | Institutos técnicos | Technical institutes | Institutos técnicos
education.universities | Universidades | Universities | Universidades
education.teachers | Professores por mil alunos | Teachers per 1,000 pupils | Docentes por mil alumnos
education.dropout | Evasão escolar | School dropout | Abandono escolar
education.tertiary | Acesso ao ensino superior | Access to higher education | Acceso a la educación superior
education.research | Gasto em pesquisa (% PIB) | Research spending (% GDP) | Gasto en investigación (% PIB)
education.budget_hint | Mais gasto em educação contrata professores e reduz a evasão gradualmente. | More education spending hires teachers and gradually reduces dropout. | Más gasto en educación contrata docentes y reduce el abandono gradualmente.
education.build | Construir unidades de ensino | Build education facilities | Construir unidades educativas
ind.human_capital | Capital humano | Human capital | Capital humano
# --- resources (section 17) ---
resources.intro | Produção, reservas, demanda e estoques estratégicos. Preços são do mercado mundial simulado. | Production, reserves, demand and strategic stocks. Prices come from the simulated world market. | Producción, reservas, demanda y existencias estratégicas. Los precios vienen del mercado mundial simulado.
resources.resource | Recurso | Resource | Recurso
resources.production | Produção | Production | Producción
resources.reserves | Reservas (anos) | Reserves (years) | Reservas (años)
resources.demand | Demanda | Demand | Demanda
resources.net_trade | Saldo comercial | Net trade | Saldo comercial
resources.price | Preço (índice) | Price (index) | Precio (índice)
resources.stock_days | Estoque (dias) | Stock (days) | Existencias (días)
resources.avail | Disponibilidade | Availability | Disponibilidad
resources.actions | Ações sobre o recurso | Resource actions | Acciones sobre el recurso
resources.stock_target | Estoque estratégico alvo (dias) | Strategic stock target (days) | Existencias estratégicas objetivo (días)
resources.set_stock | Definir estoque | Set stock | Definir existencias
resources.emergency | Liberar estoque de emergência | Release emergency stock | Liberar existencias de emergencia
resources.quota | Cota de exportação | Export quota | Cuota de exportación
resources.no_quota | Sem cota | No quota | Sin cuota
resources.set_quota | Definir cota | Set quota | Definir cuota
resources.n_days | {n} dias | {n} days | {n} días
resources.source_note | Produção e reservas iniciais: estimativas aproximadas baseadas em dados públicos; a evolução é simulada. | Starting production and reserves: approximate estimates based on public data; their evolution is simulated. | Producción y reservas iniciales: estimaciones aproximadas basadas en datos públicos; su evolución es simulada.
resource.oil | Petróleo | Oil | Petróleo
resource.natural_gas | Gás natural | Natural gas | Gas natural
resource.coal | Carvão | Coal | Carbón
resource.uranium | Urânio | Uranium | Uranio
resource.iron_ore | Minério de ferro | Iron ore | Mineral de hierro
resource.copper | Cobre | Copper | Cobre
resource.bauxite | Bauxita | Bauxite | Bauxita
resource.nickel | Níquel | Nickel | Níquel
resource.lithium | Lítio | Lithium | Litio
resource.cobalt | Cobalto | Cobalt | Cobalto
resource.rare_earths | Terras raras | Rare earths | Tierras raras
resource.gold | Ouro | Gold | Oro
resource.silver | Prata | Silver | Plata
resource.phosphate | Fosfato | Phosphate | Fosfato
resource.potash | Potássio | Potash | Potasa
resource.wheat | Trigo | Wheat | Trigo
resource.corn | Milho | Maize | Maíz
resource.rice | Arroz | Rice | Arroz
resource.soy | Soja | Soybeans | Soja
resource.sugar | Açúcar | Sugar | Azúcar
resource.coffee | Café | Coffee | Café
resource.cotton | Algodão | Cotton | Algodón
resource.meat | Carne | Meat | Carne
resource.fish | Pescado | Fish | Pescado
resource.timber | Madeira | Timber | Madera
resource.water | Água | Water | Agua
# --- industry (section 18) ---
industry.intro | Produção = capacidade × utilização × eficiência, limitada por insumos, energia e mão de obra. | Output = capacity × utilisation × efficiency, limited by inputs, energy and labour. | Producción = capacidad × utilización × eficiencia, limitada por insumos, energía y mano de obra.
industry.sectors | Setores industriais | Industrial sectors | Sectores industriales
industry.sector | Setor | Sector | Sector
industry.output | Produção | Output | Producción
industry.util | Utilização | Utilisation | Utilización
industry.eff | Eficiência | Efficiency | Eficiencia
industry.inputs | Insumos | Inputs | Insumos
industry.energy | Energia | Energy | Energía
industry.state | Participação estatal | State share | Participación estatal
industry.chain | Insumos: {inputs} · Incentivo: {incentive} | Inputs: {inputs} · Incentive: {incentive} | Insumos: {inputs} · Incentivo: {incentive}
industry.actions | Ações | Actions | Acciones
industry.modernize | Modernizar (+5% eficiência) | Modernise (+5% efficiency) | Modernizar (+5% eficiencia)
industry.incentive_on | Conceder incentivo (3%) | Grant incentive (3%) | Conceder incentivo (3%)
industry.incentive_off | Retirar incentivo | Remove incentive | Retirar incentivo
industry.nationalize | Ampliar participação estatal | Increase state share | Ampliar participación estatal
industry.privatize | Privatizar parte | Privatise a share | Privatizar una parte
industry.decommission | Desativar 10% da capacidade | Decommission 10% of capacity | Desactivar el 10% de la capacidad
industry.build | Construir fábrica | Build a factory | Construir fábrica
industry.food_processing | Alimentos processados | Processed food | Alimentos procesados
industry.meat_processing | Frigoríficos | Meat processing | Frigoríficos
industry.beverages | Bebidas | Beverages | Bebidas
industry.animal_feed | Ração animal | Animal feed | Alimento balanceado
industry.textiles | Têxteis | Textiles | Textiles
industry.apparel | Vestuário | Apparel | Confección
industry.footwear_leather | Couro e calçados | Leather and footwear | Cuero y calzado
industry.wood_products | Produtos de madeira | Wood products | Productos de madera
industry.furniture | Móveis | Furniture | Muebles
industry.pulp_paper | Papel e celulose | Pulp and paper | Papel y celulosa
industry.printing_publishing | Gráfica e editorial | Printing and publishing | Imprenta y editorial
industry.refinery | Refino de petróleo | Oil refining | Refinación de petróleo
industry.petrochemicals | Petroquímica | Petrochemicals | Petroquímica
industry.chemicals | Química | Chemicals | Química
industry.fertilizers | Fertilizantes | Fertilisers | Fertilizantes
industry.pharmaceuticals | Farmacêutica | Pharmaceuticals | Farmacéutica
industry.plastics_rubber | Plásticos e borracha | Plastics and rubber | Plásticos y caucho
industry.glass_ceramics | Vidro e cerâmica | Glass and ceramics | Vidrio y cerámica
industry.cement | Cimento | Cement | Cemento
industry.steel | Siderurgia | Steel | Siderurgia
industry.aluminium | Alumínio | Aluminium | Aluminio
industry.nonferrous_metals | Metais não ferrosos | Non-ferrous metals | Metales no ferrosos
industry.rare_earth_processing | Processamento de terras raras | Rare-earth processing | Procesamiento de tierras raras
industry.lithium_refining | Refino de lítio | Lithium refining | Refinación de litio
industry.nuclear_fuel | Combustível nuclear | Nuclear fuel | Combustible nuclear
industry.machine_tools | Máquinas-ferramenta | Machine tools | Máquinas herramienta
industry.industrial_equipment | Equipamentos industriais | Industrial equipment | Equipos industriales
industry.agricultural_machinery | Máquinas agrícolas | Agricultural machinery | Maquinaria agrícola
industry.electrical_equipment | Equipamentos elétricos | Electrical equipment | Equipos eléctricos
industry.consumer_appliances | Eletrodomésticos | Household appliances | Electrodomésticos
industry.electronics | Eletrônicos | Electronics | Electrónica
industry.semiconductors | Semicondutores | Semiconductors | Semiconductores
industry.telecom_equipment | Equipamentos de telecomunicação | Telecom equipment | Equipos de telecomunicaciones
industry.medical_equipment | Equipamentos médicos | Medical equipment | Equipos médicos
industry.batteries | Baterias | Batteries | Baterías
industry.solar_panels | Painéis solares | Solar panels | Paneles solares
industry.wind_turbines | Turbinas eólicas | Wind turbines | Turbinas eólicas
industry.auto_parts | Autopeças | Auto parts | Autopartes
industry.automotive | Automóveis | Motor vehicles | Automóviles
industry.railway_equipment | Equipamento ferroviário | Railway equipment | Equipo ferroviario
industry.shipbuilding | Construção naval | Shipbuilding | Construcción naval
industry.aerospace | Aeroespacial | Aerospace | Aeroespacial
industry.defense_equipment | Equipamento de defesa | Defence equipment | Equipo de defensa
industry.biofuels | Biocombustíveis | Biofuels | Biocombustibles
industry.jewelry | Joalheria | Jewellery | Joyería
industry.construction | Construção civil | Construction | Construcción
industry.transport_logistics | Transporte e logística | Transport and logistics | Transporte y logística
industry.telecommunications | Telecomunicações | Telecommunications | Telecomunicaciones
industry.software_services | Software e serviços digitais | Software and digital services | Software y servicios digitales
industry.data_centers | Centros de dados | Data centres | Centros de datos
# --- energy (section 19) ---
energy.intro | Geração, demanda, importações e emissões. Margem de reserva baixa aumenta o risco de apagão. | Generation, demand, imports and emissions. A low reserve margin raises the risk of blackouts. | Generación, demanda, importaciones y emisiones. Un margen de reserva bajo aumenta el riesgo de apagones.
energy.demand | Demanda | Demand | Demanda
energy.imports | Importações | Imports | Importaciones
energy.shortage | Déficit de energia | Energy shortage | Déficit de energía
energy.margin | Margem de reserva | Reserve margin | Margen de reserva
energy.renewable | Parcela renovável | Renewable share | Proporción renovable
energy.security | Segurança energética | Energy security | Seguridad energética
energy.blackout_warning | Risco de apagão: a oferta não cobre a demanda. | Blackout risk: supply does not cover demand. | Riesgo de apagón: la oferta no cubre la demanda.
energy.source | Fonte | Source | Fuente
energy.capacity | Capacidade | Capacity | Capacidad
energy.generation | Geração | Generation | Generación
energy.building | Em construção | Under construction | En construcción
energy.co2 | CO₂ | CO₂ | CO₂
energy.policy | Política energética | Energy policy | Política energética
energy.tariff | Índice da tarifa | Tariff index | Índice de la tarifa
energy.apply_tariff | Aplicar tarifa | Apply tariff | Aplicar tarifa
energy.rationing | Racionamento | Rationing | Racionamiento
energy.apply_rationing | Aplicar racionamento | Apply rationing | Aplicar racionamiento
energy.subsidy_note | Tarifas abaixo do custo exigem subsídio de cerca de {value} por ano. | Tariffs below cost need a subsidy of about {value} per year. | Tarifas por debajo del costo requieren un subsidio de unos {value} al año.
energy.build | Construir usina | Build a power plant | Construir central
energy.coal | Carvão | Coal | Carbón
energy.gas | Gás natural | Natural gas | Gas natural
energy.oil | Petróleo | Oil | Petróleo
energy.nuclear | Nuclear | Nuclear | Nuclear
energy.hydro | Hidrelétrica | Hydro | Hidroeléctrica
energy.wind | Eólica | Wind | Eólica
energy.solar | Solar | Solar | Solar
energy.biomass | Biomassa | Biomass | Biomasa
energy.geothermal | Geotérmica | Geothermal | Geotérmica
# --- infrastructure (section 20) ---
infra.intro | Obras têm custo, prazo, risco de atraso e de estouro do orçamento, e geram manutenção depois de prontas. | Projects have a cost, a deadline, risk of delays and overruns, and require maintenance once finished. | Las obras tienen costo, plazo, riesgo de retraso y de sobrecosto, y requieren mantenimiento una vez terminadas.
infra.admin_eff | Eficiência administrativa | Administrative efficiency | Eficiencia administrativa
infra.maintenance | Manutenção anual | Annual maintenance | Mantenimiento anual
infra.completed | Obras concluídas | Completed projects | Obras terminadas
infra.max_active | Obras simultâneas | Simultaneous projects | Obras simultáneas
infra.new | Nova obra | New project | Nueva obra
infra.units | Unidades | Units | Unidades
infra.funding.public | Recursos públicos | Public funds | Fondos públicos
infra.funding.ppp | Parceria público-privada | Public-private partnership | Asociación público-privada
infra.funding.foreign | Financiamento externo | Foreign financing | Financiamiento externo
infra.quote | Custo {cost} · prazo {months} meses (esperado {expected}) · estouro esperado {overrun} · {jobs} empregos · manutenção {maint}/ano | Cost {cost} · deadline {months} months (expected {expected}) · expected overrun {overrun} · {jobs} jobs · maintenance {maint}/year | Costo {cost} · plazo {months} meses (esperado {expected}) · sobrecosto esperado {overrun} · {jobs} empleos · mantenimiento {maint}/año
infra.start | Iniciar obra | Start project | Iniciar obra
infra.active | Obras em andamento | Projects in progress | Obras en curso
infra.no_projects | Nenhuma obra em andamento. | No projects in progress. | Ninguna obra en curso.
infra.delays | {n} meses de atraso | {n} months late | {n} meses de retraso
infra.overrun | estouro {value} | overrun {value} | sobrecosto {value}
infra.cancel | Cancelar | Cancel | Cancelar
infra.component.transport | Transporte | Transport | Transporte
infra.component.energy | Energia | Energy | Energía
infra.component.water | Água e saneamento | Water and sanitation | Agua y saneamiento
infra.component.digital | Digital | Digital | Digital
infra.component.trade | Logística de comércio | Trade logistics | Logística comercial
infra.component.housing | Habitação | Housing | Vivienda
infra.road | Rodovia | Road | Carretera
infra.rail | Ferrovia | Railway | Ferrocarril
infra.port | Porto | Port | Puerto
infra.airport | Aeroporto | Airport | Aeropuerto
infra.waterway | Hidrovia | Waterway | Hidrovía
infra.logistics_hub | Centro logístico | Logistics hub | Centro logístico
infra.power_plant | Usina de energia | Power plant | Central eléctrica
infra.power_grid | Rede de transmissão | Power grid | Red de transmisión
infra.energy_storage | Armazenamento de energia | Energy storage | Almacenamiento de energía
infra.gas_pipeline | Gasoduto | Gas pipeline | Gasoducto
infra.oil_pipeline | Oleoduto | Oil pipeline | Oleoducto
infra.reservoir | Reservatório | Reservoir | Embalse
infra.sanitation | Saneamento | Sanitation | Saneamiento
infra.telecom_network | Rede de telecomunicações | Telecom network | Red de telecomunicaciones
infra.housing | Moradias populares | Social housing | Viviendas sociales
infra.hospital | Hospital | Hospital | Hospital
infra.clinic | Posto de saúde | Clinic | Centro de salud
infra.school | Escola | School | Escuela
infra.daycare | Creche | Day-care centre | Guardería
infra.technical_institute | Instituto técnico | Technical institute | Instituto técnico
infra.university | Universidade | University | Universidad
infra.research_center | Centro de pesquisa | Research centre | Centro de investigación
infra.tech_park | Parque tecnológico | Technology park | Parque tecnológico
infra.space_agency | Agência espacial | Space agency | Agencia espacial
infra.factory | Fábrica | Factory | Fábrica
# --- trade (section 21) ---
trade.intro | Preço mundial = referência × (demanda/oferta)^(1/elasticidade), ajustado aos poucos. Tarifas e embargos afetam preços internos e relações. | World price = reference × (demand/supply)^(1/elasticity), adjusted gradually. Tariffs and embargoes affect domestic prices and relations. | Precio mundial = referencia × (demanda/oferta)^(1/elasticidad), ajustado gradualmente. Aranceles y embargos afectan los precios internos y las relaciones.
trade.world_prices | Preços mundiais | World prices | Precios mundiales
trade.price_index | Índice de preço | Price index | Índice de precio
trade.supply_ratio | Oferta/demanda | Supply/demand | Oferta/demanda
trade.partners | Principais parceiros | Main partners | Principales socios
trade.partner | Parceiro | Partner | Socio
trade.share | Participação | Share | Participación
trade.tariff_in | Tarifa que aplicamos | Tariff we apply | Arancel que aplicamos
trade.tariff_out | Tarifa que sofremos | Tariff we face | Arancel que enfrentamos
trade.tariffs | Tarifas bilaterais | Bilateral tariffs | Aranceles bilaterales
trade.tariff_rate | Tarifa | Tariff | Arancel
trade.apply_tariff | Aplicar tarifa | Apply tariff | Aplicar arancel
trade.embargo | Embargo comercial | Trade embargo | Embargo comercial
market.move_up | Mercado: {resource} sobe {change_pct}% no mês (índice {index}). | Markets: {resource} up {change_pct}% this month (index {index}). | Mercados: {resource} sube {change_pct}% en el mes (índice {index}).
market.move_down | Mercado: {resource} cai {change_pct}% no mês (índice {index}). | Markets: {resource} down {change_pct}% this month (index {index}). | Mercados: {resource} baja {change_pct}% en el mes (índice {index}).
# --- diplomacy (section 22) ---
dip.intro | Relações bilaterais, tratados, organizações internacionais e sanções. Os outros países decidem conforme seus interesses. | Bilateral relations, treaties, international organisations and sanctions. Other countries decide according to their interests. | Relaciones bilaterales, tratados, organizaciones internacionales y sanciones. Los demás países deciden según sus intereses.
dip.rank | Influência diplomática | Diplomatic influence | Influencia diplomática
dip.relation_with | Relação com {country}: {value} | Relations with {country}: {value} | Relación con {country}: {value}
dip.relation | Relação | Relations | Relación
dip.bilateral | Ações bilaterais | Bilateral actions | Acciones bilaterales
dip.acceptance | Chance estimada de aceitação: {value} | Estimated chance of acceptance: {value} | Probabilidad estimada de aceptación: {value}
dip.action.official_visit | Visita oficial | Official visit | Visita oficial
dip.action.open_embassy | Abrir embaixada | Open an embassy | Abrir embajada
dip.action.improve_relations | Aproximação diplomática | Diplomatic outreach | Acercamiento diplomático
dip.action.negotiate_trade | Negociar acordo comercial | Negotiate a trade agreement | Negociar acuerdo comercial
dip.action.propose_treaty | Propor tratado | Propose a treaty | Proponer tratado
dip.action.form_alliance | Propor aliança | Propose an alliance | Proponer alianza
dip.action.science_cooperation | Cooperação científica | Science cooperation | Cooperación científica
dip.action.humanitarian_aid | Ajuda humanitária | Humanitarian aid | Ayuda humanitaria
dip.action.request_support | Pedir apoio | Request support | Pedir apoyo
dip.action.mediate_conflict | Mediar conflito | Mediate a conflict | Mediar conflicto
dip.action.propose_ceasefire | Propor cessar-fogo | Propose a ceasefire | Proponer alto el fuego
dip.action.apply_sanctions | Aplicar sanções | Apply sanctions | Aplicar sanciones
dip.action.lift_sanctions | Retirar sanções | Lift sanctions | Levantar sanciones
dip.action.break_relations | Romper relações | Break off relations | Romper relaciones
dip.treaties | Tratados | Treaties | Tratados
dip.no_treaties | Nenhum tratado em vigor. | No treaties in force. | Ningún tratado vigente.
dip.organizations | Organizações internacionais | International organisations | Organizaciones internacionales
dip.organization | Organização | Organisation | Organización
dip.members | Membros | Members | Miembros
dip.is_member | Membro? | Member? | ¿Miembro?
dip.org_hint | As organizações são fictícias e genéricas; entrar ou sair muda relações e compromissos. | Organisations are fictional and generic; joining or leaving changes relations and commitments. | Las organizaciones son ficticias y genéricas; entrar o salir cambia relaciones y compromisos.
dip.create_org | Criar organização | Create an organisation | Crear organización
dip.org_name | Nome da organização | Organisation name | Nombre de la organización
dip.org_type.trade | Comércio | Trade | Comercio
dip.org_type.defense | Defesa | Defence | Defensa
dip.org_type.climate | Clima | Climate | Clima
dip.org_type.science | Ciência | Science | Ciencia
dip.create_invite | Criar e convidar o país selecionado | Create and invite the selected country | Crear e invitar al país seleccionado
dip.sanctions | Sanções em vigor | Sanctions in force | Sanciones vigentes
dip.sanction_line | {from} sanciona {to} | {from} sanctions {to} | {from} sanciona a {to}
# --- defence (section 23) ---
mil.intro | Representação abstrata: pessoal, equipamento, prontidão e logística. Sem violência gráfica. | Abstract representation: personnel, equipment, readiness and logistics. No graphic violence. | Representación abstracta: personal, equipo, preparación y logística. Sin violencia gráfica.
mil.rank | Capacidade militar (ranking) | Military capacity (rank) | Capacidad militar (ranking)
mil.branch | Força | Branch | Fuerza
mil.branch.army | Exército | Army | Ejército
mil.branch.navy | Marinha | Navy | Armada
mil.branch.air_force | Força aérea | Air force | Fuerza aérea
mil.branch.territorial_defense | Defesa territorial | Territorial defence | Defensa territorial
mil.branch.cyber_defense | Defesa cibernética | Cyber defence | Ciberdefensa
mil.personnel | Pessoal | Personnel | Personal
mil.readiness | Prontidão | Readiness | Preparación
mil.morale | Moral | Morale | Moral
mil.training | Treinamento | Training | Entrenamiento
mil.tech | Tecnologia | Technology | Tecnología
mil.logistics | Logística | Logistics | Logística
mil.actions | Ações | Actions | Acciones
mil.recruit | Recrutar | Recruit | Reclutar
mil.exercise | Exercício militar | Military exercise | Ejercicio militar
mil.modernize | Modernizar | Modernise | Modernizar
mil.mobilize_on | Mobilizar | Mobilise | Movilizar
mil.mobilize_off | Desmobilizar | Demobilise | Desmovilizar
mil.peace_mission | Missão de paz | Peacekeeping mission | Misión de paz
mil.equipment | Equipamento | Equipment | Equipo
mil.units | Unidades | Units | Unidades
mil.acquire | Adquirir | Acquire | Adquirir
mil.buy_national | Comprar da indústria nacional | Buy from domestic industry | Comprar a la industria nacional
mil.buy_abroad | Importar | Import | Importar
mil.eq.land_vehicles | Veículos terrestres | Land vehicles | Vehículos terrestres
mil.eq.armored | Blindados | Armoured vehicles | Blindados
mil.eq.aircraft | Aeronaves | Aircraft | Aeronaves
mil.eq.ships | Navios | Ships | Buques
mil.eq.submarines | Submarinos | Submarines | Submarinos
mil.eq.air_defense | Defesa aérea | Air defence | Defensa aérea
mil.eq.logistics_equipment | Equipamento logístico | Logistics equipment | Equipo logístico
mil.conflicts | Conflitos | Conflicts | Conflictos
mil.no_conflicts | Nenhum conflito ativo. | No active conflicts. | Ningún conflicto activo.
mil.conflict_line | {a} × {b}: {months} meses, intensidade {intensity} | {a} vs {b}: {months} months, intensity {intensity} | {a} vs {b}: {months} meses, intensidad {intensity}
mil.conflict_rules | Conflitos só começam após crise diplomática grave, exigem aprovação interna e têm custo econômico alto. A diplomacia pode encerrá-los. | Conflicts only start after a serious diplomatic crisis, need domestic approval and carry a high economic cost. Diplomacy can end them. | Los conflictos solo empiezan tras una crisis diplomática grave, requieren aprobación interna y tienen un costo económico alto. La diplomacia puede terminarlos.
# --- security (section 24) ---
sec.intro | Criminalidade, polícia, justiça e corrupção. Programas levam meses para surtir efeito. | Crime, police, justice and corruption. Programmes take months to take effect. | Delincuencia, policía, justicia y corrupción. Los programas tardan meses en surtir efecto.
sec.crime | Criminalidade | Crime | Delincuencia
sec.organized_crime | Crime organizado | Organised crime | Crimen organizado
sec.corruption | Corrupção | Corruption | Corrupción
sec.police | Capacidade policial | Police capacity | Capacidad policial
sec.judicial | Eficiência da justiça | Judicial efficiency | Eficiencia judicial
sec.trust | Confiança nas instituições | Trust in institutions | Confianza en las instituciones
sec.institutional_security | Segurança institucional | Institutional security | Seguridad institucional
sec.programs | Programas de segurança | Security programmes | Programas de seguridad
sec.cost_line | custo {cost} do PIB · {months} meses | cost {cost} of GDP · {months} months | costo {cost} del PIB · {months} meses
sec.start | Iniciar | Start | Iniciar
sec.running | Em andamento ({n} meses) | Running ({n} months) | En curso ({n} meses)
sec.action.police_training | Treinamento policial | Police training | Capacitación policial
sec.action.modernization | Modernização policial | Police modernisation | Modernización policial
sec.action.anti_corruption | Combate à corrupção | Anti-corruption drive | Lucha contra la corrupción
sec.action.audits | Auditorias públicas | Public audits | Auditorías públicas
sec.action.prison_reform | Reforma prisional | Prison reform | Reforma penitenciaria
sec.action.social_prevention | Prevenção social | Social prevention | Prevención social
sec.action.infrastructure_protection | Proteção de infraestrutura | Infrastructure protection | Protección de infraestructura
sec.action.international_cooperation | Cooperação internacional | International cooperation | Cooperación internacional
# --- intelligence (section 24) ---
intel.intro | Estimativas sobre outros países, com margem de erro que depende da sua capacidade de inteligência. Dados de outros países nunca são exatos. | Estimates about other countries, with a margin of error that depends on your intelligence capacity. Data on other countries is never exact. | Estimaciones sobre otros países, con un margen de error que depende de su capacidad de inteligencia. Los datos de otros países nunca son exactos.
intel.capacity | Capacidade de inteligência | Intelligence capacity | Capacidad de inteligencia
intel.estimates | Estimativas | Estimates | Estimaciones
intel.range | entre {low} e {high} (confiança {confidence}) | between {low} and {high} (confidence {confidence}) | entre {low} y {high} (confianza {confidence})
intel.key.approval | Aprovação do governo | Government approval | Aprobación del gobierno
intel.key.debt | Dívida | Debt | Deuda
intel.key.military_power | Poder militar | Military power | Poder militar
intel.key.reserves | Reservas | Reserves | Reservas
intel.key.stability | Estabilidade | Stability | Estabilidad
intel.assessment | Avaliação de ameaças | Threat assessment | Evaluación de amenazas
intel.no_threats | Nenhuma ameaça relevante identificada. | No relevant threats identified. | Ninguna amenaza relevante identificada.
intel.partner_risk | Risco | Risk | Riesgo
# --- technology (section 25) ---
tech.intro | Pesquise tecnologias com pré-requisitos. A velocidade depende do gasto em P&D, universidades e institutos. | Research technologies with prerequisites. Speed depends on R&D spending, universities and institutes. | Investigue tecnologías con prerrequisitos. La velocidad depende del gasto en I+D, universidades e institutos.
tech.points | Pontos de pesquisa/mês | Research points/month | Puntos de investigación/mes
tech.capacity | Capacidade de pesquisa | Research capacity | Capacidad de investigación
tech.level | Nível tecnológico | Technology level | Nivel tecnológico
tech.done | Tecnologias concluídas | Technologies completed | Tecnologías completadas
tech.researching | Pesquisando: {name} ({progress}) | Researching: {name} ({progress}) | Investigando: {name} ({progress})
tech.queue | Fila | Queue | Cola
tech.tree | Árvore tecnológica | Technology tree | Árbol tecnológico
tech.name | Tecnologia | Technology | Tecnología
tech.category | Área | Field | Área
tech.cost | Custo (pontos) | Cost (points) | Costo (puntos)
tech.months | Meses estimados | Estimated months | Meses estimados
tech.status | Situação | Status | Estado
tech.status.available | disponível | available | disponible
tech.status.prereq | falta pré-requisito | missing prerequisite | falta prerrequisito
tech.click_hint | Toque em uma tecnologia disponível para colocá-la na fila. | Tap an available technology to add it to the queue. | Toque una tecnología disponible para añadirla a la cola.
tech.institutions | Instituições de pesquisa | Research institutions | Instituciones de investigación
tech.inst.universities | Universidades | Universities | Universidades
tech.inst.research_centers | Centros de pesquisa | Research centres | Centros de investigación
tech.inst.tech_parks | Parques tecnológicos | Technology parks | Parques tecnológicos
tech.inst.space_agency | Agência espacial | Space agency | Agencia espacial
techcat.agriculture | Agricultura | Agriculture | Agricultura
techcat.industry | Indústria | Industry | Industria
techcat.energy | Energia | Energy | Energía
techcat.medicine | Medicina | Medicine | Medicina
techcat.computing | Computação | Computing | Computación
techcat.artificial_intelligence | Inteligência artificial | Artificial intelligence | Inteligencia artificial
techcat.telecommunications | Telecomunicações | Telecommunications | Telecomunicaciones
techcat.transport | Transporte | Transport | Transporte
techcat.defense | Defesa | Defence | Defensa
techcat.space | Espaço | Space | Espacio
techcat.environment | Meio ambiente | Environment | Medio ambiente
techcat.automation | Automação | Automation | Automatización
techcat.semiconductors | Semicondutores | Semiconductors | Semiconductores
tech.precision_agriculture | Agricultura de precisão | Precision agriculture | Agricultura de precisión
tech.drought_crops | Cultivos resistentes à seca | Drought-resistant crops | Cultivos resistentes a la sequía
tech.vertical_farming | Fazendas verticais | Vertical farming | Granjas verticales
tech.lean_manufacturing | Manufatura enxuta | Lean manufacturing | Manufactura esbelta
tech.advanced_materials | Materiais avançados | Advanced materials | Materiales avanzados
tech.circular_economy | Economia circular | Circular economy | Economía circular
tech.efficient_turbines | Turbinas eficientes | Efficient turbines | Turbinas eficientes
tech.advanced_photovoltaics | Fotovoltaica avançada | Advanced photovoltaics | Fotovoltaica avanzada
tech.grid_storage | Armazenamento na rede | Grid storage | Almacenamiento en red
tech.small_modular_reactors | Reatores modulares pequenos | Small modular reactors | Reactores modulares pequeños
tech.green_hydrogen | Hidrogênio verde | Green hydrogen | Hidrógeno verde
tech.vaccine_platforms | Plataformas de vacinas | Vaccine platforms | Plataformas de vacunas
tech.telemedicine | Telemedicina | Telemedicine | Telemedicina
tech.genomic_medicine | Medicina genômica | Genomic medicine | Medicina genómica
tech.high_performance_computing | Computação de alto desempenho | High-performance computing | Computación de alto rendimiento
tech.quantum_computing | Computação quântica | Quantum computing | Computación cuántica
tech.applied_ai | IA aplicada | Applied AI | IA aplicada
tech.ai_public_services | IA nos serviços públicos | AI in public services | IA en los servicios públicos
tech.mobile_broadband | Banda larga móvel | Mobile broadband | Banda ancha móvil
tech.fiber_backbone | Rede de fibra óptica | Fibre backbone | Red troncal de fibra
tech.next_gen_networks | Redes de nova geração | Next-generation networks | Redes de nueva generación
tech.electric_vehicles | Veículos elétricos | Electric vehicles | Vehículos eléctricos
tech.high_speed_rail | Trem de alta velocidade | High-speed rail | Tren de alta velocidad
tech.autonomous_logistics | Logística autônoma | Autonomous logistics | Logística autónoma
tech.secure_communications | Comunicações seguras | Secure communications | Comunicaciones seguras
tech.air_defense_networks | Redes de defesa aérea | Air-defence networks | Redes de defensa aérea
tech.precision_systems | Sistemas de precisão | Precision systems | Sistemas de precisión
tech.satellite_launch | Lançamento de satélites | Satellite launch | Lanzamiento de satélites
tech.earth_observation | Observação da Terra | Earth observation | Observación de la Tierra
tech.carbon_capture | Captura de carbono | Carbon capture | Captura de carbono
tech.water_recycling | Reúso de água | Water recycling | Reutilización de agua
tech.reforestation_science | Ciência da restauração florestal | Reforestation science | Ciencia de la reforestación
tech.industrial_automation | Automação industrial | Industrial automation | Automatización industrial
tech.advanced_robotics | Robótica avançada | Advanced robotics | Robótica avanzada
tech.chip_packaging | Encapsulamento de chips | Chip packaging | Encapsulado de chips
tech.advanced_chip_design | Projeto avançado de chips | Advanced chip design | Diseño avanzado de chips
# --- environment (section 26) ---
env.intro | Emissões, poluição, florestas, água e riscos climáticos do seu país. | Your country's emissions, pollution, forests, water and climate risks. | Emisiones, contaminación, bosques, agua y riesgos climáticos de su país.
env.climate_note | Emissões acumuladas no mundo desde 2026: {co2} Gt CO₂. O clima reage lentamente ao total mundial. | World cumulative emissions since 2026: {co2} Gt CO₂. The climate responds slowly to the world total. | Emisiones acumuladas en el mundo desde 2026: {co2} Gt CO₂. El clima reacciona lentamente al total mundial.
env.disaster | Risco de desastres | Disaster risk | Riesgo de desastres
env.policies | Políticas ambientais | Environmental policies | Políticas ambientales
env.carbon_tax | Imposto sobre carbono | Carbon tax | Impuesto al carbono
env.green_incentives | Incentivos verdes | Green incentives | Incentivos verdes
env.protection | Proteção ambiental | Environmental protection | Protección ambiental
env.reforestation | Reflorestamento | Reforestation | Reforestación
env.prevention | Prevenção de desastres | Disaster prevention | Prevención de desastres
env.apply | Aplicar políticas | Apply policies | Aplicar políticas
# --- ministries ---
min.intro | Ministros fictícios com competência, lealdade e risco de escândalo. Trocar ministros custa capital político. | Fictional ministers with competence, loyalty and scandal risk. Replacing ministers costs political capital. | Ministros ficticios con competencia, lealtad y riesgo de escándalo. Cambiar ministros cuesta capital político.
min.area | Área | Area | Área
min.minister | Ministro(a) | Minister | Ministro(a)
min.competence | Competência | Competence | Competencia
min.loyalty | Lealdade | Loyalty | Lealtad
min.risk | Risco de escândalo | Scandal risk | Riesgo de escándalo
min.months | Meses no cargo | Months in office | Meses en el cargo
min.candidates | Candidatos para {area} | Candidates for {area} | Candidatos para {area}
min.appoint | Nomear | Appoint | Nombrar
min.fictional | Todos os nomes são fictícios. | All names are fictional. | Todos los nombres son ficticios.
min.err_area | Ministério inválido. | Invalid ministry. | Ministerio no válido.
ministry.economy | Economia | Economy | Economía
ministry.health | Saúde | Health | Salud
ministry.education | Educação | Education | Educación
ministry.social | Desenvolvimento social | Social development | Desarrollo social
ministry.industry | Indústria | Industry | Industria
ministry.energy | Energia | Energy | Energía
ministry.infrastructure | Infraestrutura | Infrastructure | Infraestructura
ministry.foreign | Relações exteriores | Foreign affairs | Relaciones exteriores
ministry.defense | Defesa | Defence | Defensa
ministry.justice | Justiça e segurança | Justice and security | Justicia y seguridad
ministry.science | Ciência e tecnologia | Science and technology | Ciencia y tecnología
ministry.environment | Meio ambiente | Environment | Medio ambiente
""")
