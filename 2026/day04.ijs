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

ok =: 4 : 0                                       NB. x = period, y = barcode
p =. y , (x | - # y) # '?'                        NB. pad with ? to a multiple of x
m =. (x ,~ x %~ # p) $ p                          NB. rows of width x; columns = residue classes
*./ 1 >: +/ (+./@(m&=))"0 'roygbv'                NB. each column has at most one known color
)

period =: 3 : 0                                   NB. smallest period that works
p =. 1
while. -. p ok y do. p =. >: p end.
p
)

giant =: ; lines                                  NB. part b: one barcode, newlines removed

echo +/ period &> lines
echo period giant
exit 0