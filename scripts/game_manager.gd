extends Node

signal resources_changed
signal building_placed(building_type: String)
signal research_unlocked(research_id: String)
signal enemy_wave_started(wave: int)

var energy: int = 100
var max_energy: int = 100
var materials: int = 200
var population: int = 5
var max_population: int = 10

var buildings: Dictionary = {}
var research_unlocked_ids: Array[String] = []

var building_costs := {
	"solar_panel": { "materials": 50, "energy": 0 },
	"battery": { "materials": 30, "energy": 0 },
	"habitat": { "materials": 100, "energy": 10 },
	"mining_drill": { "materials": 80, "energy": 20 },
	"turret": { "materials": 60, "energy": 15 },
	"lab": { "materials": 150, "energy": 30 }
}

var building_stats := {
	"solar_panel": { "energy_gen": 25, "health": 50 },
	"battery": { "energy_storage": 50, "health": 80 },
	"habitat": { "pop_capacity": 5, "health": 100 },
	"mining_drill": { "materials_gen": 5, "health": 60 },
	"turret": { "damage": 20, "range": 150, "health": 75 },
	"lab": { "research_speed": 1, "health": 80 }
}

var research_tree := {
	"advanced_solar": { "cost": 200, "requires": [], "unlocks": ["solar_panel_2"] },
	"automation": { "cost": 300, "requires": ["advanced_solar"], "unlocks": ["auto_miner"] },
	"defense_systems": { "cost": 250, "requires": [], "unlocks": ["shield_gen"] },
	"terraforming": { "cost": 500, "requires": ["automation", "defense_systems"], "unlocks": [] }
}

var current_wave: int = 0
var wave_active: bool = false

func _ready() -> void:
	buildings.clear()
	research_unlocked_ids.clear()

func can_build(building_type: String) -> bool:
	var cost = building_costs.get(building_type, {})
	return materials >= cost.get("materials", 999) and energy >= cost.get("energy", 999)

func build(building_type: String) -> bool:
	if not can_build(building_type):
		return false
	
	var cost = building_costs[building_type]
	materials -= cost.materials
	energy -= cost.energy
	
	buildings[building_type] = buildings.get(building_type, 0) + 1
	_update_resources()
	building_placed.emit(building_type)
	return true

func demolish(building_type: String) -> void:
	if buildings.get(building_type, 0) > 0:
		buildings[building_type] -= 1
		var refund = int(building_costs[building_type].materials * 0.5)
		materials += refund
		_update_resources()

func _update_resources() -> void:
	# Calculate generation
	var energy_gen = 0
	var energy_cap = 100
	var mats_gen = 0
	var pop_cap = 5
	
	for type in buildings.keys():
		var count = buildings[type]
		var stats = building_stats.get(type, {})
		energy_gen += stats.get("energy_gen", 0) * count
		energy_cap += stats.get("energy_storage", 0) * count
		mats_gen += stats.get("materials_gen", 0) * count
		pop_cap += stats.get("pop_capacity", 0) * count
	
	max_energy = energy_cap
	max_population = pop_cap
	
	# Regenerate
	energy = mini(energy + energy_gen, max_energy)
	materials += mats_gen
	
	resources_changed.emit()

func unlock_research(research_id: String) -> bool:
	if research_id in research_unlocked_ids:
		return false
	
	var research = research_tree.get(research_id)
	if not research:
		return false
	
	if materials < research.cost:
		return false
	
	# Check prerequisites
	for req in research.requires:
		if req not in research_unlocked_ids:
			return false
	
	materials -= research.cost
	research_unlocked_ids.append(research_id)
	research_unlocked.emit(research_id)
	_update_resources()
	return true
