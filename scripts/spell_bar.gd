extends VBoxContainer

const SPELLS = ["kill", "freeze", "fire", "shield"]
const KEYS = ["Z", "X", "C", "V"]
const NAMES = ["Kill", "Freeze", "Fire", "Shield"]

var player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	for button in get_children():
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.toggle_mode = false
	
func _process(delta: float) -> void:
	if player == null:
		return
	for i in get_child_count():
		var button: Button = get_child(i)
		var time_left: float = player.cooldown_left[SPELLS[i]]
		
		if i >= GameState.spells_unlocked:
			button.text = "%s ???" % KEYS[i]
			button.disabled = true
		elif time_left > 0.0:
			button.text = "%s %.1f" % [KEYS[i], time_left]
			button.disabled = true
		else:
			button.text = "%s %s" % [KEYS[i], NAMES[i]]
			button.disabled = false
