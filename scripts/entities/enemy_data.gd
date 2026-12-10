class_name EnemyData
extends RefCounted

enum Intent {
	ATTACK,
	DEFEND
}

var enemy_name: String = "Pejabat Korup"

var max_hp: int = 100
var current_hp: int = 100

var current_intent: Intent = Intent.ATTACK

var attack_damage: int = 8
var block: int = 0


func take_damage(amount: int) -> void:
	var hp_damage: int = maxi(amount - block, 0)

	block = maxi(block - amount, 0)

	current_hp = maxi(current_hp - hp_damage, 0)


func defend(amount: int) -> void:
	block += amount


func is_alive() -> bool:
	return current_hp > 0


func choose_intent() -> void:
	if current_intent == Intent.ATTACK:
		current_intent = Intent.DEFEND
	else:
		current_intent = Intent.ATTACK
