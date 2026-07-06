extends Control


@onready var miniText := $Mini
@onready var manText := $Man
@onready var preludeText := $Prelude
@onready var playButton := $"../Play"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Music.change_song_with_fade("Main Menu")
	miniText.visible = false
	manText.visible = false
	preludeText.visible = false
	playButton.visible = false
	await tweenMini()
	await tweenMan()
	await tweenPrelude()
	await tweenPlay()


func tweenMini():
	var miniPos: Vector2= miniText.position
	miniText.position += Vector2(-1000, 500)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUART)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(miniText, "position", miniPos, .5)
	miniText.visible = true
	await tween.finished

func tweenMan():
	var manPos: Vector2 = manText.position
	manText.position += Vector2(-100, -700)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUART)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(manText, "position", manPos, .5)
	manText.visible = true
	await tween.finished

func tweenPrelude():
	var preludePos: Vector2 = preludeText.position
	preludeText.position += Vector2(0, 1000)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUART)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(preludeText, "position", preludePos, .5)
	preludeText.visible = true
	await tween.finished

func tweenPlay():
	var buttonPos: Vector2 = playButton.position
	playButton.position += Vector2(0, 500)
	var tween := create_tween()
	tween.tween_property(playButton, "position", buttonPos, 3)
	playButton.visible = true
	await tween.finished
