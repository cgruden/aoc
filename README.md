# Advent of Code 2026 in J

Solutions to [Advent of Code 2026](https://adventofcode.com/2026) in
[J](https://www.jsoftware.com) (J 9.7, run with `jconsole`), written while learning the
language. The code favors array style and uses explicit loops only where they are clearer.

## Running

`run.py` runs a day's J script on each account's input and can submit answers:

```
python run.py 6 -e              # run the saved examples, with PASS/FAIL
python run.py 6 -p a            # run every account, show only part a
python run.py 6 -u NAME -s b    # run one account, then submit part b
```

See `python run.py --help` for every option. It needs the `aocd` Python package and
session tokens in `~/.config/aocd/tokens.json`.

## Layout

- `2026/dayNN.ijs`: one J script per day. It reads its input path from the environment
  variable `AOC_INPUT` and prints part a, then part b, one per line.
- `inputs/2026/exampleNN[_k].txt` with `.expected.json`: example inputs and their
  expected answers.
- Real puzzle inputs (`inputs/2026/dayNN.<account>.txt`) are not committed, as Advent of
  Code asks.

## Days

### Day 1: Dusty Shed

#### Approach
The input is a list of container IDs, one per line.

- **Part a:** multiply together the three most common IDs. `#/.~` counts each distinct ID,
  `~. \: counts` sorts the distinct IDs by count (most common first), and `*/ 3 {.` takes
  the product of the first three. An assert checks that the third-most-common count is
  strictly above the fourth, so the top three are unambiguous.
- **Part b:** the same pipeline sorted ascending (`/:`), giving the product of the three
  least common IDs.

#### Idioms
- `". ;._2 in , (LF ~: {: in) # LF`: add a final LF only if it is missing
  (`#` copies LF 0 or 1 times), then `;._2` cuts at each LF and applies `".` to each line.
- `#/.~ y`: key `/.` with `#`; the count of each distinct item, in `~. y` order.
- `~. \: #/.~`: fork; distinct items sorted by count, descending (`/:` for ascending).
  `\:~ y` sorts y itself (reflexive `~` passes y as both arguments).
- `*/@(3&{.)@g`: `@` chains verbs; `3&{.` bonds 3 as the left argument of take.

### Day 2: Fulminating Farmland

#### Approach
Waypoints repeat in the six colors `roygbv`, and the robot always moves to the next
waypoint of the requested color, starting at red.

- **Part a:** map each letter to 0..5 with `i.`. The distance of one move from color p to
  color k is 1 + ((k − p − 1) mod 6): 1 to 6 steps, where the same color costs 6. Compute
  every move at once from the list minus its predecessor list (red, 0, before the first)
  and sum.
- **Part b:** reorder the program by the key (−k) mod 6, so the colors run r, v, b, g, y, o
  (backwards around the cycle), then measure the distance exactly as in part a.

#### Idioms
- `'roygbv' i. y`: index of each item of y in the list; a missing item gives the
  list's length (6), so `assert k < 6` catches bad input.
- `(] - 0 , }:)`: fork; each item minus the one before it (0 before the first).
  `>:`/`<:` increment/decrement, `6&|` is mod 6.
- `y /: keys`: sort y by a separate list of keys.

### Day 3: Foggy Forest

#### Approach
The grid is a 0/1 matrix with 1 for a tree; count squares with a tree at every corner.

- **Part a (axis-aligned):** for each side length d, AND the grid with itself shifted
  down d rows (by dropping the first and last d rows) to mark vertical pairs, then do the
  same with columns on that result. Every 1 left is a square; sum over all d.
- **Part b (any rotation):** a square is fixed by one corner p and an edge vector (a, b),
  with corners p, p+(a,b), p+(a−b, a+b) and p+(−b, a). Requiring a ≥ 1 and b ≥ 0 counts each
  square exactly once. With s = a + b, all corners fit in an s × s box, so for each (a, b)
  slide the four corner offsets over the grid by dropping rows and columns, cut every
  slice to the same (R−s) × (C−s) size, AND them, and sum.

#### Idioms
- `<;._2 txt , ...` then `>` (also day 4): box the lines instead; `>` opens them into a
  character matrix (padding short lines with spaces).
- `txt -. CR` and `assert */ txt e. 'chars' , LF` (also day 4): strip CRs, then stop early on
  any unexpected character. `assert fexist f` stops early on a missing input file.
- `x }. y` / `(-x) }. y` / `x }."1 y`: drop the first or last x rows; with rank `"1`,
  columns. ANDing two shifted copies (`*.`) finds pairs of 1s a distance x apart.
- `sz {. y`: take with a 2-item size cuts a matrix to sz rows and columns.
- `x v"0 _ y`: rank; each atom of x paired with all of y.
- `'a b' =. x`: multiple assignment; `for_o. rows do.` loops over items.
- `+/ , m` and `<./ $ m`: sum of every cell (ravel first); smallest dimension.

### Day 4: Perilous Pier

#### Approach
A barcode of length n printed from p repeating instructions puts instruction i mod p at
position i. `?` is a wildcard. A period p works if no residue class mod p (positions r,
r+p, r+2p, …) holds two different known colors. p = n always works, so the answer is the
smallest working p.

- **Check one period:** pad the barcode with `?` to a multiple of p, reshape into rows of
  width p so each column is one residue class, and check that every column holds at most
  one distinct color.
- **Part a:** sum the smallest period of each line. **Part b:** join all the lines into one
  giant barcode and find its smallest period.

#### Idioms
- `(x | - # y) # '?'`: pad length to a multiple of x, since (-n) mod x is the gap.
- `(x ,~ x %~ # p) $ p`: reshape into rows of width x. `%~` and `,~` swap arguments
  (passive), so this is `((#p) % x) , x`.
- `+/ (+./@(m&=))"0 'roygbv'`: for each color, which columns contain it (`+./`
  ORs down the rows); summing gives the number of distinct colors per column.
- `; boxes` and `f &> boxes`: raze into one list; apply f to each opened box.

### Day 5: Rhythmic Factory

#### Approach
A "fancy microwave" display starts at 0 and has buttons that append digits, multiply,
divide (rounding down), replace digit strings, convert to octal, or backspace.

- **Part a (at most three presses):** keep the set of reachable values as extended
  integers. One step presses every button on every value at once (a `press"0 0/` table),
  joins the results to the current values and removes duplicates. Keeping the old values
  is what makes it "at most" three presses. Apply the step 3 times and sum.
- **Part b (any number of presses, four-digit display):** a press that would go past 9999
  leaves the value unchanged, so at most 10,000 values exist. Search outward from 0,
  pressing buttons only on the frontier (values first found in the last round) until a
  round finds nothing new.

#### Idioms
- `x u"0 0/ y`: table of `u` over every x paired with every y; flatten with `,`
  and dedupe with `~.` to apply every button to every value at once.
- `f^:n y`: apply f n times (`step^:3` for "at most three presses").
- `x -. y`: set difference ("less"); keeps the items of x not in y. Used to find a frontier.
- `y [^:(9999 < ]) r`: conditional `u^:v`; returns y instead of r when r > 9999.
- `". '0' , s , 'x'`: string to extended integer. The '0' guards the empty string:
  `". 'x'` would look up the name x instead of reading a number.
- `<. y % d`: floor division that stays exact for extended integers (% gives a rational).
- `10 #. 8 #.inv y`: octal digits of y, read back as a decimal number.
- `s rplc 'A';'B'` (`require 'strings'`): replace every substring A with B.
- Precedence: `m # s , b` is `m # (s , b)`; J evaluates right to left, so write `(m # s) , b`.

### Day 6: Obscured Airfield

#### Approach
Lines like `5-7,6,2` list the wires between lights; the lights form a square grid.

- **Part a (the middle light):** peel the grid like an onion. Outer-ring lights have
  fewer than 4 neighbors and inner lights exactly 4, so removing every light with fewer
  than 4 live neighbors strips one ring and leaves a smaller square. Neighbor counts come
  from a matrix product of the adjacency matrix with the live mask. Repeat until one
  light is left (the side is odd: 41 × 41).
- **Part b (place light 2026):** give every light grid coordinates using two corners
  (2-neighbor lights) n−1 apart: with shortest-path lengths d0 and d1 to them (breadth-first
  search via a boolean matrix product), column = (d0 − d1 + n − 1)/2 and
  row = (d0 + d1 − (n − 1))/2. Then try all 8 rotations and flips and keep the one that maps
  the offsets from light 1 to lights 2 and 3 onto the target offsets.

#### Idioms
- `f&.> boxes` then `;`: apply f inside each box ("under open"), then raze the results
  into one table. Use this instead of `". ;._2` when lines have different lengths:
  `".` would pad short rows with 0s.
- `1 (<"1 edges , |."1 edges)} (N , N) $ 0`: amend `}` writes 1 at each index. `<"1`
  boxes each (a,b) row so it is one cell index; `|."1` adds (b,a) for symmetry.
- `A +/ . * mask`: matrix product ("sum of products"); with a 0/1 mask, counts each
  row's live neighbors.
- `A +./ . *. fr`: boolean matrix product ("OR of ANDs"); every node next to the
  frontier, i.e. one breadth-first search step. `> seen` then drops visited nodes.
- `sgns *"1 2"1 _ perms`: rank pairs every sign row with every 2x2 permutation, giving
  all 8 rotations/flips. `D +/ . * |: M` applies M to each row of D (`|:` transposes).
- `_ - _` is a NaN error: replace infinities (`0 (I. _ = d)} d`) before arithmetic.
- `if.` only works inside an explicit definition (`3 : 0`), not at a script's top level;
  there, pick by index instead: `ex { a ,: b` (`,:` stacks a and b as two items).

### Day 7: Lava Flows

#### Approach
Rules place named locations: `X is at x,y`, `Y is dx,dy from X` and `Z is between X and Y`.
Every rule fits one form, target = v + c1·ref1 + c2·ref2, with a dummy location fixed at
0,0 standing in for missing refs.

- **Part a (find SHOVEL):** resolve in rounds. Each round computes, all at once, every rule
  whose refs are known and whose target isn't, until SHOVEL is known. Midpoints can be
  halves, so values are exact rationals.
- **Part b (find X):** X is never defined, only used as a ref, and "between" rules with two
  unknown ends mean no order of single-rule steps reaches it (running rules backwards
  doesn't help either). Treat all rules as one linear system, with one unknown per name
  and x, y as two right-hand sides, and solve with Gauss-Jordan elimination. There are
  more unknowns than equations, but X is fixed: its column has a pivot, and that pivot's
  row has no weight on any free unknown.

#### Idioms
- `num =: [: x: [: ". rplc&(...)`: capped fork chain (`[:` means "no left argument");
  `x:` makes exact (extended/rational) numbers, so `-:` (halve) gives `1r2` not 0.5.
- `'tg r1 r2' =: |: syms i. 3 {."1 R`: `i.` turns names into indices, `|:` makes each
  column a row, and the multiple assignment names the rows.
- Multiple assignment opens one level of boxing: `'Y X' =. 0 4 { w` gives strings;
  `'Y X' =. <"0 (0 4 { w)` keeps them boxed.
- `'X'` is an atom but a name cut from input is a 1-item list, so `<'X'` never matches;
  ravel first: `< , 'X'`.
- `a:` is the empty box; here it names a dummy location fixed at 0,0.
- `tg =/ i. n`: table of `=`; an E x n 0/1 matrix marking each row's target column.
  `(tg =/ i. n) - (c1 * r1 =/ i. n) + ...` builds a whole equation matrix with no loops.
- `((i , r) { m) (r , i)} m`: swap rows i and r in one amend.
- `m - (col * r ~: i. # m) */ r { m`: `*/` is the outer product; subtracting it clears a
  pivot column in every other row (one Gauss-Jordan step).
- `x:^:_1 y`: inverse of `x:`, back to floats (much faster for elimination).
- `(1 {.~ #) y` is a fork, `(# y) {. 1`, not "first item of y"; that is `1&{. y` or `{. y`.
- A J error in a script waits at "Press ENTER to inspect"; run with `</dev/null` (and
  `timeout`) so a failure exits instead of hanging.
- `(# syms) 2 $ 0x` is a syntax error ("noun noun"): the shape must be one list,
  `((# syms) , 2) $ 0x`.

### Day 8: Word Pass

#### Approach
A seed string is extended in steps: step N appends, reversed, the N letters starting at
the Nth letter (0-based indices N−1 to 2N−2). The password is a run of letters at a given
start position.

- **Part a (start near 1,500):** small enough to build the string, but the part b method
  below handles both parts, so the final script uses it for both.
- **Part b (start past 10^14):** trace each password position back to the seed instead of
  building the string. After k steps the string has s + k(k+1)/2 letters. For a position
  p ≥ s, take m as the largest k with k(k+1)/2 ≤ p − s: p was written by step m + 1, at
  offset j = p − s − m(m+1)/2 into its copy, and the copy is reversed, so p came from
  index 2m − j. Each jump shrinks p to about √(2p), so all 16 positions reach the seed
  after a few jumps. m comes from a floating-point square root, corrected by one in
  either direction with exact integer checks.

#### Idioms
- `val =: (2 + i.&':') }. ]`: fork; `i.&':'` finds the colon, and `}. ]` drops it and the
  space after it, leaving the value text.
- `'start len' =: ". &> val&.> 1 2 { lines`: apply `val` inside each box, then open each
  result and read it as a number (`". &>`), and name the two values.
- `step =: 4 : 'y , |. (x - 1) }. (_1 + 2 * x) {. y'`: one-line explicit verb, read right
  to left: take 2N−1 letters, drop N−1, reverse (`|.`), append.
- `tri =: -:@(* >:)`: the hook `(* >:) k` is k × (k+1); `-:@` halves it.
- `back^:_ positions`: repeat until nothing changes; seed positions map to themselves, so
  it stops once every position is in the seed.
- `(y < s) } p ,: y`: amend as a per-item choice; the 0/1 mask picks row 1 (`y`) or row 0
  (`p`) of the stacked pair for each position.
- `m - d < tri m`: a boolean is 0 or 1, so subtracting it decrements m only where the
  float estimate was too high.
