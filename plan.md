# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md).
- **Only what's still to do goes here.** When something's built it comes out: what happened into the [devlog](docs/index.md), how it works into [architecture.md](architecture.md); a part-built item keeps only what's left.
- **The parts' own detail** (the ship, the systems, music, situations, the log, risks) is in [plan-details.md](plan-details.md): context for when a step or a playtest points at a part, not the order.
- Elsewhere: the model's quirks in [llm-tuning.md](llm-tuning.md), testing in [tests.md](tests.md), setup in [toolchain.md](toolchain.md), what exists now in the [README](README.md#where-it-got-to).

## Golden rules

[golden-rules.md](golden-rules.md): what everything here is checked against. In short: everything made has a budget; never make the player wait; code owns facts, dice and the map, the AI words, looks and music; what the player wrote about their ship is always true; no training until it's fun without it; test the riskiest part first, with a stopping point; playing never calls a paid or online AI; measure, don't guess; try the whole thing first; Claude pushes it further.

## Do next, in order

**The aim:** a game you can start, save and fly about in, made into the real game from there, never waiting: **each wormhole jump makes the next system within 60 seconds** (Russell, 24 Dec 2026), the time the wormhole and the ship reading its log take. Making things is measured against that budget, not tested at length on its own (the trap WAISAD fell into).

1. **Now: a first look at the basic game** (the title screen, the yard, a system with its maps and the Esc menu; 90 tests pass headless; what was fixed after the first look is in the [devlog](docs/index.md)). Played with F5. GitHub also takes a picture of each screen on every push (`python tools/shots.py` fetches them; [tests.md](tests.md)): good for layout, but drawn with plainer lighting than the game, so the sky's glow is judged in play. *What to check:*
   - The sky: do the stars and the galaxy's band look like space? The star's glow, the planets' lit and dark sides, the wormhole rings, the names over each place.
   - The view round the ship: how close and far it goes, how fast it turns and zooms (both now options), the pad's sticks and triggers.
   - F5: does the game's window now come to the front (the third try: stay-on-top for a moment)? `to_front` in the newest `logs/run_*.jsonl` says what happened.
   - The title screen's corners at other window sizes; All journeys, now two lines each; delete's two clicks.
   - The camera's views (Free, Chase, Cinematic, Fly-by, Wide, Shoulder; C or the buttons): which earn their place, and is each one's distance and speed right?
   - The fonts: do Orbitron's headings and Exo 2's words read well and look like space?
   - The hum: does the generic hum sound like a ship (low, a slow wobble, louder under thrust)? Is the Ship hum level's range right, and does Quiet in the background mute it when another window's in front and bring it back on a click?
   - The maps, now zoomed, turned and moved (wheel, right-drag, left-drag, and the pad's triggers and right stick): do they feel right, and do crowded names near the star come apart when zoomed? The yard, redone with every field in view.
   - Flying: does a trip of 3 to 18 seconds feel right? Between trips the ship circles the place it's at: is 1.5 units a second right, and does joining the circle look smooth?
   - The words field (a line at rest, opened whole to edit, a count against its limit): does opening over the page feel right, and are the limits (name 40, own words 600, the rest 120) right?
   - The yard's one keynote (with its cost) and the Ship panel in space (S): do they read well, and does the keynote's hover explain it? Do the restyled hovers look right?
   *Stops when* Russell has played it through once and answered this list; anything found after that goes into plan-details.md for when its part is next, not another round here. If F5 still opens behind after this try, it's left (launching from the editor or the taskbar works) and noted.
2. **The jump, timed against 60 seconds.** A script does one jump's making back to back on the live models: one system's layers (star, sky, planets, extras, situation, parts of the theme) on `qwen3.5:9b`, a theme on ACE-Step, the model switches between, each step timed. The next system's theme counts against the time spent in the system before (it's made behind the wormholes ahead, as the concept has it), not the jump. *Passes if* the jump's own making fits in 60 s; if not, the slow step's asking is made smaller or fewer. **Stops after** one evening.
3. **Then the actual game,** in the loop's order: the jump making a real system, situations, the music coming back, the log. Each gets its own plan, with its stopping point, when it's next. What to check in play as they come (from the proofs this replaced): systems that feel different from each other; themes told apart and their parts recognisable coming back (frequency bands against Demucs stems); whether a situation typed in is fun; a judge that says "good" to everything.

## Open questions

Not for now; each says what will answer it.

- **Resonances: is six the right limit (and does the keynote count among the six? The code allows six besides it for now), and can the AI retell one as the journey goes on** (a resonance that grows or sours) without breaking rule 4? When situations are played and the first resonances are earned.
- **A longer mystery** (the themes as fragments of a larger piece that something is putting out of tune)? Parked (23 Dec 2026) until the linked systems have been played in text: whether one voyage is fun on its own decides whether a mystery is needed to carry it.
- **Can the ship's own theme be heard inside each system's music?** When the music comes into the game and shows what ACE-Step can be asked for.
- **Does changing models between stages** (20 to 30 s to load, in WAISAD) fit inside a jump and an approach? Measured when the first jump is built.
- **When a friend's ship visits,** how is its text kept safe to show and to feed to the AI? Only when the page carries the ship.
