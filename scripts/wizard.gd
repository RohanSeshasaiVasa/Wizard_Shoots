extends CharacterBody2D

signal health_changed(current: int, maximum: int)

@export var max_health: int = 5
@export var invincible_time: float = 1.0

const KILL_SPELL = preload("res://scenes/Spell.tscn")
const FROST_BITE = preload("res://scenes/Frostbite_spell.tscn")

var speed = 240.0
var can_cast = true
var cast_cooldown = 0.3
var current_spell = "kill"
var is_casting = false
var health: int
var is_invincible: bool = false
var is_dead: bool = false

@onready var wand_tip = $Wizard/Wand/Marker2D

func _ready() -> void:
	health = max_health
	
func take_damage(amount: int) -> void:
	if is_invincible or is_dead:
		return
	health -= amount
	health_changed.emit(health, max_health)
	if health <= 0:
		die()
	else:
		start_invincibility()

func start_invincibility() -> void:
	is_invincible = true
	var tween = create_tween().set_loops(5)
	tween.tween_property(self, "modulate:a", 0.3, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	await get_tree().create_timer(invincible_time).timeout
	is_invincible = false
	
func _process(_delta: float) -> void:
	look_at(get_global_mouse_position())
	if not Input.is_action_pressed("shoot"):
		is_casting = false
	if Input.is_action_pressed("shoot") and can_cast:
		cast_spell()
		
func cast_spell() -> void:
	can_cast = false
	match current_spell:
		"kill":
			shoot(KILL_SPELL)
		"freeze":
			shoot(FROST_BITE)
		"fire":
			print("Fire not made yet")
		"shield":
			print("Shield not made yet")
	await get_tree().create_timer(cast_cooldown).timeout
	can_cast = true

func shoot(spell_scene: PackedScene) -> void:
	var spell = spell_scene.instantiate()
	get_tree().current_scene.add_child(spell)
	spell.global_position = wand_tip.global_position
	spell.direction = (get_global_mouse_position() - wand_tip.global_position).normalized()
	spell.rotation = spell.direction.angle()

func _physics_process(_delta: float) -> void:
	var move_dir = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))

	if move_dir != Vector2.ZERO:
		velocity = speed * move_dir
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()

func die() -> void:
	is_dead = true
	hide()
	set_process(false)
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()

func select_spell(spell_name: String) -> void:
	current_spell = spell_name
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		is_casting = true
