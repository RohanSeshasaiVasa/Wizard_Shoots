extends CharacterBody2D

signal health_changed(current: int, maximum: int)

const SPELLS = ["kill", "freeze", "fire", "shield"]

@export var kill_bot_scene: PackedScene
@export var frostbite_scene: PackedScene
@export var fireball_scene: PackedScene
@export var speed: float = 300.0
@export var max_health: int = 10
@export var invincible_time: float = 1.5
@export var shield_duration: float = 4.0

var cooldowns = {"kill": 0.3, "freeze": 1.5, "fire": 4.0, "shield": 6.0}
var cooldown_left = {"kill": 0.0, "freeze": 0.0, "fire": 0.0, "shield": 0.0}

var health: int
var is_invincible: bool = false
var is_dead: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var wand_pivot: Node2D = $WandPivot
@onready var wand_tip = $WandPivot/Wand/WandTip
@onready var shield: Area2D = $Shield

func _ready() -> void:
	health = max_health

func _process(delta: float) -> void:
	var mouse = get_global_mouse_position()
	wand_pivot.look_at(mouse)                      # only the staff aims
	anim.flip_h = mouse.x < global_position.x      # face left or right
	
	for spell_name in SPELLS:
		cooldown_left[spell_name] = max(cooldown_left[spell_name] - delta, 0.0)
	
	for i in SPELLS.size():
		if Input.is_action_pressed("cast_" + SPELLS[i]):
			try_cast(i)
			
func _physics_process(_delta: float) -> void:
	var move_dir = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	velocity = move_dir * speed
	
	move_and_slide()
	
	if velocity.length() > 0:
		anim.play("run")
	else:
		anim.play("idle")
	
func try_cast(index: int) -> void:
	var spell_name: String = SPELLS[index]
	if index >= GameState.spells_unlocked:
		return
	if cooldown_left[spell_name] > 0.0:
		return
		
	match spell_name:
		"kill":
			shoot(kill_bot_scene)
		"freeze":
			shoot(frostbite_scene)
		"fire":
			var fireball = shoot(fireball_scene)
			if fireball != null:
				var aim_distance = wand_tip.global_position.distance_to(get_global_mouse_position())
				fireball.max_distance = clamp(aim_distance, 80.0, 600.0)
		"shield":
			shield.activate(shield_duration)
	
	cooldown_left[spell_name] = cooldowns[spell_name]

func shoot(spell_scene: PackedScene) -> Node2D:
	if spell_scene == null:
		push_warning("A spell scene slot is empty in the Wizard's Inspector.")
	var spell = spell_scene.instantiate()
	get_tree().current_scene.add_child(spell)
	spell.global_position = wand_tip.global_position
	spell.direction = (get_global_mouse_position() - wand_tip.global_position).normalized()
	spell.rotation = spell.direction.angle()
	return spell

func take_damage(amount: int) -> void:
	if is_invincible or is_dead:
		return
	if shield.is_active():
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

func die() -> void:
	is_dead = true
	hide()
	set_process(false)
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	get_tree().reload_current_scene()
