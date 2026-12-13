NB. Day 7: Lava Flows
NB. Every rule has the form  target = v + (ref1 + ref2) / 2 :
NB.   "Y is dx,dy from X"     ref1 = ref2 = X, v = dx,dy
NB.   "Z is between X and Y"  ref1 = X, ref2 = Y, v = 0,0
NB.   "X is at x,y"           ref1 = ref2 = a dummy location fixed at 0,0, v = x,y
NB. Resolve in rounds: each round computes, all at once, every rule whose refs are
NB. known and whose target is not, until SHOVEL is known. Midpoints may be
NB. halves, so values are exact rationals (x:).

require 'strings'                                 NB. for rplc

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: in -. CR
lines =: (#~ 0 < #&>) <;._2 txt , (LF ~: {: txt) # LF

num =: [: x: [: ". rplc&('+' ; '' ; '-' ; '_' ; ',' ; ' ')   NB. '+17,-161' -> 17 _161

rule =: 3 : 0                                     NB. line -> target ; ref1 ; ref2 ; v
w =. <;._1 ' ' , y
select. # w
case. 4 do. (0 { w) , a: , a: , < num > 3 { w    NB. a: (empty box) names the dummy
case. 5 do. (0 { w) , (4 { w) , (4 { w) , < num > 2 { w
case. 6 do. (0 { w) , (3 { w) , (5 { w) , < 0 0
case. do. assert 0
end.
)

R    =: > rule&.> lines                           NB. table: one row of 4 boxes per rule
syms =: a: , ~. , 3 {."1 R                        NB. all names; index 0 is the dummy
'tg r1 r2' =: |: syms i. 3 {."1 R                 NB. target and ref indices
v    =: > 3 {"1 R                                 NB. E x 2 offsets

resolve =: 3 : 0                                  NB. y = index of the name to find
V  =. ((# syms) , 2) $ 0x                            NB. coordinates (dummy stays 0,0)
kn =. 1 {.~ # syms                                NB. known mask: only the dummy
while. -. y { kn do.
  rd =. (r1 { kn) *. (r2 { kn) *. -. tg { kn      NB. rules ready this round
  assert +./ rd                                   NB. stuck: SHOVEL unreachable
  V  =. (rd # v + -: (r1 { V) + r2 { V) (rd # tg)} V
  kn =. 1 (rd # tg)} kn
end.
y { V
)

xy =: resolve syms i. <'SHOVEL'
assert xy = <. xy                                 NB. whole numbers
echo ((": {. xy) , ',' , ": {: xy) rplc '_' ; '-'
echo 0
exit 0
