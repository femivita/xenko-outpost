extends Node2D

@export var terrain: TileMap

var selected_building: String = ""
var ghost: Sprite2D = null
var buildings_placed: Array[Node2D] = []

const BUILDING_COLORS := {
	"solar_panel": Color(0.2, 0.5, 0.9),
	"battery": Color(0.5, 0.5, 0.5),
	"habitat": Color(0.2, 0.8, 0.3),
	"mining_drill": Color(0.7, 0.4, 0.2),
	"turret": Color(0.9, 0.2, 0.2),
	"lab": Color(0.6, 0.2, 0.8)
}

func _ready() -> void:
	_create_ghost()

func _create_ghost() -> void:
	ghost = Sprite2D.new()
	ghost.modulate = Color(1, 1, 1, 0.5)
	ghost.visible = false
	add_child(ghost)

func select_building(building_type: String) -> void:
	selected_building = building_type
	ghost.visible = true
	ghost.modulate = BUILDING_COLORS.get(building_type, Color.WHITE)
	ghost.modulate.a = 0.5

func _process(_delta: float) -> void:
	if not ghost.visible or selected_building.is_empty():
		return
	
	var mouse_pos = get_global_mouse_position()
	var tile_pos = terrain.local_to_map(mouse_pos)
	ghost.global_position = terrain.map_to_local(tile_pos)
	
	# Color based on valid placement
	if terrain.is_buildable(tile_pos) and GameManager.can_build(selected_building):
		ghost.modulate = BUILDING_COLORS[selected_building]
		ghost.modulate.a = 0.7
	else:
		ghost.modulate = Color(1, 0.2, 0.2, 0.5)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not selected_building.is_empty():
			_try_place_building()
	
	if event is InputEventKey and event.keycode == KEY_X and event.pressed:
		_try_demolish()

func _try_place_building() -> void:
	var mouse_pos = get_global_mouse_position()
	var tile_pos = terrain.local_to_map(mouse_pos)
	
	if not terrain.is_buildable(tile_pos):
		return
	
	if GameManager.build(selected_building):
		var building = _create_building_node(selected_building)
		building.global_position = terrain.map_to_local(tile_pos)
		add_child(building)
		buildings_placed.append(building)

func _create_building_node(building_type: String) -> Node2D:
	var node = Node2D.new()
	
	var shape = Polygon2D.new()
	shape.polygon = PackedVector2Array([
		Vector2(-12, -12), Vector2(12, -12),
		Vector2(12, 12), Vector2(-12, 12)
	])
	shape.color = BUILDING_COLORS.get(building_type, Color.WHITE)
	node.add_child(shape)
	
	# Label
	var label = Label.new()
	label.text = building_type[0].to_upper()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(-10, -8)
	node.add_child(label)
	
	return node

func _try_demolish() -> void:
	var mouse_pos = get_global_mouse_position()
	for building in buildings_placed:
		if building.global_position.distance_to(mouse_pos) < 20:
			var type = _get_building_type(building)
			GameManager.demolish(type)
			buildings_placed.erase(building)
			building.queue_free()
			return

func _get_building_type(building: Node2D) -> String:
	var shape = building.get_child(0) as Polygon2D
	var color = shape.color
	for type in BUILDING_COLORS:
		if BUILDING_COLORS[type] == color:
			return type
	return ""
