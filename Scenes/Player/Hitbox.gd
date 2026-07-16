# I'm basing this off a tutorial: https://www.youtube.com/watch?v=cX-vzfmzjnE
class_name Hitbox
extends Area2D

signal attackDone

var damage: int
var hitboxLifetime: float
var playerAttack: bool

## Call to initialize this hitbox (before adding it as a child)
func setup(_damage: int, _hitboxLifetime: float, _playerAttack: bool):
	damage = _damage
	hitboxLifetime = _hitboxLifetime
	playerAttack = _playerAttack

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
		area.receive_hit(damage)

func _on_finish():
	attackDone.emit()
	queue_free()
