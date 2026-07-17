# I'm basing this off a tutorial: https://www.youtube.com/watch?v=cX-vzfmzjnE
class_name Hitbox
extends Area2D

signal attackDone

var damage: int
var hitboxLifetime: float
var playerAttack: bool
## Whether this hitbox hits enemies once or continuously
var continuousHit: bool 
var hitAreas: Array[Hurtbox] = []

## Call to initialize this hitbox (before adding it as a child)
func setup(_damage: int, _hitboxLifetime: float, _playerAttack: bool, _continuousHit: bool = false):
	damage = _damage
	hitboxLifetime = _hitboxLifetime
	playerAttack = _playerAttack
	continuousHit = _continuousHit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	monitorable = false
	area_entered.connect(_on_area_entered)
	
	# lifetime
	if hitboxLifetime:
		var timer = Timer.new()
		add_child(timer)
		timer.timeout.connect(_on_finish)
		timer.call_deferred("start", hitboxLifetime)
	
	'''if shapeList:
		for shape in shapeList:
			var newShape = CollisionShape2D.new()
			newShape.shape = shape
			add_child(newShape)'''
	
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	if playerAttack:
		set_collision_mask_value(7, true)
	else:
		set_collision_mask_value(6, true)
	# SEVENTY SIX!!!

func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		if area in hitAreas and not continuousHit: 
			return # don't hit areas twice if we're not continuous
		area.receive_hit(damage) # deal damage
		Globals.sfx.playSoundEffect(hitSoundEffect)
		if not continuousHit:
			hitAreas.append(area)

func _on_finish():
	attackDone.emit()
	queue_free()

@onready var hitSoundEffect: AudioStream = preload("res://Assets/Audio/sfx/Sword/ribhavagrawal-hit-by-a-wood-230542.mp3")
func _process(_delta: float) -> void:
	if not continuousHit:
		return
	for area in get_overlapping_areas():
		if area is Hurtbox:
			area.receive_hit(damage)
			Globals.sfx.playSoundEffect(hitSoundEffect)
