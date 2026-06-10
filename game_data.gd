extends Node

# ===== 全トリガーデータ =====
# { name, category, startup_cost, fire_cost, damage, type }
# type: "instant"=瞬時 / "持続"=持続中占有

const TRIGGERS = {
	# 攻撃手
	"kogetsu":     {name="孤月",         cat="attacker", startup=2, fire=0, dmg=3, type="instant"},
	"scorpion":    {name="スコーピオン", cat="attacker", startup=1, fire=0, dmg=2, type="instant"},
	"geist":       {name="ガイスト",     cat="attacker", startup=2, fire=0, dmg=2, type="持続"},
	# 射手（発射時のみ消費）
	"asteroid":    {name="アステロイド", cat="shooter",  startup=0, fire=1, dmg=2, type="instant"},
	"meteora":     {name="メテオラ",     cat="shooter",  startup=0, fire=2, dmg=3, type="instant"},
	"hound":       {name="ハウンド",     cat="shooter",  startup=0, fire=2, dmg=2, type="持続"},
	# 銃手
	"handgun":     {name="ハンドガン",   cat="gunner",   startup=1, fire=1, dmg=2, type="instant"},
	"assault":     {name="アサルト",     cat="gunner",   startup=1, fire=1, dmg=2, type="instant"},
	"shotgun":     {name="ショットガン", cat="gunner",   startup=1, fire=2, dmg=1, type="instant"},
	"grenade":     {name="グレネードガン",cat="gunner",  startup=1, fire=3, dmg=4, type="instant"},
	# 狙撃手
	"eaglet":      {name="イーグレット", cat="sniper",   startup=1, fire=2, dmg=2, type="instant"},
	"ibis":        {name="アイビス",     cat="sniper",   startup=1, fire=3, dmg=4, type="instant"},
	"lightning":   {name="ライトニング", cat="sniper",   startup=1, fire=2, dmg=3, type="instant"},
	# 汎用
	"shield":      {name="シールド",     cat="utility",  startup=1, fire=0, dmg=0, type="持続"},
	"escudo":      {name="エスクード",   cat="utility",  startup=2, fire=0, dmg=0, type="持続"},
	"chameleon":   {name="カメレオン",   cat="utility",  startup=2, fire=0, dmg=0, type="持続"},
	"backworm":    {name="バックワーム", cat="utility",  startup=1, fire=0, dmg=0, type="持続"},
	"grasshopper": {name="グラスホッパー",cat="utility", startup=1, fire=0, dmg=0, type="instant"},
	"spider":      {name="スパイダー",   cat="utility",  startup=2, fire=0, dmg=1, type="持続"},
	"lead":        {name="鉛弾",         cat="utility",  startup=1, fire=1, dmg=1, type="instant"},
	# 専用
	"senku":       {name="旋空",         cat="exclusive",startup=2, fire=0, dmg=4, type="instant"},
	"thruster":    {name="スラスター",   cat="exclusive",startup=2, fire=0, dmg=0, type="instant"},
}

func get_trigger(key: String) -> Dictionary:
	if TRIGGERS.has(key):
		return TRIGGERS[key]
	return {}
