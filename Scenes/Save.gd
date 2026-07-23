extends Node

## a signal to tell scripts to update save
signal updateSaveVariables
var awaitVariableUpdateTime = 1 # Time for scripts to update variables

## fires when the save file has been loaded
signal FinishedLoading
var finishedLoading: bool = false

enum LoadingCircumstance {
	ROOMCHANGE,
	DEATH,
	SAVE
}
var loadingCircumstance: LoadingCircumstance = LoadingCircumstance.SAVE


# story variables
@warning_ignore("unused_private_class_variable")
var _storyChapter: int = 0
@warning_ignore("unused_private_class_variable")
var _storySection: float = 0.0

var currentRoom: Globals.Rooms = Globals.Rooms.TheZone
var playerPosition: Vector2 = Vector2(2939, 858)
var playerHealth: int = 100

# player powerup obtains
var obtainedBoost: bool = false
var obtainedHiJump: bool = false
var obtainedFireSuit: bool = false
var obtainedSpinSlash: bool = false
var obtainedZip: bool = false
var obtainedCrash: bool = false
var obtainedSmash: bool = false
var obtainedMagRail: bool = false
var obtainedBoard: bool = false
var metGenius: bool = false

var autosaveTime: int = 5
@export var playtime: float = 1.0

## Variables that don't need to be written to save.
## It's a hashmap since godot doesn't have hash sets.
var variablesToIgnore = {
	"awaitVariableUpdateTime"=true,
	"finishedLoading"=true,
	"loadingCircumstance"=true,
	"variablesToIgnore"=true, # I'm so meta, even this acronym
}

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
		if propName in variablesToIgnore:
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
const backupPath = "user://Saves/backupSave.json"
## Saves the game.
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

func makeSaveBackup():
	var error = DirAccess.copy_absolute(path, backupPath)
	if error == OK:
		print("Backup made successfully")
	else:
		print("Failed to make backup! Error code: ", error)

func _process(delta: float):
	playtime += delta
# on close
func _notification(what: int) -> void:
	# for some reason this doesn't run fast enough on the web
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("Quit request received. Saving...")
		save()
		await get_tree().create_timer(awaitVariableUpdateTime).timeout
		get_tree().quit()
