# based on this tutorial: https://www.youtube.com/watch?v=cX-vzfmzjnE
## Area2D that can be hurt, hence the name
class_name Hurtbox
extends Area2D

#@onready var minifigureOwner: Minifigure = owner if owner is Minifigure else null

func _ready():
	monitoring = false
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	if owner is Player:
		set_collision_layer_value(6, true)
	else:
		set_collision_layer_value(7, true)

func receive_hit(damage: int):
	var parent = get_parent()
	
	if parent.has_method("take_damage"):
		parent.take_damage(damage)
	elif parent is Minifigure:
		parent.health -= damage
	else:
		print("Owner has no health stat!")
		print(owner)
