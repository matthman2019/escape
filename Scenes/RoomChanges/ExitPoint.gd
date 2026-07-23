## This node is an area that Mini Man can enter to switch rooms.
## Technically it's an area, but I wanted the name to match EntryPoint.
class_name ExitPoint extends Area2D

@export var roomExitingTo: Globals.Rooms

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	# see if this body has a Player parent somewhere
	var minifigureParent = body
	while minifigureParent != get_tree().root and minifigureParent is not Player:
		print(minifigureParent)
		minifigureParent = minifigureParent.get_parent()
	if minifigureParent is not Player:
		return
	
	print("Engaging room switch!")
	
	# if we're a player, we're changing scenes! Exciting!
	RoomTransfer.ChangingRoomsAlert.emit(roomExitingTo)
