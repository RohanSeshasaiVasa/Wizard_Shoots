extends Enemy

const BULLET = preload("res://scenes/enemy_bullet.tscn")

@export var speed: float = 100.0
@export var preferred_distance: float = 250.0
@export var fire_interval: float = 1.5

var fire_cooldown: float = 0.0

func _ready() -> void:
	super()
	fire_cooldown = randf_range(0.5, fire_interval)
	
func _physics_process(delta: float) -> void:
	if player == null or is_stunned:
		return
	var to_player = player.global_position - global_position
	var distance = to_player.length()
	var direction = to_player.normalized()
	
	if distance > preferred_distance + 50:
		velocity = direction * speed
	elif distance < preferred_distance - 50:
		velocity = -direction * speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	update_animation()
	
	fire_cooldown -= delta
	if fire_cooldown <= 0 and distance < preferred_distance + 150:
		shoot(direction)
		fire_cooldown = fire_interval
		
func shoot(direction: Vector2) -> void:
	var bullet = BULLET.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position
	bullet.direction = direction
	bullet.rotation = direction.angle()
