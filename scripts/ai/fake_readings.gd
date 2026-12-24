extends RefCounted
## The fake words model's answers to the game's own questions (fake_words.gd asks here after a test's
## scripted replies and answers): plain readings in code, the same words always the same answer,
## enough to play and test the flow with. Not meant to be good at reading; the real model is.
## None just now: the yard's one question (the picture's background colour) went with the bright
## backgrounds (24 Dec); the jump's questions will read here.


## The answer to a question by its title, or null if there's no reading for it here.
static func answer(_title: String, _messages: Array) -> Variant:
	return null
