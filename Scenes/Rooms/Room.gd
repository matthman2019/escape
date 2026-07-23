class_name Room extends Node2D

# yeah we're mostly a dataclass
@export var roomName : Globals.Rooms

const BACKGROUNDGRAY := Color8(77,77,77)
# and when updatingVariables for saving, write our current room
func _ready():
	Save.updateSaveVariables.connect(onSaveUpdate)
	Music.change_song_with_fade(Globals.getRoomMusicCategory(roomName))
	if roomName == Globals.Rooms.Red:
		RenderingServer.set_default_clear_color(Color.DARK_RED)
	else:
		RenderingServer.set_default_clear_color(BACKGROUNDGRAY)

func onSaveUpdate():
	Save.currentRoom = roomName
