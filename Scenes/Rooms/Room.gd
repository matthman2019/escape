class_name Room extends Node2D

# yeah we're mostly a dataclass
@export var roomName : Globals.Rooms

# and when updatingVariables for saving, write our current room
func _ready():
	Save.updateSaveVariables.connect(onSaveUpdate)

func onSaveUpdate():
	Save.currentRoom = roomName
