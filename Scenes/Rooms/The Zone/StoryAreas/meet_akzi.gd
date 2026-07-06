extends StoryArea

func onTrigger():
	Music.change_song_with_fade("Akzi")
	var d = Globals.dialog
	var akzi = d.akzi
	var miniMan = d.miniMan
	Globals.setAllMinifigureMovement(false)
	await Globals.akzi.flickerIn(false)
	await d.dialog(akzi, "Hello there! Hiya! How are you doing? What's up? \n\n(Press Z to advance dialog)")
	await d.dialog(miniMan, "Hello")
	await d.dialogNoWaitForKey(akzi, 'My name is Akzi! I\'m an AI created specifically for the purpose of being a "dungeon master" or "Navi" of sorts for this station! It\'s nice to meet you! See you later! Bye Bye! Have a nice day! Sayounara! Adios! Ciao! Cya!')
	await Globals.akzi.flickerOut()
	Music.change_song_with_fade("Unfamiliar Zone")
	await get_tree().create_timer(3.0).timeout
	await d.dialog(miniMan, "...")
	await d.dialog(miniMan, "Okay.")
	Globals.setAllMinifigureMovement(true)
	Story.advanceStory()
