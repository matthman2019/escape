class_name StoryArea extends Area2D

@onready var collisionShape := $CollisionShape2D

@export var chapter: int = 0
@export var section: float = 0.0

# connect and see if we need to be enabled
func _ready() -> void:
	Story.StoryNotification.connect(checkStoryNotification)
	area_entered.connect(onTrigger)
	checkStoryNotification()

## Activates this story area.
func _activate():
	collisionShape.set_deferred("disabled", false)

## Deactivates this story area.
func _deactivate():
	collisionShape.set_deferred("disabled", true)

func checkStoryNotification():
	await get_tree().process_frame # save loads on first frame, Story on second
	await get_tree().process_frame
	if Story.chapter == chapter and Story.section == section:
		_activate()
	else:
		_deactivate()

## Fired when the chapter and section match and area is entered.
## Override this function as needed.
func onTrigger():
	Story.advanceStory()
	print("Default story area triggered! Make sure to override this function.")
	pass


func _on_body_entered(body: Node2D) -> void:
	# see if this body has a Player parent somewhere
	var minifigureParent = body
	while minifigureParent != get_tree().root and minifigureParent is not Player:
		print(minifigureParent)
		minifigureParent = minifigureParent.get_parent()
	if minifigureParent is not Player:
		return
	
	if Story.chapter == chapter and Story.section == section:
		onTrigger() # trigger our story action when body is entered by a player!
