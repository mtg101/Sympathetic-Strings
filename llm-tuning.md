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

<!-- Template for an entry:

## YYYY-MM-DD: What was changed

What was asked before and after, on what, with the scores either side, and what it means for what's next.
-->
