extends Node

# ===== キャラクター基本データ =====
var char_name: String = ""
var char_class: String = ""  # "attacker" / "shooter" / "gunner" / "sniper"

# ===== トリオン（HP兼コスト） =====
var trion_max: int = 12
var trion_current: int = 12

# ===== ステータス =====
var speed: int = 5
var attack_range: int = 2

# ===== 位置情報 =====
var map_x: int = 0
var map_y: int = 0
var floor_level: int = 1  # 1=1F, 0=B1, 2=2F ... 5=5F

# ===== トリガースロット =====
var slots_left: Array = []   # 左手4枠
var slots_right: Array = []  # 右手4枠

# ===== 状態 =====
var is_alive: bool = true
var active_effects: Array = []  # 発動中のトリガー効果

# ===== クラス別ステータスをセット =====
func setup(p_name: String, p_class: String) -> void:
	char_name = p_name
	char_class = p_class
	match p_class:
		"attacker":
			trion_max = 12; speed = 5; attack_range = 2
		"shooter":
			trion_max = 15; speed = 4; attack_range = 4
		"gunner":
			trion_max = 14; speed = 3; attack_range = 3
		"sniper":
			trion_max = 10; speed = 2; attack_range = 6
	trion_current = trion_max

# ===== トリオン消費 =====
func consume_trion(amount: int) -> bool:
	if trion_current < amount:
		print(char_name + ": トリオン不足（必要:" + str(amount) + " 残:" + str(trion_current) + "）")
		return false
	trion_current -= amount
	print(char_name + ": トリオン消費 -" + str(amount) + " 残:" + str(trion_current))
	if trion_current <= 0:
		die()
	return true

# ===== 被ダメージ =====
func take_damage(amount: int) -> void:
	print(char_name + ": " + str(amount) + "ダメージ被弾")
	consume_trion(amount)

# ===== 戦闘不能 =====
func die() -> void:
	is_alive = false
	print(char_name + ": 戦闘不能！トリオン体崩壊")

# ===== トリガーが起動できるか確認 =====
func can_activate(trigger_cost: int) -> bool:
	return is_alive and trion_current >= trigger_cost

# ===== 情報表示 =====
func status() -> String:
	return "[" + char_name + "] クラス:" + char_class + " トリオン:" + str(trion_current) + "/" + str(trion_max) + " 速度:" + str(speed) + " 生存:" + str(is_alive)
