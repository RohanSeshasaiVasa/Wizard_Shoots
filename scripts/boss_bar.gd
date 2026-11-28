extends ProgressBar

func _ready() -> void:
	show_percentage = false
	hide()
	
func _process(delta: float) -> void:
	var boss = get_tree().get_first_node_in_group("boss")
	if boss == null or boss.is_dead:
		hide()
		return
	show()
	max_value = boss.max_health
	value = boss.health
