NB. Day 10: Icy Expanse
NB. Per region: for each shelter, flood the open cells outward one step at a time
NB. (a 0/1 frontier plane, spread with edge-filling shifts as on day 9); a robot's
NB. distance to that shelter is the step at which the flood first reaches it. That
NB. gives a robots x shelters cost table (_ = unreachable). Then pick the cheapest
NB. one-to-one assignment by dynamic programming over subsets of shelters:
NB. f[mask] = cheapest way to send the first (popcount mask) robots to the
NB. shelters in mask. Answer: the product of every region's minimum.
NB. Collisions are ignored. Checked separately for the two shared mazes (3 and
NB. 2 robots): moving robots one at a time in a suitable order, no robot's
NB. shortest path crosses another robot's start or finished shelter, so the
NB. assignment cost is achievable.

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: in -. CR
assert */ txt e. '.#@S' , LF
lines =: <;._2 txt , (LF ~: {: txt) # LF          NB. keep blank lines: they split regions
regions =: (#~ 0 < #&>) (a: = lines , a:) <;._2 lines , a:
grids =: >&.> regions                             NB. each region as a char matrix

NB. one flood step: the frontier's four neighbors, edge-filled with 0
spread =: (_1&(|.!.0)) +. (1&(|.!.0)) +. (_1&(|.!.0)"1) +. 1&(|.!.0)"1

dists =: 4 : 0                                    NB. x = open plane, y = start plane
d =. ($ y) $ _                                    NB. distance map, _ = not reached
seen =. y
k =. 0
while. +./ , y do.
  d =. (k * y) + d * -. y                         NB. stamp this frontier's distance
  y =. x *. (spread y) > seen                     NB. next frontier: new open cells
  seen =. seen +. y
  k =. >: k
end.
d
)

assign =: 3 : 0                                   NB. y = k x k cost table -> min total
k =. # y
fm =. 0 , (<: 2 ^ k) $ _                          NB. f[mask]; f[0] = 0
for_m. i. 2 ^ k do.
  if. _ = m { fm do. continue. end.
  bits =. |. (k # 2) #: m                         NB. bit j <-> shelter j
  r =. +/ bits                                    NB. next robot to place
  if. r = k do. continue. end.
  av =. I. -. bits                                NB. free shelters
  nm =. m + 2 ^ av
  fm =. ((nm { fm) <. (m { fm) + av { r { y) nm} fm
end.
{: fm
)

region =: 3 : 0                                   NB. y = char matrix -> min instructions
open =. y ~: '#'
rb =. I. , y = '@'                                NB. robot cells, as flat indices
sh =. I. , y = 'S'
assert (# rb) = # sh
cost =. 0 $~ 0 , # rb                             NB. one row per shelter
for_s. sh do.
  cost =. cost , rb { , open dists ($ y) $ s = i. */ $ y
end.
assign |: cost                                    NB. robots x shelters
)

NB. Part b (broadcast): one instruction moves every robot that can move. Every
NB. robot is alone in its own compartment, so robots never collide, and a joint
NB. state is just each robot's position in its compartment, packed into one number
NB. with mixed radix (sizes #. positions). Breadth-first search over joint states:
NB. each step maps a whole frontier through one move table per direction, keeping
NB. only unseen states, and stops at the first level with every robot on a shelter.
NB. Unpruned, the 12-robot region reaches 22 million states in one level. So prune
NB. with a lower bound h: for every pair of robots, an exact table of how many
NB. instructions that pair alone needs from each joint position (solved backwards
NB. from "both on shelters": 1 + the best of the four next positions, to a fixed
NB. point); h = the largest pair value (single-robot distance where pair tables
NB. would be too big). Any sequence that finishes all robots finishes every pair,
NB. so h never overestimates. Search with limit U = h(start), dropping states at
NB. level l with l + h > U; raise U by 1 until a goal is found.

h =: 3 : 0                                        NB. state numbers -> lower bounds
loc =. hS #: y
m =. >./"1 hD {~ hO +"1 loc
for_ab. hP do.
  'a b' =. ab
  m =. m >. (> ab_index { hT) {~ ((a {"1 loc) * b { hS) + b {"1 loc
end.
m
)

broadcast =: 3 : 0                                NB. y = grid -> min broadcast instructions
open =. , y ~: '#'
W =. {: $ y
rb =. I. , y = '@'
k =. # rb
cr =. 0 $ a:                                      NB. each robot's compartment cells
for_p. rb do. cr =. cr , < I. _ > , (($ y) $ open) dists ($ y) $ p = i. */ $ y end.
sizes =. # &> cr
off =. +/\ 0 , }: sizes
cells =. ; cr                                     NB. global index -> board cell
L =. (i. # cells) cells} _1 $~ # open             NB. board cell -> global index
G =. 0 $~ 0 , # cells
for_dl. (- W) , 1 , W , _1 do.
  t =. cells + dl * (cells + dl) { open           NB. stay put if a wall is there
  G =. G , t { L
end.
shel =. (, y = 'S') {~ cells                      NB. global index on a shelter?
D =. cells { , (($ y) $ open) dists y = 'S'      NB. single-robot distance
NB. pair tables: exact two-robot distance from every joint position
pr =. (#~ </"1) ,/ ,"0/~ i. k                     NB. all pairs a < b
pr =. pr #~ 20000 >: */"1 pr { sizes              NB. only small ones
PD =. 0 $ a:
for_ab. pr do.
  'a b' =. ab
  na =. a { sizes
  nb =. b { sizes
  Ta =. (G {"1~ (a { off) + i. na) - a { off      NB. 4 x na local moves
  Tb =. (G {"1~ (b { off) + i. nb) - b { off
  nxt =. (Ta * nb) +/"1 Tb                        NB. 4 x na x nb joint moves
  nxt =. (4 , na * nb) $ , nxt                    NB. joint state = ia * nb + ib
  gl =. , (((a { off) + i. na) { shel) *./ ((b { off) + i. nb) { shel
  d =. _ * -. gl                                  NB. 0 at goals, _ elsewhere
  d =. (] <. 1 + <./@(nxt&{))^:_ d                 NB. tacit: nxt&{ captures nxt
  PD =. PD , < d
end.
code =. sizes&#.
'hS hO hD hP hT' =: sizes ; off ; D ; pr ; < PD    NB. globals for h
st =. , code (rb { L) - off
U =. {. h st
while. 1 do.
  fr =. st
  seen =. fr
  lv =. 0
  found =. 0
  while. (# fr) *. -. found do.
    if. +./ *./"1 shel {~ off +"1 sizes #: fr do. found =. 1 break. end.
    nx =. ~. , code"1 ((off +"1 sizes #: fr) {"_ 1 G) -"1 off
    fr =. nx -. seen
    lv =. >: lv
    fr =. fr #~ U >: lv + h fr                    NB. prune: cannot finish within U
    seen =. seen , fr
  end.
  if. found do. lv return. end.
  U =. >: U
end.
)

echo */ x: region&> grids
echo */ x: broadcast&> grids
exit 0
