NB. Day 12: Unfathomable Workshop
NB. Every mundane room has one door in the middle of each side (N E S W) and its
NB. maze joins some of those doors. Checked on both inputs: a room expanded once
NB. (19 x 19 mundane rooms) behaves exactly like its own mundane room, as only the
NB. middle opening of each side leads anywhere and those link in the same pattern.
NB. By induction every block at every level is a 4-door node, described by a 4 x 4
NB. table of door-to-door distances.
NB. A level-k block's table comes from a shortest-path search over its n x n
NB. sub-blocks: nodes are the 4 doors of each sub-block, joined inside a sub-block
NB. by its level k-1 table and across a shared side by 1 step. The same step makes
NB. level 0 from the maze itself, with each cell a tiny block: an open cell joins its
NB. doors at distance 0, a wall joins nothing.
NB. The workshop is T at level 1 + 8 expansions; the answer is its W -> E distance.

f   =: getenv 'AOC_INPUT'
assert fexist f
lines =: (#~ 0 < #&>) cutLF (fread f) -. CR
n     =: # > 1 { lines
rooms =: (_ , 1 + +: n) $ lines                       NB. header, template, maze
names =: 6 {"1 > {."1 rooms                           NB. Room "X":  -> X
tmpl  =: names i. > (1 + i. n) {"1 rooms              NB. types x n x n type indices
maze  =: '#' = > (1 + n + i. n) {"1 rooms             NB. types x n x n, 1 = wall
h     =: <. n % 2
doors =: <"1 (0 , h) , (h , n - 1) , ((n - 1) , h) ,: h , 0   NB. N E S W, row col
assert 0 = , doors&{"2 maze                            NB. every door is open

NB. template level tables -> 4 x 4 door distances (doors N E S W = 0 1 2 3)
level =: 4 : 0
 nodes =. i. 4 * n * n                                NB. node = 4 * block + door
 b =. <. nodes % 4
 p =. 4 | nodes
 r =. <. b % n
 c =. n | b
 nb1 =. (4 * b) +/ i. 4                               NB. doors of the same block ...
 wt1 =. ,/ (, x) { y                                  NB. ... at its table's distances
 ok =. p {"0 1 (r > 0) ,. (c < n - 1) ,. (r < n - 1) ,. c > 0  NB. a block beyond this door?
 tgt =. (4 * b + p { (-n) , 1 , n , _1) + p { 2 3 0 1 NB. its facing door, 1 step away
 nb =. nb1 ,. (ok * tgt) + nodes * -. ok              NB. no block: point at self ...
 wt =. wt1 ,. ok { _ 1                                NB. ... at infinite cost
 src =. 0 1 2 3 + 4 * h , ((h * n) + n - 1) , (((n - 1) * n) + h) , h * n
 d =. (src =/ nodes) { _ 0
 d =. (<. [: <./"1 wt&+@(nb&{))"1^:_ d                NB. relax to a fixed point
 src {"1 d
)

cell =: 2 4 4 $ (16 $ 0) , , (= i. 4) { _ 0           NB. open cell, wall cell
L0   =: maze level"2 _ cell
Lk   =: 4 : '(tmpl level"2 _ ])^:x y'                 NB. x more template levels
T    =: names i. 'T'
echo x: (<3 1) { T { (1 + 8) Lk L0
echo 0
exit 0
