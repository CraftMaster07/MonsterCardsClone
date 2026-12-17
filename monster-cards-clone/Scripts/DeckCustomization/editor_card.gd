class_name EditorCard
extends Control

var card_file: CardFile = CardFile.new()
@export var card_front: CardFront


signal card_selected(card: EditorCard)


func _ready():
	update_display()


func get_health() -> int:
	return card_file.health


func set_health(health: int) -> void:
	card_file.health = health
	set_display_health(health)


func get_attack() -> int:
	return card_file.attack


func set_attack(attack: int) -> void:
	card_file.attack = attack
	set_display_attack(attack)


func get_cost() -> int:
	return card_file.cost


func set_cost(cost: int) -> void:
	card_file.cost = cost
	set_display_cost(cost)


func get_card_name() -> String:
	return card_file.card_name


func get_file_name() -> String:
	return card_file.file_name


func set_card_name(card_name: String) -> void:
	card_file.set_name(card_name)
	set_display_name(card_name)


func save():
	card_file.save()


func load(card_path: String) -> bool:
	var status: bool = card_file.load(card_path)
	update_display()
	return status


func update_display():
	if not is_node_ready():
		return
	
	set_display_name(card_file.card_name)
	set_display_health(card_file.health)
	set_display_attack(card_file.attack)
	set_display_cost(card_file.cost)
	set_rairty(CardEditor.calculate_rairty(card_file.cost, card_file.has_ability()))

	set_display_ability_signature()
	set_display_sprite(card_file.get_serialized_sprite())


func set_display_name(card_name: String) -> void:
	card_front.set_card_name(card_name)


func set_display_health(health: int) -> void:
	card_front.set_initial_health(health)


func set_display_attack(attack: int) -> void:
	card_front.set_initial_attack(attack)


func set_display_cost(cost: int) -> void:
	card_front.set_initial_cost(cost)


func set_display_ability_signature() -> void:
	card_front.show_ability_signature(has_ability())


func set_display_sprite(serialized_sprite: Dictionary) -> void:
	var sprite_hash: String = CardSpriteManager.add_sprite(serialized_sprite)
	card_front.update_sprite(sprite_hash)
	print("set display sprite: ", sprite_hash)


func _on_card_front_pressed() -> void:
	card_selected.emit(self)


func serialize() -> Dictionary:
	return {
		"card_file": card_file.serialize()
	}


func deserialize(data: Dictionary) -> void:
	card_file.deserialize(data["card_file"])
	update_display()


func set_effect(effect: Effect, should_update_display: bool = true) -> void:
	card_file.set_effect(effect)
	
	if should_update_display:
		update_display()


func set_trigger(trigger: Trigger) -> void:
	card_file.set_trigger(trigger)
	update_display()


func get_effect() -> Effect:
	return card_file.get_effect()


func get_trigger() -> Trigger:
	return card_file.get_trigger()


func has_ability() -> bool:
	return card_file.has_ability()


func remove_ability():
	card_file.remove_ability()
	update_display()


func get_effect_multiplier() -> float:
	return card_file.get_effect_multiplier()


func get_trigger_multiplier() -> float:
	return card_file.get_trigger_multiplier()


func get_target_multiplier() -> float:
	return card_file.get_target_multiplier()


func _on_card_front_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			print(card_file.lightweight_serialize())
			

func set_rairty(rairty: CardEditor.RAIRTY) -> void:
	card_front.set_rairty(rairty)


func save_sprite(serialized_sprite: Dictionary) -> void:
	card_file.set_serialized_sprite(serialized_sprite)
	set_display_sprite(serialized_sprite)


func get_serialized_sprite() -> Dictionary:
	return card_file.get_serialized_sprite()
