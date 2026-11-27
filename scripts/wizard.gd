extends CharacterBody2D

const KILL_SPELL = preload("res://scenes/Spell.tscn")
const FROST_BITE = preload("res://scenes/Frostbite_spell.tscn")

var speed = 240.0
var can_cast = true
var cast_cooldown = 0.3
var current_spell = "kill"
var is_casting = false

@onready var wand_tip = $Wizard/Wand/Marker2D

func _process(delta: float) -> void:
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

func _physics_process(delta: float) -> void:
	var move_dir = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))

	if move_dir != Vector2.ZERO:
		velocity = speed * move_dir
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()

func die() -> void:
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
