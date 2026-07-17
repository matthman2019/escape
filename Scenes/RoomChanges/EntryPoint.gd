## This Node2D signifies the position mini man will appear from
## when switching rooms.
class_name EntryPoint extends Node2D

## Where Mini Man is coming from, for this EntryPoint to activate.
@export var roomComingFrom: Globals.Rooms

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
