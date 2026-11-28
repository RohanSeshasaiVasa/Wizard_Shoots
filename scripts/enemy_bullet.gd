extends Area2D

var speed = 300.0
var direction = Vector2.RIGHT
var damage = 1
var reflected_damage = 30.0
var reflected = false

func _physics_process(delta: float) -> void:
	position += direction * speed *delta
	
func reflect() -> void:
	if reflected:
		return
	reflected = true
	direction = -direction
	rotation = direction.angle()
	speed *= 1.5
	modulate = Color(0.5, 1.0, 1.0)
	call_deferred("set_collision_mask_value", 1, false)
	call_deferred("set_collision_mask_value", 2, true)
	
func _on_body_entered(body: Node2D) -> void:
	if reflected:
		if body.is_in_group("enemies"):
			body.take_damage(reflected_damage)
			queue_free()
	elif body.is_in_group("player"):
		body.take_damage(damage)
		queue_free()
	
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
