extends Area2D

@export var speed: float = 450.0
@export var explosion_radius: float = 120.0
@export var explosion_damage: float = 80.0
@export var burn_damage: float = 5.0
@export var burn_ticks: int = 6

var direction := Vector2.RIGHT
var max_distance: float = 500.0
var travelled: float = 0.0
var exploded: bool = false
var direct_hit: Node2D = null

func _physics_process(delta: float) -> void:
	var step = speed * delta
	position += direction * step
	travelled += step
	if travelled >= max_distance:
		explode()
		
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		direct_hit = body
		explode()
		
func explode() -> void:
	if exploded:
		return
	exploded = true

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_dead:
			continue
		var in_blast = global_position.distance_to(enemy.global_position) <= explosion_radius
		if in_blast or enemy == direct_hit:
			enemy.apply_burn(burn_damage, burn_ticks)
			enemy.take_damage(explosion_damage)

	spawn_explosion_effect()
	queue_free()

func spawn_explosion_effect() -> void:
	var fx := Sprite2D.new()
	fx.texture = $Sprite2D.texture
	fx.modulate = Color(1.0, 0.55, 0.1, 0.8)
	get_tree().current_scene.add_child(fx)
	fx.global_position = global_position
	
	var blast_scale = explosion_radius * 2.0 / fx.texture.get_width()
	var tween = fx.create_tween().set_parallel(true)
	tween.tween_property(fx, "scale", Vector2.ONE * blast_scale, 0.25)
	tween.tween_property(fx, "modulate:a", 0.0, 0.35)
	tween.chain().tween_callback(fx.queue_free)
