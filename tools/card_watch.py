"""Watches the graphics card while the game's played, to find where a model spills into system memory.

A try-out tool (the plan's step "the models kept off system memory"): nothing in the game needs it. Windows
only: it reads Windows' own counters, "dedicated" (on the card) and "shared" (the card's work kept in ordinary
memory: a model that's there has spilled, and crawls), for the whole card and for each program on it.

  python tools/card_watch.py watch <label>     samples once a second till stopped (Ctrl+C, or its stop file)
  python tools/card_watch.py report <label>    each job in the game's run logs beside what the card held

Records in reports/card_watch/<label>.jsonl; the report in reports/card_watch/<label>.md. No window.
"""

import argparse
import json
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "reports" / "card_watch"
LOGS = ROOT / "logs"
MOST_HOURS = 6  # a watch left running stops itself
SANE_MB = 64_000  # a counter saying more than this for one program is nonsense (seen: millions of MB)
SPILLED_MB = 1_500  # shared memory past this while a job ran: counted as a spill (the desktop alone sits near 800)
SAMPLER = r"""
$ErrorActionPreference = 'SilentlyContinue'
while ($true) {
  $s = (Get-Counter '\GPU Adapter Memory(*)\Shared Usage','\GPU Adapter Memory(*)\Dedicated Usage','\GPU Process Memory(*)\Shared Usage','\GPU Process Memory(*)\Dedicated Usage').CounterSamples
  $o = [ordered]@{ t = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); shared = 0; dedicated = 0; programs = @() }
  foreach ($c in $s) {
    $mb = [int]($c.CookedValue / 1MB)
    if ($c.Path -match 'gpu adapter memory') {
      if ($c.Path -match 'shared usage') { $o.shared += $mb } else { $o.dedicated += $mb }
    } elseif ($mb -ge 200 -and $c.Path -match 'pid_(\d+)_') {
      $p = Get-Process -Id ([int]$Matches[1])
      $kind = 'dedicated'; if ($c.Path -match 'shared usage') { $kind = 'shared' }
      $o.programs += @{ pid = [int]$Matches[1]; name = "$($p.ProcessName)"; kind = $kind; mb = $mb }
    }
  }
  $o | ConvertTo-Json -Compress -Depth 4
  Start-Sleep -Milliseconds 700
}
"""


def watch(label: str) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    out = OUT / f"{label}.jsonl"
    stop = OUT / f"{label}.stop"
    stop.unlink(missing_ok=True)
    sampler = subprocess.Popen(
        ["powershell", "-NoProfile", "-NonInteractive", "-Command", SAMPLER],
        stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, creationflags=subprocess.CREATE_NO_WINDOW)
    until = time.time() + MOST_HOURS * 3600
    print(f"Watching the card: {out} (stop: Ctrl+C, or make {stop})", flush=True)
    try:
        with out.open("a", encoding="utf-8") as f:
            for line in sampler.stdout:
                if line.strip().startswith("{"):
                    f.write(line.strip() + "\n")
                    f.flush()
                if stop.exists() or time.time() > until:
                    break
    except KeyboardInterrupt:
        pass
    finally:
        sampler.kill()
        stop.unlink(missing_ok=True)


def _when(text: str) -> float:
    return datetime.strptime(text, "%Y-%m-%d %H:%M:%S").timestamp()


def _jobs(since: float, until: float) -> list[dict]:
    """Each job a real maker did in the run logs between these times: its card, name, when and how long."""
    jobs = []
    for path in sorted(LOGS.glob("run_*.jsonl")):
        rows = []
        for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
            try:
                rows.append(json.loads(line))
            except json.JSONDecodeError:
                continue
        real = any(r.get("event") == "makers" and "fake" not in str(r.get("words", "fake")) for r in rows)  # (not a test's run)
        if not real or not (since - 60 <= _when(rows[-1]["t"]) and _when(rows[0]["t"]) <= until + 60):
            continue
        before = ""
        for row in rows:
            if row.get("event") == "ai_card":
                before = str(row.get("from", "")) or "nothing"
            elif row.get("event") == "ai_answer":
                end = _when(row["t"])
                jobs.append({"run": path.stem, "card": row["card"], "what": row["what"], "ok": row["ok"], "ms": int(row["ms"]),
                    "start": end - int(row["ms"]) / 1000.0 - 1.0, "end": end + 1.0, "after": before})
                before = ""
    return jobs


def report(label: str) -> None:
    samples = [json.loads(line) for line in (OUT / f"{label}.jsonl").read_text(encoding="utf-8").splitlines() if line.strip()]
    if not samples:
        sys.exit("Nothing watched.")
    for s in samples:
        s["at"] = _when(s["t"])
        programs = s["programs"] if isinstance(s["programs"], list) else [s["programs"]]
        s["programs"] = [p for p in programs if p["mb"] < SANE_MB]
    jobs = _jobs(samples[0]["at"], samples[-1]["at"])
    lines = [f"# The card through a play: {label}\n",
        f"{len(samples)} samples, {samples[0]['t']} to {samples[-1]['t']}; {len(jobs)} jobs by the real makers in the run logs.",
        "On the card and shared are the most seen while the job ran, in MB, for the whole card; shared is the card's work held in ordinary memory "
        f"(past {SPILLED_MB} MB: a spill). Who: the programs holding the most shared memory then.\n",
        "| Run | Model | Job | After | Seconds | On the card | Shared | Spilled | Who |", "|---|---|---|---|---|---|---|---|---|"]
    spilled = 0
    for job in jobs:
        during = [s for s in samples if job["start"] <= s["at"] <= job["end"]]
        if not during:
            continue
        worst = max(during, key=lambda s: s["shared"])
        who = sorted([p for p in worst["programs"] if p["kind"] == "shared"], key=lambda p: -p["mb"])[:2]
        spill = worst["shared"] > SPILLED_MB
        spilled += spill
        lines.append("| %s | %s | %s | %s | %.1f | %d | %d | %s | %s |" % (job["run"][-8:], job["card"], job["what"], job["after"] or "same", job["ms"] / 1000.0,
            max(s["dedicated"] for s in during), worst["shared"], "**yes**" if spill else "", ", ".join(f"{p['name']} {p['mb']}" for p in who)))
    lines.insert(3, f"**{spilled} of {len(jobs)} jobs ran with the card spilled.**\n")
    idle = [s["shared"] for s in samples if not any(j["start"] <= s["at"] <= j["end"] for j in jobs)]
    if idle:
        lines.append(f"\nBetween jobs: shared {min(idle)} to {max(idle)} MB.")
    out = OUT / f"{label}.md"
    out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines[:4]))
    print(out)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("what", choices=["watch", "report"])
    ap.add_argument("label")
    a = ap.parse_args()
    if a.what == "watch":
        watch(a.label)
    else:
        report(a.label)


if __name__ == "__main__":
    main()
