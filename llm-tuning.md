# Sympathetic Strings: LLM tuning

What's been learned about asking the local models: what each is asked, how answers were measured, what changed and by how much. Golden rule 8: every change is measured before and after.

What WAISAD learned about the same model is in its own `llm-tuning.md`; the parts worth knowing go here when they're first used.

## 2026-12-24: The jump, timed against 60 seconds

`tools/jump_try.py` did one jump's making back to back on this PC's RTX 3080 Ti (12 GB): the system's text layers on `qwen3.5:9b` (sky, planets, extras, situation, parts of the theme, each told the ones before, then one picture prompt a thing), each planet's surface and each station or ship painted on FLUX.2 Klein 4B (ComfyUI, 384 px, 2 steps), and each station or ship made a rough shape on TripoSR. The prompts stand in for the game's, with answers of the size it will want: the time was measured, not the words. Records in `reports/jump_try/`.

| Run | The jump | Text | Pictures | Rough shapes |
|---|---|---|---|---|
| 4 planets, 2 ships, models loaded in turn (one heavy job at a time) | **97.5 s: over** | 36 s (18 s of it the 9B loading) | 58 s (27 s of it Klein loading; then 5 s each, Klein moved off the card after each) | 3 s |
| 7 planets, 2 ships, the 9B and Klein both kept on the card, TripoSR loaded beside them after the pictures (its load outside the jump) | **37.6 s: fits** | 22 s | 15 s (1.3 s each) | 2 s (all three on the card together) |
| 7 planets, the 4B kept on the card | (92 s, not a fair run: the 9B from the run before was still loaded, so the card overflowed; not run again, as the 9B already fits) | | | |

Outside the jump: the next system's theme (45 s of music) on ACE-Step 1.5 turbo, 48 s with loading, 20 s loaded; a ship made whole on TRELLIS.2, 45 s with loading; loading TripoSR 21 to 42 s, Klein 15 to 27 s, the 9B 12 to 20 s.

**What it means:** the making fits in 60 s even at the dice's most (7 planets), but only with the models kept loaded: the loads, not the asking, were what ran over. So the game loads the 9B, Klein and TripoSR once, in the yard before the first jump, and keeps them; the theme and the whole models (ACE-Step, TRELLIS.2) take turns on the card in the system, outside the jump. Not yet measured: the game's own drawing on the card beside them (these runs had no Godot window), and whether ACE-Step or TRELLIS.2 pushes the kept models off.

## 2026-12-24: Themes on ACE-Step 1.5, told apart and split

`tools/theme_try.py` made five 45-second themes on ACE-Step 1.5 turbo (ComfyUI's template: 8 steps, the 0.6B and 1.7B text encoders, instrumental), from five stars and moods worded by hand (red dwarf, mournful; blue giant, triumphant; yellow star, hopeful; pulsar, tense; white dwarf, eerie). 45 s for the first with its load, then 19 to 20 s each. Each was split into low, middle and high parts by filters (200 Hz and 2 kHz) and by Demucs stems (htdemucs: bass, the rest, drums; 1.1 s a theme on the card). Records and the sounds in `reports/theme_try/night-1/`.

- **Told apart:** each theme's fingerprint (loudness in 24 bands, how much it moves, the 12 notes' share) is further from every other theme's (0.134 to 0.405) than from its own other half (at most 0.123). The closest pair, the blue giant and the pulsar (0.134), are both fast and driving: words that differ in speed and instruments, not only mood, keep themes apart.
- **What a part carries** (averaged over the five; harmony and rhythm are the part against the whole theme, 1 the same):

| Split | Part | Energy | Harmony | Rhythm |
|---|---|---|---|---|
| Filters | low / middle / high | 0.59 / 0.36 / 0.02 | 0.91 / 0.78 / 0.44 | 0.75 / 0.83 / 0.82 |
| Stems | low / middle / high | 0.14 / 0.47 / 0.36 | 0.82 / 0.78 / 0.88 | 0.35 / 0.67 / 0.83 |

Every part matched its own theme better than the other four, by either split; but a part is cut from its own theme in step with it, so that's expected, and weak evidence. The useful difference is the energy: filters leave a high part that's barely there, stems share the theme out. **What it means:** stems lead for the puzzle; Russell's ears decide whether a part sounds like its theme coming back.

**Russell's listen (25 Dec, the try-out pages):** the five sound good, but the averages hid that some stems are nearly empty: a theme with no bass or drums has no low or high part (each stem's loudness, root mean square: the hopeful theme low 0.002, middle 0.082, high 0.001; the eerie one low 0.001; the mournful one high 0.005; only the blue giant and the pulsar carry three). A collected part must make a difference you can hear, so the measure that counts is each theme's quietest part. Next: the asking names three layers in every theme, measured on the same five seeds.

## 2026-12-24: The situation, in text, first look

`tools/situation_try.py`: code rolls a system (star, an odd ingredient, which part of the theme is lost) and keeps the facts (steps back, trouble, tries); `qwen3.5:9b` sets the scene, judges each attempt good, fair or poor (temperature 0.2), and tells what happened, held to code's roll (temperature 0.7); three good steps bring the part back, six tries at most. Played three times with the 9B as the player (temperature 0.9), the yard's example ship. Transcripts in `reports/situation_try/night-1/`. No change measured yet: this is the "before".

- **Judged:** 7 good, 3 fair, 0 poor in 10 attempts (a small sample: enough to see a lean, not to measure one); the same attempt twice in a row was judged good both times. Leans "good", as the plan feared (the 9B as the player writes fair ideas, but not that fair).
- **The teller broke rule 4** once: the ship's words say "an engineer who talks to the engines"; after a cost, the teller had him unable to talk to the machinery for good. Costs it told were permanent and grew (a cracked pipe, a lost voice, then another), though code only said "at a cost".
- **The telling:** echoes the attempt word for word as its first sentence; once repeated the previous telling whole; says "the dice say it works" and "2 of 3 steps now" (the asking gave it those words); drifts between I, you and we; opened the wormhole before the part was back.

Russell played it once in the try-out pages (25 Dec): "quite interesting"; his three tries were judged good, fair, fair. **What it means** (fixed in the asking, measured before and after, when situations come into the game): the judge needs examples of each mark and the repeat to count against; the cost needs to be code's (what it hits, rolled from the sheet, and how long it lasts), told rather than invented; the teller must not be handed the bookkeeping's words.

<!-- Template for an entry:

## YYYY-MM-DD: What was changed

What was asked before and after, on what, with the scores either side, and what it means for what's next.
-->
