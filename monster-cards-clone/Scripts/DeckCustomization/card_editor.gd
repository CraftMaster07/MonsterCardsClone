class_name CardEditor
extends Control

enum RAIRTY {
	COMMON,
	RARE,
	EPIC,
	LEGENDARY,
}

@export var name_line_edit: LineEdit
@export var error_label: Label
@export var editor_card: EditorCard

@export var health_spin_box: SpinBox
@export var attack_spin_box: SpinBox
@export var cost_label: Label

@export var ability_toggle_button: Button

@export var effect_label: Label
@export var target_label: Label
@export var trigger_label: Label
@export var effect_dropdown: OptionButton
@export var target_dropdown: OptionButton
@export var trigger_dropdown: OptionButton

@export var sprite_editor: SpriteEditor

@export var unsaved_changes_notification: UnsavedChangesNotification

const DIALOG_ACTIONS: Dictionary[String, String] = unsaved_changes_notification.DIALOG_ACTIONS

var _current_effects: Array = []
var _current_targets: Array = []
var _current_triggers: Array = []

var last_target: int = -1
var last_trigger: Trigger = null

var is_unsaved: bool = false

signal leave()


func _ready() -> void:
	editor_card.set_card_name(name_line_edit.text)
	editor_card.set_health(int(health_spin_box.value))
	editor_card.set_attack(int(attack_spin_box.value))
	editor_card.set_cost(int(cost_label.text))
	CardFile.ensure_folder_exists()
	fill_options()

	_on_ability_toggle_button_toggled(false)
	is_unsaved = false


static func calculate_cost(health: float, attack: float, trigger_mult: float = 0.0, effect_mult: float = 0.0, target_mult: float = 0.0) -> int:
	const BASE_ATK_MULT = 1.2
	const BASE_HEALTH_MULT = 0.7
	const BASE_COMBINED_MULT = 0.2
	const STAT_VALUE_DIVISOR = 2.5
	const ATTACK_EXPONENT = 1.15
	const ABILITY_VALUE_MULT = 0.6
	const MAX_ATTACK = 1.5
	const MIN_MANA_COST = 1
	const MAX_MANA_COST = 99

	# 1. Calculate Base Stat Value
	# Attack is weighted 1.15x exponentially to make high attack very pricey
	# Health is weighted linearly at 0.7 to keep tanks affordable
	var stat_value = (pow(attack, ATTACK_EXPONENT) * BASE_ATK_MULT + health * BASE_HEALTH_MULT + attack * health * BASE_COMBINED_MULT) / STAT_VALUE_DIVISOR

	# 2. Calculate Ability Value
	# Synergy: Abilities are more expensive on high-attack cards
	# We use max(attack, 1.0) so abilities still cost something on 0-attack walls
	var ability_power = trigger_mult * effect_mult * target_mult
	var ability_value = (max(attack, MAX_ATTACK) * ability_power * ABILITY_VALUE_MULT)

	# 3. Sum and Final Adjustments
	var total_raw_cost = stat_value + ability_value
	
	# PvZ Heroes usually caps at 10+ mana, and 1/1s cost 1.
	var final_cost = round(total_raw_cost)
	return int(clamp(final_cost, MIN_MANA_COST, MAX_MANA_COST))


static func calculate_rairty(cost: int, has_ability: bool) -> RAIRTY:
	var rairty: RAIRTY = RAIRTY.COMMON

	if cost <= 2:
		pass
	elif cost <= 4:
		rairty = RAIRTY.RARE
	elif cost <= 7:
		rairty = RAIRTY.EPIC
	else:
		rairty = RAIRTY.LEGENDARY
	
	if has_ability and rairty != RAIRTY.LEGENDARY:
		# rairty becomes the next rairty if there is an ability
		rairty = int(rairty) + 1 as RAIRTY
	
	return rairty


func _on_back_button_pressed() -> void:
	if not is_unsaved:
		leave.emit.call_deferred()
	else:
		if is_name_line_edit_empty():
			generate_card_name()

		unsaved_changes_notification.set_card_name(editor_card.get_card_name())
		unsaved_changes_notification.show()


func generate_card_name():
	var new_name: String = "NewCard#" + str(randi_range(0, 10000))
	name_line_edit.text = new_name
	_on_name_line_edit_text_changed(new_name)


func _on_health_spin_box_value_changed(value: int) -> void:
	editor_card.set_health(value)
	update_cost()


func _on_attack_spin_box_value_changed(value: int) -> void:
	editor_card.set_attack(value)
	update_cost()


func is_name_line_edit_empty() -> bool:
	return len(name_line_edit.text.strip_edges()) < 1


func _on_save_button_pressed() -> void:
	if is_name_line_edit_empty():
		error_label.activate("Enter a name")
	else:
		save_card()


func save_card():
	editor_card.save()
	is_unsaved = false


func _on_name_line_edit_text_changed(new_text: String) -> void:
	editor_card.set_card_name(new_text)
	error_label.deactivate()
	is_unsaved = true


func _on_open_folder_button_pressed() -> void:
	# 1. Convert "user://" to a real system path (e.g., C:/Users/Name/AppData...)
	var absolute_path = ProjectSettings.globalize_path(PathConstants.CARD_SAVE_PATH)
	
	# 2. Tell the OS to open that path in the default file explorer
	OS.shell_open(absolute_path)


func _on_load_button_pressed() -> void:
	# Define the filters (Extension, then Description)
	var filters = PackedStringArray(["*.json ; Save Data"])
	
	# Open the native dialog
	DisplayServer.file_dialog_show(
		"Select a Card to Load", # Title of the window
		ProjectSettings.globalize_path(PathConstants.CARD_SAVE_PATH), # Initial directory
		"", # Default filename (leave empty for opening)
		false, # Boolean: Show hidden files?
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, # Mode (Open File, Save, etc)
		filters, # The filters we defined above
		_on_card_file_selected # The function to call when they pick something
	)


func _on_card_file_selected(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int):
	if status:
		# status is true if they clicked 'Open', false if they clicked 'Cancel'
		var chosen_path = selected_paths[0]
		print("Load Card selected: ", chosen_path)
		load_card(chosen_path)
	else:
		print("User cancelled the selection.")


func load_card(path: String):
	editor_card.load(path)
	update_values_from_loaded_card()
	is_unsaved = false


func update_values_from_loaded_card():
	name_line_edit.text = editor_card.get_card_name()
	health_spin_box.value = editor_card.get_health()
	attack_spin_box.value = editor_card.get_attack()
	update_cost()

	if editor_card.has_ability():
		update_effect_from_loaded_card()

	ability_toggle_button.button_pressed = editor_card.has_ability()
	error_label.deactivate()


func update_cost():
	var new_cost: int = calculate_cost(health_spin_box.value, attack_spin_box.value, editor_card.get_trigger_multiplier(), editor_card.get_effect_multiplier(), editor_card.get_target_multiplier())
	cost_label.text = " " + str(new_cost)
	editor_card.set_cost(new_cost)
	update_rairty()


func update_rairty():
	editor_card.set_rairty(calculate_rairty(cost_label.text.to_int(), editor_card.has_ability()))
	is_unsaved = true


func fill_options():
	fill_effect_options()
	fill_trigger_options()
	_on_effect_option_button_item_selected(effect_dropdown.get_selected_id())


func fill_effect_options():
	_current_effects = []

	for effect in EffectFactory.get_effects():
		effect_dropdown.add_item(effect.get_display_name())
		_current_effects.append(effect)


func fill_trigger_options(effect: Effect = null):
	_current_triggers = []

	for trigger in TriggerFactory.get_triggers():
		if effect and effect.check_trigger_compatibility(trigger.get_id()):
			trigger_dropdown.add_item(trigger.get_display_name())
			_current_triggers.append(trigger)


func format_text(text: String) -> String:
	var word_list = text.split("_")

	for i in len(word_list):
		var word = word_list[i]
		word_list[i] = word[0].to_upper() + word.substr(1).to_lower()
	
	return " ".join(word_list)


func _on_ability_toggle_button_toggled(toggled_on: bool) -> void:
	effect_label.visible = toggled_on
	effect_dropdown.visible = toggled_on

	target_label.visible = toggled_on
	target_dropdown.visible = toggled_on
	
	trigger_label.visible = toggled_on
	trigger_dropdown.visible = toggled_on

	if toggled_on:
		_on_effect_option_button_item_selected(effect_dropdown.get_selected_id())
	else:
		editor_card.remove_ability()
	
	update_cost()


func _on_effect_option_button_item_selected(index: int) -> void:
	var effect = _current_effects[index]
	update_targets_from_effect(effect)
	retrive_last_target()
	_on_target_option_button_item_selected(target_dropdown.get_selected_id())
	update_triggers_from_effect(effect)
	retrive_last_trigger()
	_on_trigger_option_button_item_selected(trigger_dropdown.get_selected_id())


func retrive_last_target():
	var last_target_index = get_index_from_target(last_target)

	if last_target_index != -1:
		target_dropdown.select(last_target_index)


func update_targets_from_effect(effect: Effect):
	var valid_targets = effect.target_whitelist.keys()
	target_dropdown.clear()
	_current_targets = []
	
	for target in valid_targets:
		target_dropdown.add_item(format_text(Effect.get_target_name(target)))
		_current_targets.append(target)


func update_triggers_from_effect(effect: Effect):
	trigger_dropdown.clear()
	fill_trigger_options(effect)


func update_editor_card_ability():
	editor_card.set_effect(_current_effects[effect_dropdown.get_selected_id()], false)

	editor_card.set_trigger(_current_triggers[trigger_dropdown.get_selected_id()])
	update_cost()


func _on_target_option_button_item_selected(index: int) -> void:
	last_target = _current_targets[index]
	_current_effects[effect_dropdown.get_selected_id()].target = last_target
	update_cost()


func retrive_last_trigger():
	if not last_trigger: return
	var last_trigger_index = get_index_from_trigger(last_trigger)

	if last_trigger_index != -1:
		trigger_dropdown.select(last_trigger_index)


func _on_trigger_option_button_item_selected(index: int) -> void:
	last_trigger = _current_triggers[index]
	update_editor_card_ability()


func update_effect_from_loaded_card():
	var effect = editor_card.get_effect()
	last_target = effect.target
	last_trigger = editor_card.get_trigger()

	effect_dropdown.select(get_index_from_effect(effect))
	_on_effect_option_button_item_selected(get_index_from_effect(effect))

	target_dropdown.select(get_index_from_target(effect.target))
	_on_target_option_button_item_selected(get_index_from_target(effect.target))


# This is an expensive function, try to avoid calling it too often
func get_index_from_effect(effect: Effect) -> int:
	return get_index_from_value(effect, _current_effects, true)


func get_index_from_target(target: int) -> int:
	return get_index_from_value(target, _current_targets, false)


func get_index_from_trigger(trigger: Trigger) -> int:
	return get_index_from_value(trigger, _current_triggers, true)


func get_index_from_value(value: Variant, array: Array, should_compare_ids: bool = false) -> int:
	for i in len(array):
		if should_compare_ids:
			if array[i].get_id() == value.get_id():
				return i
		else:
			if array[i] == value:
				return i

	return -1


func _on_serialize_button_pressed() -> void:
	var serialized = editor_card.serialize()
	print(serialized)


func _on_sprite_editor_button_pressed() -> void:
	sprite_editor.set_display_image(editor_card.get_serialized_sprite())
	sprite_editor.visible = true


func _on_sprite_editor_leave() -> void:
	var new_serialized_sprite: Dictionary = sprite_editor.get_serialized_sprite()

	if not are_dictionaries_identical(new_serialized_sprite, editor_card.get_serialized_sprite()):
		print("new: ", hash(new_serialized_sprite), "\nold: ", hash(editor_card.get_serialized_sprite()))
		is_unsaved = true

	editor_card.save_sprite(new_serialized_sprite)
	sprite_editor.visible = false


func _on_unsaved_changes_notification_confirmed() -> void:
	save_card()
	leave.emit.call_deferred()


func _on_unsaved_changes_notification_custom_action(action: StringName) -> void:
	if action == DIALOG_ACTIONS["DISCARD"]:
		leave.emit.call_deferred()


# this function can be moved to a better place
static func are_dictionaries_identical(dict1: Dictionary, dict2: Dictionary) -> bool:
	# This func is NOT recursive
	if len(dict1) != len(dict2):
		return false

	for key in dict1.keys():
		if not dict2.get(key):
			return false
		
		if dict1[key] != dict2[key]:
			return false
	
	return true