class_name PlayerArea
extends Control

@export var field: Field
@export var deck: Deck
@export var hand: Hand
@export var health_icon: StatIcon
@export var mana_icon: StatIcon


func get_field() -> Field:
	return field


func get_deck() -> Deck:
	return deck


func get_hand() -> Hand:
	return hand
	

func get_health_icon() -> StatIcon:
	return health_icon


func get_mana_icon() -> StatIcon:
	return mana_icon


func disable_area():
	deck.disable_functionality()
	field.disable_functionality()
	hand.disable_functionality()
