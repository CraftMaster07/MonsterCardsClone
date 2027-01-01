extends Control

signal host_game(name: String, deck: DeckFile)
signal join_game(name: String, ip: String, deck: DeckFile)
signal goto_card_editor()
signal goto_deck_editor()
signal goto_sprite_editor()

@export var play_menu_container: Control
@export var settings_menu_container: Control
@export var deck_menu_container: Control
@export var host_menu: Control
@export var join_menu: Control
@export var name_line_edit: LineEdit
@export var ip_line_edit: LineEdit
@export var join_status_label: Label
@export var select_deck_label: Label
@export var more_options_label: Label

var menu_containers: Array[Control] = []
var deck: DeckFile


func _ready() -> void:
	menu_containers = [play_menu_container, settings_menu_container, deck_menu_container]

	var selected_deck_path = SaveGameManager.get_selected_deck_path()
	
	if selected_deck_path and ResourceLoader.exists(selected_deck_path):
		select_deck(selected_deck_path)
	
	ip_line_edit.text = "127.0.0.1"
	


func reinitialize() -> void:
	join_status_label.text = ""
	join_status_label.visible = false


func close_all_menus() -> void:
	for menu in menu_containers:
		menu.visible = false


func toggle_menu(menu: Control) -> void:
	if menu.visible:
		menu.visible = false
	else:
		# Close all other menus, then open this one
		close_all_menus()
		menu.visible = true


func _on_idk_button_pressed() -> void:
	print("i'm sorry.")


func _on_deck_button_pressed() -> void:
	toggle_menu(deck_menu_container)


func _on_play_button_pressed() -> void:
	toggle_menu(play_menu_container)


func _on_settings_button_pressed() -> void:
	more_options_label.text = ""
	toggle_menu(settings_menu_container)


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_host_button_pressed() -> void:
	join_menu.visible = false
	host_menu.visible = true


func _on_join_button_pressed() -> void:
	host_menu.visible = false
	join_menu.visible = true


func _on_host_start_button_pressed() -> void:
	if not check_deck_selected(): return
	print("Hosting game")
	host_game.emit(name_line_edit.text, deck)


func _on_join_start_button_pressed() -> void:
	if not check_deck_selected(): return
	print("Joining game")
	join_status_label.text = "Connecting..."
	join_game.emit(name_line_edit.text, ip_line_edit.text, deck)


func show_connection_failure() -> void:
	join_status_label.text = "Connection timed out"


func show_invalid_ip_address() -> void:
	join_status_label.text = "Invalid IP address"


func check_deck_selected() -> bool:
	if not deck:
		print("No deck selected")
		select_deck_label.text = "No deck selected"

	return deck != null

func _on_name_line_edit_text_changed(new_text: String) -> void:
	check_gaster(new_text)


func check_gaster(player_name: String) -> void:
	if player_name.to_lower().find("gaster") != -1:
		get_tree().quit()


func _on_card_editor_button_pressed() -> void:
	goto_card_editor.emit()


func _on_deck_editor_button_pressed() -> void:
	goto_deck_editor.emit()


func _on_select_deck_button_pressed() -> void:
	select_deck_label.text = ""

	# Define the filters (Extension, then Description)
	var filters = PackedStringArray(["*.json ; Save Data"])

	# Open the native dialog
	DisplayServer.file_dialog_show(
		"Select a Deck", # Title of the window
		ProjectSettings.globalize_path(PathConstants.DECK_SAVE_PATH), # Initial directory
		"", # Default filename (leave empty for opening)
		false, # Boolean: Show hidden files?
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, # Mode (Open File, Save, etc)
		filters, # The filters we defined above
		_on_deck_file_selected # The function to call when they pick something
	)


func _on_deck_file_selected(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int):
	if status:
		# status is true if they clicked 'Open', false if they clicked 'Cancel'
		var chosen_path = selected_paths[0]
		print("Load Deck selected: ", chosen_path)
		SaveGameManager.set_selected_deck_path(chosen_path)
		select_deck(chosen_path)
	else:
		print("User cancelled the selection.")

		if deck:
			select_deck_label.text = "Selected deck: " + deck.name


func select_deck(file_path) -> void:
	deck = DeckFile.new()
	deck.load(file_path)
	select_deck_label.text = "Selected deck: " + deck.name


func _on_sprite_editor_button_pressed() -> void:
	goto_sprite_editor.emit()
