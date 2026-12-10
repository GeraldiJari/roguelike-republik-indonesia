extends Node

signal combat_log(message: String)
signal state_changed
signal combat_finished(player_won: bool)

@onready var card_manager: CardManager = $CardManager

var player: PlayerData
var enemy: EnemyData

var is_player_turn: bool = true
var combat_over: bool = false


func _ready() -> void:
	start_combat()


func start_combat() -> void:
	player = PlayerData.new()
	enemy = EnemyData.new()

	is_player_turn = true
	combat_over = false

	card_manager.setup_deck()
	card_manager.draw_hand()

	print("=== INDONESIAN ROGUELIKE ===")
	print("Combat Started!")
	print(player.character_name, " VS ", enemy.enemy_name)

	state_changed.emit()
	
	print("=== TEST CARD SYSTEM ===")

	play_card(0)
	print_status()


func play_card(index: int) -> void:
	if combat_over or not is_player_turn:
		return

	var success: bool = card_manager.play_card(
		index,
		player,
		enemy
	)

	if success:
		check_combat_status()
		state_changed.emit()


func end_player_turn() -> void:
	if combat_over or not is_player_turn:
		return

	is_player_turn = false

	card_manager.discard_hand()

	print("--- Enemy Turn ---")

	execute_enemy_turn()


func execute_enemy_turn() -> void:
	if combat_over:
		return

	enemy.block = 0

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

	card_manager.draw_hand()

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
	print("Player Energy: ", player.current_energy)

	print("Enemy HP: ", enemy.current_hp)
	print("Enemy Block: ", enemy.block)
