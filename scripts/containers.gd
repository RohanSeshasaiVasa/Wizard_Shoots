extends HBoxContainer

@export var full_heart: Texture2D
@export var empty_heart: Texture2D

var player


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	for i in player.max_health:
		var heart = TextureRect.new()
		heart.texture = full_heart
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.custom_minimum_size = Vector2(48, 48)
		add_child(heart)
	player.health_changed.connect(_on_health_changed)


func _on_health_changed(current: int, _maximum: int) -> void:
	for i in get_child_count():
		if i < current:
			get_child(i).texture = full_heart
		else:
			get_child(i).texture = empty_heart
