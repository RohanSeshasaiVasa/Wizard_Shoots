extends Node2D

signal wave_started(wave_number: int)
signal wave_cleared(wave_number: int)
signal victory

const CHARGER = preload("res://scenes/enemies.tscn")
const SHOOTER = preload("res://scenes/shooter.tscn")
const BOSS = preload("res://scenes/boss.tscn")

@export var time_between_waves: float = 3.0
@export var spawn_delay: float = 0.4

var waves = [
	{"chargers": 5, "shooters": 2, "speed": 150.0},
	{"chargers": 6, "shooters": 4, "speed": 180.0},
	{"chargers": 10, "shooters": 5, "speed": 210.0},
	{"boss": true},
]

var current_wave: int = -1
var enemies_alive: int = 0
var game_won: bool = false

@onready var spawn_points = $SpawnPoints.get_children()

func _ready() -> void:
	current_wave = GameState.checkpoint_wave - 1
	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree():
		return
	start_next_wave()
	
func _unhandled_input(event: InputEvent) -> void:
	if game_won and event is InputEventKey and event.pressed and event.keycode == KEY_R:
		GameState.reset()
		get_tree().reload_current_scene()
	
func start_next_wave() -> void:
	current_wave += 1
	if current_wave >= waves.size():
		game_won = true
		victory.emit()
		return
	GameState.checkpoint_wave = current_wave

	var wave = waves[current_wave]
	wave_started.emit(current_wave + 1)

	if wave.has("boss"):
		enemies_alive = 1
		var boss = spawn_enemy(BOSS)
		boss.global_position = $BossSpawn.global_position
		return

	enemies_alive = wave["chargers"] + wave["shooters"]

	var spawn_list = []
	for i in wave["chargers"]:
		spawn_list.append(CHARGER)
	for i in wave["shooters"]:
		spawn_list.append(SHOOTER)
	spawn_list.shuffle()

	for scene in spawn_list:
		if not is_inside_tree():
			return
		var enemy = spawn_enemy(scene)
		if scene == CHARGER:
			enemy.speed = wave["speed"]
		await get_tree().create_timer(spawn_delay).timeout
	
func spawn_enemy(scene: PackedScene) -> Node:
	var enemy = scene.instantiate()
	enemy.died.connect(_on_enemy_died)
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = spawn_points.pick_random().global_position
	return enemy
	
func _on_enemy_died() -> void:
	enemies_alive -= 1
	if enemies_alive != 0:
		return

	GameState.spells_unlocked = max(GameState.spells_unlocked, current_wave + 2)
	get_tree().call_group("enemies", "die")
	wave_cleared.emit(current_wave + 1)

	await get_tree().create_timer(time_between_waves).timeout
	if not is_inside_tree():
		return
	start_next_wave()
