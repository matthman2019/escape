extends Room


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	roomName = Globals.Rooms.ErrorRoom
	$Player.position = Vector2(2939, 758)
	Save.updateSaveVariables.connect(onSaveUpdate)
	Save.makeSaveBackup()

func onSaveUpdate():
	Save.currentRoom = Globals.Rooms.TheZone
