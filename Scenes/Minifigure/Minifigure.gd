## A base class for any of the humanoid-like figures that are redrawn every frame.
class_name Minifigure extends CharacterBody2D


@export var trigger_redraw : bool = false:
	set(value):
		queue_redraw()
@export var fists : bool = false

## Whether this minifigure can move.
## (Used for globally freezing all minifigures.
## For instance, on the player, all inputs are ignored.)
var canMove: bool = true

var auraColor: Color = Color.BLACK # black means no aura

# Health stuff
signal healthChanged(health: int)
var timeSinceHurt: float = 0.0
@export var maxHealth: float = 100
@export var health: float = 100:
	set(value):
		if value < health:
			timeSinceHurt = 0
		health = clampf(value, 0, maxHealth)
		healthChanged.emit(health)
## Takes damage.
## This function serves as a global name for a thing that can take damage, though.
func take_damage(damage: int):
	health -= damage

func _ready():
	$AnimationPlayer.play("idle")

func _process(_delta: float) -> void:
	queue_redraw()

@export var headTexture: Texture2D = load("res://Assets/Images/heads/Mini Man.svg"):
	set(value):
		headTextureOffset = headTexture.get_size() / 2
		headTexture = value
@onready var headTextureOffset: Vector2 = headTexture.get_size() / 2
@onready var skeleton = $Skeleton2D
func _draw() -> void:
	var drawAura : bool = auraColor != Color.BLACK and not Engine.is_editor_hint()
	var hip = $Skeleton2D/Hip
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
			
			if drawAura:
				draw_line(startingPos, nextPos, auraColor, 20, true)
				draw_circle(nextPos, 10, auraColor)

			draw_line(startingPos, nextPos, Color.BLACK, 10, true)
			draw_circle(nextPos, 5, Color.BLACK)
			self_ref.call(child, nextPos, nextRotation, self_ref)
		# head
		if parentBone.name == "Neck":
			if drawAura:
				draw_circle(startingPos, 25, auraColor)
			#draw_circle(startingPos, 20, Color.BLACK, true, -1.0, true)
			#draw_set_transform(startingPos - headTextureOffset, hip.rotation)
			draw_texture(headTexture, startingPos - headTextureOffset)
			#draw_circle(Vector2(0, 0), 1, Color.WHITE)
			#draw_set_transform(Vector2.ZERO)
		# fists
		elif (parentBone.name == "LForearm" or parentBone.name == "RForearm") and fists:
			draw_circle(startingPos, 9, Color.BLACK, true, -1.0, true)
	
	draw_lines_to_children.call(hip, hip.position, 0, draw_lines_to_children)
	
