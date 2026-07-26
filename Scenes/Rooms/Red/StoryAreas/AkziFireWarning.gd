extends StoryArea

func onTrigger():
	Music.change_song_with_fade("Akzi")
	var d = Globals.dialog
	var akzi = d.akzi
	Globals.setAllMinifigureMovement(false)
	await Globals.akzi.flickerIn(true)
	await d.dialog(akzi, "That fire looks painful!")
	await d.dialog(akzi, "There's a powerup in The Main to help you get through it... you should try and find it!")
	if Save.obtainedFireSuit:
		await d.dialog(akzi, "oh... you already have it. ⏸Well, good for you!")
	Music.change_song_with_fade("Red")
	await Globals.akzi.flickerOut()
	Globals.setAllMinifigureMovement(true)
	Story.advanceStory()
