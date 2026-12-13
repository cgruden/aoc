# Advent of Code 2026 in J

I'm practicing J (jsoftware.com, J 9.7, `jconsole` on Pop!_OS 24.04) with AoC 2026.
I'm a knowledgeable beginner in J: explain idioms, prefer array style, and keep
explicit loops only where they are clearer.

## Layout
- `run.py`: runner. `python run.py DAY [-p a|b] [-u USER] [-s a|b] [-e] [-f] [-y YEAR]`
  (see `python run.py --help`). Submits only with `--submit`, which requires `--user`.
- `dayNN.ijs`: one J script per day (looked up as `<year>/dayNN.ijs`, then `./dayNN.ijs`).
  Reads the input path from env var `AOC_INPUT`, prints part a then part b, one per line,
  and ends with `exit 0`. An unsolved part prints `0` (run.py hides it).
- `inputs/<year>/dayNN.<account>.txt`: real inputs (git-ignored, never commit).
- `inputs/<year>/exampleNN[_k].txt` + `.expected.json` (`{"a": "...", "b": "..."}`):
  example inputs and expected answers, made by hand when `-f` scrapes the wrong block.
- Accounts (`github`, `google`) are in `~/.config/aocd/tokens.json`. Never print tokens.

## Workflow per day
1. Settle the approach in prose, then write J.
2. `python run.py N -e` (examples, PASS/FAIL), then `python run.py N -p a` for both accounts.
3. Submit one account at a time: `python run.py N -u github -s a`, then `-u google`.
4. When rewriting a shared helper for part b, re-run part a first.
5. After both stars on both accounts: add a `### Day N: Title` section to `README.md`
   with `#### Approach` (the approach that worked, per part) and `#### Idioms` (new J
   idioms from that day; README.md is the only record of them). Commit README.md (and
   CLAUDE.md, if changed) with the day.

## Done so far
Days 1 to 12 complete on both accounts: all of AoC 2026 is done (day 12 has only part a).
