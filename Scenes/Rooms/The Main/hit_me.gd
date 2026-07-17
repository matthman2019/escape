extends Polygon2D

@export var health: float = 100:
	set(value):
		health = clampf(value, 0.0, maxHealth)
@export var maxHealth: float = 100
@export var regenRate: int = 10
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$ProgressBar.max_value = maxHealth
	set_process(true)

func take_damage(damage: int):
	health -= damage

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	health += delta * regenRate
	$ProgressBar.value = health
