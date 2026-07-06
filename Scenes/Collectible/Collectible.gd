class_name Collectible extends Sprite2D

@export var collectibleType := Global.Collectibles.BOOST

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	texture = Globals.CollectibleTextures[collectibleType]
	hideIfObtained()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_area_2d_body_entered(body: Node2D) -> void:
	var minifigureParent = body
	while minifigureParent != get_tree().root and minifigureParent is not Player:
		print(minifigureParent)
		minifigureParent = minifigureParent.get_parent()
	if minifigureParent is not Player:
		print("Not a minifigure!")
		return

	minifigureParent.obtainCollectible.emit(collectibleType)
	$Area2D/CollisionShape2D.set_deferred("disabled", true)
	while not get_tree().paused: # this works, annoyingly enough
		await get_tree().process_frame
	while get_tree().paused:
		await get_tree().process_frame
	visible = false

## If we've already gotten this powerup (i.e. we loaded the game), hide
func hideIfObtained():
	var hideSelf = func():
		visible = false
		$Area2D/CollisionShape2D.set_deferred("disabled", true)
	
	var c = Globals.Collectibles
	if Save.obtainedBoost and collectibleType == c.BOOST:
		hideSelf.call()
	elif Save.obtainedHiJump and collectibleType == c.HIJUMP:
		hideSelf.call()
	elif Save.obtainedFireSuit and collectibleType == c.FIRESUIT:
		hideSelf.call()
	elif Save.obtainedBoard and collectibleType == c.BOOST:
		hideSelf.call()
	elif Save.obtainedCrash and collectibleType == c.CRASH:
		hideSelf.call()
	elif Save.obtainedMagRail and collectibleType == c.MAGRAIL:
		hideSelf.call()
	elif Save.obtainedSmash and collectibleType == c.SMASH:
		hideSelf.call()
	elif Save.obtainedSpinSlash and collectibleType == c.SPINSLASH:
		hideSelf.call()
	elif Save.obtainedZip and collectibleType == c.ZIP:
		hideSelf.call()
