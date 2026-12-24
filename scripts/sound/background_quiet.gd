extends RefCounted
## Quiet in the background (the options' tick box, on to start with): every sound muted while the
## game's window is behind another, back as soon as it's in front again. Game hears the window's
## focus and keeps Settings.behind up to date. Brought from KTBT (sound/background_quiet.gd), with
## its lessons: Windows doesn't always say when the window comes forward, so a click or a key in it
## proves it's in front; and a window launched behind (tools/launch_quietly.py) starts quiet, its
## first focus-out being the window coming forward, not going.


## Whether an input event proves the window's in front: a click or a key pressed in it (moving the
## mouse over a window behind another doesn't).
static func proves_in_front(event: InputEvent) -> bool:
	return (event is InputEventMouseButton or event is InputEventKey) and event.is_pressed()


## Whether a focus-out means the window's coming forward: the first after a quiet launch, while still
## thought behind (Windows gives the window focus for a moment as it opens, before anything's
## listening; the click that brings it forward then sends a focus-out, late).
static func coming_forward(launched_behind: bool, in_front: bool) -> bool:
	return launched_behind and not in_front
