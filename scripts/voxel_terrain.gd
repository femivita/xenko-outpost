extends TileMap

const CHUNK_SIZE := 32
const TILE_SIZE := 32

var noise := FastNoiseLite.new()
var chunks := {}

func _ready() -> void:
	noise.seed = randi()
	noise.frequency = 0.05
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	
	_generate_chunk(0, 0)

func _generate_chunk(cx: int, cy: int) -> void:
	var chunk_key = "%d,%d" % [cx, cy]
	if chunk_key in chunks:
		return
	
	chunks[chunk_key] = true
	
	for x in range(CHUNK_SIZE):
		for y in range(CHUNK_SIZE):
			var world_x = cx * CHUNK_SIZE + x
			var world_y = cy * CHUNK_SIZE + y
			
			var height = noise.get_noise_2d(world_x, world_y)
			var tile_type = _get_tile_type(height, world_x, world_y)
			
			set_cell(0, Vector2i(world_x, world_y), tile_type)

func _get_tile_type(height: float, x: int, y: int) -> int:
	if height < -0.3:
		return 2  # Water
	elif height < 0.0:
		return 1  # Sand
	elif height < 0.4:
		return 0  # Grass
	elif height < 0.7:
		return 3  # Rock
	else:
		return 4  # Snow

func is_buildable(pos: Vector2i) -> bool:
	var tile = get_cell_atlas_coords(0, pos)
	return tile != Vector2i(-1, -1) and get_cell_source_id(0, pos) != 2  # Not water
