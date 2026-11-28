extends Enemy

@export var speed: float = 150.0
@export var stop_distance: float = 40.0

@onready var hit_box: Area2D = $HitBox

func _physics_process(delta: float) -> void:
	if player == null or is_stunned:
		return
		
	var distance_to_player := global_position.distance_to(player.global_position)
	if distance_to_player > stop_distance:
		velocity = global_position.direction_to(player.global_position) * speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	update_animation()
	
	for body in hit_box.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.take_damage(contact_damage)
