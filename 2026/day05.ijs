NB. Day 5: Rhythmic Factory
NB. Breadth-first over the set of reachable displayed values. One step applies
NB. every button to every value (a table, via press"0 0/) and adds the results to
NB. the values already there, so after 3 steps we have everything reachable in
NB. AT MOST 3 presses. ~. (nub) removes duplicates after each step.
NB. Values are extended integers (x suffix) so big products cannot overflow.
NB. Append, replace and bksp work on the decimal string (": y), while *, / and
NB. oct work on the number itself.

require 'strings'                                 NB. for rplc

f   =: getenv 'AOC_INPUT'
assert fexist f
in  =: fread f
txt =: (in -. '[]' , CR) rplc LF ; ' '            NB. drop brackets, newlines -> spaces
btns =: (#~ 0 < #&>) <;._1 ' ' , txt              NB. boxed button labels, e.g. '*9' '1->9'

num =: [: ". '0' , ,&'x'                          NB. digits -> extended int; '' -> 0

press =: 4 : 0                                    NB. x = boxed button, y = value
b =. > x
s =. ": y
if. +./ '->' E. b do.                             NB. [A->B]: replace all A with B
  i =. 1 i.~ '->' E. b
  num s rplc (i {. b) ; (i + 2) }. b
elseif. '*' = {. b do. y * num }. b
elseif. '/' = {. b do. <. y % num }. b            NB. % gives a rational; <. floors it
elseif. b -: 'oct' do. 10 #. 8 #.inv y            NB. octal digits read as decimal
elseif. b -: 'bksp' do. num (1 < # s) # }: s      NB. one digit -> '' -> 0
elseif. do. num ((y ~: 0) # s) , b                NB. append; 0 is replaced
end.
)

assert 0 123 -: (num '') , num '0123'

step =: 3 : '~. y , , btns press"0 0/ y'          NB. keep old values: "at most"

NB. Part b: any number of presses, but a result over four digits leaves the
NB. value unchanged. Since there are at most 10000 values, a search outward from 0
NB. ends. Only the frontier (values first found in the previous round)
NB. needs pressing; stop when a round finds nothing new.
pressb =: 4 : 'y [^:(9999 < ]) x press y'         NB. keep y if result is too big

reachb =: 3 : 0
seen =. front =. y
while. # front do.
  front =. (~. , btns pressb"0 0/ front) -. seen  NB. new values only
  seen =. seen , front
end.
seen
)

echo +/ step^:3 ,0x
echo +/ reachb ,0x
exit 0
