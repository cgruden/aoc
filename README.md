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

### Day 9: Peaceful Parlor

#### Approach
A grid of traces (`| - F 7 L J`), obstructions (`#`) and damaged cells (`.`). Every trace
connects in exactly two directions, and connections must agree between neighbors.

**The arrays.** The board is held as stacks of boolean planes, each the size of the board:

- **Candidates C, R×W×6:** six R×W planes, one per shape in the order `| - F 7 L J`.
  Plane k has a 1 wherever the cell could still be shape k. Reading down the last axis
  at one cell gives that cell's 6-item candidate vector instead. A given trace is 1 in
  exactly one plane, `.` is 1 in all six, and `#` is 0 in all six.
- **Directions, R×W×4:** a 6×4 table S says which directions (up, right, down, left) each
  shape connects. The boolean matrix product `C +./ . *. S` works along the last axis, so
  it folds the six shape planes into four direction planes. Plane d of "yes" is 1 where
  some candidate connects in direction d, and plane d of "no" (from `-. S`) is 1 where
  some candidate does not. `#` and everything beyond the board edge count as "no" in
  every plane.

**Why whole planes solve it.** The rule is local and the same for every cell: a cell
connects up exactly when the cell above it connects down. Shifting the "down" plane down
one row (`|.!.` fills the edge) puts, at every cell at once, what the cell above can do;
the other three directions work the same way. Shape k then survives at a cell only if,
in all four directions, the neighbor can match it: "yes" where k connects, "no" where it
does not. That is one elementwise AND per plane, for the whole board in a single step.
Each step only removes shapes that some neighbor rules out, so every removal is a sound
deduction and the candidates only shrink; `^:_` repeats until they stop changing.

- **Part a (deduce what you can):** run that propagation to a fixed point. A cell left
  with exactly one plane set is deduced; score those cells. The puzzle's own examples
  are this rule: a top-left `.` loses every shape needing up or left, leaving `F`, and a
  `.` between a right-connecting and a left-connecting trace can only be `-`.
- **Part b (one loop through every cell):** about 1,900 cells per board stay undecided,
  mostly in 2×2 blocks that can be wired two ways that look the same locally. Add the
  single-loop rule. A connection is definite where "yes" is 1 and "no" is 0; definite
  connections join cells into path segments, labelled by repeatedly taking the smallest
  cell index among each cell and its definite neighbors (with a jump to the label's
  label to speed it up). An undecided connection between the two ends of the same
  segment would close a loop that leaves cells out, so it is cut, unless that segment
  already holds every cell. Cutting removes the matching shapes from the planes on both
  sides. Alternating this with the propagation decides every cell, with no guessing.
  The script asserts the result is one loop: one shape and two connections per cell,
  and a single segment.

#### Idioms
- `g ="0 1 shapes`: rank pairs each character with the whole shape list, turning the
  R×W grid into R×W×6 one-hot planes in one step.
- `_1 |.!.0 m` and `1 |.!.0"1 m`: shift with fill. `|.` rotates; `!.0` shifts in 0s
  instead. Without `"1` it moves rows (neighbor above/below); with `"1`, within each row
  (neighbor left/right).
- `0 |: > u ; r ; d ; l`: box and open to stack four R×W matrices as 4×R×W, then `0 |:`
  moves axis 0 to the end (R×W×4). `u ,"0 r ,"0 d ,"0 l` does not do this.
- `C +./ . *. S`: a matrix product on an R×W×6 array works along its last axis, folding
  shape planes into direction planes; `F +./ . *. |: S` goes back from directions to shapes.
- `(1 + i. R) +/ 1000 * i. W`: addition table; every cell's position factor at once.
- `(RW , 4) $ , A`: `$` reshapes by items, so ravel first. Without `,`, an R×W×4 array
  became RW×4×W×4, which hit a "limit error" (out of memory) on the real board.
- `L =. {~ L <. <./"1 P { L`: segment labelling; take the smallest neighbor label, then
  jump (`{~` reflexive: `L { L`) so labels travel far in each pass.
- `(#/.~ L) {~ (~. L) i. L`: the size of each cell's group: key counts, mapped back
  to every cell with `i.`.

### Day 10: Icy Expanse

#### Approach
Regions (separated by blank lines) of mazes with robots (`@`) and shelters (`S`). Each
region has as many shelters as robots; the answer is the product of every region's
minimum number of instructions.

- **Part a (instructions to one robot at a time):** for each shelter, flood the open
  cells outward one step at a time, using day 9's edge-filling shifts on a 0/1 frontier
  plane; a robot's distance to that shelter is the step at which the flood reaches it.
  That gives a robots × shelters cost table. The cheapest one-to-one assignment comes from
  dynamic programming over subsets of shelters: f[mask] is the cheapest way to send the
  first popcount(mask) robots to the shelters in mask (4,096 states for 12 robots).
  Collisions are ignored; a separate check showed that, moving robots one at a time in
  a suitable order, no shortest path crosses another robot.
- **Part b (broadcast: one instruction moves every robot that can):** every robot turns
  out to be alone in its own compartment, so robots never collide, and a joint state is
  just each robot's position in its compartment, packed into one integer with mixed
  radix. Breadth-first search over joint states maps the whole frontier through one move
  table per direction, keeps unseen states, and stops at the first level where every
  robot is on a shelter. Unpruned, the 12-robot region reaches 22 million states in one
  level (17.8 GB). Pruning fixes that: for every pair of robots, an exact table of the
  instructions that pair alone needs from each joint position (computed backwards from
  "both on shelters" as 1 + the best of the four next positions, repeated to a fixed
  point). The largest pair value is a lower bound h, since any sequence that finishes all
  robots finishes every pair. Searching with a limit U and dropping states where
  level + h > U (raising U from h(start) until a goal appears) takes about 4 seconds and
  80 MB per input.

#### Idioms
- `(a: = lines , a:) <;._2 lines , a:`: cut with a boolean fret; boxes each run of lines
  ending at a blank one, splitting the input into regions.
- `spread =: (_1&(|.!.0)) +. (1&(|.!.0)) +. …`: a train of bonded edge-filled shifts; one
  flood step in all four directions as a reusable verb.
- `d =. (k * y) + d * -. y`: arithmetic "where"; stamps k on frontier cells, keeps d
  elsewhere (frontier cells are still `_` in d, and `_ * 0` is 0).
- `|. (k # 2) #: m`: the bits of m fixed to k digits, least significant first.
- `((nm { fm) <. new) nm} fm`: one amend relaxes every successor state at once.
- `sizes #. loc` and `sizes #: code`: mixed-radix packing of a joint state into one
  integer and back, so `~.` and `-.` work on plain numbers.
- `(i. # cells) cells} _1 $~ n`: an inverse lookup table (board cell -> list position).
- `(glob fr) {"_ 1 G`: the whole index matrix applied to each row of G (4 × N × k).
- `(Ta * nb) +/"1 Tb`: an outer sum within each matching pair of rows. `+"1/` instead
  pairs every row with every row, and runs silently when the lengths happen to match.
- `,/ ,"0/~ i. k`: all index pairs as rows; `,/` merges the first two axes (plain `,`
  would flatten everything).
- `(] <. 1 + <./@(nxt&{))^:_ d`: a tacit fixed-point relaxation. An inner `3 : '…'` verb
  cannot see its caller's locals, but `nxt&{` captures the value. For the same reason a
  multi-line helper must be defined at top level, not nested in another definition.
- `$` reshapes by items, again: `($ y) $ m` on a matrix m adds axes instead of doing
  nothing.

### Day 11: Sprawling Warehouse

#### Approach
- **Part a:** parse each line into a row `op X cond Y` (op 0 is `acc + X`, op 1 is
  `X - acc`; cond 0 means always, 1 means `acc < Y`, 2 means `acc > Y`). Running the
  program is a fold of the accumulator, starting at 2026, over the rows.
- **Part b:** run the program backwards on a set of values. The set is a table of
  disjoint inclusive intervals `lo hi`, starting as `2026 2026`. Before an instruction,
  the set is (where it runs ∩ op⁻¹(S)) ∪ (where it doesn't run ∩ S). Each op is a
  bijection (`acc + X` undoes to `lo-X .. hi-X`, `X - acc` to `X-hi .. X-lo`), so the
  pieces stay disjoint and their lengths simply add. The answer is the total length of
  the set before the first line. This takes about 100k intervals, which is
  instant, while the values span about ±10¹⁴, far too many to try one by one.

#### Idioms
- `y ] F.. step P`: fold (J 9). It starts from `y`, calls `row step acc` for each row
  in order and keeps only the final result (`]` passes it through). Part b folds the
  same way over `|. P` with a table of intervals as the accumulator.
- `op { (y + X) , X - y`: compute both results and index with a 0/1 flag, instead of
  `if.`.
- `' ' cut y` instead of `;:` to split a line: word formation splits `-8` into `-` and
  `8`, while `". '-8'` gives `_8`.
- `X - |."1 y`: maps intervals through `X - acc`; reversing each row keeps `lo <: hi`.
- `3 2 2 $ ...` then `c { T`: a lookup table of (runs, doesn't run) intervals per
  condition type, with `1 0` as an empty interval and `10x ^ 30` as infinity.
- `(#~ <:/"1) ((lo >. ...) ,. hi <. ...)`: intersect an interval with a list of
  intervals and drop the empty ones.
- Merging intervals: sort with `(/: {."1 y) { y`, flag where a new run starts, then
  keep `new # lo` and `(}. new , 1) # hi`.
- Precedence: `(a >. b) ,. c` needs its parentheses; without them `,.` binds first and
  the result is silently wrong.

### Day 12: Unfathomable Workshop

#### Approach
- **Part a:** the expanded map is 19¹⁰ cells across, so it is never built. Every
  mundane room has one door in the middle of each side, and its maze joins some of
  them. A scratch check on both inputs showed that a room expanded once (19 × 19
  mundane rooms) behaves exactly like its mundane room: only the middle opening of
  each side leads anywhere, and those openings link in the same pattern. By
  induction, every block at every level is a 4-door node, described by a 4 × 4 table
  of door-to-door distances. A level-k block's table comes from a shortest-path
  search over its sub-blocks' doors: joined inside a sub-block by its level k−1
  table, and across a shared side by 1 step. Level 0 uses the same search on the
  maze itself, with each cell a tiny block (an open cell joins its four doors at
  distance 0, a wall joins nothing). The answer is T's W → E distance after 1 + 8
  levels. That is 36 types × 10 levels of a 1444-node search, under a second.
- **Part b:** none; day 12 completes the calendar.

#### Idioms
- One verb for every level: `maze level"2 _ cell` builds level 0, and
  `(tmpl level"2 _ ])^:x` applies the template levels on top.
- `(<. [: <./"1 wt&+@(nb&{))"1^:_ d`: Bellman-Ford-style relaxation from several
  sources at once. `nb` is a fixed-width node × neighbour table. A missing neighbour
  points at the node itself with weight `_`.
- `(= i. 4) { _ 0`: a 4 × 4 table with 0 on the diagonal and `_` elsewhere (a wall
  cell).
- `(<3 1) { t` picks one entry; `3 1 { t` picks rows 3 and 1.
- `doors&{"2 maze`: the same boxed positions taken from every maze at once.
- `x:` on a float answer prints it in full: `echo` shows only 6 significant digits.
  Floats stay exact below 2⁵³.
