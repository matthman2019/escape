extends Room


@onready var cutscenePlayer: CutscenePlayer = $CutscenePlayer
@onready var UI := $UI
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	UI.visible = false
	
	cutscenePlayer.isRunning = false
	if RoomTransfer.roomComingFrom == Globals.Rooms.TheZone:
		cutscenePlayer.inputVector = Vector2(1, 0)
	else:
		cutscenePlayer.inputVector = Vector2(-1, 0)
	
	# start story events, since this is a cutscene
	if Story.isStoryAt(0, 1):
		await minimanIntroduction()

# Makes the hallway infinite
func _process(_delta: float) -> void:
	if cutscenePlayer.position.x > 2900:
		cutscenePlayer.position += Vector2(-64, 0)
	if cutscenePlayer.position.x < 2800:
		cutscenePlayer.position += Vector2(64, 0)

func timer(time: float):
	await get_tree().create_timer(time).timeout

func minimanIntroduction():
	cutscenePlayer.inputVector = Vector2(1, 0)
	var d = Globals.dialog
	var miniMan = d.miniMan
	await timer(7)
	await d.dialog(miniMan, "... I guess I should introduce myself.")
	await timer(4)
	await d.dialog(miniMan, "... Ok fine, I will.")
	await d.dialog(miniMan, "I'm Mini. ⏸Mini man.")
	await timer(2)
	await d.dialog(miniMan, "Yeah, I'm not really sure why I'm here.")
	await d.dialog(miniMan, "I was coming here to tour a friend's science project...")
	await d.dialog(miniMan, "You see, I'm buddies with this guy named Genius. (His name is Gene, but he goes by Genius.)")
	await d.dialog(miniMan, "Anyways, he's working on a degree at college, and his course required him to go 'above and beyond' for this particular project...")
	await d.dialog(miniMan, "Well, he's a genius. He made ⏸[i]a freaking space colony[/i].")
	await d.dialog(miniMan, "He needed a moon for this colony. Unfortunately for him, most nearby planets have been legally dibs-ed by companies.")
	await d.dialog(miniMan, "So get this. ⏸[i]He created a warp drive ⏸so he could fly to separate solar systems ⏸in a matter of hours.[/i]")
	await d.dialog(miniMan, "There's a reason I call him 'Genius'.")
	await d.dialog(miniMan, "Point being... He was taking me here to tour his space colony since, well, we're friends. He wanted me to see it, and I wanted to see it too.")
	await d.dialog(miniMan, "Regardless, we got close to that moon, Genius started descending... ⏸and that's all I remember.")
	await d.dialog(miniMan, "I assume that I'm on said moon right now, but I honestly don't know. He was showing me the colony blueprints in the ship, and they looked NOTHING like this.")
	await d.dialog(miniMan, "Ok, I've wrapped up the situation. I'm done.")
	Story.advanceStory()
	await timer(3)
	RoomTransfer.ChangingRoomsAlert.emit(Globals.Rooms.TheMain)
	
	
	
	
	
	
	
