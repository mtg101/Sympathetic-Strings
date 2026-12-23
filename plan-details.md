# Sympathetic Strings: Plan details

Each part's own to-dos and risks: context for when a proof or a playtest points at a part. The order of the work is in [plan.md](plan.md); kept up the same way (only what's left).

## How the proofs are run

- **Text proofs will be Python try-outs** (`tools/systems_try.py`, `tools/voyage_try.py`, not written yet), as WAISAD's `*_try.py`: code rolls the dice with a seed, asks `qwen3.5:9b` through Ollama one layer at a time, and writes each system to `reports/` as Markdown to read in one go, with every question and answer in the run log. No Godot until there's something to see.
- **The themes proof** goes through ComfyUI (ACE-Step 1.5), set up as WAISAD's painter is; its splitting and bringing back are a small Python tool, then a page to listen on.
- **The dice** in the try-outs are Python and throwaway; the game's are GDScript, from `seeded_rng.gd`, written when the game first needs them, keeping what the proofs found worked.

## The ship

- The ship sheet's reading: one question, the player's text in, the sheet's five fields out; the player corrects it. Checked against rule 4 (nothing the player wrote is lost or contradicted).
- Up to four features, each with its drawback: does the 9B give drawbacks that matter in a situation, or only flavour?
- The yard (four pictures, one picked, made 3D) comes over from WAISAD's picture-to-3D pipeline.
- Moving parts later, each as its own small model.

## The systems

- The layers in order, each told about the ones before: star, theme, planets, extras, situation, parts of the theme.
- What code rolls for each layer, so the AI never picks from nothing (the twenty-systems proof says whether it's enough).
- What's made is kept: the same place, the same tune, on a return.
- The map: wormholes per system, dead ends, loops back to somewhere known.

## Music and sound

- One theme per system from the star and a mood; the next system's theme settled before the jump, so it can leak through near the wormhole.
- Splitting into parts and bringing them back (the open choice is in plan.md's questions).
- The hum, made by code from layered tones: rises with speed, strains near a wormhole, stutters with damage.
- The console's strings light up as parts return, so nobody has to rely on hearing.

## Situations

- Code keeps the facts; the AI picks the outcome and tells it (who picks is an open question in plan.md). Never stuck: a part always comes back, sour if things went badly.
- Different ships get different options from the same situation: tested by playing the same system with two ships.

## The captain's log

- One entry per jump in the ship's voice, a picture and the theme with each; the voyage published as a page.
- Later: the page carries the ship.

## Risks

- **The music.** Not measured: whether ACE-Step makes themes distinct enough to tell apart and steer by, whether they loop, whether they survive being split. The themes proof is for this.
- **Making a theme in time.** Not timed yet; each jump makes the themes behind every new wormhole, plus any splitting (Demucs, if stems are chosen, is another model on the card). The themes proof times them.
- **A judge that always says yes.** Small models asked to judge the player's attempt tend to favour it; whoever picks the outcome, the linked-systems proof watches for every attempt working.
- **Sameness.** Small models repeat themselves; twenty systems that read alike would sink the game. Code's dice are the answer the concept gives; the twenty-systems proof checks it.
- **Situations that are dull in text.** If typing what you try isn't fun before anything's drawn, drawing won't fix it: the linked-systems proof checks it.
- **The card.** One heavy job at a time, with model loads of 20 to 30 s between stages (WAISAD's timings on a 12 GB card).
