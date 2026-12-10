class_name CardManager
extends Node

signal hand_changed
signal card_played(card: CardData)

const ATTACK_CARD = preload("res://data/cards/serangan_rakyat.tres")
const DEFEND_CARD = preload("res://data/cards/bertahan.tres")

var deck: DeckSystem


func setup_deck() -> void:
	deck = DeckSystem.new()

	var starting_deck: Array[CardData] = []

	for i in range(5):
		starting_deck.append(ATTACK_CARD)
		starting_deck.append(DEFEND_CARD)

	deck.setup_deck(starting_deck)

	print("Deck berhasil dibuat: ", deck.draw_pile.size(), " kartu")


func draw_hand() -> void:
	deck.draw_cards(5)
	hand_changed.emit()

	print("Kartu di tangan: ", deck.hand.size())


func play_card(
	index: int,
	player: PlayerData,
	enemy: EnemyData
) -> bool:

	if index < 0 or index >= deck.hand.size():
		return false

	var card: CardData = deck.hand[index]

	if player.current_energy < card.cost:
		print("Energy tidak cukup!")
		return false

	player.current_energy -= card.cost

	if card.damage > 0:
		enemy.take_damage(card.damage)
		print(card.card_name, " memberikan ", card.damage, " damage!")

	if card.block > 0:
		player.gain_block(card.block)
		print(card.card_name, " memberikan ", card.block, " Block!")

	if card.healing > 0:
		player.heal(card.healing)
		print(card.card_name, " memulihkan ", card.healing, " HP!")

	print("Energy tersisa: ", player.current_energy)

	deck.discard_card(index)

	card_played.emit(card)
	hand_changed.emit()

	return true


func discard_hand() -> void:
	deck.discard_hand()
	hand_changed.emit()
