class_name EnemyPlayer
extends Player


signal attacked(player_id: int)


func draw_card() -> bool:
	var result: bool = super.draw_card()
	if result:
		hand.add_card()

	return result


func set_attack_button(new_attack_button: Button):
	attack_button = new_attack_button
	attack_button.pressed.connect(_on_attack_button_pressed)


func update_attack_button_visibility(visiblity: bool):
	super.update_attack_button_visibility(visiblity)
	attack_button.visible = visiblity


func _on_attack_button_pressed() -> void:
	attacked.emit(player_id)
