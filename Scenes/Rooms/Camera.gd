extends Camera2D

@export var target : Node2D
@export var trackingPlayer: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not is_instance_valid(target):
		target = get_parent().find_child("Player", true)
		print(target)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if trackingPlayer:
		position = target.global_position
