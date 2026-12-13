NB. Day 11: Sprawling Warehouse
NB. Each line becomes a row  op X cond Y :  op 0 = acc+X, 1 = X-acc;
NB. cond 0 = always, 1 = acc<Y, 2 = acc>Y. Running the program is a fold of the
NB. accumulator over the rows.
NB. Part b runs it backwards on a set of values, kept as an n x 2 table of disjoint
NB. inclusive intervals lo hi, starting from 2026 2026. Before an instruction the
NB. set is  (cond meets op^-1 S) , (not-cond meets S) : op is a bijection
NB. (acc+X undoes as lo-X..hi-X, X-acc as X-hi..X-lo), so the pieces stay
NB. disjoint. The answer is the total length of the set before the first line.

f   =: getenv 'AOC_INPUT'
assert fexist f
lines =: cutLF (fread f) -. CR

parse =: 3 : 0
 w =. ' ' cut y
 add =. 'acc' -: > 2 { w
 X =. ". > (add { 2 4) { w
 if. 9 = # w do. (-. add) , X , (1 + '<>' i. {. > 7 { w) , ". > 8 { w
 else. (-. add) , X , 0 0 end.
)
P =: x: parse"1 > lines

NB. row step acc -> new acc
step =: 4 : 0
 'op X c Y' =. x
 if. c = 1 do. if. y >: Y do. y return. end. end.
 if. c = 2 do. if. y <: Y do. y return. end. end.
 op { (y + X) , X - y
)
run =: 3 : 'y ] F.. step P'

B =: 10x ^ 30                                         NB. stands in for infinity
meet =: 4 : '(#~ <:/"1) (({. x) >. {."1 y) ,. ({: x) <. {:"1 y'   NB. interval x meets list y
merge =: 3 : 0                    NB. sort, then join touching intervals
 y =. (/: {."1 y) { y
 new =. 1 , (}. {."1 y) > 1 + }: {:"1 y               NB. starts a new run
 (new # {."1 y) ,. (}. new , 1) # {:"1 y
)
back =: 4 : 0                     NB. row back S -> values before the row
 'op X c Y' =. x
 inv =. op { (y - X) ,: X - |."1 y
 NB. per cond 0 1 2: the interval where it runs, then where it does not
 T =. 3 2 2 $ (-B) , B , 1 0 , (-B) , (Y - 1) , Y , B , (Y + 1) , B , (-B) , Y
 'in out' =. <"1 c { T
 merge (in meet inv) , out meet y
)

echo run 2026x
echo +/ >: -~/"1 (1 2 $ 2026x) ] F.. back |. P
exit 0
