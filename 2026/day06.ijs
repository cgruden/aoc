NB. Day 6: Obscured Airfield
NB. The lights form a square grid. On the outer ring every light has fewer than 4
NB. neighbors, and every inner light has exactly 4. So removing every light with
NB. fewer than 4 live neighbors peels off exactly one ring and leaves a smaller
NB. square grid. Repeat until a single light remains: that is the middle
NB. (the side length must be odd, which the final assert checks).

require 'strings'                                 NB. for rplc

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: in -. CR
assert */ txt e. '0123456789-,' , LF
lines =: (#~ 0 < #&>) <;._2 txt , (LF ~: {: txt) # LF

NB. one line '5-7,6,2' -> rows 5 7 , 5 6 , 5 2 (light, neighbor)
pairs =: 3 : 0
n =. ". y rplc '-' ; ' ' ; ',' ; ' '
({. n) ,. }. n
)
edges =: ; pairs&.> lines                         NB. E x 2 edge list
N     =: >: >./ , edges                           NB. IDs index 0..N-1
A     =: 1 (<"1 edges , |."1 edges)} (N , N) $ 0  NB. symmetric adjacency matrix
alive0 =: 1 (, edges)} N $ 0                      NB. IDs that exist

middle =: 3 : 0                                   NB. y = alive mask
while. 1 < +/ y do.
  y =. y *. 4 <: A +/ . * y                       NB. drop lights with < 4 live neighbors
end.
assert 1 = +/ y                                   NB. odd side: one light left
{. I. y
)

NB. Part b: give every light grid coordinates, then orient the grid.
NB. A corner has 2 neighbors. Take one corner c0 as (0,0) and a corner c1 at
NB. distance n-1 as (0,n-1). A light at (row,col) is d0 = row+col steps from c0 and
NB. d1 = row+(n-1-col) steps from c1, so col = (d0-d1+n-1)/2, row = (d0+d1-(n-1))/2.
NB. Then try the 8 rotations/flips M (signed permutation matrices) and keep the
NB. one mapping the offsets 1->2 and 1->3 onto the target offsets.

dist =: 3 : 0                                     NB. y = start ID -> steps to every light
d =. N $ _
fr =. 1 y} N $ 0                                  NB. frontier mask
k =. 0
while. +./ fr do.
  d =. k (I. fr)} d
  fr =. (A +./ . *. fr) > d < _                   NB. neighbors of frontier, not yet seen
  k =. >: k
end.
0 (I. _ = d)} d                                   NB. unused IDs: 0, not infinity
)

n  =: %: +/ alive0
assert n = <. n
corners =: I. alive0 *. 2 = +/ A
d0 =: dist c0 =: {. corners
d1 =: dist c1 =: {. corners #~ (n - 1) = corners { d0
P  =: (-: d0 + d1 - n - 1) ,. -: d0 - d1 - n - 1   NB. row ,. col  (J: a - b - c = a - (b - c))

NB. targets for lights 1 2 3, and the light asked about (the example uses its own)
ex =: n = 3                                       NB. 1 for the example grid
tg =: ex { (3 2 $ 47 30  29 59  56 35) ,: 3 2 $ 11 20  10 22  12 20
q  =: ex { 2026 7

perms =: 2 2 2 $ 1 0 0 1  0 1 1 0                 NB. identity, swap
sgns  =: _1 ^ #: i. 4                             NB. 1 1, 1 _1, _1 1, _1 _1
ms    =: ,/ sgns *"1 2"1 _ perms                  NB. 8 2 2: diag(s) times perm
D =: (2 3 { P) -"1 (1 { P)                        NB. offsets 1->2, 1->3 on our grid
T =: (}. tg) -"1 {. tg                            NB. the same offsets at the targets
ok =: (T -: D +/ . * |:)"2 ms
assert 1 = +/ ok
M  =: {. ok # ms
xy =: ({. tg) + ((q { P) - 1 { P) +/ . * |: M

echo middle alive0
echo (": {. xy) , ',' , ": {: xy
exit 0
