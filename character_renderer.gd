extends Node3D

const CELL_SIZE = 2.0
const FLOOR_HEIGHT = 1.5

var character = null
var mesh_instance: MeshInstance3D
var label: Label3D
var is_selected: bool = false

# クラスごとの色
const CLASS_COLORS = {
	"attacker": Color(0.85, 0.25, 0.15),  # 赤
	"shooter":  Color(0.20, 0.50, 0.90),  # 青
	"gunner":   Color(0.55, 0.25, 0.85),  # 紫
	"sniper":   Color(0.85, 0.60, 0.10),  # 黄
}

func setup(chara) -> void:
	character = chara
	_build_mesh()
	_build_label()
	update_position()

func _build_mesh() -> void:
	mesh_instance = MeshInstance3D.new()
	var capsule = CapsuleMesh.new()
	capsule.radius = 0.35
	capsule.height = 1.0
	mesh_instance.mesh = capsule
	var mat = StandardMaterial3D.new()
	mat.albedo_color = CLASS_COLORS.get(character.char_class, Color.WHITE)
	mesh_instance.material_override = mat
	add_child(mesh_instance)

func _build_label() -> void:
	label = Label3D.new()
	label.text = character.char_name
	label.font_size = 24
	label.position = Vector3(0, 1.2, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

# マップ座標→3D座標に変換して移動
func update_position() -> void:
	if character == null:
		return
	var height = character.floor_level * FLOOR_HEIGHT
	position = Vector3(
		character.map_x * CELL_SIZE,
		height,
		character.map_y * CELL_SIZE
	)

# 選択状態の表示切替
func set_selected(value: bool) -> void:
	is_selected = value
	var mat = StandardMaterial3D.new()
	var base_color = CLASS_COLORS.get(character.char_class, Color.WHITE)
	if is_selected:
		mat.albedo_color = base_color.lightened(0.4)
		mat.emission_enabled = true
		mat.emission = base_color
		mat.emission_energy_multiplier = 1.5
	else:
		mat.albedo_color = base_color
	mesh_instance.material_override = mat

# トリオンバーを更新（ラベルに反映）
func update_label() -> void:
	if character == null:
		return
	label.text = character.char_name + "\n" + str(character.trion_current) + "/" + str(character.trion_max)
	if not character.is_alive:
		label.modulate = Color(0.5, 0.5, 0.5)
		mesh_instance.visible = false
