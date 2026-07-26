class_name UILayer extends CanvasLayer


@onready var boostReloadBar : ReloadBar = $Control/BoostReloadBar
@onready var healthBar : ProgressBar = $Control/StatusPanel/HBoxContainer/MarginContainer2/VBoxContainer/HBoxContainer/HealthBar

## Calls showReload on boostReloadBar
func showBoostReload(time: float):
	boostReloadBar.showReload(time)

## Sets the health bar
func setHealthBar(value: float):
	healthBar.value = value

func _ready():
	visible = true
