NB. Day 3: Foggy Forest
NB. Count axis-aligned squares with a tree at each corner. 
NB. Tree = #
NB. Ground = .
NB. Handle one side length d at a time (1 up to the smaller grid dimension minus 1).
NB. 
NB. 1. Vertical pairs. For a side d, v[r][c] is 1 if there's a tree at (r,c) and at (r+d,c). 
NB.    That's the grid with its first d rows dropped, ANDed with the grid with its last d rows dropped.
NB. 2. Horizontal pairs. A square exists at (r,c) if v[r][c] and v[r][c+d] are both 1. 
NB.    That's v with the first d columns dropped, ANDed with v with the last d columns dropped.
NB. 3. Count. Sum all the 1s for each d, then sum over all d.

NB. Part B - squares do not need to align to axes.
NB. A square is fixed by one corner p and an edge vector (a, b). 
NB. Go counterclockwise, and the other corners are p+(a,b), p+(a−b, a+b) and p+(−b, a). 
NB. Requiring a ≥ 1, b ≥ 0 counts each square exactly once, because the four edges of a square are 90° 
NB. rotations of each other and only one falls in that quadrant. 
NB. The cases b = 0 (axis-aligned) and a = b (45° diamonds) fall out naturally.
NB. 
NB. With s = a + b, all four corners fit inside an s × s bounding box. So for each (a, b):
NB. Slide each of the four corner offsets over the grid by dropping rows and columns, 
NB. with every slice cut to the same size, (R−s) × (C−s).
NB. AND the four 0/1 matrices together, then sum.
NB. 
NB. Loop s from 1 to min(R,C) − 1 and a from 1 to s (b = s − a).

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: in -. CR
assert */ txt e. '#.' , LF                      NB. only trees, ground, newlines
g   =: '#' = > <;._2 txt , (LF ~: {: txt) # LF  NB. 0/1 matrix, 1 = tree

NB. part 1: axis-aligned squares of side x
cnt =: 4 : 0
v =. (x }. y) *. (-x) }. y
+/ , (x }."1 v) *. (-x) }."1 v
)

p1 =: 3 : 0
+/ (1 + i. <: <./ $ y) cnt"0 _ y
)

NB. part 2: squares at any rotation. x = a,b with a>=1, b>=0 (each square
NB. counted once); corners are p, p+(a,b), p+(a-b,a+b), p+(-b,a)
sq =: 4 : 0
'a b' =. x
sz =. ($ y) - a + b
offs =. 4 2 $ 0 0 , a , b , (a - b) , (a + b) , (-b) , a
t =. 1
for_o. offs do.
  'dr dc' =. o
  t =. t *. sz {. ((b + dr) , dc) }. y
end.
+/ , t
)

p2 =: 3 : 0
tot =. 0
for_s. 1 + i. <: <./ $ y do.
  for_a. 1 + i. s do.
    tot =. tot + (a , s - a) sq y
  end.
end.
tot
)

echo p1 g
echo p2 g
exit 0