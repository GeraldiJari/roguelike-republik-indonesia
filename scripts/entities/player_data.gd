class_name PlayerData
extends RefCounted

var character_name: String = "The Commoner"

var max_hp: int = 80
var current_hp: int = 80

var max_energy: int = 3
var current_energy: int = 3

var block: int = 0


func take_damage(amount: int) -> int:
	var absorbed: int = mini(block, amount)

	block -= absorbed

	var hp_damage: int = amount - absorbed

	current_hp = maxi(current_hp - hp_damage, 0)

	return hp_damage


func gain_block(amount: int) -> void:
	block += amount


func heal(amount: int) -> void:
	current_hp = mini(current_hp + amount, max_hp)


func reset_turn() -> void:
	current_energy = max_energy
	block = 0


func is_alive() -> bool:
	return current_hp > 0
