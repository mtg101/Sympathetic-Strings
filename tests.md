# Sympathetic Strings: Testing

How Sympathetic Strings is tested: what's checked automatically, what needs the live model, and what still needs a person. Setting up the tools is in [toolchain.md](toolchain.md).

## The approach

Code owns the facts, the dice and the map (golden rule 3), so those are what the tests protect. Two habits from KTBT and WAISAD make that possible:

- **The fake AI and seeds everywhere.** Every random choice comes from a seeded generator, and (once there's AI in the game) a fake backend answers from fixtures, so the whole game runs with no graphics card and gives the same output for the same input. That's what lets GitHub run the tests.
- **Logs as evidence.** Each run logs what the AI was asked and answered and what was made, so a log alone shows what happened.

## Running them

- **`python tools/run_tests.py`** (or VS Code's Run Test Task): the plan check, lint (`gdlint`), Godot's asset import, then every gdUnit4 test headless. One PASSED or FAILED at the end with the failures, a line in `reports/test_runs.log`, then the Git LFS line (`tools/lfs_size.py`; it never fails the tests).
  - `--llm` sets `STRINGS_LLM=1` for live tests against local Ollama (none yet); test file names run just those files.
  - Godot comes from `tools/godot_path.txt`; gdlint from `.venv`.
- **GitHub** runs the same on every push to `main` and on Dependabot's pull requests (`.github/workflows/tests.yml`): a lint job (gdlint and the plan check), and a test job (the gdUnit4 action, Godot 4.7.2, the project's own gdUnit4). LFS files come through a cache. The test report is kept with the run, not posted back as a check run (GitHub currently breaks that, found in KTBT).

## The layers

| Layer | Where | What it checks | Needs Ollama? | GitHub? |
|---|---|---|---|---|
| **Unit** | `tests/unit/` | The run log (lines written and read back in order, a new file starts fresh); seeded randomness (same seed and name, same numbers; different names differ; the hashing fixed) | No | Yes |
| **Lint** | `gdlintrc` | GDScript style and static checks (lines up to 160) | No | Yes |
| **The plan kept whole** | `tools/plan_check.py`, with the lint | Outside the plan (and the devlog, which is history) its steps are named, never numbered; every link into `plan.md` still finds its heading. Its `--hook` is Claude Code's commit gate (`.claude/settings.json`): a commit without `plan.md` is refused unless its message says "Plan unchanged: <why>" | No | Yes |

## What still needs a person

- The proofs' pass marks are judgements ("they feel different", "you want a fourth", "the return of a part feels good"): read and heard by Russell, with Claude reading blind where it helps.
