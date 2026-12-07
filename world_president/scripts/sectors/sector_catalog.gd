class_name SectorCatalog
extends RefCounted
## Game-design tables for the sector systems (Marco 2). These are simulation
## parameters, not data about real countries. Country endowments come from
## data/countries/countries.json (see docs/DATA.md).
##
## Units
##   resources: physical unit per year (see "unit"); prices in USD per unit.
##   industry:  capacity and output in USD bn per year (2026 prices).
##   energy:    TWh per year, capacity in GW.

# --- Natural resources ----------------------------------------------------------
# elasticity: price response to log(demand/supply); demand_elasticity: substitution;
# cost: production cost as share of the reference price (median producer);
# env: environmental impact 0..1; logistics: dependence on transport 0..1.
const RESOURCES := {
	"oil":         {"unit": "Mbbl", "price": 75.0e6, "elasticity": 1.6, "demand_elasticity": 0.10, "cost": 0.55, "env": 0.8, "logistics": 0.7, "renewable": false, "group": "energy"},
	"natural_gas": {"unit": "bcm", "price": 300.0e6, "elasticity": 1.8, "demand_elasticity": 0.12, "cost": 0.5, "env": 0.6, "logistics": 0.9, "renewable": false, "group": "energy"},
	"coal":        {"unit": "Mt", "price": 120.0e6, "elasticity": 1.2, "demand_elasticity": 0.15, "cost": 0.6, "env": 1.0, "logistics": 0.8, "renewable": false, "group": "energy"},
	"iron_ore":    {"unit": "Mt", "price": 100.0e6, "elasticity": 1.0, "demand_elasticity": 0.10, "cost": 0.45, "env": 0.6, "logistics": 0.9, "renewable": false, "group": "metal"},
	"copper":      {"unit": "kt", "price": 9.0e6, "elasticity": 1.1, "demand_elasticity": 0.12, "cost": 0.55, "env": 0.6, "logistics": 0.5, "renewable": false, "group": "metal"},
	"gold":        {"unit": "t", "price": 110.0e6, "elasticity": 0.6, "demand_elasticity": 0.30, "cost": 0.45, "env": 0.5, "logistics": 0.1, "renewable": false, "group": "metal"},
	"silver":      {"unit": "t", "price": 1.2e6, "elasticity": 0.8, "demand_elasticity": 0.25, "cost": 0.5, "env": 0.5, "logistics": 0.2, "renewable": false, "group": "metal"},
	"lithium":     {"unit": "kt", "price": 55.0e6, "elasticity": 1.5, "demand_elasticity": 0.08, "cost": 0.6, "env": 0.5, "logistics": 0.4, "renewable": false, "group": "metal"},
	"uranium":     {"unit": "t", "price": 0.19e6, "elasticity": 1.3, "demand_elasticity": 0.03, "cost": 0.6, "env": 0.6, "logistics": 0.3, "renewable": false, "group": "energy"},
	"nickel":      {"unit": "kt", "price": 16.0e6, "elasticity": 1.1, "demand_elasticity": 0.10, "cost": 0.6, "env": 0.7, "logistics": 0.5, "renewable": false, "group": "metal"},
	"bauxite":     {"unit": "Mt", "price": 65.0e6, "elasticity": 0.9, "demand_elasticity": 0.10, "cost": 0.5, "env": 0.6, "logistics": 0.9, "renewable": false, "group": "metal"},
	"rare_earths": {"unit": "kt", "price": 8.0e6, "elasticity": 1.6, "demand_elasticity": 0.05, "cost": 0.6, "env": 0.9, "logistics": 0.3, "renewable": false, "group": "metal"},
	"cobalt":      {"unit": "kt", "price": 30.0e6, "elasticity": 1.4, "demand_elasticity": 0.08, "cost": 0.6, "env": 0.7, "logistics": 0.4, "renewable": false, "group": "metal"},
	"phosphate":   {"unit": "Mt", "price": 100.0e6, "elasticity": 1.0, "demand_elasticity": 0.08, "cost": 0.5, "env": 0.6, "logistics": 0.8, "renewable": false, "group": "mineral"},
	"potash":      {"unit": "Mt", "price": 300.0e6, "elasticity": 1.0, "demand_elasticity": 0.08, "cost": 0.5, "env": 0.5, "logistics": 0.8, "renewable": false, "group": "mineral"},
	"timber":      {"unit": "Mm3", "price": 45.0e6, "elasticity": 0.8, "demand_elasticity": 0.15, "cost": 0.6, "env": 0.7, "logistics": 0.8, "renewable": true, "group": "forest"},
	"water":       {"unit": "km3", "price": 0.0, "elasticity": 0.0, "demand_elasticity": 0.10, "cost": 0.0, "env": 0.2, "logistics": 1.0, "renewable": true, "group": "water"},
	"wheat":       {"unit": "Mt", "price": 230.0e6, "elasticity": 1.4, "demand_elasticity": 0.05, "cost": 0.7, "env": 0.3, "logistics": 0.7, "renewable": true, "group": "food"},
	"corn":        {"unit": "Mt", "price": 190.0e6, "elasticity": 1.3, "demand_elasticity": 0.08, "cost": 0.7, "env": 0.3, "logistics": 0.7, "renewable": true, "group": "food"},
	"rice":        {"unit": "Mt", "price": 450.0e6, "elasticity": 1.5, "demand_elasticity": 0.04, "cost": 0.7, "env": 0.4, "logistics": 0.6, "renewable": true, "group": "food"},
	"soy":         {"unit": "Mt", "price": 400.0e6, "elasticity": 1.2, "demand_elasticity": 0.10, "cost": 0.7, "env": 0.5, "logistics": 0.7, "renewable": true, "group": "food"},
	"coffee":      {"unit": "Mt", "price": 6000.0e6, "elasticity": 1.0, "demand_elasticity": 0.20, "cost": 0.65, "env": 0.3, "logistics": 0.5, "renewable": true, "group": "food"},
	"sugar":       {"unit": "Mt", "price": 450.0e6, "elasticity": 1.1, "demand_elasticity": 0.10, "cost": 0.7, "env": 0.4, "logistics": 0.6, "renewable": true, "group": "food"},
	"cotton":      {"unit": "Mt", "price": 1700.0e6, "elasticity": 1.0, "demand_elasticity": 0.15, "cost": 0.7, "env": 0.4, "logistics": 0.6, "renewable": true, "group": "food"},
	"meat":        {"unit": "Mt", "price": 3500.0e6, "elasticity": 1.0, "demand_elasticity": 0.10, "cost": 0.75, "env": 0.7, "logistics": 0.5, "renewable": true, "group": "food"},
	"fish":        {"unit": "Mt", "price": 2000.0e6, "elasticity": 1.0, "demand_elasticity": 0.12, "cost": 0.7, "env": 0.4, "logistics": 0.5, "renewable": true, "group": "food"},
}
const FOOD := ["wheat", "corn", "rice", "soy", "sugar", "meat", "fish"]

# --- Industry --------------------------------------------------------------------
# inputs: resource units or other-industry USD bn per USD bn of output.
# energy: TWh per USD bn; labour: thousand workers per USD bn; tech: minimum
# technology level (0..1) for efficient operation; weight: typical share of
# manufacturing in a diversified economy (used to size starting capacity).
const INDUSTRIES := {
	"refinery":            {"cat": "energy", "inputs": {"oil": 11.0}, "energy": 0.05, "labour": 0.5, "tech": 0.3, "weight": 6.0},
	"petrochemicals":      {"cat": "chemical", "inputs": {"refinery": 0.35, "natural_gas": 0.15}, "energy": 0.12, "labour": 0.8, "tech": 0.4, "weight": 3.0},
	"steel":               {"cat": "heavy", "inputs": {"iron_ore": 2.7, "coal": 1.3}, "energy": 0.35, "labour": 1.5, "tech": 0.3, "weight": 5.0},
	"aluminium":           {"cat": "heavy", "inputs": {"bauxite": 1.5}, "energy": 5.0, "labour": 1.0, "tech": 0.4, "weight": 2.0},
	"nonferrous_metals":   {"cat": "heavy", "inputs": {"copper": 60.0, "nickel": 6.0}, "energy": 0.4, "labour": 1.0, "tech": 0.4, "weight": 2.0},
	"cement":              {"cat": "heavy", "inputs": {"coal": 0.6}, "energy": 0.6, "labour": 2.0, "tech": 0.2, "weight": 2.0},
	"fertilizers":         {"cat": "chemical", "inputs": {"natural_gas": 0.6, "phosphate": 2.0, "potash": 0.5}, "energy": 0.3, "labour": 0.8, "tech": 0.3, "weight": 1.5},
	"chemicals":           {"cat": "chemical", "inputs": {"petrochemicals": 0.25, "natural_gas": 0.05}, "energy": 0.2, "labour": 1.2, "tech": 0.4, "weight": 6.0},
	"pharmaceuticals":     {"cat": "high_tech", "inputs": {"chemicals": 0.15}, "energy": 0.03, "labour": 1.5, "tech": 0.6, "weight": 4.0},
	"plastics_rubber":     {"cat": "chemical", "inputs": {"petrochemicals": 0.3}, "energy": 0.1, "labour": 2.5, "tech": 0.3, "weight": 3.0},
	"automotive":          {"cat": "mechanical", "inputs": {"steel": 0.08, "auto_parts": 0.35, "electronics": 0.05, "plastics_rubber": 0.04}, "energy": 0.05, "labour": 2.0, "tech": 0.5, "weight": 8.0},
	"auto_parts":          {"cat": "mechanical", "inputs": {"steel": 0.1, "nonferrous_metals": 0.03, "plastics_rubber": 0.06}, "energy": 0.06, "labour": 3.5, "tech": 0.4, "weight": 4.0},
	"shipbuilding":        {"cat": "mechanical", "inputs": {"steel": 0.25, "industrial_equipment": 0.1}, "energy": 0.05, "labour": 4.0, "tech": 0.5, "weight": 1.0},
	"aerospace":           {"cat": "high_tech", "inputs": {"aluminium": 0.06, "electronics": 0.1, "nonferrous_metals": 0.03}, "energy": 0.03, "labour": 2.5, "tech": 0.8, "weight": 2.0},
	"electronics":         {"cat": "high_tech", "inputs": {"semiconductors": 0.2, "copper": 8.0, "plastics_rubber": 0.03}, "energy": 0.04, "labour": 3.0, "tech": 0.6, "weight": 8.0},
	"semiconductors":      {"cat": "high_tech", "inputs": {"chemicals": 0.05, "rare_earths": 0.5}, "energy": 0.25, "labour": 1.0, "tech": 0.85, "weight": 3.0},
	"batteries":           {"cat": "energy_equipment", "inputs": {"lithium": 0.6, "nickel": 2.0, "cobalt": 0.4, "chemicals": 0.05}, "energy": 0.1, "labour": 1.2, "tech": 0.65, "weight": 1.5},
	"solar_panels":        {"cat": "energy_equipment", "inputs": {"semiconductors": 0.08, "aluminium": 0.05, "silver": 12.0}, "energy": 0.3, "labour": 1.5, "tech": 0.55, "weight": 1.0},
	"wind_turbines":       {"cat": "energy_equipment", "inputs": {"steel": 0.15, "rare_earths": 0.8, "nonferrous_metals": 0.05}, "energy": 0.05, "labour": 2.0, "tech": 0.6, "weight": 0.8},
	"agricultural_machinery": {"cat": "mechanical", "inputs": {"steel": 0.15, "auto_parts": 0.1}, "energy": 0.05, "labour": 2.5, "tech": 0.45, "weight": 1.5},
	"industrial_equipment": {"cat": "mechanical", "inputs": {"steel": 0.12, "electronics": 0.05, "nonferrous_metals": 0.03}, "energy": 0.05, "labour": 3.0, "tech": 0.5, "weight": 6.0},
	"electrical_equipment": {"cat": "mechanical", "inputs": {"copper": 15.0, "steel": 0.05, "electronics": 0.05}, "energy": 0.05, "labour": 3.0, "tech": 0.5, "weight": 4.0},
	"food_processing":     {"cat": "agrifood", "inputs": {"wheat": 1.0, "corn": 0.6, "rice": 0.4, "soy": 0.3, "sugar": 0.2}, "energy": 0.05, "labour": 4.0, "tech": 0.2, "weight": 9.0},
	"meat_processing":     {"cat": "agrifood", "inputs": {"meat": 0.2, "fish": 0.06}, "energy": 0.04, "labour": 4.0, "tech": 0.2, "weight": 4.0},
	"beverages":           {"cat": "agrifood", "inputs": {"sugar": 0.3, "coffee": 0.01, "water": 0.002}, "energy": 0.03, "labour": 2.0, "tech": 0.2, "weight": 3.0},
	"animal_feed":         {"cat": "agrifood", "inputs": {"soy": 1.2, "corn": 2.0}, "energy": 0.03, "labour": 1.0, "tech": 0.2, "weight": 1.5},
	"biofuels":            {"cat": "energy", "inputs": {"corn": 2.0, "sugar": 1.0}, "energy": 0.05, "labour": 1.0, "tech": 0.3, "weight": 0.8},
	"textiles":            {"cat": "consumer", "inputs": {"cotton": 0.1, "petrochemicals": 0.05}, "energy": 0.08, "labour": 8.0, "tech": 0.2, "weight": 3.0},
	"apparel":             {"cat": "consumer", "inputs": {"textiles": 0.35}, "energy": 0.02, "labour": 12.0, "tech": 0.15, "weight": 3.0},
	"footwear_leather":    {"cat": "consumer", "inputs": {"meat": 0.02, "plastics_rubber": 0.08}, "energy": 0.02, "labour": 10.0, "tech": 0.15, "weight": 1.0},
	"pulp_paper":          {"cat": "consumer", "inputs": {"timber": 4.0, "water": 0.005}, "energy": 0.4, "labour": 1.5, "tech": 0.3, "weight": 2.0},
	"wood_products":       {"cat": "consumer", "inputs": {"timber": 5.0}, "energy": 0.05, "labour": 4.0, "tech": 0.15, "weight": 1.5},
	"furniture":           {"cat": "consumer", "inputs": {"wood_products": 0.3, "steel": 0.03, "textiles": 0.03}, "energy": 0.02, "labour": 6.0, "tech": 0.15, "weight": 1.5},
	"glass_ceramics":      {"cat": "heavy", "inputs": {"natural_gas": 0.1}, "energy": 0.5, "labour": 3.0, "tech": 0.3, "weight": 1.5},
	"medical_equipment":   {"cat": "high_tech", "inputs": {"electronics": 0.15, "plastics_rubber": 0.05, "steel": 0.02}, "energy": 0.03, "labour": 2.5, "tech": 0.7, "weight": 2.0},
	"defense_equipment":   {"cat": "defense", "inputs": {"steel": 0.1, "electronics": 0.12, "aluminium": 0.03}, "energy": 0.04, "labour": 2.5, "tech": 0.65, "weight": 1.5},
	"telecom_equipment":   {"cat": "high_tech", "inputs": {"semiconductors": 0.15, "copper": 5.0, "electronics": 0.1}, "energy": 0.03, "labour": 2.0, "tech": 0.7, "weight": 2.0},
	"data_centers":        {"cat": "services", "inputs": {"electronics": 0.1, "semiconductors": 0.05, "water": 0.003}, "energy": 2.0, "labour": 0.5, "tech": 0.7, "weight": 1.5},
	"software_services":   {"cat": "services", "inputs": {"data_centers": 0.05, "telecommunications": 0.03}, "energy": 0.02, "labour": 3.0, "tech": 0.6, "weight": 5.0},
	"telecommunications":  {"cat": "services", "inputs": {"telecom_equipment": 0.12, "electrical_equipment": 0.02}, "energy": 0.1, "labour": 1.5, "tech": 0.5, "weight": 4.0},
	"transport_logistics": {"cat": "services", "inputs": {"refinery": 0.15, "automotive": 0.03}, "energy": 0.05, "labour": 6.0, "tech": 0.2, "weight": 8.0},
	"construction":        {"cat": "heavy", "inputs": {"cement": 0.08, "steel": 0.06, "wood_products": 0.02, "glass_ceramics": 0.02}, "energy": 0.03, "labour": 9.0, "tech": 0.2, "weight": 10.0},
	"railway_equipment":   {"cat": "mechanical", "inputs": {"steel": 0.2, "electrical_equipment": 0.1}, "energy": 0.04, "labour": 3.0, "tech": 0.5, "weight": 0.8},
	"machine_tools":       {"cat": "mechanical", "inputs": {"steel": 0.1, "electronics": 0.08}, "energy": 0.04, "labour": 3.0, "tech": 0.6, "weight": 1.5},
	"consumer_appliances": {"cat": "consumer", "inputs": {"steel": 0.08, "electronics": 0.1, "plastics_rubber": 0.06, "copper": 4.0}, "energy": 0.04, "labour": 3.5, "tech": 0.4, "weight": 3.0},
	"jewelry":             {"cat": "consumer", "inputs": {"gold": 0.006, "silver": 30.0}, "energy": 0.01, "labour": 3.0, "tech": 0.2, "weight": 0.8},
	"nuclear_fuel":        {"cat": "energy", "inputs": {"uranium": 2500.0, "chemicals": 0.05}, "energy": 0.3, "labour": 0.5, "tech": 0.8, "weight": 0.3},
	"rare_earth_processing": {"cat": "heavy", "inputs": {"rare_earths": 60.0, "chemicals": 0.1}, "energy": 0.3, "labour": 1.0, "tech": 0.6, "weight": 0.2},
	"lithium_refining":    {"cat": "chemical", "inputs": {"lithium": 12.0, "chemicals": 0.1}, "energy": 0.2, "labour": 0.6, "tech": 0.55, "weight": 0.2},
	"printing_publishing": {"cat": "consumer", "inputs": {"pulp_paper": 0.2}, "energy": 0.02, "labour": 4.0, "tech": 0.2, "weight": 1.0},
}
const INDUSTRY_CATEGORIES := ["energy", "heavy", "chemical", "mechanical", "high_tech", "energy_equipment",
	"agrifood", "consumer", "services", "defense"]

# --- Energy ------------------------------------------------------------------------------
# cf: capacity factor; capex: USD bn per GW; months: construction time;
# opex: USD per MWh excluding fuel; co2: t per MWh; fuel: resource and units per TWh.
const ENERGY_SOURCES := {
	"hydro":      {"cf": 0.42, "capex": 2.5, "months": 60, "opex": 8.0, "co2": 0.0, "fuel": "", "fuel_per_twh": 0.0, "renewable": true, "dispatchable": true},
	"solar":      {"cf": 0.17, "capex": 0.8, "months": 12, "opex": 6.0, "co2": 0.0, "fuel": "", "fuel_per_twh": 0.0, "renewable": true, "dispatchable": false},
	"wind":       {"cf": 0.30, "capex": 1.4, "months": 18, "opex": 10.0, "co2": 0.0, "fuel": "", "fuel_per_twh": 0.0, "renewable": true, "dispatchable": false},
	"nuclear":    {"cf": 0.85, "capex": 7.0, "months": 84, "opex": 25.0, "co2": 0.0, "fuel": "uranium", "fuel_per_twh": 20.0, "renewable": false, "dispatchable": true},
	"coal":       {"cf": 0.55, "capex": 1.8, "months": 42, "opex": 12.0, "co2": 0.95, "fuel": "coal", "fuel_per_twh": 0.42, "renewable": false, "dispatchable": true},
	"gas":        {"cf": 0.50, "capex": 0.9, "months": 24, "opex": 8.0, "co2": 0.45, "fuel": "natural_gas", "fuel_per_twh": 0.19, "renewable": false, "dispatchable": true},
	"oil":        {"cf": 0.30, "capex": 1.0, "months": 18, "opex": 10.0, "co2": 0.75, "fuel": "oil", "fuel_per_twh": 1.47, "renewable": false, "dispatchable": true},
	"biomass":    {"cf": 0.55, "capex": 2.5, "months": 24, "opex": 20.0, "co2": 0.05, "fuel": "timber", "fuel_per_twh": 0.9, "renewable": true, "dispatchable": true},
	"geothermal": {"cf": 0.75, "capex": 4.0, "months": 36, "opex": 15.0, "co2": 0.0, "fuel": "", "fuel_per_twh": 0.0, "renewable": true, "dispatchable": true},
}

# --- Infrastructure ----------------------------------------------------------------------
# cost: USD bn per unit; months: base duration; maint: yearly maintenance as share of cost;
# jobs: thousand jobs per USD bn during construction; component: stock it raises;
# effect: index points per USD bn relative to GDP size (see InfrastructureEngine); env: impact.
const INFRASTRUCTURE := {
	"road":            {"cost": 2.0, "months": 30, "maint": 0.03, "jobs": 9.0, "component": "transport", "env": 0.4, "unit": "1000 km"},
	"rail":            {"cost": 8.0, "months": 48, "maint": 0.025, "jobs": 7.0, "component": "transport", "env": 0.2, "unit": "1000 km"},
	"port":            {"cost": 3.0, "months": 36, "maint": 0.02, "jobs": 6.0, "component": "trade", "env": 0.3, "unit": "terminal"},
	"airport":         {"cost": 2.5, "months": 36, "maint": 0.03, "jobs": 6.0, "component": "trade", "env": 0.3, "unit": "airport"},
	"waterway":        {"cost": 1.5, "months": 30, "maint": 0.02, "jobs": 5.0, "component": "transport", "env": 0.3, "unit": "1000 km"},
	"logistics_hub":   {"cost": 0.8, "months": 18, "maint": 0.03, "jobs": 6.0, "component": "trade", "env": 0.1, "unit": "hub"},
	"power_grid":      {"cost": 3.0, "months": 30, "maint": 0.02, "jobs": 5.0, "component": "energy", "env": 0.1, "unit": "1000 km"},
	"telecom_network": {"cost": 1.5, "months": 18, "maint": 0.05, "jobs": 4.0, "component": "digital", "env": 0.05, "unit": "region"},
	"sanitation":      {"cost": 1.0, "months": 24, "maint": 0.03, "jobs": 8.0, "component": "water", "env": -0.3, "unit": "1M people"},
	"housing":         {"cost": 0.05, "months": 18, "maint": 0.01, "jobs": 10.0, "component": "housing", "env": 0.1, "unit": "1000 homes"},
	"reservoir":       {"cost": 1.2, "months": 36, "maint": 0.015, "jobs": 6.0, "component": "water", "env": 0.4, "unit": "reservoir"},
	"oil_pipeline":    {"cost": 1.5, "months": 30, "maint": 0.02, "jobs": 5.0, "component": "energy", "env": 0.4, "unit": "1000 km"},
	"gas_pipeline":    {"cost": 1.8, "months": 30, "maint": 0.02, "jobs": 5.0, "component": "energy", "env": 0.3, "unit": "1000 km"},
	"power_plant":     {"cost": 0.0, "months": 0, "maint": 0.02, "jobs": 4.0, "component": "energy", "env": 0.0, "unit": "GW"},
	"energy_storage":  {"cost": 0.35, "months": 12, "maint": 0.02, "jobs": 3.0, "component": "energy", "env": 0.05, "unit": "GWh"},
	"hospital":        {"cost": 0.15, "months": 30, "maint": 0.08, "jobs": 8.0, "component": "health", "env": 0.0, "unit": "hospital"},
	"clinic":          {"cost": 0.004, "months": 9, "maint": 0.1, "jobs": 8.0, "component": "health", "env": 0.0, "unit": "unit"},
	"school":          {"cost": 0.006, "months": 12, "maint": 0.06, "jobs": 8.0, "component": "education", "env": 0.0, "unit": "school"},
	"daycare":         {"cost": 0.002, "months": 9, "maint": 0.08, "jobs": 8.0, "component": "education", "env": 0.0, "unit": "unit"},
	"university":      {"cost": 0.3, "months": 36, "maint": 0.06, "jobs": 6.0, "component": "education", "env": 0.0, "unit": "campus"},
	"technical_institute": {"cost": 0.05, "months": 18, "maint": 0.06, "jobs": 6.0, "component": "education", "env": 0.0, "unit": "institute"},
	"research_center": {"cost": 0.2, "months": 24, "maint": 0.08, "jobs": 4.0, "component": "science", "env": 0.0, "unit": "center"},
	"tech_park":       {"cost": 0.5, "months": 30, "maint": 0.04, "jobs": 5.0, "component": "science", "env": 0.05, "unit": "park"},
	"space_agency":    {"cost": 1.0, "months": 36, "maint": 0.15, "jobs": 3.0, "component": "science", "env": 0.0, "unit": "agency"},
	"factory":         {"cost": 0.0, "months": 24, "maint": 0.03, "jobs": 5.0, "component": "industry", "env": 0.3, "unit": "USD bn capacity"},
}
const INFRA_COMPONENTS := ["transport", "trade", "energy", "digital", "water", "housing"]

# --- Social programs (section 15) -------------------------------------------------------------
# segment: eligible population; months: payments per year; admin: base administrative share;
# effects per 1% of GDP spent (before diminishing returns).
const SOCIAL_POLICIES := {
	"cash_transfer":     {"segment": "poor", "months": 12, "admin": 0.04, "poverty": -0.30, "consumption": 0.8, "education": 0.02, "health": 0.02},
	"student_grant":     {"segment": "students", "months": 10, "admin": 0.05, "poverty": -0.05, "consumption": 0.5, "education": 0.15, "health": 0.0},
	"unemployment_insurance": {"segment": "unemployed_formal", "months": 12, "admin": 0.05, "poverty": -0.10, "consumption": 0.9, "education": 0.0, "health": 0.0},
	"popular_housing":   {"segment": "low_income_households", "months": 12, "admin": 0.08, "poverty": -0.08, "consumption": 0.4, "education": 0.0, "health": 0.05, "housing": 0.25},
	"school_meals":      {"segment": "school_children", "months": 10, "admin": 0.06, "poverty": -0.06, "consumption": 0.3, "education": 0.08, "health": 0.06, "food": 0.2},
	"preventive_health": {"segment": "everyone", "months": 12, "admin": 0.06, "poverty": -0.02, "consumption": 0.1, "education": 0.0, "health": 0.20},
	"child_benefit":     {"segment": "children", "months": 12, "admin": 0.04, "poverty": -0.18, "consumption": 0.7, "education": 0.05, "health": 0.04},
	"pension":           {"segment": "elderly", "months": 13, "admin": 0.03, "poverty": -0.12, "consumption": 0.8, "education": 0.0, "health": 0.03},
	"job_training":      {"segment": "unemployed", "months": 12, "admin": 0.10, "poverty": -0.04, "consumption": 0.3, "education": 0.06, "health": 0.0, "employment": 0.15},
}
const CONDITIONALITIES := ["none", "school_attendance", "health_checkups", "job_search", "community_work"]
const INDEXATION := ["none", "inflation", "wages"]
const REGIONS := ["all", "urban", "rural"]

# --- Technology tree (section 25) ---------------------------------------------------------
# cost: research points (1 point ~ USD 0.1 bn of effective R&D); months: minimum duration;
# capacity: minimum scientific capacity 0..1; effects: modifiers applied when completed.
const TECHS := {
	"precision_agriculture": {"cat": "agriculture", "cost": 20.0, "months": 24, "req": [], "capacity": 0.2, "effects": {"agri_yield": 0.06}},
	"drought_crops":         {"cat": "agriculture", "cost": 35.0, "months": 36, "req": ["precision_agriculture"], "capacity": 0.35, "effects": {"agri_yield": 0.05, "disaster_resilience": 0.05}},
	"vertical_farming":      {"cat": "agriculture", "cost": 60.0, "months": 48, "req": ["drought_crops", "industrial_automation"], "capacity": 0.5, "effects": {"agri_yield": 0.04, "water_efficiency": 0.06}},
	"efficient_turbines":    {"cat": "energy", "cost": 25.0, "months": 24, "req": [], "capacity": 0.3, "effects": {"wind_cost": -0.15}},
	"advanced_photovoltaics": {"cat": "energy", "cost": 30.0, "months": 30, "req": [], "capacity": 0.35, "effects": {"solar_cost": -0.2}},
	"grid_storage":          {"cat": "energy", "cost": 45.0, "months": 36, "req": ["advanced_photovoltaics"], "capacity": 0.45, "effects": {"storage_cost": -0.25, "grid_losses": -0.02}},
	"small_modular_reactors": {"cat": "energy", "cost": 90.0, "months": 60, "req": ["grid_storage"], "capacity": 0.7, "effects": {"nuclear_cost": -0.25, "nuclear_months": -0.3}},
	"green_hydrogen":        {"cat": "energy", "cost": 70.0, "months": 48, "req": ["grid_storage"], "capacity": 0.6, "effects": {"industry_emissions": -0.08}},
	"vaccine_platforms":     {"cat": "medicine", "cost": 30.0, "months": 30, "req": [], "capacity": 0.4, "effects": {"epidemic_resilience": 0.2, "health_efficiency": 0.03}},
	"telemedicine":          {"cat": "medicine", "cost": 15.0, "months": 18, "req": ["mobile_broadband"], "capacity": 0.25, "effects": {"health_coverage": 0.04}},
	"genomic_medicine":      {"cat": "medicine", "cost": 70.0, "months": 48, "req": ["vaccine_platforms", "high_performance_computing"], "capacity": 0.7, "effects": {"life_expectancy": 0.8, "pharma_efficiency": 0.06}},
	"lean_manufacturing":    {"cat": "industry", "cost": 15.0, "months": 18, "req": [], "capacity": 0.2, "effects": {"industry_efficiency": 0.03}},
	"industrial_automation": {"cat": "automation", "cost": 35.0, "months": 30, "req": ["lean_manufacturing"], "capacity": 0.4, "effects": {"industry_efficiency": 0.05, "labour_need": -0.06}},
	"advanced_robotics":     {"cat": "automation", "cost": 70.0, "months": 48, "req": ["industrial_automation", "applied_ai"], "capacity": 0.65, "effects": {"industry_efficiency": 0.06, "labour_need": -0.08}},
	"advanced_materials":    {"cat": "industry", "cost": 45.0, "months": 36, "req": ["lean_manufacturing"], "capacity": 0.5, "effects": {"input_efficiency": 0.05}},
	"electric_vehicles":     {"cat": "transport", "cost": 40.0, "months": 36, "req": ["grid_storage"], "capacity": 0.5, "effects": {"oil_demand": -0.06, "automotive_efficiency": 0.04}},
	"high_speed_rail":       {"cat": "transport", "cost": 35.0, "months": 36, "req": [], "capacity": 0.45, "effects": {"transport_efficiency": 0.05}},
	"autonomous_logistics":  {"cat": "transport", "cost": 60.0, "months": 48, "req": ["applied_ai", "electric_vehicles"], "capacity": 0.6, "effects": {"logistics_cost": -0.08}},
	"mobile_broadband":      {"cat": "telecommunications", "cost": 15.0, "months": 18, "req": [], "capacity": 0.2, "effects": {"digital": 0.05}},
	"fiber_backbone":        {"cat": "telecommunications", "cost": 25.0, "months": 24, "req": ["mobile_broadband"], "capacity": 0.3, "effects": {"digital": 0.06, "services_efficiency": 0.03}},
	"next_gen_networks":     {"cat": "telecommunications", "cost": 50.0, "months": 36, "req": ["fiber_backbone"], "capacity": 0.55, "effects": {"digital": 0.06, "services_efficiency": 0.04}},
	"applied_ai":            {"cat": "artificial_intelligence", "cost": 50.0, "months": 36, "req": ["high_performance_computing"], "capacity": 0.55, "effects": {"services_efficiency": 0.05, "admin_efficiency": 0.04}},
	"ai_public_services":    {"cat": "artificial_intelligence", "cost": 40.0, "months": 30, "req": ["applied_ai"], "capacity": 0.5, "effects": {"admin_efficiency": 0.06, "health_efficiency": 0.03}},
	"high_performance_computing": {"cat": "computing", "cost": 35.0, "months": 30, "req": ["fiber_backbone"], "capacity": 0.5, "effects": {"research_speed": 0.08}},
	"quantum_computing":     {"cat": "computing", "cost": 120.0, "months": 72, "req": ["high_performance_computing", "advanced_chip_design"], "capacity": 0.85, "effects": {"research_speed": 0.12, "cyber": 0.1}},
	"chip_packaging":        {"cat": "semiconductors", "cost": 40.0, "months": 36, "req": ["lean_manufacturing"], "capacity": 0.5, "effects": {"semiconductors_efficiency": 0.06}},
	"advanced_chip_design":  {"cat": "semiconductors", "cost": 80.0, "months": 48, "req": ["chip_packaging", "high_performance_computing"], "capacity": 0.75, "effects": {"semiconductors_efficiency": 0.1, "electronics_efficiency": 0.04}},
	"satellite_launch":      {"cat": "space", "cost": 60.0, "months": 48, "req": ["advanced_materials"], "capacity": 0.6, "effects": {"digital": 0.03, "intel": 0.08}},
	"earth_observation":     {"cat": "space", "cost": 30.0, "months": 30, "req": ["satellite_launch"], "capacity": 0.5, "effects": {"agri_yield": 0.02, "disaster_resilience": 0.06, "intel": 0.05}},
	"secure_communications": {"cat": "defense", "cost": 30.0, "months": 30, "req": ["fiber_backbone"], "capacity": 0.45, "effects": {"cyber": 0.1}},
	"precision_systems":     {"cat": "defense", "cost": 60.0, "months": 48, "req": ["advanced_materials", "applied_ai"], "capacity": 0.65, "effects": {"military_tech": 0.1}},
	"air_defense_networks":  {"cat": "defense", "cost": 55.0, "months": 48, "req": ["secure_communications"], "capacity": 0.6, "effects": {"military_tech": 0.06, "defense": 0.08}},
	"carbon_capture":        {"cat": "environment", "cost": 60.0, "months": 48, "req": ["advanced_materials"], "capacity": 0.6, "effects": {"industry_emissions": -0.1}},
	"water_recycling":       {"cat": "environment", "cost": 20.0, "months": 24, "req": [], "capacity": 0.25, "effects": {"water_efficiency": 0.08}},
	"reforestation_science": {"cat": "environment", "cost": 15.0, "months": 18, "req": [], "capacity": 0.2, "effects": {"reforestation": 0.3}},
	"circular_economy":      {"cat": "environment", "cost": 30.0, "months": 30, "req": ["lean_manufacturing"], "capacity": 0.35, "effects": {"input_efficiency": 0.04, "pollution": -0.05}},
}
const TECH_CATEGORIES := ["agriculture", "energy", "medicine", "industry", "transport", "telecommunications",
	"artificial_intelligence", "computing", "semiconductors", "automation", "space", "defense", "environment"]

# --- Armed forces (section 23): abstract, strategic, non-operational ----------------------------
const BRANCHES := ["army", "navy", "air_force", "territorial_defense", "cyber_defense"]
# equipment category -> branch and abstract cost (USD bn per unit of 100 items)
const EQUIPMENT := {
	"land_vehicles": {"branch": "army", "cost": 0.05}, "armored": {"branch": "army", "cost": 0.6},
	"aircraft": {"branch": "air_force", "cost": 5.0}, "ships": {"branch": "navy", "cost": 30.0},
	"submarines": {"branch": "navy", "cost": 60.0}, "air_defense": {"branch": "territorial_defense", "cost": 3.0},
	"logistics_equipment": {"branch": "army", "cost": 0.1},
}

# --- WORLD AI personalities (section 27): weights over objectives -------------------------------
const OBJECTIVES := ["growth", "fiscal_stability", "low_inflation", "energy_security", "industrial_development",
	"poverty_reduction", "reelection", "regional_influence", "national_security"]
const PERSONALITIES := {
	"developmentalist": {"growth": 1.3, "fiscal_stability": 0.7, "low_inflation": 0.8, "energy_security": 1.0, "industrial_development": 1.5, "poverty_reduction": 1.0, "reelection": 1.0, "regional_influence": 0.9, "national_security": 0.9},
	"liberal":          {"growth": 1.2, "fiscal_stability": 1.4, "low_inflation": 1.3, "energy_security": 0.8, "industrial_development": 0.6, "poverty_reduction": 0.7, "reelection": 1.0, "regional_influence": 0.8, "national_security": 0.8},
	"social_democrat":  {"growth": 1.0, "fiscal_stability": 0.9, "low_inflation": 1.0, "energy_security": 0.9, "industrial_development": 0.9, "poverty_reduction": 1.5, "reelection": 1.0, "regional_influence": 0.8, "national_security": 0.8},
	"conservative":     {"growth": 1.0, "fiscal_stability": 1.3, "low_inflation": 1.2, "energy_security": 1.0, "industrial_development": 0.8, "poverty_reduction": 0.7, "reelection": 1.0, "regional_influence": 0.9, "national_security": 1.3},
	"nationalist":      {"growth": 1.0, "fiscal_stability": 0.8, "low_inflation": 0.8, "energy_security": 1.4, "industrial_development": 1.3, "poverty_reduction": 0.8, "reelection": 1.0, "regional_influence": 1.3, "national_security": 1.5},
	"environmentalist": {"growth": 0.8, "fiscal_stability": 1.0, "low_inflation": 1.0, "energy_security": 1.2, "industrial_development": 0.7, "poverty_reduction": 1.1, "reelection": 1.0, "regional_influence": 0.7, "national_security": 0.7},
	"expansionist":     {"growth": 1.0, "fiscal_stability": 0.7, "low_inflation": 0.7, "energy_security": 1.2, "industrial_development": 1.1, "poverty_reduction": 0.6, "reelection": 0.8, "regional_influence": 1.6, "national_security": 1.5},
	"technocrat":       {"growth": 1.2, "fiscal_stability": 1.2, "low_inflation": 1.3, "energy_security": 1.0, "industrial_development": 1.0, "poverty_reduction": 1.0, "reelection": 0.7, "regional_influence": 0.8, "national_security": 0.9},
	"pragmatic":        {"growth": 1.1, "fiscal_stability": 1.0, "low_inflation": 1.0, "energy_security": 1.0, "industrial_development": 1.0, "poverty_reduction": 1.0, "reelection": 1.1, "regional_influence": 1.0, "national_security": 1.0},
	"isolationist":     {"growth": 0.9, "fiscal_stability": 1.1, "low_inflation": 1.0, "energy_security": 1.3, "industrial_development": 1.1, "poverty_reduction": 0.9, "reelection": 1.0, "regional_influence": 0.4, "national_security": 1.2},
}

# --- International organizations (section 22): simplified rules --------------------------------
# entry: minimum relation with members on average, extra rule; vote: share needed to admit.
const ORGANIZATIONS := {
	"UN":    {"type": "global", "entry": -100.0, "vote": 0.67, "rule": "", "founders": "all"},
	"UNSC":  {"type": "security", "entry": 0.0, "vote": 1.0, "rule": "permanent_only", "founders": ["USA", "CHN", "RUS", "GBR", "FRA"]},
	"IMF":   {"type": "finance", "entry": -100.0, "vote": 0.85, "rule": "", "founders": "all_but_some"},
	"WB":    {"type": "finance", "entry": -100.0, "vote": 0.85, "rule": "", "founders": "all_but_some"},
	"WTO":   {"type": "trade", "entry": -20.0, "vote": 0.67, "rule": "tariff_below_15", "founders": "wto"},
	"NATO":  {"type": "defense", "entry": 40.0, "vote": 1.0, "rule": "europe_or_north_america", "founders": "data"},
	"BRICS": {"type": "economic", "entry": 20.0, "vote": 1.0, "rule": "", "founders": "data"},
	"EU":    {"type": "union", "entry": 50.0, "vote": 1.0, "rule": "europe_democracy", "founders": "data"},
	"MERCOSUR": {"type": "trade", "entry": 30.0, "vote": 1.0, "rule": "south_america", "founders": "data"},
	"AU":    {"type": "regional", "entry": -20.0, "vote": 0.67, "rule": "africa", "founders": "data"},
	"ASEAN": {"type": "regional", "entry": 10.0, "vote": 1.0, "rule": "southeast_asia", "founders": "data"},
	"OPEC":  {"type": "cartel", "entry": 0.0, "vote": 1.0, "rule": "oil_exporter", "founders": "data"},
	"G20":   {"type": "forum", "entry": 0.0, "vote": 1.0, "rule": "large_economy", "founders": "data"},
	"G7":    {"type": "forum", "entry": 30.0, "vote": 1.0, "rule": "large_advanced_economy", "founders": "data"},
	"GCC":   {"type": "regional", "entry": 30.0, "vote": 1.0, "rule": "gulf", "founders": "data"},
	"USMCA": {"type": "trade", "entry": 30.0, "vote": 1.0, "rule": "north_america", "founders": "data"},
}
# Permanent members of the security council.
const UNSC_PERMANENT := ["USA", "CHN", "RUS", "GBR", "FRA"]


static func industry_ids() -> Array:
	var ids := INDUSTRIES.keys()
	ids.sort()
	return ids


static func resource_ids() -> Array:
	var ids := RESOURCES.keys()
	ids.sort()
	return ids


## Industries in dependency order (inputs before users), so one pass per month
## can propagate shortages along the chain.
static func industry_order() -> Array:
	var order: Array = []
	var seen := {}
	for id in industry_ids():
		_visit(id, seen, order)
	return order


static func _visit(id: String, seen: Dictionary, order: Array) -> void:
	if seen.has(id):
		return
	seen[id] = true
	var inputs: Dictionary = INDUSTRIES[id]["inputs"]
	var keys := inputs.keys()
	keys.sort()
	for k in keys:
		if INDUSTRIES.has(k):
			_visit(k, seen, order)
	order.append(id)
