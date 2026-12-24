extends RefCounted
## The fake words model's answers to the game's own questions (fake_words.gd asks here after a test's
## scripted replies and answers): plain readings in code, the same words always the same answer,
## enough to play and test the flow with. Not meant to be good at reading; the real model is.
## The picture's background: the first of code's colours whose word isn't in the player's words.

const PicturePrompt = preload("res://scripts/ship/picture_prompt.gd")


## The answer to a question by its title, or null if there's no reading for it here.
static func answer(title: String, messages: Array) -> Variant:
	var said := str(messages[-1].get("content", "")) if not messages.is_empty() else ""
	match title:
		PicturePrompt.TITLE:
			return background(said)
	return null


## A background colour the words don't mention (the last word of each: "bright green" is "green").
static func background(words: String) -> Dictionary:
	var lower := words.to_lower()
	for colour: String in PicturePrompt.BACKGROUNDS:
		if not lower.contains(colour.get_slice(" ", colour.get_slice_count(" ") - 1)):
			return {"background": colour}
	return {"background": PicturePrompt.DEFAULT_BACKGROUND}
