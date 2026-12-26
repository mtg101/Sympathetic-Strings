extends RefCounted
# gdlint: disable=max-line-length
## Ships to start from in the yard (Russell, 24 Dec): each fills the fields in one click, the player's to change
## from there (golden rule 4: they're the player's words once in the fields, kept as written). Quicker testing,
## and a quick start. The first is the concept's example ship, the yard's default. The other five are the odd
## shapes no block kit could make (llm-tuning.md, the odd-shapes test), their colours spread over what a
## spaceship might wear (Russell, 24 Dec: too many came out white or grey): copper and green, black and green,
## blue and gold, red and cream, gunmetal and orange, purple and yellow.

const SHIPS := [
	{
		"name": "The Patient Whaler",
		"description": "An old whaling ship, refitted for the stars: patched copper and green glass. It grumbles about everything, but it would never leave you behind.",
		"personality": "Gloomy, fond of you, hums when nervous",
		"wormhole_effect": "Tears space like wet paper",
		"hum": "Low, with a groan in it",
		"travel": "Ploughs along under a drift of grey smoke",
		"crew": "Three old whalers who never learned to whisper",
		"keynote": ["Whale-song pipes that can sing a lost part back", "they only know sad songs"],  # (Russell: tied to the music)
	},
	{
		"name": "The Hive",
		"description": "The Hive: a vast black cube, every face covered in pipes, grilles and machinery, glowing green from deep inside.",
		"personality": "Many voices as one, unsettlingly polite",
		"wormhole_effect": "Folds space into a box and steps through it",
		"hum": "A choir of machines holding one chord",
		"travel": "Slides along without a sound, a green glow all round it",
		"crew": "Three caretakers who finish each other's sentences",
		"keynote": ["Any part of it can be rebuilt from the rest", "each time, it forgets a little of who it was"],
	},
	{
		"name": "Pearl",
		"description": "Pearl: a perfect sphere of deep blue enamel, banded in gold, with a ring of small round windows round its middle and no engines you can see.",
		"personality": "Serene and curious, answers in questions",
		"wormhole_effect": "Opens like the iris of an eye, full of light",
		"hum": "A pure high note, like a finger round a wet glass",
		"travel": "Glides inside a bubble of blue light",
		"crew": "A stargazer, a gardener and a child who stowed away",
		"keynote": ["Sees out of every window at once", "it can never look away"],
	},
	{
		"name": "The Long Quiet",
		"description": "The Long Quiet: a thin needle of a ship in red and cream, ten times longer than it is wide, with one blue engine at the back.",
		"personality": "Shy and exact, says little",
		"wormhole_effect": "Pierces space like a needle through cloth",
		"hum": "A thin whistle, almost too high to hear",
		"travel": "Draws one thin red line across the dark",
		"crew": "A pilot, a mapmaker and a cook, all at home in silence",
		"keynote": ["Nothing is faster in a straight line", "it turns like a barge"],
	},
	{
		"name": "Halo Wanderer",
		"description": "Halo Wanderer: a great ring like a wheel, gunmetal grey with hazard-orange stripes, four spokes meeting at a hub in the middle where the engines sit.",
		"personality": "Cheerful and restless, loves company",
		"wormhole_effect": "Spins up a hoop of light and rolls through",
		"hum": "Rises and falls, like a spinning top",
		"travel": "Rolls along throwing off orange sparks",
		"crew": "Travelling players picked up along the way, always rehearsing",
		"keynote": ["Its turning ring has room for anyone in need", "it can never stop turning"],
	},
	{
		"name": "Old Mother",
		"description": "Old Mother: a ship grown in the shape of a whale, dusky purple and barnacled, with fins and a long glowing yellow mouth.",
		"personality": "Ancient and kind, a little forgetful",
		"wormhole_effect": "Swallows the dark and sings it open",
		"hum": "Deep, slow whale-song",
		"travel": "Swims, leaving bubbles of gold light in her wake",
		"crew": "Three sisters who grew up inside her and know her moods",
		"keynote": ["Knows the old songs of every star", "she sings when she should be quiet"],
	},
]
