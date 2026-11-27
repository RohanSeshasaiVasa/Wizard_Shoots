extends HBoxContainer

@export var heart_texture: Texture2D

var player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	for i in player.max_health:
		var heart = TextureRect.new()
		heart.texture = heart_texture
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.custom_minimum_size = Vector2(32, 32)
		add_child(heart)
	player.health_changed.connect(_on_health_changed)
	
func _on_health_changed(current: int, maximum: int) -> void:
	for i in get_child_count():
		if i < current:
			get_child(i).modulate = Color.WHITE
		else:
			get_child(i).modulate = Color(0.2, 0.2, 0.2, 0.5)
