NB. Day 4: Perilous Pier
NB. A barcode of length n printed from p instructions is those p colors repeated, so position i gets 
NB. instruction i mod p. A period p works if every residue class mod p (positions r, r+p, r+2p, ...) 
NB. has no two known colors that disagree. 
NB. ? positions are wildcards. 
NB. The period p = n always works because each position is its own class, 
NB. so the answer is the smallest p in 1..n that works.
NB. 
NB. For a given p, pad the barcode with ? to a multiple of p and reshape it into rows of width p. 
NB. Each column is then one residue class. For each column, drop the ?s and check that all remaining 
NB. characters are equal.

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: in -. CR
assert */ txt e. 'roygbv?' , LF                  NB. only colors, ?, newlines
lines =: <;._2 txt , (LF ~: {: txt) # LF
assert */ 0 < # &> lines                          NB. no blank lines

col =: 3 : 0                                      NB. one column: known chars all equal?
k =. y -. '?'
*./ k = {. k
)

ok =: 4 : 0                                       NB. x = period, y = barcode
p =. y , (x | - # y) # '?'                        NB. pad with ? to a multiple of x
m =. (x ,~ x %~ # p) $ p                          NB. rows of width x
*./ col"1 |: m                                    NB. every column consistent
)

period =: 3 : '1 + 1 i.~ (1 + i. # y) ok"0 _ y'   NB. smallest period that works

echo +/ period &> lines
echo 0                                            NB. part 2 placeholder
exit 0