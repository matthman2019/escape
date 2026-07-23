extends ExitPoint

func _on_body_entered(body: Node2D) -> void:
	if Story.isStoryAt(0, 1):
		roomExitingTo = Globals.Rooms.LongHallwayCutscene
	else:
		roomExitingTo = Globals.Rooms.TheMain
	super(body)
