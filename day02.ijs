f  =: getenv 'AOC_INPUT'
assert fexist f
in =: fread f
k  =: 'roygbv' i. in -. LF            NB. color letters -> indices 0..5
assert k < 6                           NB. stop on any unexpected character

dist  =: >:@(6&|)@<:@(] - 0 , }:)      NB. 1 + ((k - prev - 1) mod 6)
rearr =: 3 : 'y /: 6 | - y'            NB. sort by (-k) mod 6: r, v, b, g, y, o

p1 =: +/@dist
p2 =: p1@rearr

echo p1 k
echo p2 k
exit 0