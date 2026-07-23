extends Hitbox

@onready var fireParent: Fire = get_parent()
# fire hitbox pushes
func _process(_delta: float) -> void:
	if not continuousHit:
		return
	for area in get_overlapping_areas():
		if area is Hurtbox:
			var areaOwner = area.owner
			if areaOwner is Player and Save.obtainedFireSuit:
				continue
			area.receive_hit(damage)
			Globals.sfx.playSoundEffect(hitSoundEffect)
			if area.owner is Minifigure:
				area.owner.velocity = fireParent.pushVector * fireParent.pushStrength

func _on_area_entered(area: Area2D) -> void:
	return
