class_name Global extends Node

enum Collectibles {
	BOOST,
	MAGRAIL,
	GRAPPLER,
	BOARD,
	HIJUMP,
	FIRESUIT,
	SPINSLASH,
	SLIDE,
	ZIP,
	GUN,
	CRASH,
	SMASH,
	SPARK
}

var CollectibleNames : Array[String] = [
	"Boost",
	"Mag Rail",
	"Grappler",
	"Board",
	"Hi Jump",
	"Fire Suit",
	"Spin Slash",
	"Slide",
	"Zip",
	"Gun",
	"Crash",
	"Smash",
	"Spark"
]

var CollectibleNameOnAquisition : Array[String] = [
	"Boost - hold Z to charge, release Z for a speed boost",
	"Mag Rail - Tell the developers to add this!",
	"Grappler - This item should be unobtainable. Please contact the developers!",
	"Board - Tell the developers to add this!",
	"Hi Jump - hold Z for even longer to jump high",
	"Fire Suit - Makes you immune to fire",
	"Spin Slash - Jump with your sword equipped and press Z to perform a spin attack",
	"Slide - Tell the developers to add this!",
	"Zip - You shouldn't be able to obtain this one yet - contact the devs!",
	"Gun - This item should be unobtainable. Please contact the developers!",
	"Crash - Tell the developers to add this!",
	"Smash - Tell the developers to add this!",
	"Spark - This item should be unobtainable. Please contact the developers!"
]
const powerupBase = "res://Assets/Images/powerups/"
const _zip := preload("res://Assets/Images/powerups/zip.svg")
func _getTexture(_name: String) -> Texture2D:
	if not FileAccess.file_exists(powerupBase + _name + ".import"):
		return _zip
	else:
		return load(powerupBase + _name)

@onready var CollectibleTextures : Array[Texture2D] = [
	_getTexture("speedBooster.svg"),
	_zip,
	_zip,
	_zip,
	_getTexture("hiJump.svg"),
	_getTexture("fireSuit.svg"),
	_getTexture("spinSlash.svg"),
	_zip,
	_zip,
	_getTexture("gun.svg"),
	_getTexture("crash.svg"),
	_getTexture("smash.svg"),
	_getTexture("spark.svg")
]


# rooms
enum Rooms {
	ErrorRoom,
	TheZone,
	TheMain,
	LongHallwayCutscene,
	Red,
}
## give this array the enum index of the room, and it'll give you the path back.
## This must be updated every time a new room is added.
var roomPaths: Array[String] = [
	"res://Scenes/Rooms/Error Room/ErrorRoom.tscn",
	"res://Scenes/Rooms/The Zone/The Zone.tscn",
	"res://Scenes/Rooms/The Main/The Main.tscn",
	"res://Scenes/CutsceneRooms/LongHallway/LongHallway.tscn",
	"res://Scenes/Rooms/Red/Red.tscn",
]
var _roomMusicCategory: Array[String] = [
	"The Zone",
	"The Zone",
	"The Main",
	"Unfamiliar Zone",
	"Red"
]

func getRoomMusicCategory(room: Rooms) -> String:
	if not Save.metGenius and room == Rooms.TheZone:
		return "Unfamiliar Zone"
	elif not Save.metGenius and room == Rooms.TheMain:
		return "Unfamiliar Main"
	else:
		return _roomMusicCategory[room]

# now for actual variables
# shortcuts
## a shortcut to the player.
var player: Player
## a shortcut to Akzi.
var akzi: Akzi
## a shortcut to the dialog canvaslayer.
var dialog: DialogLayer
## a shortcut to the scene switch animation
var sceneSwitch: SceneSwitch
## a shortcut to SFX
var sfx: SFX

## Makes all minifigures unable (or able) to move.
func setAllMinifigureMovement(canMove: bool = true):
	for minifigure in get_tree().current_scene.find_children("*", "Minifigure", true):
		minifigure.canMove = canMove

func _ready():
	pass
	'''
	await get_tree().create_timer(1.0).timeout
	setAllMinifigureMovement(false)
	await dialog.dialog(dialog.miniMan, "Hey there! The name's mini man.")
	setAllMinifigureMovement(true)
	'''

func _process(_delta: float):
	if Input.is_action_just_pressed("OpenSave"):
		OS.shell_show_in_file_manager(ProjectSettings.globalize_path("user://Saves"))
