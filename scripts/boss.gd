extends Enemy

const BULLET = preload("res://scenes/enemy_bullet.tscn")
const MINION = preload("res://scenes/enemies.tscn")

enum State { WALK, WIND_UP, CHARGE, REST }

@export var walk_speed: float = 70.0
@export var charge_speed: float = 650.0
@export var bullets_per_ring: int = 16
@export var minions_to_summon: int = 4

var state: State = State.WALK
var state_time_left: float = 2.0
var next_attack: String = "ring"
var charge_direction := Vector2.ZERO
var has_summoned: bool = false

@onready var hit_box: Area2D = $HitBox
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	super()
	add_to_group("boss")
	
func _physics_process(delta: float) -> void:
	if player == null or is_stunned:
		return
		
	state_time_left -= delta
	match state:
		State.WALK:
			velocity = global_position.direction_to(player.global_position) * walk_speed
			if state_time_left <= 0:
				enter_state(State.WIND_UP, 0.8)
		State.WIND_UP:
			velocity = Vector2.ZERO
			if state_time_left <= 0:
				do_attack()
		State.CHARGE:
			velocity = charge_direction * charge_speed
			if state_time_left <= 0:
				enter_state(State.REST, 1.0)
		State.REST:
			velocity = Vector2.ZERO
			if state_time_left <= 0:
				enter_state(State.WALK, 2.5)
	move_and_slide()
	update_animation()
			
func enter_state(new_state: State, duration: float) -> void:
	state = new_state
	state_time_left = duration
	if new_state == State.WIND_UP:
		sprite.modulate = Color(1.0, 0.3, 0.3)
	else:
		sprite.modulate = Color.WHITE

func do_attack() -> void:
	if next_attack == "ring":
		fire_ring()
		next_attack = "charge"
		enter_state(State.REST, 1.0)
	else:
		charge_direction = global_position.direction_to(player.global_position)
		next_attack = "ring"
		enter_state(State.CHARGE, 0.7)
		
func fire_ring() -> void:
	for i in bullets_per_ring:
		var dir = Vector2.RIGHT.rotated(TAU * i / bullets_per_ring)
		var bullet = BULLET.instantiate()
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = global_position + dir * 60
		bullet.direction = dir
		bullet.rotation = dir.angle()
		
func apply_stun(duration: float) -> void:
	super(duration)
	if state == State.WIND_UP or state == State.CHARGE:
		enter_state(State.REST, 0.5)
		
func take_damage(amount: float) -> void:
	super(amount)
	if not is_dead and not has_summoned and health <= max_health / 2.0:
		has_summoned = true
		walk_speed *= 1.4
		call_deferred("summon_minions")
		
func summon_minions() -> void:
	if is_dead:
		return
	for i in minions_to_summon:
		var minion = MINION.instantiate()
		get_tree().current_scene.add_child(minion)
		var angle = TAU * i / minions_to_summon
		minion.global_position = global_position + Vector2.RIGHT.rotated(angle) * 150
