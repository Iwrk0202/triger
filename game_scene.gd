extends Node3D

func _ready() -> void:
	# カメラ位置を設定（斜め上から見下ろす）
	var camera = $Camera3D
	camera.position = Vector3(11, 20, 25)
	camera.rotation_degrees = Vector3(-35, 0, 0)

	# ライト設定
	var light = $DirectionalLight3D
	light.position = Vector3(10, 20, 10)
	light.rotation_degrees = Vector3(-45, 30, 0)
	light.light_energy = 1.2

	# マップをロードして描画
	var map = preload("res://map.gd").new()
	map.init_grid()
	map.load_map(1)

	var renderer = $MapRenderer
	renderer.render_map(map)
