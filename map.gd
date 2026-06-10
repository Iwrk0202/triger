extends Node

const WIDTH = 12
const HEIGHT = 12
const FLOOR_MIN = 1
const FLOOR_MAX = 5
const VISION_RADIUS = 4

enum CellType { ROAD, BUILDING, PLAZA }

var grid = []

func _ready() -> void:
	init_grid()

func init_grid() -> void:
	grid = []
	for x in WIDTH:
		var col = []
		for y in HEIGHT:
			col.append({"type": CellType.ROAD, "floor_max": 1, "occupant": null})
		grid.append(col)

func load_map(map_id: int) -> void:
	init_grid()
	match map_id:
		1: _load_map_juujigai()
		2: _load_map_kanjoku()
		3: _load_map_haikouijou()
	print("マップ" + str(map_id) + "をロードしました")

func _load_map_juujigai() -> void:
	var buildings = [
		[0,0,5],[1,0,3],[0,1,2],[1,1,3],[2,0,3],[2,1,2],
		[6,0,4],[7,0,5],[6,1,3],[7,1,2],[8,0,3],[9,0,5],[8,1,2],[9,1,4],
		[0,6,4],[1,6,3],[0,7,5],[1,7,2],[2,6,2],[2,7,3],
		[6,6,3],[7,6,2],[6,7,4],[7,7,5],[8,6,5],[9,6,2],[8,7,3],[9,7,4],
		[0,2,2],[0,3,3],[1,2,3],[1,3,2],[9,2,3],[9,3,2],[8,2,2],[8,3,3],
		[0,8,3],[0,9,2],[1,8,2],[1,9,3],[9,8,2],[9,9,3],[8,8,3],[8,9,2],
	]
	for b in buildings:
		set_building(b[0], b[1], b[2])
	for x in range(4, 8):
		for y in range(4, 8):
			grid[x][y]["type"] = CellType.PLAZA
			grid[x][y]["floor_max"] = 1

func _load_map_kanjoku() -> void:
	var buildings = [
		[0,0,4],[1,0,2],[2,0,3],[3,0,5],[4,0,4],
		[6,0,4],[7,0,5],[8,0,3],[9,0,2],[10,0,4],
		[0,10,4],[1,10,2],[2,10,3],[3,10,5],[4,10,4],
		[6,10,4],[7,10,5],[8,10,3],[9,10,2],[10,10,4],
		[0,2,3],[0,3,5],[0,4,2],[0,6,2],[0,7,5],[0,8,3],
		[10,2,3],[10,3,5],[10,4,2],[10,6,2],[10,7,5],[10,8,3],
	]
	for b in buildings:
		set_building(b[0], b[1], b[2])
	for x in range(3, 9):
		for y in range(3, 9):
			grid[x][y]["type"] = CellType.PLAZA
			grid[x][y]["floor_max"] = 1

func _load_map_haikouijou() -> void:
	var buildings = [
		[0,0,2],[1,0,2],[2,0,2],[3,0,2],[0,1,3],[1,1,2],[2,1,3],[3,1,2],
		[0,2,2],[1,2,2],[2,2,2],[3,2,2],[0,3,1],[1,3,1],[2,3,2],[3,3,2],
		[0,5,2],[1,5,3],[2,5,2],[3,5,2],[0,6,3],[1,6,2],[2,6,2],[3,6,3],
		[0,8,2],[1,8,2],[2,8,2],[3,8,2],[0,9,2],[1,9,3],[2,9,2],[3,9,2],
		[7,0,5],[8,0,4],[9,0,5],[10,0,4],[7,1,4],[8,1,3],[9,1,2],[10,1,5],
		[7,3,3],[8,3,4],[9,3,5],[10,3,3],[7,4,5],[8,4,4],[9,4,3],[10,4,5],
		[7,6,4],[8,6,5],[9,6,4],[10,6,3],[7,7,3],[8,7,4],[9,7,5],[10,7,4],
		[7,9,5],[8,9,3],[9,9,4],[10,9,5],[7,10,4],[8,10,5],[9,10,3],[10,10,4],
	]
	for b in buildings:
		set_building(b[0], b[1], b[2])

func set_building(x: int, y: int, floor_max: int) -> void:
	if not in_bounds(x, y):
		return
	grid[x][y]["type"] = CellType.BUILDING
	grid[x][y]["floor_max"] = floor_max

func in_bounds(x: int, y: int) -> bool:
	return x >= 0 and x < WIDTH and y >= 0 and y < HEIGHT

func get_cell(x: int, y: int) -> Dictionary:
	if not in_bounds(x, y):
		return {}
	return grid[x][y]

func can_move_to(x: int, y: int, flv: int) -> bool:
	if not in_bounds(x, y):
		return false
	var cell = grid[x][y]
	if cell["type"] == CellType.ROAD:
		return flv == 1
	if cell["type"] == CellType.BUILDING:
		return flv >= FLOOR_MIN and flv <= cell["floor_max"]
	if cell["type"] == CellType.PLAZA:
		return flv == 1
	return false

func move_cost(from_x: int, from_y: int, from_flv: int,
			   to_x: int, to_y: int, to_flv: int) -> int:
	var cost = 0
	cost += abs(to_x - from_x) + abs(to_y - from_y)
	cost += abs(to_flv - from_flv)
	return cost

func in_vision(from_x: int, from_y: int, to_x: int, to_y: int) -> bool:
	return abs(to_x - from_x) + abs(to_y - from_y) <= VISION_RADIUS

func place_character(character, x: int, y: int, flv: int) -> bool:
	if not can_move_to(x, y, flv):
		print("配置失敗: (" + str(x) + "," + str(y) + ") F" + str(flv))
		return false
	if character.map_x >= 0 and character.map_y >= 0:
		grid[character.map_x][character.map_y]["occupant"] = null
	character.map_x = x
	character.map_y = y
	character.floor_level = flv
	grid[x][y]["occupant"] = character
	return true

func move_character(character, to_x: int, to_y: int, to_flv: int) -> bool:
	if not can_move_to(to_x, to_y, to_flv):
		print(character.char_name + ": 移動不可")
		return false
	var cost = move_cost(character.map_x, character.map_y, character.floor_level, to_x, to_y, to_flv)
	if not character.consume_trion(cost):
		print(character.char_name + ": トリオン不足で移動できない")
		return false
	place_character(character, to_x, to_y, to_flv)
	print(character.char_name + ": (" + str(to_x) + "," + str(to_y) + ") F" + str(to_flv) + "へ移動（コスト:" + str(cost) + "）")
	return true

func print_map() -> void:
	print("\n--- マップ（1F） ---")
	for y in HEIGHT:
		var row = ""
		for x in WIDTH:
			var cell = grid[x][y]
			if cell["occupant"] != null:
				row += "@ "
			elif cell["type"] == CellType.BUILDING:
				row += str(cell["floor_max"]) + " "
			elif cell["type"] == CellType.PLAZA:
				row += "P "
			else:
				row += ". "
		print(row)
