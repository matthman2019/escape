class_name SceneSwitch extends CanvasLayer

@onready var label : Label = $Container/Label
@onready var container : Control = $Container

const LEFTPOS : int = -2200
const RIGHTPOS : int = 0
const LEFTVECTOR := Vector2(LEFTPOS, 0)
const RIGHTVECTOR := Vector2.ZERO
# RIGHTVECTOR is just Vector.ZERO

## This hides the main scene.
func slideRight():
	container.position.x = LEFTPOS
	visible = true
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(container, "position", RIGHTVECTOR, 1)
	await tween.finished

## This reveals the main scene.
func slideLeft():
	container.position.x = RIGHTPOS
	var tween := create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(container, "position", LEFTVECTOR, 1)
	tween.tween_callback(func():
		visible = false
	)
	await tween.finished

func setText(text: String):
	label.text = text

func _ready():
	label.text = "Have a blast!\n:D"
	visible = false
	container.anchor_right = 1
	
	Globals.sceneSwitch = self
	if (Save.loadingCircumstance == Save.LoadingCircumstance.ROOMCHANGE 
	or Save.loadingCircumstance == Save.LoadingCircumstance.DEATH):
		visible = true
		container.position.x = RIGHTPOS
		await get_tree().create_timer(.5).timeout
		slideLeft()
	else:
		container.position.x = LEFTPOS
	
	if self == get_tree().current_scene:
		await slideRight()
		await get_tree().create_timer(2.0).timeout
		await slideLeft()
	
