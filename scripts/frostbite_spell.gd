extends Area2D

var speed = 600.0
var direction = Vector2.RIGHT
@export var stun_duration: float = 2.5

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		if body.has_method("apply_stun"):
			body.apply_stun(stun_duration)
		queue_free()
