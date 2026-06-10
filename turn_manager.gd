extends Node

# ===== 参加キャラクター一覧 =====
var characters: Array = []
var turn_order: Array = []
var current_turn_index: int = 0
var round_count: int = 0

# ===== キャラクターを登録 =====
func register(character) -> void:
	characters.append(character)

# ===== 速度順にソートしてターン順を決定 =====
func build_turn_order() -> void:
	turn_order = characters.filter(func(c): return c.is_alive)
	# 速度順（高い順）にソート。同速はランダム
	turn_order.sort_custom(func(a, b):
		if a.speed == b.speed:
			return randi() % 2 == 0  # 同速はランダム
		return a.speed > b.speed
	)
	print("\n===== ターン順決定 =====")
	for i in turn_order.size():
		print(str(i+1) + "番手: " + turn_order[i].char_name + " (速度:" + str(turn_order[i].speed) + ")")

# ===== 現在のターンのキャラクターを取得 =====
func current_character():
	if turn_order.is_empty():
		return null
	return turn_order[current_turn_index]

# ===== 次のターンへ進む =====
func next_turn() -> void:
	current_turn_index += 1
	# 全員行動したらラウンド終了
	if current_turn_index >= turn_order.size():
		current_turn_index = 0
		round_count += 1
		print("\n===== ラウンド " + str(round_count) + " 終了 =====")
		# 死亡者を除いてターン順を再構築
		build_turn_order()

# ===== 勝利チェック =====
func check_victory() -> String:
	var alive = characters.filter(func(c): return c.is_alive)
	if alive.is_empty():
		return "引き分け"
	# チーム情報がある場合はチームで判定（今は個人で判定）
	if alive.size() == 1:
		return alive[0].char_name + " の勝利！"
	return ""  # まだ決着なし

# ===== 生存者一覧 =====
func alive_characters() -> Array:
	return characters.filter(func(c): return c.is_alive)

# ===== ターン情報表示 =====
func status() -> String:
	var cur = current_character()
	if cur == null:
		return "キャラクターなし"
	return "ラウンド" + str(round_count + 1) + " | " + cur.char_name + "のターン"
