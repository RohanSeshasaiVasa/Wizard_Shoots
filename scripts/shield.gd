extends Area2D

@onready var radius: float = $CollisionShape2D.shape.radius

func _ready() -> void:
	hide()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(0.4, 0.8, 1.0, 0.3))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(0.6, 0.9, 1.0, 0.9), 3.0)
	
func activate(duration: float) -> void:
	show()
	await get_tree().create_timer(duration).timeout
	hide()
	
func is_active() -> bool:
	return visible
	
func _on_area_entered(area: Node2D) -> void:
	if is_active() and area.has_method("reflect"):
		area.reflect()
