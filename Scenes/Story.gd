## An autoload to help with the story.
extends Node

## Connect to this signal to be notified when chapter or section change.
signal StoryNotification

## Chapter is a major section of the story (like switching zones).
## If you edit this variable, make sure to emit StoryNotification (or use advanceStory()).
var chapter: int = 0:
	set(value):
		_chapter = value
		Save._storyChapter = value
		# StoryNotification.emit()
		# Save.save()
	get:
		return _chapter
var _chapter: int
## Section is a minor section of the story, like a dialog scene or collecting a powerup.
## If you edit this variable, make sure to emit StoryNotification (or use advanceStory()).
var section: float = 0.0:
	set(value):
		_section = value
		Save._storySection = value
		# StoryNotification.emit()
		# Save.save()
	get:
		return _section
var _section: float

func isStoryAt(chapterToCheck: int, sectionToCheck: float):
	return chapter == chapterToCheck and section == sectionToCheck

func _ready() -> void:
	if not Save.finishedLoading:
		await Save.FinishedLoading
	chapter = Save._storyChapter
	section = Save._storySection

func advanceStory():
	section += 1.0
	if section >= sectionsPerChapter[chapter]:
		section = 0.0
		chapter += 1
	StoryNotification.emit()


const sectionsPerChapter = [
	5,
	5
]
