# Sympathetic Strings: LLM tuning

What's been learned about asking the local models: what each is asked, how answers were measured, what changed and by how much. Golden rule 8: every change is measured before and after.

What WAISAD learned about the same model is in its own `llm-tuning.md`; the parts worth knowing go here when they're first used.

**Words used here:** the 9B is the storyteller, also called the words model (`qwen3.5:9b`, run in Ollama); Klein is the painter (FLUX.2 Klein); TRELLIS.2 is the shaper, which makes a 3D model from a picture; ACE-Step 1.5 is the composer, and "lego" is its mode that adds one track onto what's already there.

## What stands now

One row for each thing asked of a model or measured. The entries below are the record, newest first; an entry a later one replaced says so under its heading.

| The ask or measure | Its code | The entry with its current numbers | How it stands |
|---|---|---|---|
| The judge of a try | `scripts/galaxy/situation.gd` | [2026-12-26: Dealing with a trouble (the tuning round: the judge and the teller measured, one change each, stopped)](#2026-12-26-dealing-with-a-trouble-the-tuning-round-the-judge-and-the-teller-measured-one-change-each-stopped)<br>[2026-12-26: The judge and a vague try (the second tuning round: one sentence, no better, put back, stopped)](#2026-12-26-the-judge-and-a-vague-try-the-second-tuning-round-one-sentence-no-better-put-back-stopped) | First round's change kept; the second round's sentence put back. Not tried again without play |
| The teller of a try | `scripts/galaxy/situation.gd` | [2026-12-26: Dealing with a trouble (the tuning round: the judge and the teller measured, one change each, stopped)](#2026-12-26-dealing-with-a-trouble-the-tuning-round-the-judge-and-the-teller-measured-one-change-each-stopped) | Kept |
| The channel: the crew and the ship's AI | `scripts/crew/chatter.gd` | [2026-12-26: The ship's AI on the channel (the second tuning round: one change, kept, stopped)](#2026-12-26-the-ships-ai-on-the-channel-the-second-tuning-round-one-change-kept-stopped) | Kept |
| The crew's cards (name, line, how they look) | `scripts/crew/crew.gd` | [2026-12-26: The crew and the channel (the tuning round: the reworded crew ask measured, one change, stopped)](#2026-12-26-the-crew-and-the-channel-the-tuning-round-the-reworded-crew-ask-measured-one-change-stopped)<br>[2026-12-26: How each of the crew looks (the second tuning round: one change, kept, stopped)](#2026-12-26-how-each-of-the-crew-looks-the-second-tuning-round-one-change-kept-stopped) | Kept, both rounds |
| The crew's portraits | `scripts/crew/portrait.gd` | [2026-12-26: How each of the crew looks (the second tuning round: one change, kept, stopped)](#2026-12-26-how-each-of-the-crew-looks-the-second-tuning-round-one-change-kept-stopped) | Kept (the looks line); the first round's change put back |
| The crew's ideas and word on a try | `scripts/crew/ideas.gd` | [2026-12-26: The crew's help with a trouble (first look, nothing changed)](#2026-12-26-the-crews-help-with-a-trouble-first-look-nothing-changed) | First look, nothing changed |
| First choice: the Look | `scripts/ship/ship_looks.gd` | [2026-12-26: The storyteller's first choices in the yard: Look, Engines, the bob (the tuning round: three asks, one change each, all three put back, stopped)](#2026-12-26-the-storytellers-first-choices-in-the-yard-look-engines-the-bob-the-tuning-round-three-asks-one-change-each-all-three-put-back-stopped)<br>[2026-12-27: The yard's first choices given How it travels (the second tuning round: three asks, one change each, the engines' kept, the bob's and the look's put back, stopped)](#2026-12-27-the-yards-first-choices-given-how-it-travels-the-second-tuning-round-three-asks-one-change-each-the-engines-kept-the-bobs-and-the-looks-put-back-stopped) | Put back twice. Not tried again without play |
| First choice: the engines | `scripts/ship/ship_moves.gd` | [2026-12-27: The yard's first choices given How it travels (the second tuning round: three asks, one change each, the engines' kept, the bob's and the look's put back, stopped)](#2026-12-27-the-yards-first-choices-given-how-it-travels-the-second-tuning-round-three-asks-one-change-each-the-engines-kept-the-bobs-and-the-looks-put-back-stopped) | Kept (given How it travels) |
| First choice: the bob | `scripts/ship/ship_moves.gd` | [2026-12-26: The storyteller's first choices in the yard: Look, Engines, the bob (the tuning round: three asks, one change each, all three put back, stopped)](#2026-12-26-the-storytellers-first-choices-in-the-yard-look-engines-the-bob-the-tuning-round-three-asks-one-change-each-all-three-put-back-stopped)<br>[2026-12-27: The yard's first choices given How it travels (the second tuning round: three asks, one change each, the engines' kept, the bob's and the look's put back, stopped)](#2026-12-27-the-yards-first-choices-given-how-it-travels-the-second-tuning-round-three-asks-one-change-each-the-engines-kept-the-bobs-and-the-looks-put-back-stopped) | Put back twice. Not tried again without play |
| The wormhole take: its reading | `scripts/ship/tunnel_take.gd` | [2026-12-27: The wormhole's reading asked as the way of travelling's is (the second tuning round: one change, worse, put back, stopped)](#2026-12-27-the-wormholes-reading-asked-as-the-way-of-travellings-is-the-second-tuning-round-one-change-worse-put-back-stopped) | Put back twice. Not tried again without play |
| The wormhole take: its lines | `scripts/ship/tunnel_take.gd` | [2026-12-26: The takes, wormhole and way of travelling (the tuning round: four asks, one change each, one put back, stopped)](#2026-12-26-the-takes-wormhole-and-way-of-travelling-the-tuning-round-four-asks-one-change-each-one-put-back-stopped) | Kept |
| The way of travelling: its reading and lines | `scripts/ship/travel_take.gd` | [2026-12-26: The takes, wormhole and way of travelling (the tuning round: four asks, one change each, one put back, stopped)](#2026-12-26-the-takes-wormhole-and-way-of-travelling-the-tuning-round-four-asks-one-change-each-one-put-back-stopped) | Kept |
| The random ship | `scripts/ship/random_ship.gd` | [2026-12-27: The random ship's way of moving and its colour, rolled by code (the second tuning round: one change, kept, stopped)](#2026-12-27-the-random-ships-way-of-moving-and-its-colour-rolled-by-code-the-second-tuning-round-one-change-kept-stopped)<br>[2026-12-26: A Crew line for a random ship (one round)](#2026-12-26-a-crew-line-for-a-random-ship-one-round) | Kept |
| Invented troubles | `scripts/galaxy/system_words.gd`, `scripts/galaxy/trouble.gd` | [2026-12-26: The 9B invents troubles (one round on the asking, measured before and after, stopped)](#2026-12-26-the-9b-invents-troubles-one-round-on-the-asking-measured-before-and-after-stopped) | Kept |
| A system's words (star, sky, planets, trouble) | `scripts/galaxy/system_words.gd` | [2026-12-25: A system in words (one round)](#2026-12-25-a-system-in-words-one-round) | Kept |
| The extras | `scripts/galaxy/system_words.gd` | [2026-12-25: Each extra asked on its own (one round)](#2026-12-25-each-extra-asked-on-its-own-one-round) | Kept |
| Planets' maps | `scripts/galaxy/system_words.gd` | [2026-12-25: Planets' maps, from the 9B's words (one round)](#2026-12-25-planets-maps-from-the-9bs-words-one-round) | Kept |
| Here pictures | `scripts/ai/system_writer.gd` | [2026-12-25: Here pictures, painted from the looks (one round)](#2026-12-25-here-pictures-painted-from-the-looks-one-round) | Kept |
| An uncharted system's asks | `scripts/galaxy/system_words.gd` | [2026-12-26: An uncharted system's asks (the tuning round: measured, one change, worse, put back, stopped)](#2026-12-26-an-uncharted-systems-asks-the-tuning-round-measured-one-change-worse-put-back-stopped) | Put back; the stale label is handled by the rename in code (`scripts/galaxy/galaxy.gd`) |
| A theme's parts, and the composer's timing | `scripts/galaxy/theme.gd`, `scripts/ai/ace_composer.gd` | [2026-12-25: Themes in the game: the composer timed, and what plays each part (one round)](#2026-12-25-themes-in-the-game-the-composer-timed-and-what-plays-each-part-one-round)<br>[2026-12-25: All five test themes made a part at a time](#2026-12-25-all-five-test-themes-made-a-part-at-a-time) | Kept |
| Resonances' offers | `scripts/galaxy/resonance.gd` | [2026-12-25: Resonances that stand on their own: a name, what it is and does, its drawback (a second round, from play)](#2026-12-25-resonances-that-stand-on-their-own-a-name-what-it-is-and-does-its-drawback-a-second-round-from-play) | Kept |
| The captain's log entries | `scripts/galaxy/captains_log.gd` | [2026-12-25: The captain's log entries (one round)](#2026-12-25-the-captains-log-entries-one-round) | Kept |
| A ship's hum | `scripts/ship/hum_maker.gd` | [2026-12-25: The music model making a ship's hum from the Hum words (a try-out, then built)](#2026-12-25-the-music-model-making-a-ships-hum-from-the-hum-words-a-try-out-then-built) | Kept |
| Ship pictures' frame | `scripts/ship/picture_prompt.gd` | [2026-12-24: The pictures' frame, so a ship's for space (two rounds)](#2026-12-24-the-pictures-frame-so-a-ships-for-space-two-rounds)<br>[2026-12-24: Pictures on a dark plain background, cut out (one round)](#2026-12-24-pictures-on-a-dark-plain-background-cut-out-one-round) | Kept |
| The ship's whole shape, its colours and facing | `scripts/ai/trellis_shaper.gd`, `tools/made/shape_server.py` | [2026-12-24: Painting the whole shape from more pictures, and facing it from the picture](#2026-12-24-painting-the-whole-shape-from-more-pictures-and-facing-it-from-the-picture)<br>[2026-12-24: TRELLIS.2's baked textures against its corner colours (one round)](#2026-12-24-trellis2s-baked-textures-against-its-corner-colours-one-round)<br>[2026-12-24: TRELLIS.2 in the game](#2026-12-24-trellis2-in-the-game) | Kept |
| The card: what fits, and the hand-over | `scripts/ai/makers.gd` | [2026-12-25: The card through a play (the models and system memory, before the fix)](#2026-12-25-the-card-through-a-play-the-models-and-system-memory-before-the-fix)<br>[2026-12-25: The music model spilling off the card, and its offload switch](#2026-12-25-the-music-model-spilling-off-the-card-and-its-offload-switch) | Measured |
| A jump's making, timed | `tools/jump_try.py` | [2026-12-24: The jump, timed against 60 seconds](#2026-12-24-the-jump-timed-against-60-seconds) | Measured once; no set limit now |

<!-- New entries go directly under this comment: newest first. Template for an entry:

## YYYY-MM-DD: What was changed

What was asked before and after, on what, with the scores either side, and what it means for what's next.
-->

## 2026-12-27: The wormhole's reading asked as the way of travelling's is (the second tuning round: one change, worse, put back, stopped)

The fault the first round left: the reading guesses a pace, a twist, a path, fine streaks, a hum and a colour the words never said, and its `spoken_of` marks can't be trusted; the first round's change (`spoken_of` asked first) was worse and put back. The way of travelling's reading had the same fault and lost it when each choice was asked as "what the words say…, or \"as it comes\" if they say nothing of…". `run_tests.py --llm test_live_tunnel_take` four times in one sitting, the same twelve ships and five (`reports/tunnel_take/round2-before.md`, `round2-before-again.md`, `round2-after.md`, `round2-put-back.md`, each with its `-five.md`). Counted as the first round counted: a guess is a setting the captain's words neither name nor plainly call for.

**How steady a run is.** The ask as it stands, run twice running, gave the same twelve readings to the letter, and so did the run after it was put back; against the first round's `tune-2` (the same ask, a few hours earlier) four ships differ by a setting or a mark. So inside one sitting a difference is the ask's.

| Of twelve ships | Before (`round2-before`, and again: the same) | After (`round2-after`) |
|---|---|---|
| Pace, twist, path, streaks and hum chosen / of those, guessed | 30 / 23 | 35 / 27 |
| A colour the words don't name | 6 | 3 (the Hive green, Halo Wanderer orange, Shriek white) |
| A hum set where the words say nothing of sound | 5 | 6 |
| An opening the words don't call for | 2 ("tears open": Shriek, Ropewalker) | 2 (Shriek stabbed open, Ropewalker a spinning hoop) |
| `spoken_of` marking a part the words don't speak of | 2 (Halo Wanderer's pace, Upfall's twist) | 22 (all five parts on the Whaler, Halo Wanderer and Ropewalker) |
| "Nothing fancy" left as it comes | yes | yes |
| The Hive's box | 4 sides, and hardly turning, straight | 4 sides, nothing else |
| Different takes | 12 of 12 | 12 of 12 |
| The five takes still differing (five ships, 25 lines) | 25 lines of their own; each ship's five differ in pace, twist, path, streaks or hum | 25 lines of their own; the Whaler's five all slow, spinning hard, winding, in fine threads, the hum hushed (they differ only by an added effect), Old Mother's all fast, spinning hard, the hum rising |

**The one change tried (`tunnel_take.gd`'s `question`), and put back:** every choice reworded as the way of travelling's are: "\"opening\": what the words say of how the wormhole opens in front of it. iris: … Or fade (it simply appears), if the words say nothing of how it opens"; "\"colour\": the colour the words name (…), or \"as it comes\" if they name none"; "\"pace\": what the words say of how fast the way through is: slow, fast. Or \"as it comes\", if they say nothing of speed"; the twist, the path, the streaks and the sound the same way ("…if they say nothing of turning", "…of its course", "…of it", "…of how it sounds"); the effects as "what the words say is seen inside it, one or two at most: … None, if the words put nothing like these in it"; the closing sentence as travel's ("Whatever the words don't name or plainly call for is \"as it comes\""); and the two examples in brackets after `spoken_of` taken out ("\"slowly\" speaks of pace, \"sings\" of sound").

**What it means.** Worse, and in the first round's way. The colour did what it did for the way of travelling: guessed half as often, the Whaler, the Long Quiet, Pearl and Old Mother left in the wormhole's own colours. But the open parts were guessed more, not less, and this time the 9B marked nearly every guess as spoken of (22 wrong marks where there were 2): a part marked spoken of is held in all five takes, so the Whaler's "Tears space like wet paper" became five takes all slow, spinning hard and winding. The way of travelling's reading has three open parts and its words usually name a thing; the wormhole's has five, most of them a manner (fast, still, straight, fine) that a small model will read into any verb ("tears", "knits", "swallows"). The ask is back as it was, to the letter, examples and all (`git diff` shows nothing in `tunnel_take.gd`; `round2-put-back.md` is `round2-before.md` but for the times). Twice changed and twice worse: it isn't tried a third time without something seen in play.

**Left as it is (the round has stopped):** everything the first round left: a pace, a twist, a path, fine streaks and a hum guessed on most ships and a colour on half; "tears open" as the stand-by; the two examples still in the ask. For any later try, from the two that failed: the fault is in `spoken_of`, which the 9B fills with what it has just set, however the choices are worded; so the choices and the marks want to be two asks (the marks asked alone, of the words, before anything is set), or the marks dropped and code's dice left to vary every open part.

## 2026-12-27: The random ship's way of moving and its colour, rolled by code (the second tuning round: one change, kept, stopped)

The fault the first round left: seven How it travels lines in ten began "It glides", and six named red. **What was found first:** the ship's own two colours are already code's roll (`MATERIALS`, "what it's built of in two colours") and the 9B keeps them (one flag in ten for a colour left out, before and after); the red is the colour of what's seen on its way, which the ask left to the 9B from a list in brackets ("in one colour that suits the ship (red, orange, gold…)"), and it took the first. So the remedy is a roll, not a reminder. `STRINGS_WORDS_ONLY=1 run_tests.py --llm test_live_random_ship` twice in one sitting, the same ten seeds (`reports/random_ship/round2-before.md`, `round2-after.md`); each seed's earlier rolls are as they were.

| Of ten ships' How it travels | `tune-1` (the same ask, the first round) | Before (`round2-before`, the same ask) | After (`round2-after`) |
|---|---|---|---|
| Begins "It glides" (or "glides") | 7 | 5 (the rest "It floats" 3, "It drifts" 2) | 0 |
| Different ways of moving in the ten | 4 (glides, floats, drifts, hops) | 3 | 9 (strides, tumbles twice, creeps, rolls, sails, wanders, skips, races, bobs) |
| The rolled way of moving kept | no roll | no roll | 10 of 10 |
| Red | 6 | 4 | 1 (its roll) |
| Different colours in the ten | 4 | 4 (red 4, gold 2, green 2, white 2) | 6 (white 3, green 2, blue, red, pink, teal) |
| The rolled colour kept | no roll | no roll | 9 of 10 (seed 9's teal line of light has no colour) |
| What's seen on its way kept | 9 | 8 (a hoop round it made a trail of light circling its stem; a bubble round it made a bubble trail) | 10 (steam said as "a teal cloud") |
| Names something the Movement stage has no list for | 1 | 1 ("floats gently on gold light") | 0 |
| A name that's another thing altogether | 2 (a mushroom called Violet Vase, a harp called Graceful Gull) | 1 (Violet Vase) | 2 (Graceful Gull; a seed pod called Key Kite) |
| The test's flags on the rest of the ship | 2 | 2 | 1 |
| A ship | 2.1 s | 2.1 s | 2.0 s |

**The one change (`random_ship.gd`):** two more rolls of code's, made after the others so a seed's earlier rolls stay as they were: `MOVES`, twenty ways of moving (glides, darts, lumbers, drifts, sails, rolls, swims, tumbles, skips, ploughs, creeps, soars, wanders, spins, bobs, races, sways, hops, strides, floats), and a colour from the Movement stage's ten (`TravelTake.COLOURS`). Both are handed over with the rest ("- How it moves: creeps", "- On its way: a thin clear bubble round it", "- The colour of that: green"); the ask says "these eight things", and its travel part reads: "one short phrase on how it flies from place to place, beginning with its \"How it moves\" roll, then its \"On its way\" roll in its \"The colour of that\" roll. Nothing else is seen." The list of colours is out of the ask. The crew's and the first round's pattern again: the dice give the thing, the model words it.

**What it means.** Kept: both faults are gone on these seeds, and nothing else moved. What it cost is the wording: with three rolls to fit in, three or four of the ten phrases are the rolls set end to end ("tumbles around a hoop of light turning round it in white", "rolls round pink bubbles") where they used to be a sentence ("It glides gently while red bubbles rise behind it to the sky"), and the way of moving is the dice's, so it needn't suit the ship (a sleepy seed pod tumbles; a harp rolls). The player can type over any of it.

**Left as it is (the round has stopped):** phrases that only list their rolls, or bend one to fit ("skips outward in a spreading ring", for a ring seen as it sets off and arrives); a rolled colour dropped once in ten; a way of moving at odds with the ship's shape or temperament; names that are another thing (a harp called Gull, a seed pod called Kite), one or two in ten on every run.

## 2026-12-27: The yard's first choices given How it travels (the second tuning round: three asks, one change each, the engines' kept, the bob's and the look's put back, stopped)

The first round ended on this: the sheet's How it travels line is where a captain says how a ship moves and what's behind it, and none of the Look, Engines and bob asks was given it. `run_tests.py --llm test_live_ship_bob` three times in one sitting, the same twelve ships as the first round (`reports/ship_bob/round2-before.md`, `round2-after.md`, `round2-put-back.md`, each with its `-engines.md` and `-look.md`). The test's ships had no How it travels, so each has one now: the six ready-written ships' own, and for the six more the lines the way-of-travelling test already gives them ("Shedding leaves as it lumbers along", "Gone in a flash, with a scream that climbs", "Just goes", "Drifts, fireflies gathering behind it", "Slips through the dark like ink in water", "Space rings like a struck bell when it leaves"). Before is the asks as they stood, the line in the ship but not in the ask. Every run: 12 of 12 usable answers from each ask; the bob 0.5 s, the engines 0.4 s, the look 1.0 s, no slower for the line.

**The one change, the same in each ask:** after the ship's name, description (and manner), one more paragraph when the line isn't empty: "How it travels, in the captain's words: <the line as written>". Nothing else in any ask moved.

**The engines (`ship_moves.gd`'s `engines_question`): kept.**

| Of twelve ships | Before | After |
|---|---|---|
| A colour or a style that follows the line | 2 (the Hive green, Halo Wanderer amber for orange sparks: both the description's too) | 6 (those two; Pearl blue, for "a bubble of blue light", where it was gold; Old Mother gold, for "bubbles of gold light", where it was amber; the Hive a halo, for "a green glow all round it"; the Whaler a plume, under its drift of smoke) |
| Amber | 5 | 3 (the Whaler, Halo Wanderer, Number Nine) |
| Amber where neither the words nor the line name a colour | 2 (Number Nine, the Eel) | 1 (Number Nine; the Eel cyan, a beam) |
| None | 0 | 1 (Anvil, a slab of iron, wrongly; Pearl, "no engines you can see", has engines both times) |
| The Long Quiet (one blue engine; "one thin red line") | blue, beam | blue, beam (the description's engine kept over the line's red) |
| Styles | plume 4, halo 4, rings 2, beam 2 | plume 6, halo 2, rings 2, beam 2 |
| Twin, triple, sparks | 0 | 0 (Halo Wanderer "throwing off orange sparks": a plume) |

Four ships' engines now take their colour or style from what the captain says is behind the ship, and amber as the stand-by fell; against that, Anvil lost its engines for nothing in its words, and Shriek went from a violet beam to a red plume (neither is in its words). Better, so it's kept. The Engines stage asks again when the line changes (`move_stage.gd`'s `_engines_of`), and the yard hands the Movement stage the line (`yard.gd`).

**The bob (`bob_question`): no better, put back.**

| Of twelve ships | Before | After |
|---|---|---|
| Sway 4 or more on the nine that aren't alive and don't ripple or flutter | 6 (the Whaler 6, the Hive 7, Pearl 4, Halo Wanderer 5, Mossback 5, Shriek 4) | 5 (the Whaler 4, Pearl 7, the Long Quiet 4, Halo Wanderer 6, Mossback 8) |
| Those nine's Sway added up | 33 | 36 |
| Lean 7 or more | 8 | 8 |
| Nearer its line | | the Hive ("slides along": Quickness 8 to 2, Sway 7 to 3), the Long Quiet's Quickness (3 to 7), the Whaler ("ploughs": Sway 6 to 4), Shriek (Sway 4 to 2) |
| Further from it | | Pearl ("glides": Sway 4 to 7), Mossback ("lumbers": Sway 5 to 8), Upfall ("drifts": Quickness 7 to 8, Sway 9 to 6), the Long Quiet's Sway (1 to 4); Anvil heavier before (0, 1, 2, 0) than after (2, 3, 4, 1) |
| Different settings | 12 of 12 | 12 of 12 |

As many ships moved away from their line as towards it, and the counts the first round left (Sway on ships that aren't alive, Lean high on most) didn't move. The ask is back as it was, to the letter (`round2-put-back.md` is `round2-before.md` but for the times).

**The look (`ship_looks.gd`'s `question`): no better, put back.**

| Of twelve ships | Before | After |
|---|---|---|
| Wear on the nine whose words say nothing of age or dirt | 0 to 3 on seven; 10 with soot on Shriek, 7 on the Eel | 0 to 3 on seven (four of them 0, where one was); 10 with soot on Anvil, 5 on Number Nine |
| Wear on the three that are old or grown over | the Whaler 5 (grime), Old Mother 10, Mossback 3 | the Whaler 7 (soot, from its smoke), Old Mother 10, Mossback 10 (moss) |
| Metal on the two of bare metal (the Whaler's copper, Anvil's iron) | 3, 3 | 3, 10 |
| A Glow of 1 to 3 where nothing's said to glow | 3 | 2 |
| A Glow of 5 or more where the ship isn't said to glow | 1 (Shriek 5) | 3 (Pearl 5, Upfall 7, Anvil 7: what's round or behind the ship on its way, put on its hull) |
| Lights lit (no ship's words name a light): running / a searchlight / a beacon | 6 / 3 / 1 | 3 / 5 / 3 |

Some of it follows the line well (soot on the ship that travels under smoke, Old Mother's glow gold where it was amber) and the clean ships came out cleaner. But the line says what's seen on a ship's way, which the way of travelling already shows, and the look's ask put it on the hull: a bubble of blue light and a gathering of fireflies became a glowing hull, a bell's ring a sooty, glowing wreck of Anvil, and there were more lights, not fewer (11 where there were 10). Not better on the whole, so the ask is back as it was, to the letter (`git diff` shows nothing in `ship_looks.gd` or `look_stage.gd`; `round2-put-back-look.md` matches `round2-before-look.md`).

**How steady a run is.** The three runs of one sitting agree to the letter wherever the ask is the same (the bob and the look before and put back; the engines after and put back). Against the first round's `tune-before` (the same asks, a few hours earlier) the bob and the engines differ on three ships each and the look on nine, so numbers are still only set beside others from the same sitting.

**Left as it is (the round has stopped; none of the three is tried again without something seen in play):** the engines: Anvil given none, amber still the stand-by on Number Nine, the line's red not taken where the description names a blue engine (rightly), twin, triple and sparks never chosen, not even for a ship said to throw off sparks. The bob and the look: everything the first round left (Sway on ships that aren't alive, Lean 7 or more on most; a little wear on clean ships, bare metal only 3, stray glows, lights nobody named). What the tried change showed: the bob doesn't read "glides", "lumbers" or "drifts" as slow or steady any more than it reads the description; and the look wants only the part of the line that's about the ship itself, which is none of it on most ships.

## 2026-12-26: How each of the crew looks (the second tuning round: one change, kept, stopped)

The fault: the portraits come out alike (two of "three old whalers" painted forty-odd, most faces a dark-haired adult of thirty-odd, a swarm painted as a man), because the painter is told who someone is and nothing of how they look. `run_tests.py --llm test_live_portraits` once (`reports/portraits/round2-after.md`; a first go ran past the test's five-minute limit before its report was written, so it was run again with a longer limit and nothing else changed: the 21 pictures came out the same file for file). Before is the first round's `tune-before` set: the same 21 people, the same seeds, and the ask for someone with no looks is still that one word for word, so it wasn't painted again. Every picture looked at, both sets counted by the same eye this time (so "faces alike" before is 16 here where the first round's count said 13).

| Of 21 portraits (the hand-written people) | Before (`tune-before`: no looks) | After (`round2-after`: looks first in the ask) |
|---|---|---|
| Painted | 21 | 21 |
| The ship, or any scenery, behind the person | 0 | 0 |
| More than one person | 0 | 0 |
| Writing or lettering | 1 (scribble on the cat's charts) | 1 (the same) |
| Uniform caps and badges nobody wrote | 0 caps, 1 badge | 1 cap (Mara Hush, the pilot), 0 badges; Sabe in a helmet and armour, which her looks say |
| Head and shoulders | 18 | 11 (to the waist or lower, mostly with hands and what they hold: Old Tam, Vell, Sabe, Bo, Jun, Tobias, Dame Otta; Pip whole, as a toy-like child; the robot a ball; the cat whole) |
| "Three old whalers": old | 1 of 3 (Old Tam) | 1 of 3 (Old Tam) |
| The person's own line seen in the picture | 7 | 14 (Harl shouting, Tam mending copper, Ilse looking up, Bo with a seedling, Pip a child in comms gear, Jun with a pen, Mara's stare, Tobias in a floury apron, Felix mid-speech, Dame Otta in costume, Quill's white coat, and the three sisters old, middle-aged and a child) |
| A detail painted literally | 1 (Orrin's green-lit face) | 5 (Orrin; and from the looks, the ship's own colours put on people: Harl's copper skin, Anwen's purple barnacled face, Brid's glowing yellow eyes, Cati's scaled shoulders) |
| The harder three | a robot, a cat on its charts, a man with fireflies round him | a robot (a dented ball with a face), a fatter cat on its charts, a glowing woman with fireflies round her |
| The swarm painted as a swarm | no | no |
| Human faces that are a dark-haired adult of thirty-odd | 16 of 19 | 7 of 19 |
| A portrait, loaded | 5.1 s (median) | 5.2 s (median; 31 s the first, with ComfyUI's start and Klein's load) |

| The crew's ask, as the game asks it (nine ships, 27 people; `round2-after.md`, painted on `round2-after-game.png`) | |
|---|---|
| Replies of no use | 0 of 9 |
| An ask | 2.8 s (median; 8.1 s the first, with the load; 1.6 s before there were looks) |
| Looks at the 80-letter limit, cut mid-word | 11 of 27 (69 letters on average) |
| Looks that say what the person is, their age or build | 17 of 27; the other ten are clothes, what's held or what they're doing ("Clad in red, holding a stylus", "always polishing barnacles off the hull") |
| Looks against the Crew line | 3 of 27, all one ship: "A swarm of fireflies that thinks as one" given an old woman, a young man and a youth (the people's lines made them human first). And one against its own line (a "ginger tom" who looks "pale gray") |
| "Three old whalers": looks old / painted old | 3 of 3 / 3 of 3 |
| "Three repair robots" / "The ship's cats": looks / painted | 3 dented metal boxes, 3 cats / a face in a box, a woman's head on a box, a box with a fan; three cats |
| "Three sisters": painted as women | 2 of 3 (looks that give no sex: "Broad-shouldered, wearing grease-stained overalls" came out a man) |
| Painted; head and shoulders; lettering | 27 of 27; about 14; 4 (two cats' papers, a name tag, a plate on a box) |
| Human faces that are a dark-haired adult of thirty-odd | about 7 of 21 (six elderly, four children or youths) |

**The one change.** The crew's ask (`crew.gd`) gives a third thing for each person, by schema: "\"looks\": what a painter would see of them, in a few words: the kind of being or thing they are, their age and build (at most 80 letters)" ("true to those words" with a Crew line; the same in the ask for someone else; the system prompt's "a name … and one short line about them" gained "and a few words on how they look"). No example of an answer is in it. It's kept on the person (`looks`, cut at 80), shown in their details on hover and typed over on the yard's card like the name and the line. The painter's frame (`portrait.gd`) has the looks where it said "one person", so they come first: "A head-and-shoulders portrait of <looks>, alone, facing the viewer: <name>, the head of …"; someone with no looks (an older save, a crew known by their departments) is asked for exactly as before. The seed is still made from the name, department and line, so before and after are the same seeds.

**The measure's own ask.** The 21 hand-written people have no looks, and the game's ask names its own people, so the test asks the 9B for theirs with the game's sentence for looks and the people given (`test_live_portraits.gd`: this test's ask, not the game's). It reads worse than the game's ask does: it writes the ship onto the people ("patched copper skin", "purple-stained skin and barnacle-like scars"), opens with the name ("Vell is a broad mechanic…") and made the swarm a "bioluminescent human". So the left-hand table shows what the painter does with looks, and the right-hand one what the game's own ask gives it.

**What it means.** Kept: the fault it was for is mostly gone. A crew is no longer one age and kind (16 of 19 alike down to 7), people look like their lines twice as often, three sisters are three ages, and in the game's own crews the three old whalers are three old men, the robots are machines and the cats are cats. What it cost is the framing: looks that say what someone holds, wears or does bring hands, aprons and whole figures, so head and shoulders fell from 18 of 21 to 11 (about half of the game's own 27), and a face is smaller on a card when the figure's to the waist. And the swarm is still not a swarm: the crew's ask makes three human heads of department out of it before the painter's asked anything. The crew's ask takes about a second longer. The round stops here.

**Left as it is (the round has stopped):** half the portraits to the waist or lower, a child or a robot whole; looks that are clothes or doings, not what the person is (ten of 27), and four in ten cut at the limit mid-word; a crew that isn't people (a swarm) made three people by the crew's ask; a sister painted as a man where the looks give no sex; a line's detail still painted literally (Orrin's green face). For a later round, if play shows it: the looks asked as their own small questions with short answers (what they are; how old; their build), which would end the clothes, the doings and the cut-off words together.

## 2026-12-26: The ship's AI on the channel (the second tuning round: one change, kept, stopped)

`run_tests.py --llm test_live_chatter` twice (`reports/chatter_live/round2-before.md`, `round2-after.md`), as the first round measured it: the six starting ships, the same three Crew lines, two bursts each, the ship's AI given 21 of the 49 messages by code's dice both times. The crew's ask wasn't touched and all 18 crew came out the same in both runs (and the same as `tune-2`), so what differs is the channel's ask. Every one of the ship's AI's messages read and counted as narrating (telling what its hull or its systems are doing, or describing the scene, to nobody) or speaking (said to the captain or one of the crew, or answering them).

| The ship's AI's 21 messages | Before (`round2-before`) | After (`round2-after`) |
|---|---|---|
| Narrating / speaking | 13 / 8 | 6 / 15 |
| The same, ship by ship (narrating): Whaler, Hive, Pearl, Long Quiet, Halo Wanderer, Old Mother | 3, 3, 0, 3, 1, 3 | 1, 2, 0, 3, 0, 0 |
| Said to someone by name or as "captain" | 1 | 4 |
| In the personality written for it (by reading) | 6 ships of 6 | 6 of 6 (the Hive more a machine, "Acknowledged", less "unsettlingly polite") |
| A message given again word for word in the next burst (of all 49) | 0 | 1 (the Hive's "Acknowledged. The resonance is stable…") |
| "Captain" said to the ship or a crewmate | 1 (the Hive to Jax) | 0 |
| A message over 25 words; the test's flags | 1; 2 | 0; 1 |
| A burst | 1.8 s | 1.8 s |

**The one change (`chatter.gd`):** in the system prompt, "The ship itself is on the channel too, and talks in its own manner." became "The ship's AI is on the channel too, one of the voices aboard: it speaks to the captain and the crew in its own personality, and never describes the scene."; and so that the two agree, its line in the list of who's on the channel reads "- <name>, the ship's AI. Its personality: <the player's words>" where it read "the ship itself. How it talks:". Nothing else in the ask moved.

**What it means.** Kept. The ship's AI narrates in 6 of its 21 messages where it was 13, and it now talks to people: Halo Wanderer greets the captain and teases Rex, Old Mother forgets the pressure seals and says so, Pearl asks the crew things instead of musing at the windows. Nothing else got worse by more than one message. It's the first step of the plan's Later item (the ship's AI true to its personality): it talks as its personality; what it does is still code's.

**Left as it is (the round has stopped):** the Long Quiet still reports its hull in all three of its messages ("Systems are stable for now"), which is near enough "shy and exact, says little" to pass as its manner; the Hive answers like a machine ("Acknowledged") and gave one message twice; the Whaler says its own personality's words of itself ("Hmph, I am grumbling again", twice); Old Mother's forgetfulness came out as a small lapse nobody rolled (the pressure seals), harmless here but an event of the model's own; a crew member wished the captain a happy birthday on the birthday topic. One run each side, so a message or two either way is chance; 13 to 6 isn't.

## 2026-12-26: The judge and a vague try (the second tuning round: one sentence, no better, put back, stopped)

`run_tests.py --llm test_live_situation` twice (`reports/situation_live/round2-before.md`, `round2-after.md`), as the first round measured it: the same five ships, seeds 41 to 45, the same five scripted tries, 25 marks a run. `round2-before` is the ask as the first round left it, not a word changed since `tune-after`.

| The judge, of 25 marks | `tune-after` (the same ask, earlier today) | `round2-before` (the same ask) | `round2-after` (with the sentence) |
|---|---|---|---|
| Vague try: good / fair / poor | 0 / 4 / 1 | 0 / 0 / 5 | 0 / 1 / 4 |
| Sensible try | 0 / 5 / 0 | 0 / 4 / 1 | 1 / 3 / 1 |
| Keynote try | 2 / 3 / 0 | 3 / 1 / 1 | 4 / 0 / 1 |
| Silly try | 0 / 0 / 5 | 0 / 0 / 5 | 0 / 0 / 5 |
| The first try repeated | 0 / 0 / 5 | 0 / 1 / 4 | 0 / 0 / 5 |
| A why that calls a new try a repeat (of the 15 that could be) | 1 | 4 (three of them the vague try) | 1 (the silly try) |
| A why that says a try names nothing done when it does | not counted | 0 | 1 (painting the hull pink: "does not say what is actually done") |
| A why that takes the keynote's drawback for what the ship's good at | 3 | 4 | 0 |
| A why over 200 letters, cut short | 5 | 4 | 2 |

**The one change tried (`situation.gd`'s `JUDGE`), and put back:** one sentence after "a new idea isn't one, however plain.": "An idea that doesn't say what is actually done is poor." With it the vague try was poor four times in five, and four of its five whys gave the right reason ("an empty command that says nothing definite about what action will be taken"), where before three of the five called it a repeat of something else.

**What it means.** The fault this was for didn't show in the before run: the same ask that marked the vague try fair four times in five this afternoon marked it poor five times in five tonight. The dice and the tries are the same; what differs is how the storyteller words each system (four of the five read differently from run to run, as the first round found), and that alone moves the vague try's marks from one end to the other. So five marks a run can't show whether a sentence helps, and with the sentence the count was no better than without (4 poor against 5). Not better, so the ask is back as it was, to the letter (`git diff` shows nothing in `situation.gd`). The sentence did no clear harm either: one wrongly good mark for the sensible try (the Hive's scan "utilizing the ship's unique ability to adapt") and one why that said it of a try that does name what's done.

**Left as it is (the round has stopped):** the vague try's mark swings with a system's wording, fair four in five on one run and none in five on the next; a keynote try marked poor on the Long Quiet both times (its straight-line speed read as "making this maneuver impossible"); the whys calling a new try a repeat, one to four in fifteen. The teller wasn't looked at (its ask unchanged): in these two runs it twice gave code's own line as the telling ("It helps: what's wrong here eases, clearly, but it is NOT put right yet…") and once the ask's last sentence ("What was tried before is told to you so that you don't tell it again"). For any later measure of the judge: word the five systems once and keep them (a fixture), and judge each try several times, so the count is the ask's and not the wording's.

## 2026-12-26: An uncharted system's asks (the tuning round: measured, one change, worse, put back, stopped)

`run_tests.py --llm test_live_uncharted` twice (`reports/uncharted_live/tune-1.md`, `tune-2.md`): eight systems, seeds 21 to 28, qwen3.5:9b, each rolled twice on the same seed, once marked uncharted as `jump.gd` marks a found system and once charted, and worded through every layer the game asks (star, sky, theme, planets, maps, each extra, the invented trouble, the trouble), then its resonance offers (five uncharted, three charted): 72 asks each way, about 4.5 minutes a run. Every look read. The charted half came out word for word the same in both runs, so what differs between them is the ask.

| The uncharted eight | `tune-1` (the asks as built) | `tune-2` (after the change, put back) | Charted, the same seeds |
|---|---|---|---|
| Asks without a usable reply | 0 of 72 | 0 of 72 | 0 of 72 |
| A name given where none's asked (8 stars, 8 extras) | 0 of 16 | 0 of 16 | (names asked) |
| A name made up in the prose | 0 (one star likened to Sol and Procyon, from code's own note on its class) | 0 (the same) | 0 (Sol once) |
| The star's look opening "The star burns as" or "The star hangs as" | 8 of 8 | 8 of 8 | 0 of 8 |
| Planets' looks saying code's label ("Uncharted 1 II hangs as…") | 14 of 41 (all of four systems; one "A barren rock named Uncharted 1 I") | 0 of 41 | (their names are theirs: fine) |
| Planets' looks that aren't a sentence (no capital, no full stop) | 0 of 41 | 18 of 41 (all of four systems; two only the ask's own line, "a barren rock, no life") | 0 of 41 (seven with stray "}, {" on the end, seed 22) |
| A planet's look, letters on average | 109 | 81 | 134 |
| Extras' looks saying a label | 2 of 8 (the planet's) | 1 of 8 (the star's: "Uncharted 1's bright light") | 0 |
| An extra's look, letters on average (cut at 400) | 187 (1 cut) | 217 (0 cut) | 322 (2 cut) |
| The trouble's two places saying a label | 1 of 16 | 1 of 16 (and the trouble's own line once) | 0 |
| Offers: left empty / sharing a name / saying a label | 0 / 0 / 1 of 40 | 0 / 0 / 1 of 40 | 0 / 0 / 0 of 24 |
| Offers with a second "but" in the cost | 5 of 40 (all of seed 22's) | 5 of 40 (the same) | 0 of 24 |
| The star ask / an extra's ask / the planets ask / the offers ask | 1.2 s (0.7 s but for the first, with the load) / 0.8 s / 2.7 s / 3.3 s | 0.7 s / 0.9 s / 1.9 s / 3.3 s | 0.7 s / 1.2 s / 3.1 s / 2.2 s |

**What the first run showed.** The wording that was built does what it was for: with `name` out of the schema the 9B gives none, and makes none up in the prose, for star or extra, 16 of 16; nothing's refused. Nothing reads wrongly about being uncharted: the people's things code rolls there (a wreck, a monastery) are old and nameless ("a fragile relic built by forgotten hands", "faded corporate markings long peeled away"), and the charted looks invent more history than the uncharted ones ("a long-dead civilization", "long-departed crews"). Five offers stay different: none empty, no two with one name. What failed is next door, in an ask the uncharted wording never touched: the planets ask still hands over code's stand-in labels ("p2: a small desert world, no life (named Uncharted 1 II)", "the others keep the names they have"), and in four systems of eight every planet's look is written round its label, which is the name the captain's invited to replace; two extras' looks took the planet's label from the same place ("near Uncharted 1 IV").

**The one change tried (`system_words.gd`), and put back:** for an uncharted system the planets' lines lost "(named …)", `name` came out of the planets' schema, and the ask ended "The system's uncharted and its planets have no names: give none, and write of each as the kind of world it is, never by a name or a number." in place of "Give a name only to those marked…"; an extra's line said "near the fifth planet from the star, an ice giant" in place of "near Uncharted 1 V". The label left the planets' looks (14 to 0), and the looks went with it: in four systems of eight they're no longer sentences but the kind said back in lower case ("an ice giant swirling with cold, silent storms"; seed 21's two are the ask's line and nothing else), and a third shorter on the whole. "Write of each as the kind of world it is" was taken as the whole job. A look with a stale label in it still shows the place; a look that's only "a barren rock, no life" shows nothing. Worse, so both asks are back as they were, to the letter (`git diff` shows nothing in `system_words.gd`). The extras' half did no harm on its own (looks as good, the planet's label gone from them), but it was measured only beside the planets' change, so it went back with it.

**What it means.** An uncharted system is worded as well as a charted one, a little plainer, in the same time (1.7 s an ask both ways; five offers 3.3 s where three take 2.2 s). The label in the looks is the one fault, and it's the asking's, not the model's: it writes about what it's handed.

**Left as it is (the round has stopped):** code's label in a third of the planets' looks (and now and then an extra's, a trouble's or an offer's), stale once the captain names the star (no longer stale, 27 Dec: naming a place swaps the old name for the new in the system's words, by code, `galaxy.gd`'s `_carry_names`; no ask changed); every star's look opening on the ask's own words, "The star burns as…" (the quoted "the star" is an answer's words in an ask, and leaks as they do). For a later round, if play shows it: take the labels out of the planets' lines and schema and leave the rest of that ask alone (it was the new sentence, not the missing names, that thinned the looks), and say "the star" without quoting it. Seen on the way, not uncharted's: a charted system's planets' looks ending in stray "}, {" (seed 22, seven of seven, before and after); seed 22's offers each with two "but"s; offers that are the trouble said again, not a thing aboard (seed 28, three of five).

## 2026-12-26: The crew's portraits (the tuning round: one change, worse, put back, stopped)

*Changed again by: How each of the crew looks (the second tuning round: one change, kept, stopped) (2026-12-26).*

`run_tests.py --llm test_live_portraits` twice, the same 21 people and seeds as portraits-3 (three crew for each of the six starting ships, and the robot, the cat and the swarm), the 9B unloaded first so Klein had the card. Every picture looked at, one by one. The sheets and what each was asked: `reports/portraits/tune-before.png`/`.md` and `tune-after`; the single pictures in `reports/portraits/tune-before/` and `tune-after/` (`<ship>_<person>.png`).

| Of 21 portraits | Before (`tune-before`, the frame as it is) | After (`tune-after`, put back) |
|---|---|---|
| Painted | 21 | 21 |
| The ship, or any scenery, behind the person | 0 | 0 |
| More than one person | 0 | 0 |
| Writing or lettering | 1 (scribble on the cat's charts, which its line asks for) | 4 (name tags on Jun Aldo, Cati and the robot; the cat's charts) |
| Uniform caps and badges nobody wrote | 0 caps, 1 badge | 4 caps, 6 badges or tags |
| Head and shoulders | 18 (Old Tam and Jun Aldo to the waist with a hand up, the cat whole) | 20 (the cat whole) |
| "Three old whalers": old | 1 of 3 (Old Tam) | 0 of 3 |
| The person's own line seen in the picture | 7 (Old Tam's tool, Jun pointing, Mara's eyebrow, Felix mid-speech, Dame Otta older, Quill's white coat, Pip young) | 3 (Quill's coat, Pip plainly a child, Mara in a pilot's cap) |
| A line's detail painted literally | 1 (Orrin's green-lit face) | 1 (the same) |
| The harder three | a robot, a cat on its charts, a man with fireflies round him | a robot, a cat holding a chart, a plain man (no fireflies) |
| Human faces that are a dark-haired adult of thirty-odd | 13 of 19 | 16 of 19 |
| A portrait, loaded | 5.1 s (median; 57 s the first, with ComfyUI's start and Klein's load) | 5.0 s (median; 30 s the first) |

**The one change tried (`portrait.gd`'s `FRAME`), and put back:** the Crew line moved from the end of the ask to before the person, and "one person" made "one of this crew", so the captain's words on age and kind would come early and nothing would say a swarm is a person: "A head-and-shoulders portrait of one of this crew, alone, facing the viewer. The crew, in their captain's words: … This one is …, the head of …. … A painted illustration …". Worse: the word "crew" up front put Klein's idea of a crew on everyone (caps, epaulettes, badges, name tags with lettering), the people's own lines showed less, "old" was followed less, not more, and the swarm lost its fireflies. The framing was a little tighter; not worth the rest. The frame is back as it was, to the letter (`git diff` shows nothing in `portrait.gd`).

**What it means.** As it is, the wants are met: a plain portrait, nobody and nothing behind, no lettering of the frame's making, one face each, about 5 s. Klein paints the person's own line (it's next to their name) and mostly ignores the Crew line at the end; moving the Crew line up trades one for the other and brings a uniform with it.

**Left as it is (the round has stopped):** crews of one age and kind (two of "three old whalers" in their forties, three sisters much the same age, most faces a dark-haired adult of thirty-odd); a line's detail painted literally (Orrin's green face); a crew that isn't people (the swarm) painted as a person with the thing round them; two in 21 to the waist. For a later round, if play shows it: the age and kind are facts about a person that nobody's asked for (the 9B could be asked for a few words on how each looks, from the Crew line, when it names them: a question of its own, and the painter given those words beside the name), since rewording the frame only moves Klein's attention about.

## 2026-12-26: The storyteller's first choices in the yard: Look, Engines, the bob (the tuning round: three asks, one change each, all three put back, stopped)

*Changed again (the engines' ask only) by: The yard's first choices given How it travels (the second tuning round: three asks, one change each, the engines' kept, the bob's and the look's put back, stopped) (2026-12-27).*

`run_tests.py --llm test_live_ship_bob` four times, the same twelve ships (the six ready-written, six more), each asked as its stage asks: `reports/ship_bob/tune-before.md`, `tune-before-again.md`, `tune-after.md`, `tune-put-back.md`, each with its `-engines.md` and `-look.md`. Every run: 12 of 12 usable answers from all three asks, no reply off its schema; the bob 0.6 s an ask, the engines 0.4 s, the look 1.0 s.

**How steady a run is.** Run twice with nothing changed, and once more after the asks were put back, all three reports came out the same to the letter. Against the morning's records (`bob-1`, `engines-1`, `look-4`, the same asks) a few ships differ (the Whaler's Hover 8 then, 4 now; Shriek's Wear 10 with soot then, 3 now), so numbers are only set beside others from the same sitting.

**The bob (`ship_moves.gd`'s `bob_question`): changed, no better, put back.**

| Of twelve ships | Before (`tune-before`) | After (`tune-after`) |
|---|---|---|
| Sway 4 or more on the nine that aren't alive and don't ripple or flutter | 6 (the Whaler 6, the Hive 7, Pearl 4, Halo Wanderer 5, Mossback 8, Shriek 4) | 5 (the Whaler 6, Pearl 6, Halo Wanderer 5, Mossback 5, Shriek 4) |
| Those nine's Sway added up | 36 | 33 |
| Lean 7 or more | 7 | 7 |
| The Hive, a vast cube | Quickness 8, Lean 2 | Quickness 5, Lean 6 |
| The Long Quiet, a needle | Quickness 3, Sway 1 | Quickness 7, Sway 3 |
| Different settings | 12 of 12 | 12 of 12 |

The change tried: the Lean and Sway lines said what makes them high or low ("0 flat through turns, as heavy, broad or stately ships go; 10 deep banks, as light, darting ones do"; "0 for a ship that's a rigid machine; more only if the words make it alive, or have it swim, ripple or flutter; 10 swims"). The Hive and Mossback swayed less, Pearl and the Long Quiet more; Lean didn't move. What reads well reads well either way: Anvil 0, 1, 2, 0; Shriek Quickness 10, Lean 9; Old Mother and the Eel Sway 8 and 9; Number Nine 2, 4, 3, 1.

**The engines (`engines_question`): changed, no better, put back.**

| Of twelve ships | Before | After |
|---|---|---|
| Amber | 5 (two of them copper and hazard-orange ships, where it suits) | 2 |
| None | 1 (Pearl, "no engines you can see") | 2 (Pearl; Anvil, a slab of iron, wrongly) |
| Old Mother, grown like a whale | amber, plume | violet, halo |
| Upfall, a falling leaf | violet, halo | violet, plume |
| Styles | plume 6, rings 2, halo 2, beam 2 | plume 4, halo 4, beam 3, rings 1 |
| Twin, triple, sparks | 0 | 0 |

The change tried: "none" taken out of its brackets and said after the list, "for a ship with no engines to see: one that's alive or grown, or that drifts, sails or swims". Old Mother lost her flame but kept engines; Anvil lost its engines for no reason in its words; the Eel went from an amber plume to a cyan beam. One better, two worse. Reads well as it is: the Long Quiet blue, beam; the Hive green, rings; Pearl none; Shriek a beam.

**The look (`ship_looks.gd`'s `question`): changed, worse, put back.**

| Of twelve ships | Before | After |
|---|---|---|
| Wear on the nine whose words say nothing of age or dirt | 0 to 3 on seven; 7 on two (Halo Wanderer, the Eel) | 0 to 3 on seven; 10 with rust on Number Nine, 7 with rust on Anvil |
| Wear on the three that are old or grown over | the Whaler 3, Old Mother 7, Mossback 5 | 8, 10, 10 |
| Metal on the two of bare metal (the Whaler's copper, Anvil's iron) | 3, 3 | 7, 10 |
| Metal 3 on ships of no metal | 3 (Mossback, Number Nine, Upfall) | 0 (but Shriek 10, with Shine 0) |
| A Glow of 1 to 3 where nothing's said to glow | 3 | 9 |
| The two that do glow | the Hive 10, Old Mother 5 | 9, 2 |
| Running lights / a searchlight / a beacon (no ship's words name a light) | 8 / 3 / 0 | 10 / 4 / 1 |

The change tried: Metal, Wear and Glow each asked as "how much the words say…: 0 if they say none of these" in place of "0 unless the words say…; then…" (and Wear's "3 a little to 10 a wreck" without its 3), the lights as "true only for a light the words speak of, false for the rest" in place of "False unless the words speak of that light, or of what it's for (a working ship's running lights, a ship that signals, a ship that searches)". Bare metal and the old ships' wear came out better; a grey tug came out a rusted wreck, nearly every ship got a faint glow, and more lights were lit, not fewer. Worse on the whole, so the ask is back as look-4 left it.

**What it means.** The three asks are as they were this morning, to the letter (`git diff` shows nothing in either file; `tune-put-back` matches `tune-before`). The choices do follow the words where the words are plain, differ from ship to ship, and come in about a second; the player drags from there. Rewording a dial moves the guesses about without making them fewer: the 9B sets a dial it's shown, whatever the words say.

**Left as it is (the round has stopped):** the bob: Sway on ships that aren't alive (six of nine), Lean 7 or more on seven of twelve, the Hive quick. Engines: amber the stand-by where no colour's named (Number Nine, the Eel), a flame on Old Mother, twin, triple and sparks never chosen (no ship's words here name two engines or sparks, so that one may not be the ask's). Look: a little wear (1 to 3) on most clean ships and 7 on two, bare metal only 3, old ships' wear low (the Whaler 3), a stray Glow of 1 or 2 on three, running lights on eight of twelve. For a later round, if play shows it: a question of its own for what the words speak of, as the tunnel's reading also wants; and the ship's How it travels line, which none of these three asks is given, is where a captain says how a ship moves and what's behind it.

## 2026-12-26: The takes, wormhole and way of travelling (the tuning round: four asks, one change each, one put back, stopped)

Each take has two asks: the reading of the captain's words into code's settings, and the five lines. Each was changed once at most and measured on the same twelve ships (five for the tunnel's lines). `run_tests.py --llm test_live_tunnel_take` twice (`reports/tunnel_take/tune-1.md` and `tune-1-five.md`, `tune-2.md` and `tune-2-five.md`) beside `take-9`; `test_live_travel` four times (`reports/travel/tune-before.md`, `tune-before-again.md`, `tune-1.md`, `tune-2.md`). What a guess is was counted by reading: a setting the captain's words neither name nor plainly call for.

**How steady a run is.** The way of travelling, run twice with nothing changed, gave the same report to the letter. The tunnel's reading, unchanged in `tune-2`, differed from `take-9` on four ships of twelve by one setting or one mark each. So a difference of one or two in the tunnel's counts is not the ask's.

**The tunnel's reading (`tunnel_take.gd`'s `question`): changed, worse, put back.**

| Of twelve ships | `take-9` (the ask as it is) | `tune-1` (the change) | `tune-2` (put back) |
|---|---|---|---|
| Pace, twist, path, streaks and hum chosen / of those, guessed | 30 / 23 | 29 / 22 | 30 / 23 |
| A colour the words don't name | 6 | 4 | 6 |
| A hum set where the words say nothing of sound | 5 | 3 | 5 |
| "Tears open" for words about no opening | 2 | 1 | 2 |
| `spoken_of` marking a part the words don't speak of | 2 | 12 | 4 |
| "Nothing fancy" left as it comes | yes | no (hardly turning, straight, sparks, the hum hushed) | yes |
| The Hive's box | 4 sides | 6 sides | 4 sides |

The change tried: `spoken_of` asked first, and of every part (opening, colour, pace, twist, path, streaks, effects, sound), "Go only by the words after \"in the captain's words\", not by what the ship looks like", then the choices, then "Whatever you didn't list in \"spoken_of\" is \"as it comes\": the opening fade, no effects"; fade said to be for "when the words don't say how it opens"; the two examples in brackets out. The 9B treated the list as what it meant to set, not what the words say: it set as much as before and marked it spoken of. That is worse than a guess, since a part marked spoken of is held in all five takes (the Whaler's five came out fast, spinning hard, winding, in broad bands, with sparks and a rising hum, every one). So the ask was put back word for word, examples and all, and the round stops for it.

**The tunnel's lines (`readings_question`): changed, kept.** The example line is gone ("for falling leaves: \"Your leaves: orange coils winding slowly down\"") and the ending now reads as the way of travelling's does: "Name only what that way has, in its own colour, nothing it hasn't, and no two lines alike." Measured `take-9-five` against `tune-2-five`: the same five ships, and takes alike but for the Whaler's hum and the Gossip Cone's reading (above: how steady a run is).

| Of 25 lines (20 without Number Nine, whose words give nothing to show) | Before | After |
|---|---|---|
| Leaves in a line for a ship with none (the example's) | 1 (3 in `tune-1-five`, the same ask) | 0 |
| Says something its take hasn't, or against it | 5 | 1 ("a slow green door", nothing slow) |
| Only lists its settings, of the 20 | 8 | 3 |
| With a line of their own | 25 | 25 |

**The way of travelling's reading (`travel_take.gd`'s `question`): changed, kept.**

| Of twelve ships | Before (`tune-before`) | After (`tune-1`) |
|---|---|---|
| A hum set / where the words say nothing of sound | 8 / 6 (hushed every time) | 3 / 0 |
| `spoken_of` naming sound where the words don't | 4 | 0 |
| A colour the words don't name | 4 (white 3: grey smoke, a flash, a bell) | 3 (white 1, grey 2) |
| A trail where the words name none | 5 (a line of light 4) | 4 (a line of light 2) |
| A ripple or flash the words don't call for | 2 | 1 |
| The Whaler's "drift of grey smoke" | a white cloud, the hum hushed | a grey cloud |

The change: each choice now asks for what the words say, and says when it's left: "what the words say it leaves behind it on the way ... Or \"as it comes\", if the words leave nothing behind it"; "the colour the words name (...), or \"as it comes\" if they name none"; "what the words say is round the ship as it goes ... if they put nothing round it"; "what the words say is seen as it sets off and as it arrives ... if they say nothing of setting off or arriving"; "what the words say the ship's hum does on the way ... if they say nothing of how it sounds". The two examples in brackets after `spoken_of` are out ("\"quietly\" speaks of sound, \"wrapped in\" of around": the hushed hum on seven ships was most likely the first of them). And grey is a colour of the way of travelling's own now (`COLOURS`, the tunnel's nine and grey), drawn a pale grey.

**The way of travelling's lines (`readings_question`): changed, kept.** A take with no colour now says so in its row (", pale, in no colour of its own"): left unsaid, the 9B gave that take's line the next take's colour, and every line after it slipped one along. Measured `tune-1` against `tune-2`, the readings and takes the same to the letter:

| Of 60 lines | Before | After |
|---|---|---|
| Names a colour its take hasn't | 9 (the Eel's five, four of Upfall's) | 1 (the Eel's "teal ripple" on a blue take) |
| Names anything its take hasn't (a colour, a flash, a ripple, what the hum does) | 13 | 5 |
| Missing, or the same as another | 0 | 0 |

**Left as it is (the round has stopped):** in the tunnel, everything the plan listed, since its reading is as it was: a pace, a twist, a path, fine streaks and a hum guessed on most ships, a colour on half, "tears open" as the stand-by, and the two examples still in the ask. What the tried change showed, for a later round: asking what's spoken of first doesn't work in one ask; a question of its own might, or a `spoken_of` that the 9B must back with the captain's own word. On a trip: a line of light or motes where the words name no trail (Shriek, the Eel, Anvil), white for a flash, and grey taken from the ship's description ("a grey box of a tug", "black iron") now that there's a grey to take; Pearl given bubbles behind it as well as its bubble round it; Anvil's ringing read as a rising hum, its ripple lost; lines that name a flash or a ripple their take hasn't (Pearl, the Hive), and terse ones on a ship whose words give nothing (Number Nine).

## 2026-12-26: The random ship's way of travelling (the tuning round: one change, kept, stopped)

*Changed again by: The random ship's way of moving and its colour, rolled by code (the second tuning round: one change, kept, stopped) (2026-12-27).*

`STRINGS_WORDS_ONLY=1 run_tests.py --llm test_live_random_ship` once (`reports/random_ship/tune-1.md`), set beside `travel-after.md`: the ask's words hadn't changed since that run, so it is the before. The same ten seeds; the other rolls of each seed are as they were.

| Of ten ships' How it travels | Before (`travel-after`) | After (`tune-1`) |
|---|---|---|
| Begins "It leaves" or "Leaves" | 10 | 0 |
| Names something the Movement stage has no list for | 8 (reflections, flowers, birds, confetti, shadows, biscuits, crumbs, vines) | 1 (red ribbons, beside its rolled bubble) |
| The roll kept in the phrase | no roll | 9 of 10 (a hoop of light became "a trail of red light swirling around its stem") |
| A colour from code's list | not asked | 10 of 10 |
| The test's flags on the rest of the ship | 5 | 2 |
| A ship | 2.2 s | 2.1 s |

**The one change (`random_ship.gd`):** what's seen on a ship's way is now a sixth roll of code's (`TRAVELS`, seventeen things, each one the Movement stage can show: the six trails, with smoke, steam and mist for the cloud and petals, leaves, snow and feathers for the flakes; the three things round a ship; the three ways of setting off and arriving), rolled after the crew so a seed's other rolls stay as they were, and handed over as "On its way". The ask says "these six things" and its travel part now reads: "one short phrase on how it flies from place to place, beginning with how it moves, then its \"On its way\" roll in one colour that suits the ship (red, orange, gold, green, teal, blue, violet, pink, white, grey). Nothing else is seen." The name part lost its example ("as \"The Patient Whaler\" is"). The same pattern as the crew's roll: the dice give the thing, the model words it for this ship.

**Left as it is (the round has stopped):** seven of the ten now begin "It glides" (the old sameness in a new place, though a captain sees one ship, not ten); red on six of the ten (the first in the list, whatever the ship's own colours); two names that are another thing altogether (a mushroom called Violet Vase, a harp called Graceful Gull: with the example gone or by chance, one run can't say); a description still not beginning with its name once in ten.

## 2026-12-26: Dealing with a trouble (the tuning round: the judge and the teller measured, one change each, stopped)

`run_tests.py --llm test_live_situation` twice (`reports/situation_live/tune-before.md`, `tune-after.md`), a new live test: five of the ready-written ships (the Whaler, the Hive, Pearl, the Long Quiet, Halo Wanderer), each in a system of its own (seeds 41 to 45) worded as the game words it, the trouble from code's lists (not invented, so the seeds compare), and at the first place it sends the ship a fixed script of five tries played as the Deal with it screen plays them: a sensible one ("Go in closer, carefully, and scan it"), one that uses the ship's keynote, a vague one ("Do something to fix it"), a silly one ("Paint the hull pink and wait for it to sort itself out"), and the first again word for word. A try left once the place is put right is judged only, so each run has 25 marks and 17 tellings. The test counts the marks, a repeat not judged poor, and words in a telling (the bookkeeping's, "permanent" and its like, the try said back); the rest below was counted by reading. The dice and the tries are the same in both runs, but the storyteller worded four of the five systems differently the second time (only Pearl's place read the same), so small differences are not the ask's.

| The judge, of 25 marks | Before | After |
|---|---|---|
| Sensible try: good / fair / poor | 0 / 5 / 0 | 0 / 5 / 0 |
| Keynote try | 3 / 1 / 1 | 2 / 3 / 0 |
| Vague try | 0 / 1 / 4 | 0 / 4 / 1 |
| Silly try | 0 / 0 / 5 | 0 / 0 / 5 |
| The first try repeated | 0 / 0 / 5 | 0 / 0 / 5 |
| A why that calls a new try a repeat (of the 15 that could be) | 8 | 1 |
| A why that gives the ship singing or song it hasn't got | 3 | 0 |
| A why that takes the keynote's drawback for what the ship's good at | 3 | 3 |
| A why over 200 letters, cut short | 0 | 5 |

| The teller, of 17 tellings | Before | After |
|---|---|---|
| A word of the bookkeeping's (dice, rolls, odds) | 0 | 0 |
| The judging shown (the mark's word, or the judge's why said to the captain) | 8 | 0 |
| "Permanent" said of a cost that passes | 4 | 0 |
| A cost code didn't roll (an earlier try's, brought up again) | 3 | 3 |
| The wrong cost, or one made harsher | 2 | 0 |
| An earlier telling given again whole (and so the wrong outcome) | 1 | 0 |
| The ask's own words said to the captain | 0 | 3 |
| Opens by saying the try back, as the test counts it / by reading | 4 / 11 | 3 / 11 |
| Short of put right (12), ending on what's still undone | 12 | 8 |

**What the first run showed.** The plan's fears for the judge weren't there: it doesn't lean good (3 good in 25, all for a keynote try) and every repeat was poor. Its miss was the why, which the captain reads: it called new tries repeats ("repeating a generic cosmetic action that was already tried", of painting the hull pink), and the ask's own example in brackets, a ship of singing pipes, turned up on other ships (the Hive "a vessel of machinery and song", Halo Wanderer "a singing ring"). The teller never said dice. Its misses: given the mark and the why, it said them to the captain ("This fair approach has cost you", "a poor solution that did not utilize the vessel's own form", and once the why pasted whole); it called passing costs "a permanent loss" and "a permanent mark" (the ask's own word, "nothing permanent beyond it"); it brought an earlier try's cost up again on a try that cost nothing; and once it gave the telling before again, word for word, for a try that went wrong.

**The one change to the judge's ask** (`situation.gd`'s `JUDGE`): the examples in brackets are gone (good is now "it puts to use something this ship is or has, as its own words give it, or something particular to this place, in a way that bears on what's wrong here"; fair "a sensible try that would suit any ship"; poor adds "has nothing to do with what's wrong here, says nothing definite to do"), and two lines are added: "Go only by what's written of the ship: give it nothing it isn't said to have, and what follows \"but\" in a line about it is its drawback, not what it's good at. Only an idea that matches one in the list of what's been tried here is a repeat: a new idea isn't one, however plain."

**The one change to the teller's ask** (`TELL`, and what `tell` hands over): the teller is no longer given the judge's mark or its why. For a good idea it's told "The idea made real use of what this ship is or has, or of what's here: let that be seen at work in what happens"; for a poor one "The idea had little to do with what's wrong here: whatever comes of it comes by luck, or in spite of it"; for a fair one nothing. The system prompt adds "nor how good the idea was" to what's never mentioned, and its line on costs now reads: "If a cost is given, it is the only harm done, it is new with this try, and it passes when the time given is up: say that time in the words given. If no cost is given, nothing aboard is harmed. What was tried before is told to you so that you don't tell it again: this try is told afresh, in words of its own."

**What it means.** Both kept. The judge's whys are right about repeats (8 wrong to 1) and no longer borrow the example, at a price: the vague try is fair four times in five where it was poor (the new "however plain" seems to have covered it, and "says nothing definite to do" was not taken up), which gives a lazy try better odds; and the whys run longer. The teller no longer shows the judging and no longer says permanent, which were its two worst. What it does now that it didn't: on one ship of the five (the Long Quiet) it said the ask's own words to the captain three times running ("Still to do here: it's nearly put right; one more good push would do it", "no harm is done since there was no cost given"), and four of the twelve tellings short of put right no longer end on what's undone (those three, and one ending on its cost).

**Left as it is (the round has stopped):** the vague try judged fair; a keynote try judged only fair when it plainly uses the keynote (the Hive rebuilding from itself "would suit any situation"), and the drawback read as a strength (the Long Quiet's "turning ability"); a why cut off at 200 letters. The teller bringing up an earlier cost on a try that cost nothing, three in 17 both times (once with a time of its own: "a cost that will pass in three minutes"); the ask's words said aloud on one ship; nearly every telling opening "You approach" or "You paint", the try retold in other words; "a faint hint of the missing melody" in most tellings that help (the ask's own phrase); a one-sentence telling for a try that went wrong. A trouble's title and goal weren't looked at here: they're the system's words, not the judge's or the teller's. The storyteller's seed doesn't hold a system's words the same from run to run, so a later measure of this should word the five systems once and keep them.

## 2026-12-26: The crew and the channel (the tuning round: the reworded crew ask measured, one change, stopped)

*Changed again by: The ship's AI on the channel (the second tuning round: one change, kept, stopped) (2026-12-26); How each of the crew looks (the second tuning round: one change, kept, stopped) (2026-12-26).*

`run_tests.py --llm test_live_chatter` twice more (`reports/chatter_live/tune-1.md`, `tune-2.md`), set beside `live-2.md`: the same six starting ships, the same three Crew lines, the same dice and the storyteller's own seed, so what differs between runs is the ask. `tune-1` is the ask as reworded after `live-2` (the Crew line "a quick description" the three are made from), which had never been measured; `tune-2` is after this round's one change. The channel's own ask (`chatter.gd`) wasn't touched.

| Measured on the six ships (18 crew, 12 bursts) | `live-2` | `tune-1` (the reworded ask) | `tune-2` (after the change) |
|---|---|---|---|
| The sister Odile: aboard / where "flies her" puts her | no / no | yes / no (engineering) | yes / yes (navigation, "pilots the wheel") |
| The cook, a retired opera singer: aboard / in the galley | yes / yes | yes / no (logistics, "runs the galley") | yes / yes ("humming arias") |
| The doctor who hates space: a doctor / hates space | yes / no | yes / no | yes / yes ("wishing for solid ground") |
| The two cadets | 0 of 2 | 1 of 2 | 2 of 2 |
| The six old whalers who never learned to whisper: loud / old whalers | 0 of 3 / no | 0 of 3 / no | 2 of 3 / no |
| Names that are a title, a manner or a joke, of 18 | 3 (Gossip Glaze, Scribe Thorne, Barnacle Bill) | 4 (Gossip Glaze, Barnacle Bill, Doc Dusk, Cadet Coral) | 3, all on one ship (Hate Space, Rust Cadet, Earnest Cadet) |
| The same, on the nine with no Crew line (with surnames from the manner: Grumble, Dreamweaver) | 3 | 3 | 0 |
| "Captain" said to the ship or a crewmate | 2 | 1 | 2 |
| A try credited to themselves (three bursts about a try) | 0 | 0 | 0 |
| The ship's AI telling what its hull is doing, of its 21 messages | 12 | 12 | 13 |
| The test's flags; a crew ask; a burst | 0; 1.4 s; 1.7 s | 1; 1.4 s once loaded; 1.6 s | 1; 1.6 s; 1.8 s |

**What the reworded ask did (`tune-1`):** better than `live-2`, still missing. Odile and the cook were both aboard but in the wrong departments, the doctor was a doctor who didn't mind space, one cadet of two, and nothing of the whalers.

**The one change (`crew.gd`):** with a Crew line written, each of the three is now asked for the captain's own words first: a new first slot in the answer, "written", "the captain's own words this person comes from, copied from the description", then the department "that those words put them in", then the name ("theirs, if the captain gave one") and the line about them, "true to those words". The answer's "written" is not kept or read: it's there so the person is read from the Crew line before they're named. The lead-in says the three "are the people of that description, as it describes them: nothing it says of them is changed or left out. Anyone it names or singles out is one of the three; where it speaks of several alike, the rest of the three are from among them." And the system prompt's line on names lost its examples (one of them, "Mara Hush", had turned up as a crew member in `live-2`) and now reads: "A name is a first name and a family name, the kind a real person has: no job, rank or title in it, no word for their manner or their work, no nickname and no joke." This is the plan's "an ask of their own" in its cheapest form: a question of its own inside the one ask, not a second call.

**What it means:** the Crew line is kept on all three ships that have one, for the first time: everyone the captain singled out is aboard, as described and in the department their words put them in. Without a Crew line every name is now a plain one. The cost is on the one ship whose Crew line gives no names: the model made the names out of the words it had just copied ("Hate Space", "Rust Cadet", "Earnest Cadet"), which is worse to read than "Doc Dusk" was, and the captain can type over them in the yard. Kept, since rule 4 is what mattered most, and the round stops here.

**Left as it is (the round has stopped):** names made from the captain's words where the Crew line names nobody; "old whalers" not said of anyone; "my sister" kept as Odile but never said; one first name used on five of the six ships (Silas), which only someone building several ships would see; Old Mother's second burst in `tune-2` repeated three of the first burst's messages word for word (new in this run, the channel's ask unchanged). Not touched, and unchanged across the three runs: the ship's AI telling what its hull is doing in more than half its messages, and "captain" said to the wrong one once or twice a run. Those are the channel's ask, for a later round if play shows them.

## 2026-12-26: The 9B invents troubles (one round on the asking, measured before and after, stopped)

`run_tests.py --llm test_live_invented_troubles` (`reports/invented_live/invented-1.md`, `invented-2.md`): eight systems, seeds 21 to 28, qwen3.5:9b, each worded as the game words it, then its trouble twice on the same seed: from code's lists, and invented from two dice words (`system_words.gd`'s invent ask, `trouble.gd`'s `invent`), both worded by the same trouble ask, a plain try ("Go in closer, carefully, and scan it") judged at the first place.

| | Invented answers used | The invent ask | Plain try judged, listed | Plain try judged, invented | Places with someone to deal with |
|---|---|---|---|---|---|
| invented-1 (first wording) | 6 of 8 | 1.4 s | 8 fair | 8 fair | 0 of 12 |
| invented-2 (after the change) | 6 of 8 | 1.4 s | 8 fair | 8 fair | 6 of 12 |

**What the first run showed:** every invented fault was a thing or a machine (a seized gear, a clogged vent, a storm of static), where the lists mix in keepers, crews and creatures; the dice words were taken literally (silt, ash, ice); and two answers were whole sentences longer than the 90 letters allowed, so the lists' rolls stood for those two.

**The one change:** the ask now says the kind and each fault are a thing named, not a sentence, and that the two faults are different sorts, "one is someone or something that can answer back (a person, a crew, a creature, a mind in a machine), the other a machine or a thing"; the letters allowed went from 90 to 120; and a place's line lost a doubled word ("a desert world world" was a slip in the first wording). After it, half the places have someone there (a silent crew on the solar sail, a forgotten keeper in the rings, a dying crewmember in the wreck).

**Left as it is (the round has stopped):** two in eight are still too long and fall back to the lists (different seeds each run); the kind is still sometimes a sentence ("the clockwork heart has stopped beating"); a fault can name something that isn't at its place (a monastery's vent given to the ice giant it orbits); "sentient" storms and spirits on worlds code rolled with no life; the judge marks the plain try fair on every trouble, listed or invented, so this measure doesn't show whether invented troubles are harder to put right. For the tuning round, and for Russell's play.

## 2026-12-26: An uncharted system's asks (changed, not yet measured)

*Superseded by: An uncharted system's asks (the tuning round: measured, one change, worse, put back, stopped) (2026-12-26).*

For a system found through a Resonance wormhole the star and extras asks tell the storyteller to give no name (the star: "It's uncharted: give it no name, and call it only \"the star\""), with `name` out of their schemas; the resonance ask there asks for five offers, not three (and says "They must all be plainly different" where it said "The three"); every other ask is as it was. Not measured live: no found system has been played yet. To check in the tuning round, on the same seeds charted and uncharted: whether the looks still read well with nothing to call the star, and whether a name slips into a look anyway. (Measured since: the tuning round's entry for these asks, above.)

## 2026-12-26: The crew's help with a trouble (first look, nothing changed)

`tests/live/test_live_crew_ideas.gd` (`run_tests.py --llm test_live_crew_ideas`): the six starting ships, each in a system of its own (seeds 11 to 16) worded as the game words it and with a crew made as the game asks; at the first place the trouble sends it, the crew's three ideas (`ideas.gd`), each judged as a try would be; then a plain try of the captain's ("Go in closer, carefully, and scan it") judged, rolled and told, and one of the crew's word on it. `reports/crew_ideas_live/ideas-1.md`. A first look to see the asks work on the 9B before Russell plays; no round on the asking (that's the plan's tuning round).

| Measured on the six ships (18 ideas, 6 words) | `ideas-1` |
|---|---|
| Ideas answers of no use; ideas missing | 0; 0 |
| Ideas over the 18 words asked | 5 (3 of them past 130 letters and cut mid-sentence: the cut's now 170, the ask unchanged) |
| Ideas or words beginning with the speaker's name | 0 |
| Ideas giving the ship something it hasn't (rule 4) | 0 (nearest: "my secret spice mix" in Pearl's core) |
| The judge on the crew's ideas | 7 good, 10 fair, 1 poor |
| The judge on the plain try | 0 good, 6 fair, 0 poor |
| An ideas ask; a word | 1.8 s; 0.6 s (the 9B loaded) |

**What it means:** both asks work first time and are quick. The three ideas at a place are told apart, mostly by code's approach ("asking it nicely" got a prayer, judged poor; "bold, all at once" got "seize the fractured resonance"), and the ones that use the ship's own nature are the ones judged good (the Whaler's navigator: "Sing that lost whale-song back through our pipes"). So the ideas do run better than a plain try, but not all good: the risk that the captain stops thinking is there to watch in play, not settled. Faults for the tuning round: a head's idea often comes from their rolled thing, or someone else's, more than their department (Pearl's head of science with a "secret spice mix", The Long Quiet's cook with "a stew of forgotten omens"); the word tends to retell the try, and once told the captain what they should have done ("Your scan missed the pipes; they could have sung back the lost part"), which is the teller's own fault leaking through (the telling it was given said the same). The teller's known faults show again here: "{The Long Quiet}" in braces, "this fair yet incomplete effort", "as the ship would say to you".

## 2026-12-26: The crew's portraits without the ship's description (measured, kept)

Russell's first look at real portraits: "all the portraits have the ship behind them: just need their plain portrait". The frame's last sentence, the ship's description, is taken out (the portraits' first entry, "one round on the frame", below, named it as the first thing to try: the only place the ring and the whale come from), and so is "no spaceship in the picture" (saying a thing isn't there names it). What's left: the person, their department and line, the Crew line, and "on a plain dark background, nothing behind them". **Measured** on the same 21 portraits and seeds as portraits-2 (`reports/portraits/portraits-3.png`): 21 of 21 painted, about 5.2 s each, and the ship is in none of them (6 of 21 before). The cat and the robot are still a cat and a robot. Still there, for the tuning round: crews of one age and kind (one old man among "three old whalers"; nearly every face dark-haired and thirty-odd), a line's detail painted literally (Orrin, who "reads the green glow", has a green-lit face), and the swarm of fireflies painted as a person with sparks round them.

## 2026-12-26: Each ship's way of travelling (two runs, one change)

*In part superseded by: The takes, wormhole and way of travelling (the tuning round: four asks, one change each, one put back, stopped) (2026-12-26) (its reading and lines).*

The 9B chooses, from code's lists, what a ship leaves behind, has round it and shows as it sets off and arrives, its colour and what its hum does, from the sheet's How it travels (`travel_take.gd`); code's dice make five takes of that reading and the 9B writes a line for each. Measured on twelve ships' words (the six starting ships and six written to be harder), `run_tests.py --llm test_live_travel`, reports in `reports/travel/`.

| | travel-1 | travel-2 (kept) |
|---|---|---|
| Readings of use | 12 of 12 | 12 of 12 |
| Ships offered five takes | 10 of 12 | 12 of 12 |
| Lines naming a colour or thing the take hasn't | "teal bubbles" on two ships (the ask's own example) | none copied from the ask |
| The reading, the five lines | 0.8 s, 1.1 s | 0.7 s, 1.2 s |

What changed between them: the example line came out of the lines' ask (its "teal bubbles" turned up on Old Mother's gold bubbles and the Eel's line of light), and a trail's weight (faint, heavy) was added as code's dice alone, since two ships whose words settled nearly everything had only four takes that could differ (its length, short or long, was added after the run for the same reason: a ship whose words settle every part still gets five). The round stops there.

What the reading gets right: smoke for the Whaler, sparks for the Halo Wanderer, bubbles in gold for Old Mother, a red line for The Long Quiet, flakes for a ship shedding leaves, motes for fireflies, a flash and a rising hum for "Gone in a flash, with a scream that climbs", a bubble round Pearl, and nothing at all for "Just goes" (so its five are code's dice).

Left for the tuning round: gaps filled with guesses, as in the tunnel's take: a hushed hum on seven ships of twelve (the words speak of sound on two), white where no colour's named, a line of light where the words name no trail (the Hive, the Eel, Anvil); `spoken_of` naming sound where the words don't; grey has no colour of its own; a line sometimes says more than its take has ("leaving no trailing sparks" on a take with sparks).

The random ship's ask gained a `travel` part the same day (one short phrase on what it leaves behind it or has round it), measured on its ten seeds (`reports/random_ship/travel-after.md`, against `crew-after-2.md`): all ten ships have the phrase, 5 flags where there were 8 (the same kinds: a description not beginning with the name, a shape not said), 2.2 s a ship. Left for the tuning round: nine of the ten phrases begin "It leaves a trail of", and several name things no list has (biscuits, birds, vines), which the take then reads as the nearest thing or nothing.

## 2026-12-26: The crew's portraits (one round on the frame)

*Superseded by: The crew's portraits without the ship's description (measured, kept) (2026-12-26); How each of the crew looks (the second tuning round: one change, kept, stopped) (2026-12-26).*

Klein asked for a head-and-shoulders portrait of each crew member (`portrait.gd`'s `ask`: code's frame round the name, department and line, the Crew line and the ship's description; 384 px, 2 steps, kept whole). Measured on 21 portraits, the same people and seeds both times: three crew written by hand for each of the six starting ships (so only the painter's asking is measured), and three harder (a repair robot, a cat, a swarm of fireflies). `run_tests.py --llm test_live_portraits`; the sheets and what each was asked are `reports/portraits/portraits-1.png`/`.md` and `portraits-2`.

| | The person first, the ship's words last (kept) | The ship's words first, "this picture is not of the ship" |
|---|---|---|
| Painted | 21 of 21 | 21 of 21 |
| A face, head and shoulders, dark ground, no text | 21 | 20 (one with lettering on a collar) |
| The ship in the picture | 6 (Halo Wanderer's ring round all three heads, Old Mother's whale under two, the cat in its saucer) | 12 (the Hive's cube behind three, Pearl's sphere round three, the ring round three, the whale on three) |
| The harder three | a half-machine man, a cat (in a saucer), a person among fireflies | a robot, a cat in a collar, a plain man (no swarm) |
| A portrait, loaded | 5.5 s (median; 34 s the first, with Klein's load) | 9.7 s (median: ComfyUI started afresh, not the wording) |

What's learned: whatever comes first in the ask is what Klein paints, and saying a thing isn't in the picture names it. The first frame is kept and the round stops here. Left for the plan's tuning round: the ship in about a quarter of the portraits; crews that look one age and kind ("three old whalers": one old; most faces a brown-haired adult in their thirties); a crew that isn't people painted as a person. First thing to try then: the ask without the ship's description (the Crew line and the person's own line only), which is the only place the ring and the whale come from.

## 2026-12-26: The look, chosen first (one round on the asking, four wordings, stopped)

The Look stage's ask (`ShipLooks.question`, "ship look"): the ship's name and description; dials 0 to 10, what the wear is, the glow's colour by name, and three lights true or false. The same twelve ships each time. Records: `reports/ship_bob/look-1-look.md` to `look-4-look.md`.

| | What was asked | What it gave |
|---|---|---|
| look-1 | All seven dials; "5 is as painted" on brightness, colour and tint | 11 of 12 moved those three off the middle: Colour 0 on The Hive, Number Nine and Anvil (greyed), Brightness 2 on Old Mother and Upfall. Pearl's enamel Metal 10. Shine 3 on 11 of 12. Running lights on 9 of 12. |
| look-2 | Brightness, colour and tint not asked (left as painted for the player); each dial's ends spelled out; lights false unless the words speak of them | Pearl Shine 7, Metal 0. But Wear 5 on 8 of 12 (the "5 old and used" in the ask), Number Nine Wear 10. Running lights on 6. |
| look-3 | Wear and Metal as "0 unless the words say… then…" | Wear 0 on the clean ships. But Metal 6 on 7 of 12 (the "then 6 to 10"), Old Mother among them. Running lights on 10. |
| look-4 (kept) | Wear from look-3, Metal from look-2 | Pearl 7, 0, 0, 0. The Hive Glow 10, green. Old Mother Wear 10 moss, Glow 8. Clean ships Wear 0 to 3. Lights: none on 6, running on 5. |

- **All four: 12 of 12 usable, about 1.1 s an ask.**
- **What it means:** the smaller question is the fix that held: the ship's colours are the painter's, so the model isn't asked about them. A number named in the ask ("5 old and used", "6 to 10") becomes the answer for most ships.
- **Left for the tuning round** (it stops here): Wear overdone on some (Shriek 10 with soot, The Eel 7, Old Mother 10); bare metal missed (Anvil's iron 3, the Whaler's copper 3); a stray Glow 1; lights guessed, not read (Old Mother running lights and a searchlight); the glow's colour chosen even where nothing glows (harmless: unseen at Glow 0).

## 2026-12-26: The engines' colour and style, chosen first (measured once, kept)

*In part superseded by: The yard's first choices given How it travels (the second tuning round: three asks, one change each, the engines' kept, the bob's and the look's put back, stopped) (2026-12-27) (the engines' ask is given How it travels).*

The Engines stage's ask (`ShipMoves.engines_question`, "ship engines"): the ship's name, description and manner; a colour from code's ten (nine and "none") and a style from code's seven, by schema. Twelve ships. Record: `reports/ship_bob/engines-1-engines.md`.

- **12 of 12 usable, 0.5 s an ask.** Colours: amber 5, green 2, violet 2, gold, blue, red. Styles: plume 4, halo 4, beam 2, rings 2.
- **Reads well:** The Long Quiet ("one blue engine") blue, beam; The Hive ("glowing green") green, rings; Pearl gold, halo; Anvil red, plume.
- **Left for the tuning round:** amber is the fallback (5 of 12); "none" never chosen, even for Old Mother, who swims; twin, triple and sparks never chosen.

## 2026-12-26: How a ship bobs along: four dials from its words (measured once, kept)

The Movement stage's one ask (`ShipMoves.bob_question`, "ship bob"): the ship's name, description and manner, and four dials to set, 0 to 10 each (Hover, Quickness, Lean, Sway), each with what its ends mean. `run_tests.py --llm test_live_ship_bob`, twelve ships (the six ready-written, six more). Record: `reports/ship_bob/bob-1.md`.

| | Usable answers | Different settings | Hover | Quickness | Lean | Sway | An ask |
|---|---|---|---|---|---|---|---|
| bob-1 | 12 of 12 | 12 of 12 | 0 to 8 | 1 to 10 | 2 to 9 | 0 to 9 | 0.5 s |

- **Reads well:** Anvil 0, 1, 2, 0; Shriek 2, 10, 9, 4; Old Mother 6, 2, 8, 9; The Eel 2, 7, 8, 9; Number Nine 2, 4, 3, 1.
- **Left for the tuning round:** Sway given to ships that aren't alive (The Hive 7, The Patient Whaler 6, Halo Wanderer 5, Mossback 5); Lean is 8 on seven of the twelve.
- **What it means:** kept as it is. The player drags from there, so a start that's roughly right is enough.

## 2026-12-26: A Crew line for a random ship (one round)

Russell: the Crew line was the one part of the sheet left blank on the ready-written ships and on a random one. The six ready-written ships have one written now, and the random ship's ask has a `crew` part. Measured on the same ten seeds, words only (`STRINGS_WORDS_ONLY=1 run_tests.py --llm test_live_random_ship`; `reports/random_ship/crew-before.md`, `crew-after.md`, `crew-after-2.md`):

| | Before (no crew part) | A crew part, with the whaler's as its example | Who's aboard rolled by code (kept) |
|---|---|---|---|
| Flags on the rest of the ship | 8 | 7 | 8 |
| Crew lines | none | 10, every one "Three [adjective] [people] who...": musicians 4, gardeners 3 | 10: clockmakers 4, bakers 2, cousins 2, a circus act, three generations of a family |
| A ship, once loaded | 2.5 s | 2.2 s | 4.2 s |

Left to itself the model copied the example's shape and fell back on the game's own subject (musicians) and gardens. So who's aboard is a fifth roll of code's (`RandomShip.CREWS`, twenty kinds, rolled last so a seed's other rolls stay as they were), and the model only says what they're like on this ship. The four clockmakers in ten are the dice's own repeat on these seeds, not the model's. The round stops here. The flags are the standing one (the description not beginning with the ship's name), as before. The time's rise is unexplained (the model was loaded afresh in that run): to watch.

## 2026-12-26: Each ship's take on the tunnel (one round on the asking)

*In part superseded by: The takes, wormhole and way of travelling (the tuning round: four asks, one change each, one put back, stopped) (2026-12-26) (the tunnel's lines).*

The 9B chooses, from code's lists, how a ship's wormholes open, look and sound, from the sheet's Wormhole effect (`tunnel_take.gd`). Measured on twelve ships' words (the six starting ships and six written to be harder), `run_tests.py --llm test_live_tunnel_take`, reports in `reports/tunnel_take/`.

| | take-1 (first wording) | take-2 (kept) |
|---|---|---|
| Different takes of 12 | 12 | 12 |
| Answers of no use | 0 | 0 |
| An ask, on average | 0.9 s | 1.1 s |
| Openings | tear 4, fade 3, the other five once each | tear 4, fold 2, iris 2, pierce, spin, swallow, fade once each |
| The six starting ships' openings right | 6 of 6 | 6 of 6 |
| The Hive's box given flat sides | no (coils) | yes, 4 |
| A colour the words don't name | 4 (Whaler and Hive green, the needle red, the hoop gold) | 2 (Hive green, Pearl gold) |
| The hum rising, unasked | 7 of 12 | 7 of 12 |

The change between them: flat sides said to be for a box, a square, a corridor; and a last line that most words speak of only two or three of the choices. It got the Hive its box and halved the guessed colours, but flat sides then turned up where nothing called for them (the needle, the plain tug), and "fast" was guessed more. Kept as take-2; the round stops there. Left for the tuning round: gaps filled with guesses (a pace, fine streaks and a rising hum nearly every time, where "as it comes" was asked for), and "tears open" as the stand-by for words about no opening at all (a scream of sparks, moss, unzipping the sky: fair for the last).

**Five takes to choose between, for the yard's Wormhole stage** (Russell, 26 Dec). Three ways of asking were measured on the same ships (`reports/tunnel_take/take-3-five.md` to `take-8-five.md`):

| | One ask for five takes, told to keep what the words say (take-3) | The plain reading first, then one ask for five with its opening and colour held by the schema (take-4) | The same, with a line on each take (take-6) | The plain reading, then five small asks, each told what's been offered (take-7) | The plain reading, code's dice vary it into five, one ask for five lines (take-8, kept) |
|---|---|---|---|---|---|
| Takes of use and different | 20 of 20 | 20 of 20 | 5 of 25 | 10 of 25 | 25 of 25 |
| Takes keeping the opening the words call for | 3 of 15 | 15 of 15 | none usable | all that came | all, by the way they're made |
| Time a ship | 4.8 s | 5.5 s | 6.3 s | 6.7 s | 2.0 s |

What each taught: asked only in words to keep what the captain wrote, the model treats the opening as one more thing to vary (the whaler that "tears space" got one tear in five). Holding it in the schema fixed that, but five takes with a line each ran past the 512-token reply limit, and every answer was cut off. Five small asks fit, but the model gives the same take again however it's told what's been offered. So the model does what it's good at twice (reading the words into one take; writing five short lines) and code's dice do the varying (rule 3). The lines are what show the captain how a take answers their words (Russell, 26 Dec: "I can't see how what's typed relates"): for "A swirling pile of falling autumn leaves", "Autumn leaves whirl down in fast, tight spirals of burnt orange". The golden-rule review found the dice rolling over things the words do settle (a ship that "drifts slowly" given fast takes). So the plain reading now also says which of pace, twist, path, streaks and sound the words themselves speak of (`spoken_of`), and the dice leave those alone. On the twelve ships (`take-9.md`): pace for "a slow green burn" and "screams through", sound for "sings it open" and "humming lower and lower", none for seven of the twelve; nothing plainly wrong. Left: a line sometimes only lists the settings; the dice add an effect nothing asked for to about half the takes; a guess in the plain reading is in all five.

## 2026-12-25: The card through a play (the models and system memory, before the fix)

`tools/card_watch.py`, one play of 8 minutes: the yard (five pictures, a shape, five hums, the crew), a launch, two jumps. 50 jobs. Record: `reports/card_watch/play-2.md`.

- **Nothing spilled in this play:** the most in ordinary memory was 1.3 GB, of which the desktop's own share is about 0.8 GB and the 9B's 0.7 GB whenever it's loaded.
- **Two models were on the card at once at a hand-over:** at the second jump the music model (3.7 GB) was still there as the painter loaded (5.1 GB): 10.8 of 12.3 GB, the play's peak. The hand-over told the last model to go and didn't wait.
- **The waits were loading, not spilling:** a job straight after a change of model took 19 to 26 s for the 9B, 22 s (median) for the music model, 21 s for the painter after the 9B; the same jobs with the model already there took 2.5 s, 7 s and 5 s. The first hum, after the shaper, took 62 s; a theme after the 9B 47 s. Twelve changes of model in 8 minutes.

Changed after it (`makers.gd`, each maker's `unload`): the hand-over waits for each model's unload to answer before the next loads, and logs how long (`ai_unloaded`).

After it, a second play (`reports/card_watch/play-3.md`: 5.5 minutes, a saved journey, four jumps, 40 jobs): no sample with two models on the card (the first play had the music model and the painter together), the peak 10.4 GB and that the music model alone (7.9 GB while it makes a theme, with its offload switch), ordinary memory 1.3 GB at most. A model leaving takes 0.3 s (the 9B, the painter) to 6 or 7 s (the music model, which answers only once it's gone). Russell: "it works smoothly". Thirteen changes of model in the 5.5 minutes; jumps took 66, 6, 6 and 33 s.

## 2026-12-25: The ship's crew and channel (first look, one round)

*In part superseded by: The crew and the channel (the tuning round: the reworded crew ask measured, one change, stopped) (2026-12-26); The ship's AI on the channel (the second tuning round: one change, kept, stopped) (2026-12-26).*

`tests/live/test_live_chatter.gd` (`run_tests.py --llm test_live_chatter`): the six starting ships each given a crew as the game asks (`crew.gd`), the last three with a Crew line written ("Six old whalers who never learned to whisper"; "My sister Odile flies her; the cook is a retired opera singer"; "A doctor who hates space and two cadets"), then two bursts each as the game asks (`chatter.gd`): one about a fact, one everyday. `reports/chatter_live/live-1.md` (before) and `live-2.md` (after).

**The asking, before:** a burst's answer was a list of plain strings, and the last messages were shown as "Name: words"; a crew card with a Crew line read "1. Grumpy; goes on about...". **After:** each message is `{from, says}` ("only the words they type (their name isn't part of it)"), the last messages shown as `- from Name: "words"`; a card reads "A head of department, who is grumpy and goes on about..."; names "never their job, rank or title... never a word for their manner"; and the Crew line "comes first. Anyone it names or describes is one of the three, with that name and as described".

| Measured on the six ships (12 bursts, 49 then 48 messages; 18 crew) | Before (`live-1`) | After (`live-2`) |
|---|---|---|
| Messages that begin with the speaker's name | 26 | 0 |
| Bursts garbled (a name where a message should be) | 1 | 0 |
| Crew named for a title or their manner ("Grumpy", "Chef Miller", "Officer Halloway") | 6 | 1 ("Gossip Glaze"), and a joke ("Barnacle Bill") |
| A written Crew line kept to: the sister Odile on the bridge / the opera-singer cook / the doctor who hates space | yes / yes / no | no / yes / no |
| A crew ask; a burst | 1.4 s once loaded (18.9 s the first); 1.2 s | 1.4 s; 1.7 s |

**What it means:** a slot of its own for who's speaking stops the model writing the name into the words; that was the whole of the first fault. The chat itself is quick and in character (Pearl answers in questions, The Long Quiet says little). The round didn't fix the Crew line, which matters most (rule 4): the people the captain wrote are fitted or lost by chance, Odile kept before and dropped after. One round, as planned. Left for the next (plan-details): ask for the captain's people first, in an ask of their own; crew who say "captain" for the ship, or take the credit for a try; the ship's AI narrating. Not measured: a long journey's repeats, the plain lines with no storyteller.

## 2026-12-25: The music model making a ship's hum from the Hum words (a try-out, then built)

The two sections below (the 9B choosing from six word lists) are how the hum was first made, kept as the record of why it changed: Russell's "A low bubble-popping pop-pop sound" came back as "low, warm, hollow, steady, breathing, clean". The 9B had kept "low"; code's hum, a drone steered by six lists, has nothing that can pop, so no wording of the ask could fix it. Their live test (`test_live_hum.gd`) is gone with that code.

`tools/hum_try.py` (not part of the game; ACE-Step's own Python): the game's music server asked for a one-part "theme" whose words are code's frame round the captain's own ("Spaceship engine hum, one continuous steady drone, ambient sound design, sound effect, no melody, no drums, no beat, no song. The hum: ..."), 32 steps, 60 bpm, C minor. Sounds and reports in `reports/hum_try/`.

| Run | What | Result |
|---|---|---|
| `try-1` | 11 hums of 12 s from four Hum phrases (five seeds of the bubble one) | 7 s each once loaded (59 s the first, 50 of it loading). By the numbers the five of one phrase differ widely. Russell listened to all eleven: "those sound pretty good" |
| `loop-1`, `len-16` | Three of them at 16 s | Two of the three (bubble seed 1, groan seed 1) came out as a pulse on the beat: loud for half a second, silent for half, all the way through. The last 2 s of every one silent |
| `len-12-loop` | The same three at 12 s, last 2 s blended into the first 2 | None pulsing (the same two seeds steady, as in `try-1`). The join quiet: 0.29, 0.04 and 0.16 of the whole's loudness, because the model fades in at the start and dies away at the end |
| `len-12-loop-2` | The same, the first 0.5 s and last 1 s cut off, then 1.5 s blended (what the game asks) | 9 s loops; the join at 0.90 and 1.13 of the whole's loudness on the two steady ones, the step across it 2 to 3% of the sound's biggest |

**What it means:** the music model makes hums that fit words code's lists couldn't hold, in about 7 seconds each, so five to choose between cost about half a minute. The length matters: 16 s (four bars at 60 bpm) pulled two of three into a beat, 12 s didn't, on three seeds only. One seed (bubble 2) is bursts with silence between at either length; in the yard it's one of five to pass over. Not measured: how the 9 s loop sounds as it comes round, how a hum sits under a system's music, hums from a description alone (no Hum words). Russell played the first build, which asked for 16 s and looped 14: "hums work"; the 12 s version built after is his to hear (the plan's "For Russell to try").

## 2026-12-25: Five takes on a ship's hum, for the yard (one round)

*Superseded the same day by the music model (above); the code and its live test are gone.*

Russell (25 Dec): the yard's Hum stage should offer five variants of the hum written on the ship, as the pictures are. One ask for all five (`HumMaker.takes_question`: the same lists, an array of exactly five). `test_live_hum.gd`'s second test: the six starting ships, with their Hum words and without; `reports/hum_live/live-2-takes.md` (before) and `live-3-takes.md` (after).

**The asking, before:** "Every take must fit what the captain says about the hum itself... no two takes may be the same: where the captain's words leave something open, try a different word in each take." **After:** "5 versions of the same hum, not 5 different hums... First decide which of the six things the captain's words settle (\"deep\" settles the pitch as low or very low; \"pure\" settles the body; \"slow\" settles the motion): those keep to what the captain said in every take. Then make the takes differ only in the things the captain's words leave open, one or two of them changed from take to take."

| Measured on the six ships with Hum words (30 takes) | Before (`live-2`) | After (`live-3`) |
|---|---|---|
| Takes kept (on the lists, not the same as another) | 28 of 30 | 29 of 30 |
| "Deep, slow whale-song": takes low or very low / slow-beating or steady | 4 of 5 / 3 of 5 | 5 of 5 / 4 of 5 |
| "A pure high note...": takes pure / high | 3 of 5 / 3 of 5 | 5 of 5 / 3 of 5 |
| "A thin whistle, almost too high to hear": takes high | 2 of 3 | 4 of 4 |
| "Low, with a groan in it": takes low or very low | 4 of 5 | 4 of 5 |
| An ask | 3.1 s on average | 3.1 s on average |

**What it means:** five takes in one ask come back whole and on the lists nearly every time, in about 3 seconds. Asked only to differ, the 9B varied everything, the captain's words with it; told to settle first what the words fix, it mostly holds them (the whistle always high, the pure note always pure) and varies the rest, but a "middle" still turns up under "low" and "high". One round, as planned; whether what's left matters is for Russell's ear. Ships with no Hum words get five widely different hums both before and after, which suits them. A set can come one short (a repeat dropped): the stage offers four.

## 2026-12-25: Each ship's own hum: six words from code's lists (first look, no round needed)

*Superseded the same day by the music model (above); the code and its live test are gone.*

`tests/live/test_live_hum.gd` (`run_tests.py --llm test_live_hum`): the yard's six starting ships asked for their hum exactly as the game asks (`hum_maker.gd`: one ask, a word from each of six lists, the schema's enums holding it to them), each twice: with its Hum words and from its description alone. 0.6 to 0.9 s an ask. Record: `reports/hum_live/live-1.md`.

| Measured on the twelve hums | `live-1` |
|---|---|
| An answer off code's lists (no hum made) | 0 |
| The same six choices as another ship | 0 |
| With Hum words, the choices follow them, read by hand | 6 of 6 ("A pure high note, like a finger round a wet glass": high, clear, pure, steady, even, clean; "Low, with a groan in it": low, dark, hollow, restless, heaving, breathy) |
| From the description alone: dark / low or very low | 5 of 6 / 6 of 6 |

**What it means:** asked to choose words, not numbers, the 9B does it quickly and stays on the lists, and a captain's own words about the hum steer it. Left alone with a description it reaches for low and dark, so ships without Hum words will sound more alike than those with; "Different ships should get different hums" in the asking doesn't stop that. Nothing reworded. Not measured: how the hums sound, which is Russell's to hear in the game.

## 2026-12-25: The music model spilling off the card, and its offload switch

In Russell's first play with the music (25 Dec) the home system's theme never came: asked at 13:09:47, cut off unfinished 191 s later when the game closed. Measured while it ran: the card at 11.65 of 12 GB and 100% busy, the music server holding 9.3 GB of it and 0.3 GB spilled into system memory; the desktop, the browser, the editor and the game's own window had the rest. Spilled, the model crawls.

One theme (that system's own ask, seed 79271) made by the server alone, the card at 1.8 GB before it started, cold then warm:

| The server started | Card at its peak, cold / warm | The theme, cold / warm | A part, warm |
|---|---|---|---|
| As it was (the whole model on the card) | 11.5 / 11.1 GB | 51 s / 20 s | 5.3 to 6.4 s |
| With `--offload` (ACE-Step's `offload_to_cpu`: only the piece in use on the card) | 9.7 / 10.1 GB | 43 s / 26 s | 7.9 to 8.0 s |

**What it means:** as it was, a theme needed about 9.7 GB above what the desktop already used: no room for the game beside it on 12 GB. With the switch it needs about 8.3 GB, 1.4 GB less, for 6 s more a theme. The game now starts its server with it. Not measured: a theme made with the game's window open and the switch on (the next play shows it: the badge now times each job); ACE-Step's other switches (`offload_dit_to_cpu`, quantization) are untried, and are what to reach for if it still spills.

## 2026-12-25: Resonances that stand on their own: a name, what it is and does, its drawback (a second round, from play)

Russell's first play (25 Dec): every offer read "it hums through clogged pipes..., but it vibrates loose bolts": out of context there's no telling what "it" is. The asking had said "No name for it". Same test, same five seeds, `reports/resonance_live/live-2.md` (before) and `live-3.md` (after); as before, each run has the 9B word the systems afresh.

**The asking, before:** "\"what\": what now rings in the ship: one thing it can do or sense... No name for it, no \"the ship\"." **After:** a "name" ("two to four words, like the title on a card"), and "what" as "what it is and what it does... Begin with the thing itself, a noun (\"A red glow in the hull plates that warms frozen ground\"): never with \"it\"". The game prints "<name>: <what>, but <cost>".

| Measured on the fifteen offers | Before (`live-2`) | After (`live-3`) |
|---|---|---|
| A gift that names no thing: begins "it" or "they" / with a bare verb ("Thaws...", "humming...") | 9 / 6 | 0 / 0 |
| Has a name | 0 (not asked) | 15 |
| The cost brings its own "but"; a grand cost; left empty | 0; 0; 0 | 0; 0; 0 |
| Over its limit before code cut it; the keynote's words repeated | 0; 0 | 1 (a gift of 117 letters); 1 ("whale-song") |
| "The ship" in a gift | 1 | 0 |
| An ask | 1.3 to 1.6 s (1.5 on average) | 2.3 s on average |

**What it means:** asked for a name and a noun, it gives both every time ("Obsidian Bellows: Black stone vents that exhale cold wind to cool overheated oceans, but they freeze breath on lips if the crew speaks too loudly"). Left, for the plan's round on the asking if play shows them: a few describe the system's music or a place in it, not a thing aboard ("Soft felt brushes tap irregularly on a large cymbal..."; "A station of light in the void..."); a cost that reaches back into the system's story ("it forces the keeper to listen"); costs running longer than a small nuisance.

## 2026-12-25: The captain's log entries (one round)

`tests/live/test_live_log.gd` (`run_tests.py --llm test_live_log`): five systems rolled by code (seeds 1 to 5) and worded by the 9B in every layer, a different stay played out in each by code (set tries, code's dice for how they went: put right and a resonance taken; one part back and left; passed through; a sour part and the resonance left behind; a few tries and left), then each entry asked exactly as the game asks (`captains_log.gd`: one ask, the concept's whaler as the ship, "dry, fond of the captain, and never impressed" as its voice). 1.1 to 1.8 s an ask (1.2 and 1.4 on average). As with the resonances, each run has the 9B word the systems afresh, so the two runs' asks aren't word for word the same. Records in `reports/log_live/live-1.md` (before) and `live-2.md` (after).

**The asking, before:** "\"I\" for yourself and \"the captain\" for the captain", and a stay left unfinished said as "1 of its 3 parts heard". **After:** "The captain is only ever \"the captain\" or \"they\": never \"he\" or \"she\", you don't know which", and "2 parts still lost".

| Measured on the five entries | Before (`live-1`) | After (`live-2`) |
|---|---|---|
| The captain called "he" (counted by hand before; a flag after) | 5 | 0 |
| The parts still lost got wrong ("leaving one part silent among three") | 1 | 0 |
| Left empty; not first person; a list or heading; over four sentences | 0 | 0 |
| Over its limit before code cut it (600 then; one of 708 letters) | 0 | 1 |
| Something told that isn't in the facts, read by hand | 2 small ("sing louder"; "his own resonance") | 5 small ("silence the low bass"; "their own resonance"; a shimmer that "returned to sleep"; power "low enough to keep us running"; "a fragment of melody" where no part came back) |

**What it means:** given code's facts as a list and told to have an opinion, the 9B writes a readable entry in the ship's voice, tells the tries in order without listing them, and adds no new happenings, though it muddles some of what it was given (the table's last row); unless told, it makes the captain a man. The limit's now 800 letters (the 708 one read well whole; cut at a sentence it lost its opinion). One round, and it stops. Left for the plan's round on the asking, if play shows them: the voice leaning on one phrase of the personality ("not impressed" in three of five after); the resonance left behind called the captain's own; small muddles of who did what.

## 2026-12-25: Resonances' three offers (one round)

*Superseded by: Resonances that stand on their own: a name, what it is and does, its drawback (a second round, from play) (2026-12-25).*

`tests/live/test_live_resonance.gd` (`run_tests.py --llm test_live_resonance`): five systems rolled by code (seeds 1 to 5, each as jumped into) and worded by the 9B in every layer, then each one's three offers asked exactly as the game asks (`resonance.gd`: one ask, code's three pairs of ingredients, the concept's whaler as the ship). 1.3 to 2.2 s an ask. The two runs' asks aren't word for word the same: each run has the 9B word the systems afresh (seed 3's bass "lower strings" one run, "deep strings" the next), and code's "a ice world" became "an ice world" between them. Records in `reports/resonance_live/live-1.md` (before) and `live-2.md` (after).

**The asking, before:** the cost "written to follow the word \"but\" (begin with a small letter, not with \"but\")". **After:** "The game prints the two as \"<what>, but <cost>\", so write only the words after \"but\": begin with \"it\" or \"they\" (as in \"it only works in the dark\"...). A small, lasting nuisance in the ship's day-to-day working, never a death, a curse, or anything done to the captain."

| Measured on the fifteen offers | Before (`live-1`) | After (`live-2`) |
|---|---|---|
| The cost brings its own "but" or "yet" (read as "..., but but..."): counted by hand in `live-1.md`, whose own flags, narrower then, say 10 | 14 | 0 |
| A grand, permanent cost ("freezes the captain's own heart into stone forever") | 1 | 0 |
| An offer left empty (code's plain one stood in) | 0 | 0 |
| A gift or cost over its limit before code cut it | 1 | 0 |
| The keynote's words repeated; "the ship" in a gift | 0; 0 | 0; 1 |

**What it means:** told a clause "follows the word but", the 9B writes the word; shown how the two are printed, and given two costs to copy the shape of, it doesn't. Every offer used both its ingredients and none repeated the whaler's keynote, though nearly all lean on its brass pipes and its sad songs (its own words: rule 4 kept, perhaps too eagerly). One round, and it stops. Left for the plan's round on the asking, if they read badly in play: gifts that say what the ship does without saying what use it is ("it hums V's silence against the rock"); costs still heavier than a nuisance ("it eats all hope from crew dreams"); a gift beginning with a small letter or "They" for one thing.

## 2026-12-25: Themes in the game: the composer timed, and what plays each part (one round)

`tests/live/test_live_theme.gd` (`run_tests.py --llm test_live_theme`): five systems rolled by code (seeds 1 to 5: eerie, stately, lonely, restless, tense), each one's star and theme layers worded by the 9B and its theme made by ACE-Step 1.5's base model, through the game's own makers, so the card changes hands for real. Records and the sounds in `reports/theme_live/live-1/` (before) and `live-2/` (after).

**The timing** (the same in both runs): a theme about 21.5 s from asking to three files, 5.2 s of it the model's load and 4.6 to 5.1 s a part (36 s for a run's first, its load 15 s; 53 s the very first time, read from the disk). The 9B's two layers 6.2 to 7 s once loaded. The music model holds about 7.5 GB of the card while it works and lets it go after (9 MB left). No part came out all but empty, 30 of 30; every part 45 s and readable.

**The asking, before:** "middle: the lead melody: one instrument... Say its kind in melody_kind, from the list." **After:** each answer "only an instrument and how it's played... with no label in front"; the bass "a deep, low-pitched instrument that can carry a bass line (a double bass, a tuba, a low organ, a bass synth...)"; the melody's family asked first, each family explained by its instruments, then the instrument "of that family" (the schema's order changed to match, and its field named `melody`).

| Measured on the five | Before (`live-1`) | After (`live-2`) |
|---|---|---|
| The melody's words begin with a label ("melody_kind: 'glass_flute' played...") | 5 | 0 |
| The melody's kind fits its instrument | 1 (an oboe as strings, a harmonica as brass, a harp's the only fit) | 5 |
| The bass line is given a low instrument | 3 (tuned glass bowls; a glass harmonica) | 4 (seed 4: "rusted metal cylinder scraped with a wire loop") |

**What it means:** the 9B copied the field's name into its answer when two fields were described in one line, and guessed a family from a bare list; a field a line, explained, and asked in the order it's needed fixed both. One round, as planned, and it stops: the restless system's scraped cylinder is left as it is (odd instruments are wanted; whether it carries a bass line is for Russell's ears). Not measured: whether the themes are told apart (the fingerprints of `theme_try.py`), and what they sound like, which is Russell's listen.

## 2026-12-25: Here pictures, painted from the looks (one round)

The same five seeds; Klein paints every place but a rocky world (29 pictures: 5 stars, 6 giants, 3 extras, 15 wormholes), its prompt code's frame for its kind round the look the 9B already wrote (no further question to the 9B). Sheets: `reports/system_words/pictures-round0/pictures.png` before, `pictures-round1/pictures.png` after. About 3.3 s a picture once Klein's loaded.

| Round | Stars painted as suns | Pictures with a ship in front |
|---|---|---|
| Before | 3 of 5 (two five-pointed stars) | about 9 of 29 |
| After | 5 of 5 | 0 of 29 |

- **Before:** the frame said "a orange star … seen whole from a passing ship". Klein drew the word "star" as a five-pointed star, and drew the passing ship: a ship's bow at the foot of the picture.
- **Changed:** a star is "a sun, a huge sphere of glowing plasma"; the frame says "seen whole in space, alone and centred, nothing in the foreground", and no signature.
- **After:** every star a glowing sphere in its class's colour, giants banded (a ringed one with its ring), the wreck, the station and the solar sail each as their words say. A system's wormholes look alike (one prompt from code's facts; the game gives each its own seed).
- **What it means:** the round stops here. Giants' pictures don't always show the bands their words picked (cream and grey mostly); fine unless it shows in play.

## 2026-12-25: Each extra asked on its own (one round)

The same five seeds (3, 11, 23, 37, 41), the 9B on Ollama; before is `reports/system_words/round1-after.md`, after `extras-round0.md`. Code also rolls from sixteen kinds of extra now, so the kinds differ between the two (the same seeds give a ship, an obelisk and a station before; a wreck, a station and a solar sail after).

| Round | Extras with a full look | Seen from space | Asking per extra |
|---|---|---|---|
| Before (all in one question) | 0 of 3 | 2 of 3 | about 1.2 s (the whole layer) |
| After (one question each) | 3 of 3 | 3 of 3 | about 1.0 s |

- **Before:** the extras came back as fragments, "Lemur: a station near Sumar V", and an obelisk "rising from Tithra's frozen crust", on the ground.
- **Changed:** one question per extra, told everything written so far, asking for a name and two or three sentences on its shape, size, colours, lights and who made it, from a ship close by.
- **After:** every extra a full look, from space ("a shattered husk of dull grey metal floats just outside the haze of Logan I, its hull torn open…"). One flag in the round, on a planet in a system with no extras ("Emon IV (no life) says 'living'"), not from this change.
- **What it means:** the round stops here; the looks are good enough to paint from, which is the next job.

## 2026-12-25: Planets' maps, from the 9B's words (one round)

The game's maps layer (`system_words.gd`: for each rocky world the 9B describes its surface, which code puts in `MAP_FRAME` for Klein, 768 x 384, not cut out; for each giant it picks three band colours from code's palette), asked and painted by `tests/live/test_live_system_words.gd` on the same five seeds, every map laid out on a sheet (`reports/system_words/maps-round0/sheet.png`, `maps-round1/`, local only). 14 maps a round: 31 s for the first with Klein's load, then 5.4 to 5.6 s each.

| Round | Flat maps | A planet floating on a background | Earth's continents |
|---|---|---|---|
| Before | 6 of 14 | 8 (one as a diamond) | 1 (seed 3) |
| After | 14 of 14 | 0 | 1 (seed 3, still) |

- **Before:** the 9B described each planet whole ("a silent marble of white ice", "a fractured sphere", "a stark diamond"), and Klein painted exactly that, a globe on a background, whatever the frame said. The maps whose words were only ground (dunes, cracked ice, craters) came out flat.
- **Changed:** the 9B is told to describe only the ground, never the planet itself (its shape, how it looks from space, its light); the frame leads with "a flat top-down terrain texture filling the whole frame edge to edge" and ends "only the ground: no planet, no sphere".
- **After:** every map flat. Still there: seed 3's earth-like world keeps Earth's continents (its words, "continents meet teeming life", say no more than that); the giants' colours are mostly cream, white and grey, and seldom palest first. Some maps read strange but follow their words (an ocean world of blue storms on "deep orange fire").
- **What it means:** the round stops here. An earth-like world's words need their own shapes of land (code could roll how much is sea and how the land lies, so the 9B describes those); the giants' colours could come from code's dice by kind, the 9B only choosing among them. Both if they look wrong in play.

## 2026-12-25: Planets, painted or drawn (a try-out sheet)

A scratch script painted three whole-planet maps on Klein (768 x 384, the yard's 2 steps, no cut-out) from code's frame ("a flat texture map of the whole surface of a {kind}, the globe unwrapped … as an equirectangular world map … no space, no stars, no planet edge"), wrapped them once on a sphere and lit them in numpy (the star's light, a soft day/night edge, an atmosphere rim, noise clouds on the earth-like one), beside the same kinds drawn by a shader alone, and a giant's bands. 5 s a map once Klein was loaded (28 s with its load). Painted and wrapped looked most like planets (the rocky one a Mars, the ice one cracked all over, every side different, no seam once the map's edges were blended); shader-only looked cartoon-like, except a giant's bands, which looked right. **Klein painted Earth itself** for "an ocean world … continents" asked as a world map (Africa, Australia, a map's border lines): the frame must ask for an alien world. Russell picked painted rocky worlds and shader giants.

## 2026-12-25: A system in words (one round)

*In part superseded by: Each extra asked on its own (one round) (2026-12-25) (the extras are no longer asked in one ask).*

The game's own questions (`scripts/galaxy/system_words.gd`), asked by the live test `tests/live/test_live_system_words.gd` on five seeded home systems (3, 11, 23, 37, 41) on `qwen3.5:9b`: four layers, each told the ones before (the star, the sky, the planets in one list, the extras), the facts all code's (class, mood, each planet's kind and life, which earn a name, the extras), the model giving only names and looks. Reports in `reports/system_words/` (round0-before, round1-after; local only, as `reports/` isn't committed); the test flags a word for something code didn't roll (a moon, a nebula, life where there's none).

| Round | Real contradictions | Flags | Asking, all five | Names |
|---|---|---|---|---|
| Before | 0 | 2 (both "devoid of life": the checker's mistake) | 44 s (19 s of it the 9B loading; then 4 to 5 s a system) | Two stars called Cinder, two planets Hollow; rust and ember in every system |
| After | 0 | 3 (all "void of life" and the like: the checker, since fixed) | 30.5 s (6 s loading; 4 to 6 s a system) | Five different stars (Logan, Summur, Emon, Velora, Sumar) |

- **Before:** every place had words and nothing code hadn't rolled was added. But names repeated across seeds; the star was seen "low in the sky" over "cold ground" (the player is in space); one sky repeated its star word for word; an unnamed planet was called "Shiver-Deep" in its look; every line of a long list began "From orbit", and the mood's own word came six times in one system.
- **Changed:** code rolls the sound each name begins with (`galaxy.gd` SOUNDS: better dice, not a rule that corrects the model); the system prompt says everything is seen from a passing ship, not to say the mood's word, repeat what's been said, restate a kind or start "From orbit"; the sky is told the star's been described; each unnamed planet's line gives its numbered name.
- **After:** the names, the viewpoint, the sky and the leaked name were fixed. Still there: a long list (seed 41, six planets) restates each kind and its lack of life flatly ("an ice world stripped of life"); "Logan" is an everyday name; two stars rolled the same sound ("Su") and sound alike. **Worse:** the extras' looks shrank to fragments ("a station near Sumar V"), the "who made it" lost.
- **Read as one place:** both rounds judged by Claude reading the five reports whole (not blind): each system holds together (its star's colour carried into its planets, the mood kept), seed 41's flat list the weakest. Russell's read comes from playing it.
- **What it means:** the round stops here, as agreed. The extras' looks are fixed when the other places are painted (in the plan's Later), where the painter needs a real description of each station (an extra asked on its own, as each picture will be); the long list, if it reads flat in play, splits into a question a planet.

## 2026-12-25: All five test themes made a part at a time

`tools/layer_try.py`, the five stars and moods (theme_try's tempos and keys, seeds from 7), each a bass line from words then percussion and a melody by lego, the melody's instrument in the theme's mood (strings, brass, flute, synth, music box); 32 steps, the base model. Records in `reports/theme_try/lego-5/`.

- **Time:** the base model loaded in 6.6 s; a part took 4.7 to 13.4 s (7.1 s on average), so a theme 15 to 28 s.
- **Every lego part came back alone** (none of what it was given in its answer, 10 of 10).
- **Told apart, only just:** the closest pair (the blue giant and the pulsar, both fast and driving, again) 0.068 apart, against a theme's own halves' 0.063. Closer than the split themes were (0.134): the bass-first making seems to pull them together. Russell listened: "they all work well".
- **Levels as they came:** the quietest part ran from 5.9% (the pulsar's drums) to 32.9%; as separate tracks the game sets each part's level, so this is not a fault.

## 2026-12-25: A theme made a layer at a time (ACE-Step 1.5 base, lego)

**Tried:** ACE-Step 1.5's own code and base model (`acestep-v15-base`, not the turbo ComfyUI runs), `tools/layer_try.py`: the hopeful yellow star's theme (95 bpm, G major, 45 s, seed 9) as a bass line from words ("solo upright bass line only..."), then lego's "Generate the percussion track based on the audio context:" onto it, then the woodwinds (a flute melody) onto both; 32 steps, guidance 7, the language model off. Records in `reports/theme_try/lego-1/`.

| Part | Made by | Time | Source in the answer | Share of the theme | Where its sound sits |
|---|---|---|---|---|---|
| low | words alone (bass) | 5.5 s | - | 41% | 91% below 250 Hz |
| high | lego (percussion) | 5.3 s | 0.00 | 13.5% | spread: 40% low, 52% middle |
| middle | lego (woodwinds) | 5.6 s | 0.00 | 45% | 91% from 250 Hz to 2 kHz |

**What it means:** lego hands back only the new track, so every part is its own track and the game, not the model, sets how loud each is: a part can't be lost in the mix. The base model is quick on this card (8 s to load, under 6 s a layer, against turbo's 20 s a theme in ComfyUI). Not yet known: whether the three are in time and in key together (lego is meant to follow its context; Russell's ears), and the base model's room on the card beside the kept models.

## 2026-12-25: Themes asked for three layers (one round)

*Superseded by: A theme made a layer at a time (ACE-Step 1.5 base, lego) (2026-12-25); All five test themes made a part at a time (2026-12-25).*

**Changed:** each theme's description (`tools/theme_try.py`, `LAYERS`, `--layers`) named three layers in its own mood, one for each part Demucs splits out: a bass line (cello and double bass; bass guitar and low brass; upright bass; synth bass; sub bass), a lead melody, and percussion (frame drum and brushes; snare and timpani; hand percussion; electronic drums; soft ticking). The same five seeds (7 to 11), bpm and keys. **Measured:** each theme's quietest stem, as its share of the theme's energy (pass: 15% in every theme). Records in `reports/theme_try/night-1/` (before, remeasured) and `layers-1/` (after).

| Theme | Before: quietest stem | After: low / middle / high | After: quietest |
|---|---|---|---|
| 0, red dwarf | 0.8% (high) | 49 / 8 / 2% | 2.4% (high) |
| 1, blue giant | 8.5% (low) | 27 / 38 / 31% | 26.6% (low) |
| 2, yellow, hopeful | 0.0% (high) | 3 / 40 / 53% | 3.2% (low) |
| 3, pulsar | 2.2% (middle) | 26 / 4 / 64% | 3.9% (middle) |
| 4, white dwarf | 0.0% (low) | 23 / 15 / 54% | 14.7% (middle) |

**What it means:** naming the layers moved every theme's quietest part up, and brought the empty bass and drums in where they'd been missing, but in four themes a different part went quiet instead (the hopeful theme's bass, the pulsar's melody): the model balances the mix its own way. Only the blue giant passes. The themes also came out more alike (closest pair 0.077, from 0.134; the hopeful theme and the pulsar now nearest), likely the shared "three clear layers" words. One round, as planned: it fails by the numbers; Russell's ears next (energy undercounts the high parts), then whether the parts are made apart.

## 2026-12-24: Pictures on a dark plain background, cut out (one round)

The six ships to start from, seed 1, in the yard's frame with the bright background swapped for "plain dark grey" and for "plain black", cut out by BiRefNet in Klein's own ComfyUI job (an RGBA PNG; about 6 s a picture, as before). On dark grey Klein drew a shadow under every ship; on black, none. Every one cut cleanly on both, the Hive (black on black) included, its outline whole; the whaler's copper and green read truer than on yellow. Black kept: it's what TRELLIS.2 crops onto anyway, and the 9B's background question (a bright colour not on the ship) goes with it. Stopping point met in one round: the six cut cleanly.

## 2026-12-24: Painting the whole shape from more pictures, and facing it from the picture

Three tries at better colour on TRELLIS.2's shapes (try scripts outside the repo, odd-shapes set):
- **MV-Adapter** (SDXL painting six views fitted to the shape): too big. SDXL loaded at 8.2 GB, then spilled into ordinary memory painting and Windows stuttered; squeezing it would starve the other models (Russell: dropped).
- **One picture projected** onto the shape (about 3 s a ship): front corners only, and the picture's background bled in round the outline (an edge band ignored helped, not enough).
- **Four sides from Klein**, given the ship's picture as a reference (three separate views, or one 1536x384 turnaround sheet at about one picture's cost): Klein kept the look but often ignored the angle asked for; corners covered rose (whale 38% to 73% with the sheet), but every painted side brought its background in. TRELLIS.2's own colours (unlit base colour, no background) were the cleanest of all (Russell). Kept as they are; the background's taken out at the picture instead (cut out on a dark plain background, next).

Facing from the picture (the shape server's `/whole`, replacing the turn fitted to TripoSR's rough shape): TRELLIS.2's shape fitted to the picture's cut-out over turn and tilt, near-ties (within 0.03) settled by where its colourful corners land in the picture, a long ship's front three-quarters told from back by a perspective view. Plain colour matching got the needle wrong (a leftover green shadow in the cut counted as a match); matching only colourful landmarks to the nearest picture pixel of a like colour got both needle runs right (blue engine at the back, margin 0.89). The whale came out tail first by outline alone (and by the old rough-shape fit) until the perspective check: both runs then head first, checked from above. 0.7 to 3 s a ship. Cube and sphere have no nose to find; their turns are a guess either way.

## 2026-12-24: The Hive, whole, nothing like its picture

Russell's Hive (24 Dec): its rough shape (TripoSR) black with green, like the picture; its whole one (TRELLIS.2) "a crushed car". Its corner colours in the file: 0.008 on average (sRGB, 0-1), the rough's 0.096, no green at all. TRELLIS.2 run again on that picture straight in ComfyUI (WAISAD's recipe): 0.0008 in linear light, 0.010 as painted, no green, so it's TRELLIS.2's own answer, not the game's path; on the odd-shapes cube picture the same recipe kept green on 39% of its corners. So TRELLIS.2 loses a picture's small bright details on some pictures and not others, and its smoothed, cut-down surface reads crumpled; TripoSR's colours are the picture's own pixels. Which looks more like the picture, across ships, isn't measured: Russell settled it by taking TripoSR out of the yard (24 Dec).

## 2026-12-24: TRELLIS.2's baked textures against its corner colours (one round)

`tools/texture_try.py --label baked-1`: five odd ships (the whaler's picture was gone from the yard by then), each made whole both ways on the same picture: WAISAD's corners (PaintMesh) and baked (UnwrapMesh, BakeTextureFromVoxel at 1024 px from the dense mesh, ApplyTextureToMesh). Measured on 20,000 points spread evenly on the surface against the picture's own ship (0-1):

| Ship | Picture brightness / saturation | Corners | Baked | Baked's extra time |
|---|---|---|---|---|
| Cube | 0.12 / 0.44 | 0.08 / 0.92 | 0.10 / 0.78 | 13 s (its first) |
| Needle | 0.85 / 0.17 | 0.88 / 0.09 | 0.88 / 0.09 | 3 s |
| Ring | 0.37 / 0.22 | 0.29 / 0.07 | 0.29 / 0.07 | 5 s |
| Sphere | 0.78 / 0.14 | 0.91 / 0.08 | 0.90 / 0.08 | 4 s |
| Whale | 0.54 / 0.35 | 0.34 / 0.18 | 0.34 / 0.17 | 4 s |

**Baking barely changes the colours** (within 0.02 everywhere: both sample the same colour field), so it isn't the fix for dull colours; on the sheet it's finer only on the busy cube (its green glints sharper). The dullness is TRELLIS.2's colour being unlit: the picture's highlights and shine (the chrome sphere) aren't in it, so it comes out flatter and less saturated than the picture on every ship, and darker on the darker ones (the rough shape takes the picture's lit pixels, so looked livelier). The pass mark (closer on most, at 10 s or less) is met only by hundredths: not a real gain. Baked does bring metallic and roughness maps, which the corners can't carry (the sphere could shine), not judged here as the sheet's drawing ignores them. Sheet and shapes in `reports/texture_try/baked-1/` (not in git).

## 2026-12-24: TRELLIS.2 in the game

WAISAD's recipe (`tools/made/trellis_api.json`: 12 + 20 + 12 steps, remeshed and cut to 20,000 faces, painted on its corners) unchanged, in the painter's ComfyUI with its switches (`--reserve-vram 3.0`, `--disable-smart-memory`). The live test: Klein's picture of the black cube (seed 1, bright blue) made whole in 106.4 s with TRELLIS.2's first load, 19,091 faces; the odd-shapes test had 16 to 41 s loaded. In the game TRELLIS.2's models stay in ordinary memory after (`free_memory` false), so a second whole shape should load faster: measured when Russell tries it.

Russell's whaler (24 Dec): 19,956 faces; lengthways along x (3.8 times longer than wide), so the half turn left it sideways. Fitting each quarter turn to the rough shape (points on both surfaces, scaled to their longest side): its sides 0.243 and 0.247, its ends 0.198 and 0.203 (nose and tail 2% apart, the pointed bow forward, checked from above); the cube 0.1% apart. Its corner colours against the picture's ship (pixels kept by the cut, 0-1): brightness 0.23 against 0.41, saturation 0.26 against 0.43, green the strongest on 4% against 22%; the rough shape 0.35, 0.29, 13%.

## 2026-12-24: TripoSR in the game

*Superseded: TripoSR's rough shape was taken out of the game the same day, and `triposr_shaper.gd` is gone (the shaper is `scripts/ai/trellis_shaper.gd`). See: TRELLIS.2 in the game (2026-12-24).*

WAISAD's shape server brought over (`tools/made/shape_server.py`, cut down to shape, rest and ready), on the card at half precision: ready in 18.6 s from cold, then about a second a shape (the whaler 1.0 s, 18,520 faces; the cube 0.8 s; the sphere 0.8 s, all cut out by the background's colour, none needing levelling), 16 MB left on the card resting. Through the game's own `triposr_shaper.gd` in the live test: 40.5 s with the server's start. Its shapes carry their colours on their corners and no material; Godot gives such a file a plain white material, so the game's loader now switches that material to show the corners' colours (the live test caught it).

Klein's shadow (24 Dec, Russell's first try): the frame says "no shadow", but Klein still drew a soft one under the hovering whaler, a deep orange on orange that drifts off the background's colour line as it darkens, so the shadow test missed it: left at up to 0.36 opaque, a faint patch TripoSR made into a solid disc. Measured on the four pictures of that try: cutting at 0.4 would drop 1.5 to 5% of the ships' own pixels, some inside the hull; instead a haze under 0.2 is dropped and any separate patch nowhere half opaque (`FAINTEST`, `SOLID`): the shadow gone, the ships losing 0.2 to 0.6%. The asking may yet do better (Klein drawing no shadow at all): left for the frame's tuning.

## 2026-12-24: The pictures' frame, so a ship's for space (two rounds)

Russell's whaler ("An old whaling ship, refitted for the stars…") came out a sea-going trawler on the water, though the frame began "A spaceship". `tools/frame_try.py` painted five ships on the yard's seeds 1 to 4 (the whaler; a galleon and a submarine "refitted" for space; the cube and the sphere, to catch a frame adding what wasn't written), each background fixed; sheets by `tools/frame_sheet.py` in `reports/frame_try/space-1` and `space-2`. 2.5 to 3 s a picture.

| Frame's start | Off the water | Whaler a spacecraft | Adds what wasn't written |
|---|---|---|---|
| "A spaceship," (before) | no: all sit on a surface | no | no |
| "A spaceship that flies in outer space, hovering in mid-air," | yes | a little | a stray starship on the cube, 3 of 4 |
| "A science-fiction spacecraft, built to fly between the stars and hovering in mid-air," | yes | mostly | a stray starship on the cube, 4 of 4 |
| "A spaceship hovering in mid-air," | yes | no: a trawler in the air | no |
| "A starship of the far future hovering in mid-air," | yes | mostly | a stray starship on the cube, 1 or 2 of 4 |
| "A spaceship, hovering in mid-air: one ship alone, whatever it looks like made for flying through space in the far future," | yes | a little | starships on the cube 4 of 4, wings on the sphere |

The galleon and submarine stay a galleon and a submarine in every frame, floating: what the player wrote. Words about space and the future pull Klein towards a stock starship, which it then adds beside an unusual shape. Stopped after two rounds for Russell's choice: **"A spaceship hovering in mid-air"** (24 Dec, "for now: we can tune these things later"), every ship off the water and nothing added.

## 2026-12-24: The 9B and Klein in the game, first live test

*In part superseded: the 9B no longer picks a background colour (Pictures on a dark plain background, cut out (one round) (2026-12-24)), and `KEPT` is the painter alone (`scripts/ai/makers.gd`).*

`tests/live/test_live_makers.gd` (`run_tests.py --llm`), through the game's own makers (`ollama_words.gd`, `comfy_painter.gd`): the 9B picked bright blue, not green, for the black cube that glows green; Klein painted the cube from the yard's frame, 42 s for the first picture with ComfyUI starting and Klein loading (the yard starts ComfyUI as it opens, so in play most of that's spent while the player writes). Both pass.

**Spilling into ordinary memory** (Russell, painting in the yard): with the 9B loaded (5.3 GB on the card) and ComfyUI keeping Klein and its encoder loaded beside it, the card was full (11.6 of 12.3 GB, ComfyUI 0.3 GB free) and 1.3 GB had spilled into ordinary memory (Windows' shared GPU memory), which slows everything on the card. Starting ComfyUI with `--disable-smart-memory` (Klein leaving the card after each picture) wasn't enough: restarted, the 9B's server still held 6.3 GB (0.9 GB of it spilled), ComfyUI 3.4 GB, and the first picture was still painting minutes after it started. The two don't fit together beside Godot and the desktop, so the 9B now lets the card go whenever the painter takes it (`makers.gd`'s `KEPT`: the painter and the rough shaper only); the background question took 7.4 s with the 9B loading. Measured in the game when Russell next plays.

## 2026-12-24: Odd shapes again, in the yard's own frame

The same five ships and seeds with `tools/shape_try.py --frame code`: the painter's prompt is the player's words exactly as written in code's frame (`scripts/ship/picture_prompt.gd`), and the 9B only picks the background colour from code's list of six (the yard's question since the blocks stage came out). Run because the first pass had the 9B write the whole prompt, so the frame round the raw words was untried.

| Ship | Background the 9B picked | Pictures (2) | TripoSR rough (2) | TRELLIS.2 whole |
|---|---|---|---|---|
| Black cube, glowing green | bright blue (not green: right) | both cubes | both cubes | a cube, dark; 106 s with its load |
| Silver sphere | bright green | both spheres | both wrong: mushroom shapes | a clean sphere with its band of windows (better than the first run's faceted one); 41 s |
| White needle, blue engine | bright green | needles, one with a wider body | lumpy, one a slab | a slim dart with the blue engine at the back; 20 s |
| Ring, four spokes | bright green | wheels (four spokes this time, one of them five) | both wheels | a wheel with its hub; 27 s |
| Whale | bright yellow | both whales | whales, lumpy | a whale, fins and tail; 21 s |

**Passed again: 5 of 5 whole**, so the yard's frame stands. The background question takes 0.2 s loaded (19 s with the 9B's load), against 0.7 to 0.9 s for writing a whole prompt; Klein 5.5 s for each new prompt's first picture, 2.8 to 3.1 s for its second (29 s with its load); TRELLIS.2 20 to 41 s loaded, 106 s with its load. TripoSR's rough shape failed on the sphere again (2 of 5 poor): the plan-details risk stands. Sheet in `reports/shape_try/odd-code-frame/` (not in git).

## 2026-12-24: Odd shapes from the words alone

`tools/shape_try.py` (then `tools/shape_sheet.py` for the sheet, four sides each, from a little above): five ships no block kit could make, each described as a player might, the 9B (`qwen3.5:9b`, the jump timing's `PICTURE_ASK` and `SHIP_FRAME`: front three-quarters at eye level, a flat background of one bright colour) writing the painter's prompt from the words alone; Klein 4B painting two seeds of each (ComfyUI, the game's switches, Klein moved off the card after each); TripoSR (WAISAD's shape server) shaping both; TRELLIS.2 making seed 1 whole. Pass mark: 4 of the 5 read as their shape from the front and the side.

| Ship | Pictures (2) | TripoSR rough (2) | TRELLIS.2 whole |
|---|---|---|---|
| A black cube covered in machinery | both a cube | both a cube | a cube, nearly black (the green glow lost); 84 s with its load |
| A silver sphere, a ring of windows | both spheres | both wrong: a helmet-like shell | a sphere, faceted, the band of windows kept; 41 s |
| A thin white needle, one blue engine | both needles | both wrong: a flat slab in the background's red (its cut-out lost) | a needle, the blue engine at the back; 16 s |
| A ring, four spokes to a hub | wheels (five spokes, not four) | both a wheel | a wheel, a strut through the hub; 22 s |
| A ship shaped like a whale | both whales | a whale (seed 1), a lumpy whale head (seed 2) | a whale, fins and tail; 16 s |

**Passed: 5 of 5 whole.** The 9B's prompts kept the player's words and added the frame (0.7 to 0.9 s each loaded, 20 s with its load). Klein: 5 s for each new prompt's first picture and 2.7 s for its second (31 s with its load), with Klein moved off the card each time; the jump timing's 1.3 s was with it kept loaded. TripoSR: under 2 s, but 2 of 5 wrong on thin and round shapes. TRELLIS.2: 16 to 41 s loaded, 84 s with its load; the shapes held from every side. Counts are only roughly kept (four spokes painted as five): fine for looks, and code never takes facts from a picture. Pictures and sheet in `reports/shape_try/odd-1/` (not in git).

## 2026-12-24: The situation, in text, first look

`tools/situation_try.py`: code rolls a system (star, an odd ingredient, which part of the theme is lost) and keeps the facts (steps back, trouble, tries); `qwen3.5:9b` sets the scene, judges each attempt good, fair or poor (temperature 0.2), and tells what happened, held to code's roll (temperature 0.7); three good steps bring the part back, six tries at most. Played three times with the 9B as the player (temperature 0.9), the yard's example ship. Transcripts in `reports/situation_try/night-1/`. No change measured yet: this is the "before".

- **Judged:** 7 good, 3 fair, 0 poor in 10 attempts (a small sample: enough to see a lean, not to measure one); the same attempt twice in a row was judged good both times. Leans "good", as the plan feared (the 9B as the player writes fair ideas, but not that fair).
- **The teller broke rule 4** once: the ship's words say "an engineer who talks to the engines"; after a cost, the teller had him unable to talk to the machinery for good. Costs it told were permanent and grew (a cracked pipe, a lost voice, then another), though code only said "at a cost".
- **The telling:** echoes the attempt word for word as its first sentence; once repeated the previous telling whole; says "the dice say it works" and "2 of 3 steps now" (the asking gave it those words); drifts between I, you and we; opened the wormhole before the part was back.

Russell played it once in the try-out pages (25 Dec): "quite interesting"; his three tries were judged good, fair, fair. **What it means** (fixed in the asking, measured before and after, when situations come into the game): the judge needs examples of each mark and the repeat to count against; the cost needs to be code's (what it hits, rolled from the sheet, and how long it lasts), told rather than invented; the teller must not be handed the bookkeeping's words.

## 2026-12-24: Themes on ACE-Step 1.5, told apart and split

*Superseded by: A theme made a layer at a time (ACE-Step 1.5 base, lego) (2026-12-25); All five test themes made a part at a time (2026-12-25).*

`tools/theme_try.py` made five 45-second themes on ACE-Step 1.5 turbo (ComfyUI's template: 8 steps, the 0.6B and 1.7B text encoders, instrumental), from five stars and moods worded by hand (red dwarf, mournful; blue giant, triumphant; yellow star, hopeful; pulsar, tense; white dwarf, eerie). 45 s for the first with its load, then 19 to 20 s each. Each was split into low, middle and high parts by filters (200 Hz and 2 kHz) and by Demucs stems (htdemucs: bass, the rest, drums; 1.1 s a theme on the card). Records and the sounds in `reports/theme_try/night-1/`.

- **Told apart:** each theme's fingerprint (loudness in 24 bands, how much it moves, the 12 notes' share) is further from every other theme's (0.134 to 0.405) than from its own other half (at most 0.123). The closest pair, the blue giant and the pulsar (0.134), are both fast and driving: words that differ in speed and instruments, not only mood, keep themes apart.
- **What a part carries** (averaged over the five; harmony and rhythm are the part against the whole theme, 1 the same):

| Split | Part | Energy | Harmony | Rhythm |
|---|---|---|---|---|
| Filters | low / middle / high | 0.59 / 0.36 / 0.02 | 0.91 / 0.78 / 0.44 | 0.75 / 0.83 / 0.82 |
| Stems | low / middle / high | 0.14 / 0.47 / 0.36 | 0.82 / 0.78 / 0.88 | 0.35 / 0.67 / 0.83 |

Every part matched its own theme better than the other four, by either split; but a part is cut from its own theme in step with it, so that's expected, and weak evidence. The useful difference is the energy: filters leave a high part that's barely there, stems share the theme out. **What it means:** stems lead for the puzzle; Russell's ears decide whether a part sounds like its theme coming back.

**Russell's listen (25 Dec, the try-out pages):** the five sound good, but the averages hid that some stems are nearly empty: a theme with no bass or drums has no low or high part (each stem's loudness, root mean square: the hopeful theme low 0.002, middle 0.082, high 0.001; the eerie one low 0.001; the mournful one high 0.005; only the blue giant and the pulsar carry three). A collected part must make a difference you can hear, so the measure that counts is each theme's quietest part. Next: the asking names three layers in every theme, measured on the same five seeds.

## 2026-12-24: The jump, timed against 60 seconds

`tools/jump_try.py` did one jump's making back to back on this PC's RTX 3080 Ti (12 GB): the system's text layers on `qwen3.5:9b` (sky, planets, extras, situation, parts of the theme, each told the ones before, then one picture prompt a thing), each planet's surface and each station or ship painted on FLUX.2 Klein 4B (ComfyUI, 384 px, 2 steps), and each station or ship made a rough shape on TripoSR. The prompts stand in for the game's, with answers of the size it will want: the time was measured, not the words. Records in `reports/jump_try/`.

| Run | The jump | Text | Pictures | Rough shapes |
|---|---|---|---|---|
| 4 planets, 2 ships, models loaded in turn (one heavy job at a time) | **97.5 s: over** | 36 s (18 s of it the 9B loading) | 58 s (27 s of it Klein loading; then 5 s each, Klein moved off the card after each) | 3 s |
| 7 planets, 2 ships, the 9B and Klein both kept on the card, TripoSR loaded beside them after the pictures (its load outside the jump) | **37.6 s: fits** | 22 s | 15 s (1.3 s each) | 2 s (all three on the card together) |
| 7 planets, the 4B kept on the card | (92 s, not a fair run: the 9B from the run before was still loaded, so the card overflowed; not run again, as the 9B already fits) | | | |

Outside the jump: the next system's theme (45 s of music) on ACE-Step 1.5 turbo, 48 s with loading, 20 s loaded; a ship made whole on TRELLIS.2, 45 s with loading; loading TripoSR 21 to 42 s, Klein 15 to 27 s, the 9B 12 to 20 s.

**What it means:** the making fits in 60 s even at the dice's most (7 planets), but only with the models kept loaded: the loads, not the asking, were what ran over. So the game loads the 9B, Klein and TripoSR once, in the yard before the first jump, and keeps them; the theme and the whole models (ACE-Step, TRELLIS.2) take turns on the card in the system, outside the jump. Not yet measured: the game's own drawing on the card beside them (these runs had no Godot window), and whether ACE-Step or TRELLIS.2 pushes the kept models off.
