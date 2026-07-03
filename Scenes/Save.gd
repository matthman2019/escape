extends Node

## a signal to tell scripts to update save
signal updateSaveVariables
var awaitVariableUpdateTime = 1 # Time for scripts to update variables

## fires when the save file has been loaded
signal FinishedLoading
var finishedLoading: bool = false

# story variables
@warning_ignore("unused_private_class_variable")
var _storyChapter: int = 0
@warning_ignore("unused_private_class_variable")
var _storySection: float = 0.0

var currentRoom
var playerPosition: Vector2 = Vector2(2939, 858)

# player powerup obtains
var obtainedBoost: bool = false
var obtainedHiJump: bool = false

var autosaveTime: int = 45
@export var playtime: float = 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	loadSave()
	# set up timer autosave
	var timer = Timer.new()
	timer.wait_time = autosaveTime
	timer.autostart = true
	add_child(timer)
	timer.timeout.connect(save)
	# loadSave()

func getSaveDictionary() -> Dictionary:
	var returnDict : Dictionary = {}
	for prop in get_property_list():
		var propName = prop["name"]
		if propName == "autosaveTime" or propName == "awaitVariableUpdateTime":
			continue
		if prop["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var value = get(propName)
			returnDict[propName] = var_to_str(value)
	return returnDict

func loadSaveDictionary(dict: Dictionary):
	for key in dict:
		var value = dict[key]
		if value == null:
			set(key, value)
		else:
			set(key, str_to_var(dict[key]))

const dirPath = "user://Saves"
const path = "user://Saves/save.json"
func save() -> void:
	updateSaveVariables.emit()
	
	if not DirAccess.dir_exists_absolute(dirPath):
		DirAccess.make_dir_recursive_absolute(dirPath)
	
	var saveDict = getSaveDictionary()
	var json_string = JSON.stringify(saveDict, "	")
	
	# 3. Open the file for writing
	var file = FileAccess.open(path, FileAccess.WRITE)
	
	# 4. Check for errors opening the file
	if file == null:
		print("Error opening file: ", FileAccess.get_open_error())
		return
		
	# 5. Save the string and close the file
	file.store_string(json_string)
	print("Data successfully saved to JSON!")
	# Note: In Godot 4, files close automatically when the variable goes out of scope.
	
	# thanks gemini!

func loadSave():
	if not FileAccess.file_exists(path):
		print("Error: save file not found!")
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		print("Error opening save file. Code: ", FileAccess.get_open_error())
	
	var content = file.get_as_text()
	var json_data = JSON.parse_string(content)
	loadSaveDictionary(json_data)
	
	# let the world know we've loaded
	FinishedLoading.emit()
	finishedLoading = true
	
func _process(delta: float):
	playtime += delta
# on close
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("Quit request received. Saving...")
		save()
		await get_tree().create_timer(awaitVariableUpdateTime).timeout
		get_tree().quit()
