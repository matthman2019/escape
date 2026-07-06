extends StoryArea

func onTrigger():
	Music.change_song_with_fade("Akzi")
	var d = Globals.dialog
	var akzi = d.akzi
	var miniMan = d.miniMan
	Globals.setAllMinifigureMovement(false)
	await Globals.akzi.flickerIn(false)
	await d.dialog(akzi, "Welcome to THE MAIN!")
	await d.dialog(akzi, "This is a crossroads of all the major areas in this station.")
	await d.dialog(akzi, "Eventually, you'll want to go in the hole above me.")
	await d.dialog(akzi, "However, I highly recommend exploring THE MAIN for a little while, because who knows! Maybe you could find a powerup or something ;)")
	Music.change_song_with_fade("Unfamiliar Main")
	await Globals.akzi.flickerOut()
	Globals.setAllMinifigureMovement(true)
	Story.advanceStory()
