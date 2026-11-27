extends CharacterBody2D

signal died
@export var speed: float = 150.0
@export var stop_distance: float = 40.0
@export var contact_damage: int = 1
var player: CharacterBody2D = null
var is_stunned: bool = false
var is_dead: bool =  false
@onready var stun_timer: Timer = $Timer
@onready var hit_box: Area2D = $HitBox

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	
func _physics_process(_delta: float) -> void:
	if player == null or is_stunned:
		return
	
	var distance_to_player := global_position.distance_to(player.global_position)
	
	if distance_to_player > stop_distance:
		var direction := global_position.direction_to((player.global_position))
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()
	
	for body in hit_box.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.take_damage(contact_damage)
		
func apply_stun(duration: float) -> void:
	is_stunned = true
	modulate = Color(0.5, 0.8, 1.0)
	stun_timer.start(duration)
	
func _on_stun_timer_timeout() -> void:
	is_stunned = false
	modulate = Color.WHITE

func die() -> void:
	if is_dead:
		return
	is_dead = true
	died.emit()
	queue_free()
