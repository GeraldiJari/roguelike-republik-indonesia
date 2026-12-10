extends Control

@onready var combat_manager = get_node("../CombatManager")
@onready var card_manager: CardManager = combat_manager.get_node("CardManager")

var player_hp_label: Label
var player_block_label: Label
var energy_label: Label

var enemy_hp_label: Label
var enemy_intent_label: Label

var hand_container: HBoxContainer
var turn_button: Button


func _ready() -> void:
	build_ui()

	combat_manager.state_changed.connect(refresh_ui)
	card_manager.hand_changed.connect(refresh_ui)

	refresh_ui()


func build_ui() -> void:
	var background = ColorRect.new()
	background.color = Color("#171923")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)

	add_child(margin)

	var main_layout = VBoxContainer.new()
	main_layout.add_theme_constant_override("separation", 18)
	margin.add_child(main_layout)

	# HEADER
	var title = Label.new()
	title.text = "INDONESIAN ROGUELIKE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	main_layout.add_child(title)

	# ENEMY AREA
	var enemy_panel = PanelContainer.new()
	main_layout.add_child(enemy_panel)

	var enemy_layout = VBoxContainer.new()
	enemy_layout.add_theme_constant_override("separation", 8)
	enemy_panel.add_child(enemy_layout)

	var enemy_title = Label.new()
	enemy_title.text = "PEJABAT KORUP"
	enemy_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemy_title.add_theme_font_size_override("font_size", 22)
	enemy_layout.add_child(enemy_title)

	enemy_hp_label = Label.new()
	enemy_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemy_layout.add_child(enemy_hp_label)

	enemy_intent_label = Label.new()
	enemy_intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemy_layout.add_child(enemy_intent_label)

	# PLAYER AREA
	var player_panel = PanelContainer.new()
	main_layout.add_child(player_panel)

	var player_layout = VBoxContainer.new()
	player_layout.add_theme_constant_override("separation", 8)
	player_panel.add_child(player_layout)

	var player_title = Label.new()
	player_title.text = "THE COMMONER"
	player_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_title.add_theme_font_size_override("font_size", 20)
	player_layout.add_child(player_title)

	player_hp_label = Label.new()
	player_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_layout.add_child(player_hp_label)

	player_block_label = Label.new()
	player_block_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_layout.add_child(player_block_label)

	energy_label = Label.new()
	energy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_layout.add_child(energy_label)

	# HAND AREA
	var hand_title = Label.new()
	hand_title.text = "YOUR HAND"
	hand_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hand_title.add_theme_font_size_override("font_size", 20)
	main_layout.add_child(hand_title)

	hand_container = HBoxContainer.new()
	hand_container.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_container.add_theme_constant_override("separation", 12)
	main_layout.add_child(hand_container)

	# SPACER
	var spacer = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_layout.add_child(spacer)

	# END TURN BUTTON
	turn_button = Button.new()
	turn_button.text = "END TURN"
	turn_button.custom_minimum_size = Vector2(0, 55)
	turn_button.pressed.connect(_on_end_turn_pressed)
	main_layout.add_child(turn_button)


func refresh_ui() -> void:
	if combat_manager.player == null:
		return

	var player = combat_manager.player
	var enemy = combat_manager.enemy

	player_hp_label.text = "HP: %d / %d" % [
		player.current_hp,
		player.max_hp
	]

	player_block_label.text = "BLOCK: %d" % player.block

	energy_label.text = "ENERGY: %d / %d" % [
		player.current_energy,
		player.max_energy
	]

	enemy_hp_label.text = "HP: %d / %d" % [
		enemy.current_hp,
		enemy.max_hp
	]

	match enemy.current_intent:
		EnemyData.Intent.ATTACK:
			enemy_intent_label.text = "INTENT: ATTACK (%d DAMAGE)" % enemy.attack_damage

		EnemyData.Intent.DEFEND:
			enemy_intent_label.text = "INTENT: DEFEND (12 BLOCK)"

	update_hand()

	turn_button.disabled = (
		not combat_manager.is_player_turn
		or combat_manager.combat_over
	)


func update_hand() -> void:
	for child in hand_container.get_children():
		child.queue_free()

	for i in range(card_manager.deck.hand.size()):
		var card: CardData = card_manager.deck.hand[i]
		var card_index: int = i

		var card_button = Button.new()

		card_button.custom_minimum_size = Vector2(150, 190)
		card_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var effect_text = ""

		if card.damage > 0:
			effect_text += "Damage: %d\n" % card.damage

		if card.block > 0:
			effect_text += "Block: %d\n" % card.block

		if card.healing > 0:
			effect_text += "Heal: %d\n" % card.healing

		card_button.text = "%s\n\n%s\n\n%s\nCost: %d Energy" % [
			card.card_name,
			effect_text,
			card.description,
			card.cost
		]

		card_button.disabled = (
			not combat_manager.is_player_turn
			or combat_manager.combat_over
			or card.cost > combat_manager.player.current_energy
		)

		card_button.pressed.connect(
			func():
				combat_manager.play_card(card_index)
		)

		hand_container.add_child(card_button)


func _on_end_turn_pressed() -> void:
	combat_manager.end_player_turn()
