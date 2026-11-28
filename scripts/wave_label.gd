extends Label

const NEW_SPELLS = ["", "Frostbite  [X]", "Fireball  [C]", "Shield  [V]"]

func show_message(message: String) -> void:
	text = message
	show()
	await get_tree().create_timer(3.0).timeout
	hide()
	
func _on_wave_manager_wave_started(wave_number: int) -> void:
	if wave_number == 4:
		show_message("The Boss Awakens !!")
	else:
		show_message("Wave %d" % wave_number)

func _on_wave_manager_victory() -> void:
	text = "VICTORY!\nPress R to play again"
	show()

func _on_wave_manager_wave_cleared(wave_number: int) -> void:
	if wave_number < NEW_SPELLS.size():
		show_message("New spell: " + NEW_SPELLS[wave_number])
