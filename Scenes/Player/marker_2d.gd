@tool
extends Marker2D
# thanks gemini!

var path: PackedVector2Array = []
@onready var parentMarker: Marker2D = get_parent()

func _process(_delta: float):
	if not Engine.is_editor_hint():
		return
	# Store the global position of the point on the current frame
	path.append(parentMarker.global_position)
	
	# Limit path length to keep a visible "sweep trail"
	if path.size() > 300:
		path.remove_at(0)
	
	# Force a redraw to render the trace
	if Engine.is_editor_hint():
		queue_redraw()

func _draw():
	# Draw the trace as a line connecting the points
	if path.size() > 1:
		draw_polyline(path, Color.RED, 2.0)
