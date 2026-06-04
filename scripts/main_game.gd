extends Node2D

@onready var terrain: TileMap = $VoxelTerrain
@onready var building_system: Node2D = $BuildingSystem
@onready var enemy_spawner: Node2D = $EnemySpawner
@onready var hud: CanvasLayer = $HUD

func _ready() -> void:
	building_system.terrain = terrain
	GameManager.resources_changed.connect(_on_resources_changed)
	_start_wave_timer()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				building_system.select_building("solar_panel")
			KEY_2:
				building_system.select_building("habitat")
			KEY_3:
				building_system.select_building("mining_drill")
			KEY_4:
				building_system.select_building("turret")
			KEY_5:
				building_system.select_building("lab")
			KEY_6:
				building_system.select_building("battery")

func _on_resources_changed() -> void:
	if hud and hud.has_method("update_resources"):
		hud.update_resources()

func _start_wave_timer() -> void:
	get_tree().create_timer(30.0).timeout.connect(_spawn_wave)

func _spawn_wave() -> void:
	GameManager.current_wave += 1
	GameManager.wave_active = true
	GameManager.enemy_wave_started.emit(GameManager.current_wave)
	
	var enemy_count = 3 + GameManager.current_wave * 2
	for i in range(enemy_count):
		var enemy = preload("res://scenes/enemy.tscn").instantiate()
		var angle = randf() * PI * 2
		var dist = 300 + randf() * 100
		enemy.global_position = Vector2(cos(angle), sin(angle)) * dist
		enemy_spawner.add_child(enemy)
		await get_tree().create_timer(0.5).timeout
	
	GameManager.wave_active = false
	_start_wave_timer()
