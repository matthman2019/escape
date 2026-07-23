extends Button


func _on_pressed() -> void:
	var currentRoom = Save.currentRoom
	get_tree().change_scene_to_file(Globals.roomPaths[currentRoom])

func _input(event: InputEvent):
	if InputMap.event_is_action(event, "start (main menu)"):
		_on_pressed()
