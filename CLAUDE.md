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

- `". ;._2 in , (LF ~: {: in) # LF` (day 1): add a final LF only if it is missing
  (`#` copies LF 0 or 1 times), then `;._2` cuts at each LF and applies `".` to each line.
- `<;._2 txt , ...` then `>` (days 3, 4): box the lines instead; `>` opens them into a
  character matrix (padding short lines with spaces).
- `txt -. CR` and `assert */ txt e. 'chars' , LF` (days 3, 4): strip CRs, then stop early on
  any unexpected character. `assert fexist f` stops early on a missing input file.
- `#/.~ y` (day 1): key `/.` with `#`; the count of each distinct item, in `~. y` order.
- `~. \: #/.~` (day 1): fork; distinct items sorted by count, descending (`/:` for ascending).
  `\:~ y` sorts y itself (reflexive `~` passes y as both arguments).
- `*/@(3&{.)@g` (day 1): `@` chains verbs; `3&{.` bonds 3 as the left argument of take.
- `'roygbv' i. y` (day 2): index of each item of y in the list; a missing item gives the
  list's length (6), so `assert k < 6` catches bad input.
- `(] - 0 , }:)` (day 2): fork; each item minus the one before it (0 before the first).
  `>:`/`<:` increment/decrement, `6&|` is mod 6.
- `y /: keys` (day 2): sort y by a separate list of keys.
- `x }. y` / `(-x) }. y` / `x }."1 y` (day 3): drop the first or last x rows; with rank `"1`,
  columns. ANDing two shifted copies (`*.`) finds pairs of 1s a distance x apart.
- `sz {. y` (day 3): take with a 2-item size cuts a matrix to sz rows and columns.
- `x v"0 _ y` (day 3): rank; each atom of x paired with all of y.
- `'a b' =. x` (day 3): multiple assignment; `for_o. rows do.` loops over items.
- `+/ , m` and `<./ $ m` (day 3): sum of every cell (ravel first); smallest dimension.
- `(x | - # y) # '?'` (day 4): pad length to a multiple of x, since (-n) mod x is the gap.
- `(x ,~ x %~ # p) $ p` (day 4): reshape into rows of width x. `%~` and `,~` swap arguments
  (passive), so this is `((#p) % x) , x`.
- `+/ (+./@(m&=))"0 'roygbv'` (day 4): for each color, which columns contain it (`+./`
  ORs down the rows); summing gives the number of distinct colors per column.
- `; boxes` and `f &> boxes` (day 4): raze into one list; apply f to each opened box.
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
