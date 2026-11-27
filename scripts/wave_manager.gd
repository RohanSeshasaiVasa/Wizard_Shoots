extends Node2D

signal wave_started(wave_number: int)
signal wave_cleared(wave_number: int)

const CHARGER = preload("res://scenes/enemies.tscn")

@export var time_between_waves: float = 3.0
@export var spawn_delay: float = 0.4

var waves = [
	{"chargers": 5, "speed": 150.0},
	{"chargers": 8, "speed": 180.0},
	{"chargers": 12, "speed": 210.0},
]

var current_wave: int = -1
var enemies_alive: int = 0

@onready var spawn_points = $SpawnPoints.get_children()

func _ready() -> void:
	current_wave = GameState.checkpoint_wave - 1
	await get_tree().create_timer(1.5).timeout
	start_next_wave()
	
func start_next_wave() -> void:
	current_wave += 1
	if current_wave >= waves.size():
		print("All waves cleared !")
		return
	GameState.checkpoint_wave = current_wave
	var wave = waves[current_wave]
	enemies_alive = wave["chargers"]
	wave_started.emit(current_wave + 1)
	
	for i in wave["chargers"]:
		spawn_enemy(CHARGER, wave["speed"])
		await get_tree().create_timer(spawn_delay).timeout

func spawn_enemy(scene:PackedScene, enemy_speed: float) -> void:
	var enemy = scene.instantiate()
	enemy.speed = enemy_speed
	enemy.died.connect(_on_enemy_died)
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = spawn_points.pick_random().global_position
	
func _on_enemy_died() -> void:
	enemies_alive -= 1
	if enemies_alive <= 0:
		wave_cleared.emit(current_wave + 1)
		await get_tree().create_timer(time_between_waves).timeout
		start_next_wave()
