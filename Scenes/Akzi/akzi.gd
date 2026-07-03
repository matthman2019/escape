@tool
class_name Akzi extends Minifigure

@export var bodyColor := Color.SKY_BLUE

func _ready():
	super._ready()
	Globals.akzi = self
	visible = false
	
	if self == get_tree().current_scene:
		var tree = get_tree()
		while true:
			await flickerIn(false)
			await tree.create_timer(flickerDuration + 1).timeout
			await flickerOut()
			await tree.create_timer(flickerDuration + 1).timeout

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	# var drawAura : bool = auraColor != Color.BLACK and not Engine.is_editor_hint()
	# recursively draw limbs
	var draw_lines_to_children = func(
		parentBone: Bone2D, 
		startingPos: Vector2, 
		startingRotation: float, 
		self_ref: Callable
		):
		for child in parentBone.get_children():
			if not child is Bone2D:
				continue
			assert(child is Bone2D)
			var nextRotation = parentBone.rotation + startingRotation
			var nextPos = startingPos + child.position.rotated(nextRotation)
			

			draw_line(startingPos, nextPos, bodyColor, 10, true)
			draw_circle(nextPos, 5, bodyColor)
			self_ref.call(child, nextPos, nextRotation, self_ref)
		# head
		if parentBone.name == "Neck":
			draw_circle(startingPos, 20, bodyColor, true, -1.0, true)
		# fists
		elif (parentBone.name == "LForearm" or parentBone.name == "RForearm") and fists:
			draw_circle(startingPos, 9, bodyColor, true, -1.0, true)
	var hip = $Skeleton2D/Hip
	draw_lines_to_children.call(hip, hip.position, 0, draw_lines_to_children)

const hiddenVector := Vector2(0, 0)
const showingVectorRight := Vector2(1, 1)
const showingVectorLeft := Vector2(-1, 1)
const flickerDuration := 1.0
## This is essentially Akzi's appearance animation, facing right by default
func flickerIn(facingRight: bool = true):
	scale = hiddenVector
	var targetVector = showingVectorRight if facingRight else showingVectorLeft
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(self, "scale", targetVector, flickerDuration)
	visible = true
	await tween.finished
## Akzi's disappearance animation, basically
func flickerOut():
	visible = true
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(self, "scale", hiddenVector, flickerDuration)
	await tween.finished
	visible = false
