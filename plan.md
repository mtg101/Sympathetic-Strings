# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## For Russell to try

Built and waiting for a play; each comes out of here once tried.

**The crafting fixes from your play** (built 26 Dec, from the four things you found). Passes when no control can be moved before the storyteller's set it, and you can always see what a stage is being made from.

- At Look, straight after the shape: the sliders and lights stay grey till the storyteller's chosen (some seconds while it loads), then they're yours.
- At Engines: the colour and style are already chosen (asked while you were at Look); the note under them says so.
- At Movement: the four sliders are already set, not waiting behind the hums.
- On the page at the left, before Hum, Movement, Wormhole or Crew has its choice: "From your words:" and the line you wrote for it; it gives way to the thing made.
- Look at: whether the grey wait at Look is bearable, and whether the words line on the page is big enough to read.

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

### 1. Now: the second tuning round

Russell's picks from what the first round left (26 Dec), each with its remedy agreed. One round: each change made once, measured before and after on the same seeds as the first round, kept only if better, the numbers into `llm-tuning.md`, then it stops whatever the numbers say; a job that's worse again is put back and not tried a third time without something seen in play. The code job passes by a test instead. Russell can play at any point (not while a live measure runs). One at a time (the card does one job); a job comes out of this list when it's measured.

- **The judge and a vague try:** one sentence added to the judge's ask: a try that doesn't say what's actually done is poor.
- **The ship's AI on the channel:** the ask says it's one of the voices aboard, speaking to the captain and crew in its own personality, never describing the scene.
- **How each of the crew looks:** the crew's ask also gives a few words on each person's looks (age, build, what they are), shown with their details and given to the painter (measured on `reports/portraits/`).
- **The yard's first choices see How it travels:** the Look, Engines and bob asks are given that line too.
- **The random ship:** code's dice pick the way it moves and its main colour from lists; the storyteller words them.
- **The wormhole's reading:** each part asked as its own small question, the way that worked for the way of travelling.
- **A found place's name in its words** (code, no model asked): when the captain names a star or a place, the old name is swapped for the new one in that system's written words (the name's a fact, code's to keep: rule 3; the storyteller wrote it rightly at the time).

### 2. Russell's play

What's under For Russell to try. What comes after is his to say: something from Later, or another round on what stopped him (agreed as a list, with its stopping point, before it starts).

## Tuning: what's left

The tuning round is done (26 Dec: seven jobs, each ask changed once at most and measured before and after on the same seeds; in the [devlog](docs/index.md), the numbers in `llm-tuning.md`). Each line below is what a job left, and is left alone unless Russell's seen it in play, except the seven he picked for the second round (Now, above).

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
- **The ship's AI true to its personality** (Russell, 26 Dec, in place of a spoken voice): when a trouble's dealt with (the channel's half is in the second tuning round), the ship's AI behaves as the personality written for it in the yard says, not only talks in its manner. Its words are the 9B's; what it does and how a try goes stay code's (rule 3).
