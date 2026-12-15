class_name UnsavedChangesNotification
extends AcceptDialog


const DIALOG_ACTIONS: Dictionary[String, String] = {
	"DISCARD": "discard"
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_button("Discard", true, DIALOG_ACTIONS["DISCARD"])


func set_card_name(new_card_name: String):
	dialog_text = "Do you want to save changes to: '" + new_card_name + "' before exiting?"
