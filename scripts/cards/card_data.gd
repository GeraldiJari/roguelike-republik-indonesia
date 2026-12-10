class_name CardData
extends Resource

enum CardType {
	ATTACK,
	SKILL,
	POWER
}

@export var id: String = ""
@export var card_name: String = ""
@export_multiline var description: String = ""

@export var card_type: CardType = CardType.SKILL

@export var cost: int = 1

@export_group("Effects")
@export var damage: int = 0
@export var block: int = 0
@export var healing: int = 0
