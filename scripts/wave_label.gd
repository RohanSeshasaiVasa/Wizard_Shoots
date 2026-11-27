extends Label

func show_message(message: String) -> void:
	text = message
	show()
	await get_tree().create_timer(3.0).timeout
	hide()
	
func _on_wave_manager_wave_started(wave_number: int) -> void:
	show_message("Wave %d" % wave_number)

func _on_wave_manager_wave_cleared(wave_number: int) -> void:
	show_message("Wave cleared ! New Spell unlocked")
