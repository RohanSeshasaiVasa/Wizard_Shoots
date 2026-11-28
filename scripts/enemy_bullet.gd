extends Area2D

var speed = 300.0
var direction = Vector2.RIGHT
var damage = 1

func _physics_process(delta: float) -> void:
	position += direction * speed *delta
	
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(damage)
		queue_free()
	
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
