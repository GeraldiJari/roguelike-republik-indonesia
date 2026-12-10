class_name DeckSystem
extends RefCounted

var draw_pile: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []


func setup_deck(starting_deck: Array[CardData]) -> void:
	draw_pile = starting_deck.duplicate()
	hand.clear()
	discard_pile.clear()

	shuffle_deck()


func shuffle_deck() -> void:
	draw_pile.shuffle()


func draw_card() -> CardData:
	if draw_pile.is_empty():
		if discard_pile.is_empty():
			return null

		draw_pile = discard_pile.duplicate()
		discard_pile.clear()
		shuffle_deck()

	var card: CardData = draw_pile.pop_back()
	hand.append(card)

	return card


func draw_cards(amount: int) -> void:
	for i in range(amount):
		var card := draw_card()

		if card == null:
			break


func discard_card(index: int) -> void:
	if index < 0 or index >= hand.size():
		return

	var card: CardData = hand[index]

	discard_pile.append(card)
	hand.remove_at(index)


func discard_hand() -> void:
	for card in hand:
		discard_pile.append(card)

	hand.clear()
