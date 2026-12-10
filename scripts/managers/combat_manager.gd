
extends Node

signal combat_log(message: String)
signal state_changed
signal combat_finished(player_won: bool)

var player: PlayerData
var enemy: EnemyData

var is_player_turn: bool = true
var combat_over: bool = false


func _ready() -> void:
	start_combat()

	# TEMPORARY TEST
	player_attack(20)
	player_defend(5)
	end_player_turn()
	print_status()


func start_combat() -> void:
	player = PlayerData.new()
	enemy = EnemyData.new()

	is_player_turn = true
	combat_over = false

	print("=== INDONESIAN ROGUELIKE ===")
	print("Combat Started!")
	print(player.character_name, " VS ", enemy.enemy_name)

	state_changed.emit()


func player_attack(damage: int) -> void:
	if combat_over or not is_player_turn:
		return

	enemy.take_damage(damage)

	print("Player menyerang: ", damage)
	print("Enemy HP: ", enemy.current_hp)

	check_combat_status()


func player_defend(amount: int) -> void:
	if combat_over or not is_player_turn:
		return

	player.gain_block(amount)

	print("Player mendapatkan Block: ", amount)

	state_changed.emit()


func end_player_turn() -> void:
	if combat_over or not is_player_turn:
		return

	is_player_turn = false

	print("--- Enemy Turn ---")

	execute_enemy_turn()


func execute_enemy_turn() -> void:
	if combat_over:
		return

	match enemy.current_intent:

		EnemyData.Intent.ATTACK:
			var damage: int = enemy.attack_damage

			player.take_damage(damage)

			print("Pejabat Korup menyerang: ", damage)

		EnemyData.Intent.DEFEND:
			enemy.defend(12)

			print("Pejabat Korup mendapatkan Block: 12")

	state_changed.emit()

	check_combat_status()

	if not combat_over:
		enemy.choose_intent()
		start_player_turn()


func start_player_turn() -> void:
	player.reset_turn()

	is_player_turn = true

	print("--- Player Turn ---")
	print("Energy: ", player.current_energy)

	state_changed.emit()


func check_combat_status() -> void:
	if not player.is_alive():
		combat_over = true

		print("PLAYER DEFEATED!")

		combat_finished.emit(false)

	elif not enemy.is_alive():
		combat_over = true

		print("ENEMY DEFEATED!")

		combat_finished.emit(true)


func print_status() -> void:
	print("Player HP: ", player.current_hp)
	print("Player Block: ", player.block)
	print("Enemy HP: ", enemy.current_hp)
