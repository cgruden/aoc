NB. Day 8: Word Pass
NB. Step N appends, reversed, the N letters starting at letter N (1-based), i.e.
NB. 0-based indices N-1 .. 2N-2. Part b starts the password past 10^14, so instead
NB. of building the string, trace each password position back to the seed.
NB. With s = seed length, the string has s + k(k+1)/2 letters after k steps. For a
NB. position p >= s, let m = the largest k with k(k+1)/2 <= p - s. Then p was
NB. written by step N = m+1, at offset j = p - s - m(m+1)/2 into its copy, and the
NB. copy is reversed, so p came from index 2N-2-j = 2m-j. Repeat until p < s.
NB. Each jump shrinks p to about sqrt(2p), so only a few are needed.

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: in -. CR
lines =: (#~ 0 < #&>) <;._2 txt , (LF ~: {: txt) # LF
assert 3 = # lines
val =: (2 + i.&':') }. ]                          NB. text after ': '
seed =: val > 0 { lines
'start len' =: ". &> val&.> 1 2 { lines
s =: # seed

tri =: -:@(* >:)                                  NB. k -> k(k+1)/2

back =: 3 : 0                                     NB. y = 0-based positions; one jump each
d =. y - s
m =. <. -: _1 + %: 1 + 8 * 0 >. d                 NB. float estimate of m ...
m =. m - d < tri m                                NB. ... corrected down
m =. m + d >: tri >: m                            NB. ... or up, exactly
p =. (+: m) - d - tri m                           NB. 2m - j
(y < s) } p ,: y                                  NB. seed positions stay put
)

password =: 3 : 'seed {~ back^:_ (y - 1) + i. len'   NB. y = 1-based start

echo password start
echo password start + 100000000000000
exit 0
