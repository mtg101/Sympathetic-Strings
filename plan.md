# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## For Russell to try

Built and waiting for a play; each comes out of here once tried.

The first four are the ship-crafting flow, reviewed in one round (26 Dec). It passes as a whole when you've built a ship without asking what to do next; if you can't, what stopped you is the next round's list, agreed before it starts.

**Words first, then crafting** (built 26 Dec). Passes when, at any stage, the page shows you what's been made and what's left.

- Start a new game: only the words and the ship are on screen, with Craft my ship where Launch was.
- Press Craft my ship: the words fold into a narrower page on the left, and the stages appear.
- Go through a few stages: each one's line on the page ticks and says what was made (the crew's faces on the Crew line).
- Press ‹ Its words, change the Hum line, craft again: you're back on the stage you left.
- Change the description, craft again: the pictures are painted afresh.
- Look at: where the ship sits, whether the page's lines are big enough to read, and how each stage uses the wider strip.

**Every stage before launch** (built 26 Dec). Passes when you can't launch a ship that isn't whole, and never wonder why.

- Craft a ship: each Next stays grey till its stage has its choice, and the stage names along the top tick as they're done.
- At Shape: Next waits for the finished shape, and the stage says about how long is left.
- At Hum, Movement and Wormhole: the first take is already picked; pick another to change it.
- Hover Launch before the end: it lists the stages still to do. It lights up after Crew, once the faces are painted.
- Go back to the words, change the Hum line, craft again: the Hum line on the page goes back to being made, and Launch waits for it.
- Change the description: the pictures are painted afresh and every stage after is gone through again.
- Look at: whether the Shape wait is bearable, and whether the time left is about right.

**Larger previews, and the engines' sliders** (built 26 Dec). Passes when you can tell five takes apart, and can face your ship and place its engines without guessing.

- At Wormhole: the picked take plays large where the ship is; point at another tile to see that one large instead.
- At Movement: the picked way of travelling shows on your own ship, setting off and arriving in time with the tiles; point at another tile to see it.
- At Engines: the view swings behind the ship and a brass arrow marked Nose shows which way it flies; drag Faces till the ship's nose points along it.
- Drag the three Engines sliders: Left/Right, Down/Up, and Nose/Tail (new: the glow anywhere along its length).
- Look at: the wormhole's size and whether it hides too much, whether the effect reads on your ship, and whether turning stutters as you drag.

**Nothing made after launch** (built 26 Dec). Passes when a launched ship has everything it left the yard with, and the game never stops to make more.

- Launch a finished ship: its shape, hum, wormhole take, crew and faces are all there from the first moment.

**The crew help with a trouble** (built 26 Dec). Passes when you've put one place right on a crew member's idea, and another on your own with their word on it.

- Fly to a place the trouble sends you and press Deal with it (T): the screen opens as before, with "Your crew are thinking it over…" above the box.
- A second or two on (longer if the storyteller has to load), three cards appear, each a face, a name and an idea; hover one for the whole idea.
- Press a card: it's tried as theirs ("…'s idea" over your bubble), and its card goes.
- Type a try of your own: after it's told, one of the crew says a line under it.
- Look at: whether the ideas make you stop thinking of your own, whether the three read alike, and whether the shorter talk (while cards show) is too cramped.

**Found systems are better** (built 26 Dec). Passes when you've rung a wormhole open, named what you found there, and say the finding was worth the fixing.

- Put a system right, then jump through its Resonance wormhole: the new system is called Uncharted 1, and a line says it's yours to name.
- Fly to its star and open Here (P): type a name and press Name it. The title, the labels in space and the maps change at once, and the numbered planets follow the star's name.
- Name a planet or an extra the same way; a wormhole can't be named.
- Put the found system right: it offers five resonances, not three.
- Leave it and read the log: the entry says it was on no chart, and what you named.
- Look at: whether the five cards are readable at that width, and whether the system's own words fit a place with no name.

**The 9B invents troubles** (built and measured 26 Dec). Passes when you've played two systems whose troubles weren't on any list, and they could still be put right.

- Start a new journey: the home system's trouble is made up by the storyteller from two dice words and what's there (about one time in four it's too long-winded and the old lists' trouble is used instead).
- Read the trouble on the Deal with it screen at both places: one should have someone to deal with, the other a machine or a thing.
- Put it right as usual: tries, costs and the parts coming back work as before.
- Look at: whether the troubles make sense for the places they're at, whether they can be acted on, and whether they read alike from system to system.

**The tuning round's kept changes** (measured 26 Dec). Nothing to pass: only what you may notice.

- A person written into the Crew line (a sister, a cook) is among the three aboard.
- A random ship's How it travels names something the Movement stage can show.
- A telling no longer says how the try was judged ("this fair approach").
- Look at: whether a vague try gets off too lightly now (the judge marks it fair more often).

## Questions for Russell

None open: the crafting review's answered 26 Dec, the answers in the [concept](concept.md#the-ship).

## Do next, in order

Make things first, tune later.

### 1. Now: Russell's play

Nothing's being built. Russell plays what's under For Russell to try (seven things built 26 Dec, and the tuning round's changes); whether a wait is too long is his to judge in play. What comes after is his to say: something from Later, or a second tuning round on what stopped him (agreed as a list, with its stopping point, before it starts).

## Tuning: what's left

The tuning round is done (26 Dec: seven jobs, each ask changed once at most and measured before and after on the same seeds; in the [devlog](docs/index.md), the numbers in `llm-tuning.md`). Each line below is what a job left, and is left alone unless Russell's seen it in play.

- **Dealing with a trouble** (its one change each made and measured, 26 Dec: left as it is unless play shows it; `llm-tuning.md`, `reports/situation_live/`): the judge marking a vague try fair, a keynote try only fair, or reading the keynote's drawback as a strength; the teller bringing up an earlier try's cost on a try that cost nothing, saying the ask's own words ("one more good push would do it"), opening by retelling the try, or not ending on what's undone; a trouble's title and goal (the system's words, not looked at).
- **The crew and the channel** (its one change made and measured, 26 Dec: the written Crew line is kept; left as it is unless play shows it): names made from the captain's own words where the Crew line names nobody ("Hate Space", "Rust Cadet"); a burst repeating the one before; "captain" said where the ship's meant; the ship's AI narrating. The crew's help with a trouble, not in this round (`llm-tuning.md`, 26 Dec; `reports/crew_ideas_live/ideas-1.md`): ideas that leave the person's department for someone else's thing, or run past 18 words; a word that retells the try or says what should have been done.
- **How much chatter,** judged in a play: twelve bursts a system and one every two minutes; a new system too quiet at first.
- **The crew's portraits** (its one change made and measured, 26 Dec, worse and put back: left as it is unless play shows it; `llm-tuning.md`, `reports/portraits/`): a crew all one age and kind whatever the Crew line says; a line's detail painted literally (a green-lit face); a crew that isn't people (a swarm) painted as a person.
- **The storyteller's first choices in the yard** (each ask's one change made and measured, 26 Dec, all three worse or no better and put back: left as they are unless play shows it; `llm-tuning.md`, `reports/ship_bob/`): Look (a little wear on clean ships, bare metal only 3, a stray faint glow, running lights on eight of twelve); Engines (amber where no colour's named, a flame on Old Mother; twin, triple and sparks never chosen); the bob (Sway on ships that aren't alive, Lean 7 or more on most).
- **The takes, wormhole and way of travelling** (each ask's one change made and measured, 26 Dec: left as they are unless play shows it; `llm-tuning.md`): the wormhole's reading is as it was, its change made things worse and was put back (a pace, a twist, fine streaks, a hum and a colour guessed on most ships and kept in all five; "tears open" for words about no opening; two examples still in the ask); on a trip, a line of light where the words name no trail, and grey taken from the ship's description; a line that names a flash or a ripple its take hasn't.
- **The random ship** (its one change made and measured, 26 Dec: what's seen on its way is code's roll now; left as it is unless play shows it): seven travel phrases in ten begin "It glides", and six are red.
- **Resonances' offers and the log's entries,** *if play shows it*: an offer that's the system's music or a place, not a thing aboard, says no use, or costs more than a nuisance; an entry leaning on one phrase of the personality, or muddling who did what.
- **Invented troubles** (its one change made and measured, 26 Dec: left as it is unless play shows it): two in eight too long and dropped for the lists'; a kind that's a sentence; a fault naming something that isn't at its place; life invented on lifeless worlds; dice words taken literally.
- **An uncharted system's asks** (measured, its one change made and measured, 26 Dec, worse and put back: left as it is unless play shows it; `llm-tuning.md`, `reports/uncharted_live/`): code's label written into a planet's look ("Uncharted 1 II hangs…", 14 of 41), stale once the captain names the star; every star's look opening "The star burns as…" or "The star hangs as…".
- **A system's words, maps, pictures and theme,** *if play shows it* (plan-details, The systems; Music and sound).
- **Set by eye, no model asked,** with Russell watching: the sizes written before anyone saw them (the engines' styles, the Look sliders' ranges, the way of travelling's effects and its hum on a trip, the large wormhole view, the nose arrow and the view's angle at Engines: plan-details, The ship).

## Bugs to fix

None known.

## Later

- **Extras the 9B invents** (Russell, 25 Dec), after it invents troubles: an invented extra needs a look of its own in space and on the map, which the sixteen kinds have. Still from code's dice, never from nothing. (Costs it invents: dropped, Russell, 26 Dec.)
- **The captain's log as a web page to share** (Russell, 26 Dec: "we do need" it): a journey's log written out as one page a player can send to someone, made by code from the entries already kept (nothing new asked of a model, nothing online while the game's played: rule 7).
- **How a journey ends** (Russell, 25 Dec: one system plays well now: to decide): turning for home, autopilot back through known systems, the log published.
- **The log read aloud;** a ship that refuses or obeys grudgingly; refits. The whole loop's played now: any of these when picked (Russell, 25 Dec). (Dropped, Russell, 26 Dec: the next system's theme heard near each wormhole; the ship's own theme in each system's music; crossroads, systems with four or five wormholes.)
- **Crew who join and leave** (Russell, 25 Dec) as things happen on the journey: code decides when and who, the 9B only words them.
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **More for found systems,** after the first pass (Russell, 26 Dec): a found system as an echo of the one that opened it (its music a variation, its trouble a twist), a way into larger troubles that run across systems; and another ship met there, one of your own earlier journeys' with its crew on the channel.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **The ship's AI true to its personality** (Russell, 26 Dec, in place of a spoken voice): on the channel and when a trouble's dealt with, the ship's AI behaves as the personality written for it in the yard says, not only talks in its manner. Its words are the 9B's; what it does and how a try goes stay code's (rule 3).
