f   =: getenv 'AOC_INPUT'
assert fexist f                              NB. stop early if no readable file
in  =: fread f
ids =: ". ;._2 in , (LF ~: {: in) # LF       NB. one number per line -> numeric list

p1 =: */@(3&{.)@(~. \: #/.~)
p2 =: */@(3&{.)@(~. /: #/.~)

c =: \:~ #/.~ ids
assert (2 { c) > 3 { c     NB. 3rd-most-common count must beat the 4th

echo p1 ids
echo p2 ids
exit 0