extends Control

@export var shapeArray: PackedVector2Array
@export var colorArray: PackedColorArray

func _draw():
	print(size)
	#var current_size = size
	var positionChange = Vector2.ZERO #Vector2(1920 - current_size.x, 1080 - current_size.y)
	var transform := Transform2D(0.0, Vector2.ONE, 0.0, positionChange)
	draw_polygon(shapeArray * transform, colorArray)

func _ready():
	resized.connect(queue_redraw)
