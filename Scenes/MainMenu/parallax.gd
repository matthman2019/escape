extends TextureRect

@export var parallaxAmount: float = 10.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var mouse_pos := get_viewport().get_mouse_position()
	mouse_pos = Vector2(mouse_pos.x / 960, mouse_pos.y / 540) - Vector2(1, 1)
	position = Vector2.ZERO - (mouse_pos * parallaxAmount)
