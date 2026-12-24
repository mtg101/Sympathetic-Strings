#!/usr/bin/env python3
"""The situation, in text (plan.md, the overnight try-outs): is typing what you try fun?

One system's situation, played in a terminal, the way the concept's "Situations" has it:
  - code rolls the system (its star, an odd ingredient, what's broken) and keeps every fact: how far the part is
    back, the trouble the ship's in, how many tries; the storyteller (qwen3.5:9b) never picks from nothing and
    never does the bookkeeping (golden rule 3);
  - the storyteller sets the scene from those dice; the player types what they try;
  - the storyteller judges how well it fits the ship sheet and the facts: good, fair or poor, with why;
  - code rolls the outcome, with odds set by that judgement: it works, it works at a cost, or it goes wrong;
  - the storyteller tells what happened, held to the roll; and code moves the facts on.
  - Never stuck: three good steps bring the part back; after six tries it comes back anyway, but sour.
The ship's words are the player's own and always true (rule 4): they're given whole, and the storyteller is told
never to contradict them.

    python tools/situation_try.py                       # you play: type what you try (Enter on nothing to quit)
    python tools/situation_try.py --auto --plays 3      # the 9B plays the player, three times, to see it run
    python tools/tryout_server.py                       # or play it in a page: http://127.0.0.1:8321/situation
        -> reports/situation_try/<label>/play_<n>.md (what was said, judged and rolled) and plays.json

Needs Ollama with qwen3.5:9b.
"""
import argparse
import json
import random
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "reports" / "situation_try"
OLLAMA = "http://127.0.0.1:11434"
MODEL = "qwen3.5:9b"
STEPS_TO_WIN = 3
MOST_TRIES = 6
ODDS = {"good": (0.6, 0.3, 0.1), "fair": (0.35, 0.4, 0.25), "poor": (0.15, 0.35, 0.5)}  # works, works at a cost, goes wrong
OUTCOMES = ("works", "works at a cost", "goes wrong")

SHIP = {  # the yard's example ship, as a player might write it
    "name": "The Lantern Whale",
    "description": "An old whaling tender refitted for deep space: a long ribbed hull, patched brass plates, and singing pipes "
                   "along its spine that once called to whales. Slow, stubborn and warm inside. The crew is three: me, an "
                   "engineer who talks to the engines, and a navigator who hums.",
    "keynote": "Whale-song pipes that can sing a lost part back",
    "keynote_cost": "they only know sad songs",
}
STARS = ["a dim red dwarf", "a blue-white giant", "a yellow star like Sol", "an orange star, old and steady", "a pulsar, ticking"]
ODD = ["an obelisk in orbit, humming", "a derelict mining station", "a comet swinging close", "an ocean world whose creatures sing",
       "a ring of ice round the fourth planet", "a beacon that repeats a broken signal"]
BROKEN = ["the low part of the theme (the bass line)", "the middle part of the theme (the melody)", "the high part of the theme (the shimmer)"]

SCENE_ASK = """You are the storyteller of a space game about music. Each star system has a theme, its music, and something has broken part of it; the wormhole out won't open until it's back.

Code has rolled this system (use only these; invent nothing big beyond them):
- The star: %(star)s
- Something odd here: %(odd)s
- What's lost: %(broken)s

The player's ship, in their own words (always true; never contradict it):
%(ship)s

Set the scene in 3 to 5 sentences, second person: what the player sees and hears arriving, what's wrong, and a hint of where the lost part might be. In "scene". Also list 3 short facts about this system the player could use, in "facts"."""
SCENE_SCHEMA = {"type": "object", "properties": {"scene": {"type": "string"}, "facts": {"type": "array", "items": {"type": "string"}}}, "required": ["scene", "facts"]}

JUDGE_ASK = """You judge a player's idea in a space game. Judge only how well it fits: the ship (its own words, always true), the facts of this system, and what's happened so far. Be honest: most ideas are fair; good is for ideas that use the ship or the system cleverly; poor is for ideas that ignore them or can't work here. You do not decide whether it succeeds: dice do that.

The ship: %(ship)s
The system: %(scene)s
Facts: %(facts)s
So far: %(story)s

The player tries: "%(attempt)s"

Answer "fit": good, fair or poor, and "why" in one sentence."""
JUDGE_SCHEMA = {"type": "object", "properties": {"fit": {"type": "string", "enum": ["good", "fair", "poor"]}, "why": {"type": "string"}}, "required": ["fit", "why"]}

TELL_ASK = """You are the storyteller of a space game about music. Tell what happens when the player tries something, in 2 to 4 sentences, second person.

The ship (the player's own words, always true; never contradict it): %(ship)s
The system: %(scene)s
So far: %(story)s

The player tries: "%(attempt)s"
The dice say: it %(outcome)s.%(meaning)s
Tell it so that this is exactly what happens: don't soften it or change it. In "telling"."""
TELL_SCHEMA = {"type": "object", "properties": {"telling": {"type": "string"}}, "required": ["telling"]}
MEANINGS = {
    "works": " The lost part comes a step nearer to coming back (%d of %d steps now).",
    "works at a cost": " The lost part comes a step nearer (%d of %d steps now), but the ship or crew pays for it: say how.",
    "goes wrong": " No step nearer (%d of %d steps), and the ship's in more trouble: say what goes wrong.",
}
END_ASK = """You are the storyteller of a space game about music. The lost part of this system's theme comes back%(sour)s, and the wormhole opens. Tell it in 2 to 3 sentences, second person: what the player hears.

The ship: %(ship)s
The system: %(scene)s
How it went: %(story)s
In "telling"."""

PLAYER_ASK = """You are playing a text game about a spaceship that puts broken music right. You are the captain. Here is your ship, in your own words:
%(ship)s

The situation: %(scene)s
Facts: %(facts)s
What's happened so far: %(story)s

Say what you try next, in one or two sentences, as a player would type it. Vary your ideas: sometimes use your ship's keynote, sometimes the system's facts, sometimes something bold, odd or plain. In "attempt"."""
PLAYER_SCHEMA = {"type": "object", "properties": {"attempt": {"type": "string"}}, "required": ["attempt"]}


def ask(question: str, schema: dict, seed: int, temperature: float = 0.7) -> dict:
    req = urllib.request.Request(OLLAMA + "/api/chat", json.dumps({
        "model": MODEL, "stream": False, "think": False, "format": schema, "keep_alive": "10m",
        "options": {"temperature": temperature, "seed": seed},
        "messages": [{"role": "user", "content": question}]}).encode("utf-8"), {"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=300) as r:
        return json.loads(json.loads(r.read())["message"]["content"])


def ship_words() -> str:
    return "%s. %s Keynote: %s (but %s)." % (SHIP["name"], SHIP["description"], SHIP["keynote"], SHIP["keynote_cost"])


def roll(rng: random.Random, fit: str) -> str:
    works, cost, _ = ODDS.get(fit, ODDS["fair"])
    x = rng.random()
    return OUTCOMES[0] if x < works else OUTCOMES[1] if x < works + cost else OUTCOMES[2]


class Situation:
    """One system's situation, a try at a time: code keeps the facts, the 9B sets the scene, judges and tells.
    Used by play() below (the terminal) and by tools/tryout_server.py (a page in the browser)."""

    def __init__(self, seed: int, log=None) -> None:
        self.seed, self.log = seed, log or (lambda _text: None)
        self.rng = random.Random(seed)
        self.dice = {"star": self.rng.choice(STARS), "odd": self.rng.choice(ODD), "broken": self.rng.choice(BROKEN)}
        setup = ask(SCENE_ASK % dict(self.dice, ship=ship_words()), SCENE_SCHEMA, seed)
        self.scene, self.facts = setup["scene"], "; ".join(setup["facts"])
        self.steps, self.trouble, self.story, self.turns, self.ending = 0, 0, [], [], None
        self.log("## The dice\n\n%s\n\n## The scene\n\n%s\n\nFacts: %s\n" % (json.dumps(self.dice), self.scene, self.facts))

    def so_far(self) -> str:
        return " ".join(self.story[-6:]) or "Nothing yet."

    def done(self) -> bool:
        return self.steps >= STEPS_TO_WIN or len(self.turns) >= MOST_TRIES

    def auto_attempt(self) -> str:
        return ask(PLAYER_ASK % {"ship": ship_words(), "scene": self.scene, "facts": self.facts, "story": self.so_far()},
                   PLAYER_SCHEMA, self.seed * 100 + len(self.turns) + 1, 0.9)["attempt"]

    def attempt(self, attempt: str) -> dict:
        tries, so_far = len(self.turns) + 1, self.so_far()
        judged = ask(JUDGE_ASK % {"ship": ship_words(), "scene": self.scene, "facts": self.facts, "story": so_far, "attempt": attempt},
                     JUDGE_SCHEMA, self.seed * 100 + tries, 0.2)
        outcome = roll(self.rng, judged["fit"])
        if outcome != "goes wrong":
            self.steps += 1
        if outcome != "works":
            self.trouble += 1
        told = ask(TELL_ASK % {"ship": ship_words(), "scene": self.scene, "story": so_far, "attempt": attempt, "outcome": outcome,
                               "meaning": MEANINGS[outcome] % (self.steps, STEPS_TO_WIN)}, TELL_SCHEMA, self.seed * 100 + tries)["telling"]
        self.story.append("They tried: %s. It %s. %s" % (attempt, outcome, told))
        turn = {"attempt": attempt, "fit": judged["fit"], "why": judged["why"], "outcome": outcome, "steps": self.steps,
                "trouble": self.trouble, "telling": told}
        self.turns.append(turn)
        self.log("### Try %d\n\n> %s\n\n*Judged %s:* %s  \n*Dice:* %s (part %d of %d, trouble %d)\n\n%s\n" % (
            tries, attempt, judged["fit"], judged["why"], outcome, self.steps, STEPS_TO_WIN, self.trouble, told))
        return turn

    def end(self) -> str:
        sour = self.steps < STEPS_TO_WIN
        self.ending = ask(END_ASK % {"sour": ", but sour: out of tune, marked by how badly it went" if sour else "", "ship": ship_words(),
                                     "scene": self.scene, "story": self.so_far()}, TELL_SCHEMA, self.seed)["telling"]
        self.log("## The end%s\n\n%s\n" % (" (sour)" if sour else "", self.ending))
        return self.ending

    def result(self) -> dict:
        return {"seed": self.seed, "dice": self.dice, "scene": self.scene, "turns": self.turns,
                "sour": self.steps < STEPS_TO_WIN, "trouble": self.trouble}


def play(seed: int, auto: bool, log) -> dict:
    s = Situation(seed, log)
    print("\n%s\n\nFacts: %s" % (s.scene, s.facts))
    while not s.done():
        if auto:
            attempt = s.auto_attempt()
            print("\n> %s" % attempt)
        else:
            attempt = input("\nWhat do you try? > ").strip()
            if not attempt:
                break
        t = s.attempt(attempt)
        print("[%s: %s] [dice: %s] [part %d of %d, trouble %d]\n%s" % (t["fit"], t["why"], t["outcome"], t["steps"], STEPS_TO_WIN, t["trouble"], t["telling"]))
    if s.turns:
        print("\n%s\n" % s.end())
    return s.result()


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--auto", action="store_true", help="the 9B plays the player")
    ap.add_argument("--plays", type=int, default=1)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--label", default=time.strftime("%Y%m%d-%H%M"))
    a = ap.parse_args()
    folder = OUT / a.label
    folder.mkdir(parents=True, exist_ok=True)
    plays = []
    for n in range(a.plays):
        path = folder / ("play_%d.md" % n)
        path.write_text("# Play %d (%s)\n\n" % (n, "the 9B playing" if a.auto else "a person playing"), encoding="utf-8")

        def log(text: str, path=path) -> None:
            with open(path, "a", encoding="utf-8") as f:
                f.write(text + "\n")
        print("\n=== Play %d ===" % n)
        result = play(a.seed + n, a.auto, log)
        plays.append(result)
    fits = [t["fit"] for p in plays for t in p["turns"]]
    tally = {f: fits.count(f) for f in ("good", "fair", "poor")}
    (folder / "plays.json").write_text(json.dumps({"plays": plays, "fits": tally}, indent=1), encoding="utf-8")
    print("Judged: %s; %d of %d plays ended sour. In %s" % (tally, sum(p["sour"] for p in plays), len(plays), folder))


if __name__ == "__main__":
    main()
