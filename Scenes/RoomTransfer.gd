extends Node

var roomComingFrom: Globals.Rooms
var roomGoingTo: Globals.Rooms

## Fires as a warning that we're switching rooms
signal ChangingRoomsAlert(targetRoom: Globals.Rooms)

func _ready() -> void:
	ChangingRoomsAlert.connect(roomChange)

func roomChange(targetRoom: Globals.Rooms):
	var currentScene = get_tree().current_scene
	if currentScene is not Room:
		roomComingFrom = Globals.Rooms.ErrorRoom
		print("Current scene isn't a Room! What the heck?!?")
		print("Current Scene: ", currentScene)
		print("Going to the Error Room")
		return
	assert(currentScene is Room)
	roomComingFrom = currentScene.roomName
	roomGoingTo = targetRoom
	Save.loadingCircumstance = Save.LoadingCircumstance.ROOMCHANGE
	Save.currentRoom = targetRoom
	await Globals.sceneSwitch.slideRight()
	await get_tree().physics_frame
	get_tree().change_scene_to_file(Globals.roomPaths[targetRoom])
	Save.save()
	# await Globals.sceneSwitch.slideLeft()
	# slideLeft is done automatically on room change

func roomReloadBecausePlayerDeath():
	var currentScene = get_tree().current_scene
	if currentScene is not Room:
		roomComingFrom = Globals.Rooms.ErrorRoom
		print("Current scene isn't a Room! What the heck?!?")
		print("Current Scene: ", currentScene)
		print("Going to the Error Room")
		return
	assert(currentScene is Room)
	roomComingFrom = currentScene.roomName
	Save.loadingCircumstance = Save.LoadingCircumstance.DEATH
	Save.currentRoom = roomComingFrom
	await Globals.sceneSwitch.slideRight()
	await get_tree().physics_frame
	get_tree().reload_current_scene()
	Save.save()
