extends VBoxContainer

const SPELLS = ["kill", "freeze", "fire", "shield"]

var player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	var group = ButtonGroup.new()
	for i in get_child_count():
		var button: Button = get_child(i)
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.toggled.connect(_on_spell_toggled.bind(SPELLS[i]))
		button.disabled = i > GameState.checkpoint_wave
	get_child(0).button_pressed = true
	
func _on_spell_toggled(toggled_on: bool, spell_name: String) -> void:
	if toggled_on:
		player.select_spell(spell_name)

func unlock_spell(index:int) -> void:
	if index < get_child_count():
		get_child(index).disabled = false
