extends Node3D

# ===== 定数 =====
const CELL_SIZE = 2.0      # 1マスの大きさ（メートル）
const FLOOR_HEIGHT = 1.5   # 1フロアの高さ

# ===== マテリアル色 =====
var mat_road: StandardMaterial3D
var mat_plaza: StandardMaterial3D
var mat_building: Array = []  # フロアごとに色を変える

func _ready() -> void:
	_setup_materials()

func _setup_materials() -> void:
	# 道路：グレー
	mat_road = StandardMaterial3D.new()
	mat_road.albedo_color = Color(0.3, 0.3, 0.3)

	# 広場：薄いベージュ
	mat_plaza = StandardMaterial3D.new()
	mat_plaza.albedo_color = Color(0.85, 0.80, 0.65)

	# ビル：フロア数で色が変わる（1F=低い暖色、5F=高い寒色）
	var colors = [
		Color(0.95, 0.75, 0.60),  # 1F：薄オレンジ
		Color(0.90, 0.85, 0.60),  # 2F：薄黄
		Color(0.70, 0.85, 0.65),  # 3F：薄緑
		Color(0.60, 0.75, 0.90),  # 4F：薄青
		Color(0.75, 0.65, 0.95),  # 5F：薄紫
	]
	for c in colors:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = c
		mat_building.append(mat)

# ===== マップを描画 =====
func render_map(map) -> void:
	# 既存の子ノードを全削除
	for child in get_children():
		child.queue_free()

	for x in map.WIDTH:
		for y in map.HEIGHT:
			var cell = map.get_cell(x, y)
			if cell.is_empty():
				continue
			match cell["type"]:
				map.CellType.ROAD:
					_spawn_flat(x, y, mat_road)
				map.CellType.PLAZA:
					_spawn_flat(x, y, mat_plaza)
				map.CellType.BUILDING:
					_spawn_building(x, y, cell["floor_max"])

# ===== 平面タイル（道路・広場）を生成 =====
func _spawn_flat(x: int, y: int, mat: StandardMaterial3D) -> void:
	var mesh_instance = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(CELL_SIZE - 0.1, 0.2, CELL_SIZE - 0.1)
	mesh_instance.mesh = box
	mesh_instance.material_override = mat
	mesh_instance.position = Vector3(
		x * CELL_SIZE,
		0.0,
		y * CELL_SIZE
	)
	add_child(mesh_instance)

# ===== ビルを生成（フロア数分の高さ）=====
func _spawn_building(x: int, y: int, floor_max: int) -> void:
	var height = floor_max * FLOOR_HEIGHT
	var mesh_instance = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(CELL_SIZE - 0.15, height, CELL_SIZE - 0.15)
	mesh_instance.mesh = box
	# フロア数で色を変える（0始まりなのでfloor_max-1）
	var mat_idx = clamp(floor_max - 1, 0, mat_building.size() - 1)
	mesh_instance.material_override = mat_building[mat_idx]
	mesh_instance.position = Vector3(
		x * CELL_SIZE,
		height / 2.0,
		y * CELL_SIZE
	)
	add_child(mesh_instance)
