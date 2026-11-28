class_name Enemy
extends CharacterBody2D

signal died

@export var max_health: float = 20.0
@export var contact_damage: int = 1
@export var stun_multiplier: float = 1.0

var health: float
var player: CharacterBody2D = null
var is_stunned: bool = false
var is_dead: bool = false
var stun_timer := Timer.new()
var burn_timer := Timer.new()
var burn_damage: float = 0.0
var burn_ticks_left: int = 0

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")

func update_animation() -> void:
	if anim == null:
		return
	if velocity.length() > 5.0:
		anim.play("run")
	else:
		anim.play("idle")
	if player != null:
		anim.flip_h = player.global_position.x < global_position.x

func _ready() -> void:
	health = max_health
	player = get_tree().get_first_node_in_group("player")
	add_to_group("enemies")
	
	stun_timer.one_shot = true
	stun_timer.timeout.connect(_on_stun_timer_timeout)
	add_child(stun_timer)
	
	burn_timer.wait_time = 0.5
	burn_timer.timeout.connect(_on_burn_tick)
	add_child(burn_timer)
	
func take_damage(amount: float) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0:
		die()
		
func apply_stun(duration: float) -> void:
	is_stunned = true
	modulate = Color(0.5, 0.8, 1.0)
	stun_timer.start(duration * stun_multiplier)
	if anim: anim.pause()

func _on_stun_timer_timeout() -> void:
	is_stunned = false
	modulate = Color.WHITE
	if anim: anim.play()
	
func apply_burn(damage_per_tick: float, ticks: int) -> void:
	burn_damage = damage_per_tick
	burn_ticks_left = ticks
	burn_timer.start()

func _on_burn_tick() -> void:
	take_damage(burn_damage)
	burn_ticks_left -= 1
	if burn_ticks_left <= 0:
		burn_timer.stop()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	died.emit()
	queue_free()
