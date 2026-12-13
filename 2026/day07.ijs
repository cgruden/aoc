NB. Day 7: Lava Flows
NB. Every rule has the form  target = v + (c1 * ref1) + c2 * ref2 :
NB.   "X is at x,y"           X = x,y            (refs: a dummy fixed at 0,0)
NB.   "Y is dx,dy from X"     Y = X + dx,dy
NB.   "Z is between X and Y"  Z = X/2 + Y/2
NB. Part a: resolve in rounds. Each round computes, all at once, every rule whose
NB. refs are known and whose target is not, until SHOVEL is known. Midpoints may
NB. be halves, so values are exact rationals (x:).
NB. Part b: X is only ever a ref, and rounds (even run backwards) never reach it,
NB. because "between" rules with two unknown ends must be solved together.
NB. So treat the rules as a linear system (one unknown per name; x and y are two
NB. right-hand sides) and Gauss-Jordan eliminate. There are more unknowns than
NB. equations, but X is fixed if its column has a pivot and that pivot's row has
NB. no weight on any free (non-pivot) column.

require 'strings'                                 NB. for rplc

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: in -. CR
lines =: (#~ 0 < #&>) <;._2 txt , (LF ~: {: txt) # LF

num =: [: x: [: ". rplc&('+' ; '' ; '-' ; '_' ; ',' ; ' ')   NB. '+17,-161' -> 17 _161

rule =: 3 : 0               NB. line -> 5 boxes: target;ref1;ref2;c1 c2;v
w =. <;._1 ' ' , y
select. # w
case. 4 do. (0 { w) , a: , a: , (< 0 0) , < num > 3 { w   NB. a: names the dummy
case. 5 do. (0 { w) , (4 { w) , a: , (< 1 0) , < num > 2 { w
case. 6 do. (0 { w) , (3 { w) , (5 { w) , (< 1r2 1r2) , < 0 0
case. do. assert 0
end.
)

R    =: > rule&.> lines                           NB. one row of 5 boxes per rule
syms =: a: , ~. , 3 {."1 R                        NB. all names; index 0 is the dummy
n    =: # syms
'tg r1 r2' =: |: syms i. 3 {."1 R                 NB. target and ref indices
'c1 c2' =: |: x: > 3 {"1 R                        NB. coefficients
v    =: x: > 4 {"1 R                              NB. E x 2 offsets
calc =: 3 : 'v + (c1 * r1 { y) + c2 * r2 { y'      NB. y = V -> every rule's value

resolve =: 3 : 0                                  NB. y = index of the name to find
V  =. (n , 2) $ 0x                                NB. coordinates (dummy stays 0,0)
kn =. 1 {.~ n                                     NB. known mask: only the dummy
while. -. y { kn do.
  rd =. (r1 { kn) *. (r2 { kn) *. -. tg { kn      NB. rules ready this round
  assert +./ rd                                   NB. stuck: name unreachable
  V  =. (rd # calc V) (rd # tg)} V
  kn =. 1 (rd # tg)} kn
end.
y { V
)

NB. Part b. tg =/ i. n is an E x n table with 1 where rule e's target is column j,
NB. so row e of A reads  target - c1*ref1 - c2*ref2 = v.  The last row fixes the
NB. dummy at 0. Floats (x:^:_1) keep the elimination fast; the answer is rounded.
A =: (tg =/ i. n) - (c1 * r1 =/ i. n) + c2 * r2 =/ i. n
M =: x:^:_1 (A , (i. n) = 0) ,. v , 0 0

gj =: 3 : 0                                       NB. Gauss-Jordan; last 2 cols = rhs
m  =. y
pc =. 0 $ 0                                       NB. pivot column of each pivot row
r  =. 0
for_j. i. n do.
  if. r = # m do. break. end.
  c =. | r }. j {"1 m
  if. 1e_9 > >./ c do. continue. end.             NB. no pivot: j is a free column
  i =. r + (i. >./) c                             NB. partial pivoting: largest entry
  m =. ((i , r) { m) (r , i)} m                   NB. swap rows i and r
  m =. ((r { m) % (< r , j) { m) r} m             NB. scale pivot row to 1
  m =. m - ((j {"1 m) * r ~: i. # m) */ r { m     NB. clear column j in other rows
  pc =. pc , j
  r =. >: r
end.
pc ; r {. m
)

solve =: 3 : 0                                    NB. y = name index -> its x,y
'pc G' =. gj M
assert y e. pc                                    NB. X has a pivot ...
row =. (pc i. y) { G
assert 1e_6 > >./ | ((i. n) -. pc) { row          NB. ... and no free-variable weight
xy =. <. 0.5 + _2 {. row
assert 1e_6 > >./ | xy - _2 {. row                NB. whole numbers
xy
)

fmt =: 3 : 0                                      NB. two whole numbers -> 'x,y'
assert y = <. y
((": {. y) , ',' , ": {: y) rplc '_' ; '-'
)

partb =: 3 : 0
if. -. (< , 'X') e. syms do. '0' return. end.     NB. the example has no X
fmt solve syms i. < , 'X'                         NB. , : 'X' is an atom; names are lists
)

echo fmt resolve syms i. <'SHOVEL'
echo partb ''
exit 0
