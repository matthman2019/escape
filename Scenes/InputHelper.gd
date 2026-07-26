## "Do One Thing and Do It Well"
## I need to mess with inputs, since a wii remote's dpad is different than an xbox's for instance.
## I needed to put the code somewhere and only run it once. I made a new script for just that.
extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var joyName := Input.get_joy_name(0)
	print(joyName)
	if joyName == "Nintendo Wii Remote":
		remapControllerInputs()

var wiiRemoteDpadBindings := {
	"down": JOY_BUTTON_DPAD_LEFT,
	"left": JOY_BUTTON_DPAD_UP,
	"right": JOY_BUTTON_DPAD_DOWN,
	"up": JOY_BUTTON_DPAD_RIGHT
}

func remapControllerInputs():
	for axis in wiiRemoteDpadBindings:
		for event in InputMap.action_get_events(axis):
			if event is InputEventJoypadButton:
				InputMap.action_erase_event(axis, event)
		var newDownEvent = InputEventJoypadButton.new()
		newDownEvent.button_index = wiiRemoteDpadBindings[axis]
		InputMap.action_add_event(axis, newDownEvent)
