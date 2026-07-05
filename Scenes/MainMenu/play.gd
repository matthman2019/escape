extends Button


func _on_pressed() -> void:
	var currentRoom = Save.currentRoom
	get_tree().change_scene_to_file(Globals.roomPaths[currentRoom])
