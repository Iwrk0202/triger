extends Node

var game_data = preload("res://game_data.gd").new()

func _ready() -> void:
	print("===== ゲームテスト開始 =====")
	test_characters()
	test_triggers()
	test_combat()
	test_map()
	test_turn_manager()

# ===== キャラクター生成テスト =====
func test_characters() -> void:
	print("\n--- キャラクター生成 ---")
	var c1 = preload("res://character.gd").new()
	var c2 = preload("res://character.gd").new()
	var c3 = preload("res://character.gd").new()
	var c4 = preload("res://character.gd").new()
	c1.setup("三輪", "attacker")
	c2.setup("木虎", "shooter")
	c3.setup("国近", "gunner")
	c4.setup("東", "sniper")
	print(c1.status())
	print(c2.status())
	print(c3.status())
	print(c4.status())

# ===== トリガーデータ確認テスト =====
func test_triggers() -> void:
	print("\n--- トリガーデータ確認 ---")
	var keys = ["kogetsu", "asteroid", "ibis", "shield", "senku"]
	for key in keys:
		var t = game_data.get_trigger(key)
		print(t.name + " | 起動:" + str(t.startup) + " 発射:" + str(t.fire) + " DMG:" + str(t.dmg))

# ===== 戦闘シミュレーションテスト =====
func test_combat() -> void:
	print("\n--- 戦闘シミュレーション ---")
	var attacker = preload("res://character.gd").new()
	var target = preload("res://character.gd").new()
	attacker.setup("遊真", "attacker")
	target.setup("レプリカ", "sniper")

	print(attacker.status())
	print(target.status())

	# 孤月で攻撃（起動コスト2・ダメージ3）
	print("\n遊真が孤月を起動（コスト2）")
	var kogetsu = game_data.get_trigger("kogetsu")
	if attacker.can_activate(kogetsu.startup):
		attacker.consume_trion(kogetsu.startup)
		target.take_damage(kogetsu.dmg)

	print(attacker.status())
	print(target.status())

	# アイビスで反撃（起動1＋発射3）
	print("\nレプリカがアイビスで反撃（起動1+発射3）")
	var ibis = game_data.get_trigger("ibis")
	if target.can_activate(ibis.startup):
		target.consume_trion(ibis.startup)
		if target.can_activate(ibis.fire):
			target.consume_trion(ibis.fire)
			attacker.take_damage(ibis.dmg)

	print(attacker.status())
	print(target.status())
	
	test_turn_manager()

# ===== ターン生成テスト =====
func test_turn_manager() -> void:
	
	print("\n--- ターン管理テスト ---")
	var tm = preload("res://turn_manager.gd").new()

	var chars = []
	for data in [["三輪","attacker"],["木虎","shooter"],["国近","gunner"],["東","sniper"]]:
		var c = preload("res://character.gd").new()
		c.setup(data[0], data[1])
		tm.register(c)
		chars.append(c)

	tm.build_turn_order()

	print("\n--- 3ターン進行 ---")
	for i in 3:
		var cur = tm.current_character()
		print(tm.status())
		var target = chars[(i + 1) % chars.size()]
		if cur.can_activate(2) and target.is_alive:
			cur.consume_trion(2)
			target.take_damage(3)
			print(cur.char_name + " → " + target.char_name + " に攻撃！")
		tm.next_turn()

	var result = tm.check_victory()
	if result != "":
		print("\n結果: " + result)
	else:
		print("\n生存者: " + str(tm.alive_characters().size()) + "人")
		
	

	print("\n===== テスト終了 =====")

# ===== マップ生成テスト =====
func test_map() -> void:
	print("\n--- マップテスト ---")
	var map = preload("res://map.gd").new()
	map.load_map(1)
	map.print_map()

	var c1 = preload("res://character.gd").new()
	var c2 = preload("res://character.gd").new()
	c1.setup("三輪", "attacker")
	c2.setup("東", "sniper")
	c1.map_x = -1; c1.map_y = -1
	c2.map_x = -1; c2.map_y = -1

	map.place_character(c1, 3, 3, 1)
	map.place_character(c2, 9, 9, 5)
	print(c1.char_name + ": (" + str(c1.map_x) + "," + str(c1.map_y) + ") F" + str(c1.floor_level))
	print(c2.char_name + ": (" + str(c2.map_x) + "," + str(c2.map_y) + ") F" + str(c2.floor_level))

	print("\n三輪が(5,3)F2へ移動")
	map.move_character(c1, 5, 3, 2)
	print(c1.status())

	print("\n視界チェック（半径4）")
	print("三輪→東: " + str(map.in_vision(c1.map_x, c1.map_y, c2.map_x, c2.map_y)))
	print("東→三輪: " + str(map.in_vision(c2.map_x, c2.map_y, c1.map_x, c1.map_y)))

	var cost = map.move_cost(0, 0, 1, 5, 5, 3)
	print("\n(0,0)F1→(5,5)F3の移動コスト: " + str(cost))
