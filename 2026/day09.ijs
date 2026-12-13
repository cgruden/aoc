NB. Day 9: Peaceful Parlor
NB. Constraint propagation over stacked boolean planes.
NB.
NB. Candidates C, shape R x W x 6. Read it as six R x W boolean planes, one per
NB. shape in the order | - F 7 L J: plane k is a map of the board with a 1 wherever
NB. the cell could still be shape k. Looking down the last axis at one cell gives
NB. its 6-item candidate vector instead. A given trace is 1 in exactly one plane,
NB. '.' is 1 in all six, '#' is 0 in all six.
NB.
NB. Directions, shape R x W x 4. S (6 x 4) says which directions (up, right, down,
NB. left) each shape connects. The boolean matrix product C +./ . *. S works along
NB. the last axis, so it folds the six shape planes into four direction planes:
NB. plane d of "yes" is 1 where some candidate connects in direction d, and
NB. plane d of "no" (using -. S) is 1 where some candidate does not. '#' counts
NB. as "no" in every plane, and so does everything beyond the board edge.
NB.
NB. Why whole planes work: the rule is local and the same for every cell. A cell
NB. connects up exactly when the cell above it connects down. Shifting the "down"
NB. plane down one row (|.!. fills the edge) puts, at every cell at once, what the
NB. cell above can do; the same for the other three directions. Then shape k
NB. survives at a cell only if, in all four directions, the neighbor can match it:
NB. "yes" from the neighbor where k connects, "no" where it does not. That is one
NB. elementwise AND per plane, for the whole board in a single step.
NB.
NB. Each step only removes shapes that some neighbor rules out, so every removal
NB. is a sound deduction, and C only shrinks: ^:_ repeats until it stops changing.
NB. A cell left with exactly one plane set is deduced. The puzzle's own examples
NB. are this rule: a top-left '.' loses every shape needing up or left, leaving F;
NB. a '.' between a right-connecting and a left-connecting trace must connect both
NB. ways, which only - does.

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: in -. CR
assert */ txt e. '#.|-F7LJ' , LF
g   =: > (#~ 0 < #&>) <;._2 txt , (LF ~: {: txt) # LF

shapes =: '|-F7LJ'
S =: 6 4 $ 1 0 1 0  0 1 0 1  0 1 1 0  0 0 1 1  1 1 0 0  1 0 0 1   NB. U R D L
cost =: 2 3 5 7 11 13

given =: (g ="0 1 shapes)                         NB. R x W x 6: one-hot for given traces
C0    =: given +. g = '.'                         NB. '.' -> all six candidates
wall  =: g = '#'

NB. neighbor value lined up with each cell; fill = value assumed beyond the edge
nbr =: 4 : 0                                      NB. x = fill, y = R x W x 4 per-direction
u =. _1 |.!.x 2 {"1 y                             NB. cell above, its "down"
r =.  1 |.!.x"1 (3 {"1 y)                         NB. cell to the right, its "left"
d =.  1 |.!.x 0 {"1 y                             NB. cell below, its "up"
l =. _1 |.!.x"1 (1 {"1 y)                         NB. cell to the left, its "right"
0 |: > u ; r ; d ; l                              NB. stack 4 x R x W, move axis 0 last
)

fit =: 4 : '*./"1 (S *."1 x) +. (-. S) *."1 y'    NB. x, y = can / can-not 4-vectors -> 6

step =: 3 : 0                                     NB. y = candidates R x W x 6
yes =. y +./ . *. S                               NB. can connect, per direction
no  =. wall +. y +./ . *. -. S                    NB. can not connect (walls: yes)
ok  =. (0 nbr yes) fit"1 (1 nbr no)
given +. y *. ok                                  NB. given traces stay fixed
)

pos =: (1 + i. # g) +/ 1000 * i. {: $ g           NB. 1 + row + 1000 * col
score =: 3 : 0                                    NB. y = candidates -> print time
one =. 1 = +/"1 y                                 NB. deduced (or given) cells
+/ , one * pos * (one * (i.&1)"1 y) { cost
)

NB. Part b: every non-# cell is a trace, all in one loop. Add the loop rule:
NB. a connection is definite where a cell can only connect that way (yes and not
NB. no). Definite connections join cells into path segments. If an undecided
NB. connection would join the two ends of one segment, it would close a loop that
NB. leaves other cells out, so it must be "no" (unless that segment already holds
NB. every cell). Alternate this with step^:_ until neither changes anything.
RW  =: */ $ g
N   =: +/ , -. wall                               NB. cells the loop must visit
idx =: ($ g) $ i. RW                              NB. cell numbers; RW = off-board
NB4 =: (RW , 4) $ , 0 |: > (_1 |.!.RW idx) ; (1 |.!.RW"1 idx) ; (1 |.!.RW idx) ; _1 |.!.RW"1 idx

segments =: 3 : 0               NB. y = candidates -> yes ; no ; D ; labels L
yes =. (RW , 4) $ , y +./ . *. S
no  =. (RW , 4) $ , wall +. y +./ . *. -. S
D   =. yes > no                                   NB. definite connections
P   =. (D * NB4) + (-. D) * i. RW                 NB. definite neighbor, else self
L   =. i. RW                                      NB. segment labels: min cell index
old =. _1
while. -. old -: L do.
  old =. L
  L =. {~ L <. <./"1 P { L                        NB. take neighbors' min, then jump
end.
yes ; no ; D ; L
)

loopcut =: 3 : 0                                  NB. y = candidates -> fewer candidates
'yes no D L' =. segments y
dd  =. +/"1 D                                     NB. definite degree 0, 1 or 2
sz  =. (#/.~ L) {~ (~. L) i. L                    NB. size of each cell's segment
end1 =. (1 = dd) , 0                              NB. segment end (off-board: no)
F   =. (yes *. no) *. (1 = dd) *. (NB4 { end1) *. (L = NB4 { L , _1) *. sz < N
y *. ($ y) $ , -. F +./ . *. |: S                 NB. drop shapes using a cut edge
)

solve =: 3 : 0                                    NB. y = candidates
c =. step^:_ y
while. -. c -: n =. step^:_ loopcut c do. c =. n end.
c
)

isloop =: 3 : 0                                   NB. y = candidates: one loop over all?
'yes no D L' =. segments y
cells =. , -. wall
ok =. cells = 1 = +/"1 (RW , 6) $ , y             NB. one shape per cell, none on walls
ok =. ok *. cells <: 2 = +/"1 D                   NB. every cell connects twice
ok *. 1 = # ~. cells # L                          NB. all cells in one segment
)

Ca =: step^:_ C0
Cb =: solve Ca
assert *./ isloop Cb
echo score Ca
echo score Cb
exit 0
