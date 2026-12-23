---
layout: default
title: Devlog
---

# Devlog

Notes on building [Sympathetic Strings](https://github.com/mtg101/Sympathetic-Strings), newest first. Screenshots, clips and short music excerpts go in `docs/media/`.

<!-- New entries go at the top, under this line. Template:

## YYYY-MM-DD: Short title

What changed, what was learned, what's next.

![caption](media/YYYY-MM-DD-name.webp)
-->

## 2026-12-23: A new project

Sympathetic Strings starts from what [WAISAD](https://github.com/mtg101/WAISAD) showed. There, anything the player said had to be made, so there was no limit on what was wanted: things were named faster than the graphics card could make them. Here the player describes only their ship, and code decides how much each star system has, so the work always runs out. Each system has its own music, and the puzzle is bringing it back.

- **The concept** ([concept.md](https://github.com/mtg101/Sympathetic-Strings/blob/main/concept.md)) is written; its rules are now the [golden rules](https://github.com/mtg101/Sympathetic-Strings/blob/main/golden-rules.md), with three more brought over from WAISAD: measure, don't guess; try the whole thing first; Claude pushes it further.
- **Set up the way WAISAD is:** gdUnit4 tests run headless on the PC and on GitHub on every push; the plan's own check and commit gate; Dependabot; all of GitHub's free security protections; this devlog on GitHub Pages. WAISAD's run log and seeded randomness came over with their tests, the first of code's dice.
- **Next:** refining the concept (six questions, each with a recommendation, in the [plan](https://github.com/mtg101/Sympathetic-Strings/blob/main/plan.md)), then the first proof: twenty systems, written by the AI, read in one go.
