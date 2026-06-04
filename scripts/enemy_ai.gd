extends CharacterBody2D

@export var speed: float = 40.0
@export var damage: int = 10
@export var health: int = 30

var target_building: Node2D = null
var attack_cooldown: float = 1.0
var current_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("enemies")
	_find_target()

func _physics_process(delta: float) -> void:
	if current_cooldown > 0:
		current_cooldown -= delta
	
	if target_building and is_instance_valid(target_building):
		var dir = (target_building.global_position - global_position).normalized()
		velocity = dir * speed
		move_and_slide()
		
		if global_position.distance_to(target_building.global_position) < 20:
			_attack()
	else:
		_find_target()

func _find_target() -> void:
	var buildings = get_tree().get_nodes_in_group("buildings")
	if buildings.is_empty():
		target_building = null
		return
	
	var closest = buildings[0]
	var min_dist = global_position.distance_to(closest.global_position)
	
	for building in buildings:
		var dist = global_position.distance_to(building.global_position)
		if dist < min_dist:
			min_dist = dist
			closest = building
	
	target_building = closest

func _attack() -> void:
	if current_cooldown > 0:
		return
	
	current_cooldown = attack_cooldown
	
	if target_building and target_building.has_method("take_damage"):
		target_building.take_damage(damage)
	
	# Visual feedback
	modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()
