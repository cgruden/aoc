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

## Done so far
Days 1 to 5 complete on both accounts (all four stars each).

## J Idioms
This section is for recording idioms introduced in the puzzle solutions.

- `x u"0 0/ y` (day 5): table of `u` over every x paired with every y; flatten with `,`
  and dedupe with `~.` to apply every button to every value at once.
- `f^:n y` (day 5): apply f n times (`step^:3` for "at most three presses").
- `x -. y` (day 5): set difference ("less"); keeps the items of x not in y. Used to find a frontier.
- `y [^:(9999 < ]) r` (day 5): conditional `u^:v`; returns y instead of r when r > 9999.
- `". '0' , s , 'x'` (day 5): string to extended integer. The '0' guards the empty string:
  `". 'x'` would look up the name x instead of reading a number.
- `<. y % d` (day 5): floor division that stays exact for extended integers (% gives a rational).
- `10 #. 8 #.inv y` (day 5): octal digits of y, read back as a decimal number.
- `s rplc 'A';'B'` (day 5, `require 'strings'`): replace every substring A with B.
- Precedence (day 5): `m # s , b` is `m # (s , b)`; J evaluates right to left, so write `(m # s) , b`.
