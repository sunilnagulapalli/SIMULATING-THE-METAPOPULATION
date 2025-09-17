globals [
  total-prey-eaten      ; Total prey eaten by tigers
  total-tigers          ; Total number of tigers
  dead-tigers           ; Total number of dead tigers
  dead-tigers-in-fights ; Total number of tigers dead in fights
  river-patches         ; Agentset of patches that represent the river
  urban-patches         ; Agentset of patches that represent the urban area
  mountain-patches      ; Agentset of patches that represent mountains
  total-cubs            ; Total number of cubs
  total-mothers         ; Total number of mother tigers
  tigers-hunted-by-humans ; Number of tigers hunted by humans
  dead-tigers-by-humans   ; Total number of tigers dead due to human hunting
]

breed [tigers tiger]
breed [deers deer]
breed [rabbits rabbit]
breed [buffalos buffalo]
breed [trees tree]
breed [grasses grass]
breed [humans human]


turtles-own [
  energy            ; Energy level of tigers and preys
  age               ; Age of the tiger
  hunger-level      ; Hunger level of the tiger
  thirst-level      ; Thirst level of tigers and preys
  gender            ; Gender of the tiger (male or female)
  territory         ; Territory boundary for each tiger
  mother            ; Mother of the tiger (if any)
  side              ; Indicates which side of the road the animal is on (1 or 2)
]

patches-own [
  has-grass?        ; Boolean indicating if the patch has grass
  is-urban?         ; Boolean indicating if the patch is part of the urban area
  has-tree?         ; Boolean indicating if the patch has a tree
  is-mountain?      ; Boolean indicating if the patch is a mountain
  elevation         ; Elevation value of the patch for mountain shape
]

to setup
  clear-all
  set total-prey-eaten 0
  set total-tigers tiger-count  ; Use slider for initial number of tigers
  set dead-tigers 0
  set dead-tigers-in-fights 0
  set total-cubs 0
  set total-mothers 0
  set river-patches []
  set urban-patches patches with [pcolor = gray]

  setup-urban
  setup-rivers
  setup-trees
  setup-grass
  setup-mountains



  ; Create tigers on both sides of the road
  create-tigers total-tigers [
    ;set color ifelse-value (shape = "tiger-male") [red] [red]
    set shape one-of ["tiger-male" "tiger-female"]
    set size ifelse-value (shape = "tiger-male") [2] [1.5]
    set energy tiger-energy  ; Use slider value for initial energy
    set age tiger-age
    set hunger-level tiger-hunger  ; Use slider value for initial hunger level
    set thirst-level tiger-thirst  ; Use slider value for initial thirst level
    set gender ifelse-value (shape = "tiger-male") ["male"] ["female"]
    set territory (list (random-xcor - 10) (random-xcor + 10) (random-ycor - 10) (random-ycor + 10))
    setxy random-xcor (ifelse-value (random-float 1 < 0.7) [random 10 + 10] [random 10 - 10])
    set side ifelse-value (pycor > 0) [1] [2]
    set mother nobody
    avoid-urban
  ]

  ; Create preys on both sides of the road
  create-deers deer-count [  ; Use slider for initial number of preys
    ;set color 28
    set shape "deer"
    set size 1.5
    set energy deer-energy  ; Use slider value for initial prey energy
    setxy random-xcor (ifelse-value (random-float 1 < 0.7) [random 10 + 10] [random 10 - 10])
    set side ifelse-value (pycor > 0) [1] [2]
    avoid-urban
  ]

  ; Create rabbits on both sides of the road
  create-rabbits rabbit-count [  ; Use slider for initial number of rabbits
    set color white
    set shape "rabbit"
    set size 1.2
    set energy rabbit-energy  ; Use slider value for initial rabbit energy
    setxy random-xcor (ifelse-value (random-float 1 < 0.7) [random 10 + 10] [random 10 - 10])
    set side ifelse-value (pycor > 0) [1] [2]
    avoid-urban
  ]

  ; Create boars on both sides of the road
  create-buffalos buffalo-count [  ; Use slider for initial number of boars
    ;set color black
    set shape "boar"
    set size 2
    set energy buffalo-energy  ; Use slider value for initial boar energy
    setxy random-xcor (ifelse-value (random-float 1 < 0.7) [random 10 + 10] [random 10 - 10])
    set side ifelse-value (pycor > 0) [1] [2]
    avoid-urban
  ]
  ; Create humans
  create-humans 2 [
    set shape "person"
    set size 3.5
    set color white
    setxy random-xcor random-ycor
  ]

  reset-ticks
  update-population-graph  ; Call to update the graph at the start
end



;Create Mountains
to setup-mountains
  ; Clear previous mountain info
  ask patches [
    set is-mountain? false
    set elevation 0
  ]

  ; Define the first mountain above the road
  create-mountain min-pxcor max-pxcor (0 + 5) max-pycor

  ; Define the second mountain below the road
  create-mountain min-pxcor max-pxcor min-pycor (0 - 5)

  ; Set mountain patches for reference
  set mountain-patches patches with [is-mountain?]
end

to create-mountain [min-x max-x min-y max-y]
  let center-x random-xcor  ; Randomly place the peak horizontally
  let center-y (min-y + (max-y - min-y) / 2)  ; Center the peak vertically

  ; Define the size and height of the mountain
  let mountain-radius random 5 + 6
  let max-elevation random 3 + 3

  ; Create the sloping mountain shape by adjusting patch elevation
  ask patches with [pxcor >= min-x and pxcor <= max-x and pycor >= min-y and pycor <= max-y] [
    let distance-to-center sqrt ((pxcor - center-x) ^ 2 + (pycor - center-y) ^ 2)

    if distance-to-center < mountain-radius [
      set elevation max-elevation - (distance-to-center * max-elevation / mountain-radius)
      set pcolor scale-color 72 elevation 0 max-elevation  ; Color based on elevation
      set is-mountain? true
      set has-grass? true

      ; Add grass to lower elevations
      if elevation < max-elevation / 3 [
        set has-grass? true
        set pcolor green
      ]
    ]
  ]
end

to avoid-mountains
  if is-mountain? [
    move-to one-of neighbors  ; Move to a neighboring patch if it's a mountain
  ]
end


;Create urban
to setup-urban
  let urban-width 10
  let urban-height 5
  let urban-length 50


  ask patches [
    set is-urban? false
    set pcolor green
  ]

  ; Urban area definitions
  ; Bottom-left corner
  ask patches [
    if (pxcor >= min-pxcor and pxcor <= min-pxcor + urban-width) and
       (pycor >= min-pycor and pycor <= min-pycor + urban-width) [
      set pcolor gray
      set is-urban? true
    ]
  ]

  ; Bottom-right corner
  ask patches [
    if (pxcor >= max-pxcor - urban-width and pxcor <= max-pxcor) and
       (pycor >= min-pycor and pycor <= min-pycor + urban-height) [
      set pcolor gray
      set is-urban? true
    ]
  ]

  ; Top-left corner
  ask patches [
    if (pxcor >= min-pxcor and pxcor <= min-pxcor + urban-width) and
       (pycor >= max-pycor - urban-height and pycor <= max-pycor) [
      set pcolor gray
      set is-urban? true
    ]
  ]

  ; Top-right corner
  ask patches [
    if (pxcor >= max-pxcor - urban-width and pxcor <= max-pxcor) and
       (pycor >= max-pycor - urban-height and pycor <= max-pycor) [
      set pcolor gray
      set is-urban? true
    ]
  ]
  ; Bottom-line
  ask patches [
    if (pxcor >= min-pxcor and pxcor <= min-pxcor + urban-length) and
       (pycor >= min-pycor and pycor <= min-pycor + 0.5) [
      set pcolor gray
      set is-urban? true
    ]
  ]
  ; Bottom-left line
  ask patches [
    if (pxcor >= min-pxcor and pxcor <= min-pxcor + 0.5) and
       (pycor >= min-pycor and pycor <= min-pycor + 16) [
      set pcolor gray
      set is-urban? true
    ]
  ]
  ; Bottom-line
  ask patches [
    if (pxcor >= max-pxcor - 0.5 and pxcor <= max-pxcor) and
       (pycor >= min-pycor and pycor <= min-pycor + 16) [
      set pcolor gray
      set is-urban? true
    ]
  ]
   ; Top-left corner
  ask patches [
    if (pxcor >= min-pxcor and pxcor <= min-pxcor + 50) and
       (pycor >= max-pycor - 0.5 and pycor <= max-pycor) [
      set pcolor gray
      set is-urban? true
    ]
  ]


  set urban-patches patches with [is-urban?]
  setup-buildings


  ;Create Road
  let road-thickness 1
  let road-y -7.5  ; Y-coordinate of the road

  ; Define road area horizontally across the patch grid
  ask patches [
    if (pycor >= road-y - road-thickness and pycor <= road-y + road-thickness) [
      ;set pcolor black
      set pcolor black
      set is-urban? true
    ]
  ]

end


;Create buildings
to setup-buildings
  ask n-of 100 urban-patches [
    let building-color one-of [violet orange red green]
    set pcolor building-color
  ]
end

;Create grass
to setup-grass
  ask patches [
    set has-grass? false
    if not is-urban? [
      if random 100 < 50 [
        set has-grass? true
        set pcolor green
      ]
    ]
  ]
end

;Create Trees
to setup-trees
  ask patches [
    if not is-urban? and random 100 < 20 [
      set has-tree? true
      sprout-trees 1 [
        set color 57
        set size 1
        set shape "tree"
        setxy pxcor pycor
      ]
    ]
  ]
end


;Create Rivers
to setup-rivers
  ; Existing river
  ask patches [
    if pxcor > min-pxcor and pycor = -10 [
      set pcolor 91
      set river-patches lput self river-patches
    ]
  ]

  ; Additional rivers
  ask patches [
    if (pxcor >= -10 and pxcor <= 10) and (pycor = 5) [
      set pcolor 92
      set river-patches lput self river-patches
    ]
    if (pxcor = -5 and pycor >= -5 and pycor <= 5) [
      set pcolor blue
      set river-patches lput self river-patches
    ]
    if (pxcor = 0 and pycor >= 0 and pycor <= -5) [
      set pcolor blue
      set river-patches lput self river-patches
    ]
    if pxcor > min-pxcor and pycor = 10 [
      set pcolor 91
      set river-patches lput self river-patches
    ]
  ]
  set river-patches patch-set river-patches
end

;Tiger Movement
to move-tiger
  let x1 item 0 territory
  let x2 item 1 territory
  let y1 item 2 territory
  let y2 item 3 territory
  let new-x xcor + dx
  let new-y ycor + dy
  let within-territory? (new-x >= x1) and (new-x <= x2) and (new-y >= y1) and (new-y <= y2)

  if within-territory? [
    rt random 50 - random 50
    fd 30
    avoid-urban
  ]

  if age >= 4 [
    ;set color 15
    set shape ifelse-value (gender = "male") ["tiger-male"] ["tiger-female"]
    set size ifelse-value (gender = "male") [2] [1.5]
    ;set energy energy - 0.5
    ;set hunger-level hunger-level + 1
    avoid-urban

  ]

  ; Young tigers follow their mother if they are present
  if mother != nobody [
    set color 46
    ;set shape "cat"
    let mother-tiger mother
    if is-agent? mother-tiger [
      face mother-tiger
      fd 0.1
      avoid-urban

    ]
  ]

  ; Random chance for tiger to cross the road
  if (side = 1 and pycor < 1 and random 100 < 5) or
     (side = 2 and pycor > -1 and random 100 < 5) [
    cross-road
  ]
end


;Deer Movement
to move-deer
  rt random 50 - random 50
  fd 1

  avoid-urban
  set energy energy - 0.1
  set thirst-level thirst-level - 0.1
  if pcolor = green [
    set energy energy + 0.35
    set pcolor 33
    set has-grass? false
  ]

  ; Random chance for deer to cross the road
  if (side = 1 and pycor < 1 and random 100 < 5) or
     (side = 2 and pycor > -1 and random 100 < 5) [
    cross-road
  ]
end

;Rabbit Movement
to move-rabbit
  rt random 50 - random 50
  fd 1

  avoid-urban
  set energy energy - 0.1
  set thirst-level thirst-level - 0.1
  if pcolor = green [
    set energy energy + 0.3
    set pcolor 33
    set has-grass? false
  ]

  ; Random chance for rabbit to cross the road
  if (side = 1 and pycor < 1 and random 100 < 5) or
     (side = 2 and pycor > -1 and random 100 < 5) [
    cross-road
  ]
end

;Buffalo Movement
to move-buffalo
  rt random 50 - random 50
  fd 1

  avoid-urban
  set energy energy - 0.1
  set thirst-level thirst-level - 0.1
  if pcolor = green [
    set energy energy + 0.25
    set pcolor 33
    set has-grass? false
  ]

  ; Random chance for buffalo to cross the road
  if (side = 1 and pycor < 1 and random 100 < 5) or
     (side = 2 and pycor > -1 and random 100 < 5) [
    cross-road
  ]
end

to avoid-urban
  if is-urban? [
    rt random 180
    fd 180
  ]
end


;Humans Movement
to move-human
  rt random 360
  fd 1
  avoid-urban
end

to human-hunt-tiger
  if floor (count tigers / 10) > tigers-hunted-by-humans [
    ; Human hunts a tiger
    ask humans [
      ; Move towards the nearest tiger
      let target-tiger min-one-of tigers [distance myself]
      if target-tiger != nobody [
        face target-tiger
        fd 1
        if distance target-tiger < 1 [
          ; Hunt the tiger
          ask target-tiger [
            set total-tigers total-tigers - 1  ; Decrease total tiger count
            set dead-tigers dead-tigers + 1    ; Increment dead tiger count
            die
          ]
          set dead-tigers-by-humans dead-tigers-by-humans + 1
          set tigers-hunted-by-humans tigers-hunted-by-humans + 1
        ]
      ]
    ]
  ]
end


;Hunt Deer
to hunt-deer
  if age >= 4[
    let deer-in-range one-of deers in-radius 0.2
    if deer-in-range != nobody [
      ask deer-in-range [
       die
    ]
    set energy energy + 50
    set hunger-level 0
    set total-prey-eaten total-prey-eaten + 1
  ]
  ]

end


;Hunt Buffalo
to hunt-buffalo
  if age >= 4[
    let buffalo-in-range one-of buffalos in-radius 0.15
  if buffalo-in-range != nobody [
    ask buffalo-in-range [
      die
    ]
    set energy energy + 70
    set hunger-level 0
    set total-prey-eaten total-prey-eaten + 1
  ]
  ]

end

;Hunt Rabbit
to hunt-rabbit
  if age >= 4[
    let rabbit-in-range one-of rabbits in-radius 0.1
  if rabbit-in-range != nobody [
    ask rabbit-in-range [
      die
    ]
    set energy energy + 30
    set hunger-level 0
    set total-prey-eaten total-prey-eaten + 1
  ]
  ]

end

;Hunt tigers by humans
to hunt-tigers
  ask humans [
    let target one-of tigers-here  ; Select a random tiger near the human
    if target != nobody [
      ; Simulate hunting the tiger
      ask target [
        die  ; Tiger dies
        set tigers-hunted-by-humans tigers-hunted-by-humans + 1  ; Increment the count
      ]
    ]
  ]
end

;Movement of animals on mountains
to move-animals
  ask tigers [
    avoid-urban
    adjust-speed-in-mountains  ; Slower movement on mountains

  ]
  ask deers [
    avoid-urban
    adjust-speed-in-mountains  ; Slower movement on mountains

  ]
  ask rabbits [
    avoid-urban
    adjust-speed-in-mountains  ; Slower movement on mountains

  ]
  ask buffalos [
    avoid-urban
    adjust-speed-in-mountains  ; Slower movement on mountains

  ]
end

to adjust-speed-in-mountains
  if is-mountain? [
    if random-float 1.0 < 0.5 [
      move-to one-of neighbors  ; Move slower by only moving 50% of the time
    ]
  ]

    move-to one-of neighbors  ; Regular movement on non-mountain patches

end


;Regeneration of grass
to grow-grass
  ask patches [
    if not has-grass? and not is-urban? and random 100 < 10 [
      set has-grass? true
      set pcolor green
    ]
  ]
end


;Regeneration od Deer
to regenerate-deer
  ask deers [
    if energy > 100 [
      hatch-deers 1 [
        set energy 50
        set thirst-level 100 ; New prey starts with full thirst level
        set side side  ; Inherit side from parent
        setxy random-xcor random-ycor
        avoid-urban
      ]
      set energy energy / 2
    ]
  ]
end


;Regeneration of Rabbit
to regenerate-rabbit
  ask rabbits [
    if energy > 100 [
      hatch-rabbits 1 [
        set energy 50
        set thirst-level 100 ; New rabbit starts with full thirst level
        set side side  ; Inherit side from parent
        setxy random-xcor random-ycor
        avoid-urban
      ]
      set energy energy / 2
    ]
  ]
end


;Regeneration od Buffalo
to regenerate-buffalo
  ask buffalos [
    if energy > 100 [
      hatch-buffalos 1 [
        set energy 50
        set thirst-level 100 ; New boar starts with full thirst level
        set side side  ; Inherit side from parent
        setxy random-xcor random-ycor
        avoid-urban
      ]
      set energy energy / 2
    ]
  ]
end


;Regeneration of Rivers
to regenerate-rivers
  ask river-patches [
    if ticks mod 365 = 0 [ ; Regenerate river every year
      set pcolor 93
    ]
  ]
end


;Animals Drinks water
to drink-water
  if any? river-patches in-radius 1 [
    set thirst-level thirst-level - 2
    if thirst-level < 0 [ set thirst-level 0 ]
  ]
end



to cross-road
  if side = 1 [
    set side 2
    setxy xcor (-1 * abs(ycor)) ; Move to the less populated side
  ]

    set side 1
    setxy xcor abs(ycor) ; Move to the more populated side

end

to update-tiger-counts
  ; Update the count of cubs and mothers
  set total-cubs count tigers with [age < 4]
  set total-mothers count tigers with [mother != nobody]
end



to go
  if not any? turtles [ stop ]
  ask tigers [ move-tiger ]
  ask deers [ move-deer ]
  ask rabbits [ move-rabbit ]
  ask buffalos [ move-buffalo ]
  ask tigers [ hunt-deer ]
  ask tigers [ hunt-rabbit ]
  ask tigers [ hunt-buffalo ]
  ask tigers [ check-death ]
  ask turtles [ drink-water ] ; Both tigers and preys drink water
  grow-grass
  regenerate-rivers
  ask tigers [ reproduce-tiger ]
  ask tigers [ defend-territory ]
  regenerate-deer
  regenerate-rabbit
  regenerate-buffalo
  human-hunt-tiger
  ask humans [ move-human ]
  hunt-tigers  ; Human hunting procedure
  tick
  update-tiger-counts
  display-tiger-info
  update-tiger-stats
  update-population-graph  ; Call to update the graph each tick
end




;Tiger Deaths
to check-death
  if age > 15 or energy <= 20 or hunger-level > 100 or thirst-level <= 0 [
    show (word "Tiger died. Age: " age " Energy: " energy " Hunger: " hunger-level " Thirst: " thirst-level)
    set total-tigers total-tigers - 1  ; Decrease total tiger count
    set dead-tigers dead-tigers + 1   ; Increment dead tiger count
    die
  ]

  set age age + 1 / 365  ; Age increases by 1 year for every 365 ticks
end



;Tiger reproduction
to reproduce-tiger
  if age >= 4[
    if hunger-level < 20 and random-float 1 < 0.005 [
    let feamle-tiger one-of tigers with [gender = "male" and distance myself < 3]
    ;if female-tiger != nobody [
        let cub-count random 4
        hatch-tigers cub-count [
        set energy 50
        set age 1
        set hunger-level 50
        set thirst-level 100 ; New tiger starts with full thirst level
        set gender ifelse-value (random 2 = 1) ["male"] ["female"]
        set shape ifelse-value (gender = "male") ["tiger-male"] ["tiger-female"]
        set size ifelse-value (gender = "male") [1.5] [1]
        set territory (list (random-xcor - 10) (random-xcor + 10) (random-ycor - 10) (random-ycor + 10))
        set mother self
        set side side  ; Inherit side from mother
        set shape "cub"
        avoid-urban
      ]
      set total-tigers total-tigers + cub-count

    ]

  ]

end


;Defending Territory
to defend-territory
  let intruder one-of other tigers in-radius 1
  if intruder != nobody [
    let intruder-territory item 0 [territory] of intruder
    let intruder-x2 item 1 [territory] of intruder
    let intruder-y2 item 3 [territory] of intruder
    let intruder-within-territory? (xcor >= intruder-territory) and (xcor <= intruder-x2) and (ycor >= item 2 [territory] of intruder) and (ycor <= intruder-y2)

    if intruder-within-territory? [
      if gender = "male" and [gender] of intruder = "male" [
        fight intruder
      ]
    ]
  ]
end


;Tiger internal Fights
to fight [intruder]
  if random 2 = 0 [
    ask intruder [
      set total-tigers total-tigers - 1  ; Decrease total tiger count
      set dead-tigers dead-tigers + 1   ; Increment dead tiger count
      die
    ]

    set dead-tigers-in-fights dead-tigers-in-fights + 1 ; Increment dead tigers in fights count
  ]
end




;Creat Population graph
to update-population-graph
  set-current-plot "Population Count"
  set-current-plot-pen "Tigers"
  plot count tigers
  set-current-plot-pen "Deers"
  plot count deers
  set-current-plot-pen "Rabbits"
  plot count rabbits
  set-current-plot-pen "Buffalos"
  plot count buffalos
end


;Create Update status
to update-tiger-stats
  let total-tiger count tigers
  let male-tigers count tigers with [gender = "male"]
  let female-tigers count tigers with [gender = "female"]
  let cub-tigers count tigers with [age < 4]  ; Assume cubs are less than 3 years old
  let dead-tiger dead-tigers  ; Assuming `dead-tigers` is already being updated elsewhere in the code

  set total-tigers total-tigers
  set total-mothers count tigers with [mother != nobody]
  set total-cubs count tigers with [age < 4]
end


; Create tiger graph
to display-tiger-info
  clear-output
  show (word "Tiger Count: " count tigers)
  show (word "Dead Tigers: " dead-tigers)
  show (word "Dead Tigers in Fights: " dead-tigers-in-fights)
  show (word "Male Tigers: " count tigers with [gender = "male"])
  show (word "Female Tigers: " count tigers with [gender = "female"])
  show (word "Cubs Count: " total-cubs)
  show (word "Mother Tigers Count: " total-mothers)
   show (word "Tigers Hunted by Humans: " tigers-hunted-by-humans)
end
@#$#@#$#@
GRAPHICS-WINDOW
210
10
1011
682
-1
-1
13.0
1
10
1
1
1
0
1
1
1
-30
30
-25
25
0
0
1
ticks
30.0

BUTTON
50
23
113
56
NIL
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
125
23
188
56
NIL
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

MONITOR
62
341
168
386
Total Prey Eaten
total-prey-eaten
17
1
11

MONITOR
34
99
112
144
Total Tigers
count tigers with [age > 4] +  count tigers with [age < 4]
17
1
11

PLOT
1058
455
1258
605
Population Count
Ticks
Count 
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"Tigers" 1.0 0 -2674135 true "" "plot count tigers"
"Deers" 1.0 0 -13345367 true "" "plot count deers"
"Rabbits" 1.0 0 -723837 true "" "plot count rabbits"
"Buffalos" 1.0 0 -11053225 true "" "plot count Buffalos"

BUTTON
62
62
182
95
NIL
display-tiger-info
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

MONITOR
122
200
202
245
Dead Tigers
dead-tigers
17
1
11

MONITOR
51
294
180
339
Dead Tigers in Fights
dead-tigers-in-fights
17
1
11

MONITOR
122
101
196
146
Male Tigers
count tigers with [gender = \"male\"]
17
1
11

MONITOR
36
152
125
197
Female Tigers
count tigers with [gender = \"female\"]
17
1
11

SLIDER
1153
151
1325
184
tiger-count
tiger-count
1
100
31.0
5
1
NIL
HORIZONTAL

SLIDER
1153
60
1325
93
deer-count
deer-count
10
500
110.0
10
1
NIL
HORIZONTAL

SLIDER
1154
105
1326
138
tiger-energy
tiger-energy
10
200
66.0
2
1
NIL
HORIZONTAL

SLIDER
1155
11
1327
44
deer-energy
deer-energy
10
100
49.0
3
1
NIL
HORIZONTAL

SLIDER
1337
195
1509
228
tiger-age
tiger-age
1
15
5.0
1
1
NIL
HORIZONTAL

MONITOR
128
151
208
196
Cubs Count
count tigers with [age < 4]
17
1
11

SLIDER
1152
195
1324
228
tiger-hunger
tiger-hunger
10
100
100.0
5
1
NIL
HORIZONTAL

SLIDER
1151
242
1323
275
tiger-thirst
tiger-thirst
5
100
75.0
10
1
NIL
HORIZONTAL

SLIDER
1333
10
1505
43
rabbit-count
rabbit-count
0
100
38.0
1
1
NIL
HORIZONTAL

SLIDER
1333
60
1505
93
rabbit-energy
rabbit-energy
0
100
28.0
1
1
NIL
HORIZONTAL

SLIDER
1334
108
1506
141
buffalo-count
buffalo-count
0
250
70.0
10
1
NIL
HORIZONTAL

SLIDER
1336
152
1508
185
buffalo-energy
buffalo-energy
0
100
51.0
1
1
NIL
HORIZONTAL

PLOT
1322
308
1522
458
Total Tiger
Ticks
Total number of tigers
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"Total Tigers" 1.0 0 -16777216 true "" "plot count tigers"

PLOT
1534
336
1734
486
Male Tigers
Ticks
Total number of male tigers
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"Male Tigers" 1.0 0 -16777216 true "" "plot count tigers with [gender = \"male\"]"

PLOT
1535
492
1735
642
Female Tigers
Ticks
Total number of female tigers
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"Female Tigers" 1.0 0 -16777216 true "" "plot count tigers with [gender = \"female\"]"

PLOT
1533
175
1733
325
Cub Tigers
Ticks
Number of  Cub Tigers
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"Cub Tigers" 1.0 0 -16777216 true "" "plot count tigers with [age < 3]"

PLOT
1330
493
1530
643
Dead Tigers
Ticks
Number of Dead Tigers
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"Dead Tigers" 1.0 0 -16777216 true "" "plot dead-tigers"

MONITOR
44
246
203
291
Tigers Hunted by Humans
tigers-hunted-by-humans
17
1
11

PLOT
1057
297
1257
447
tiger Count
NIL
NIL
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"Male Tigers" 1.0 0 -5298144 true "" "plot count tigers with [gender = \"male\"]"
"Female Tigers" 1.0 0 -955883 true "" "plot count tigers with [gender = \"female\"]"
"Cubs" 1.0 0 -987046 true "" "plot count tigers with [age < 4]"
"Mothers" 1.0 0 -14439633 true "" ";plot count tigers with [mother != nobody]"
"Adult Tigers" 1.0 0 -16645628 true "" "plot count tigers with [age > 4]"

MONITOR
36
198
115
243
Adult Tigers
count tigers with [age > 4]
17
1
11

@#$#@#$#@
## WHAT IS IT?

(a general understanding of what the model is trying to show or explain)

## HOW IT WORKS

(what rules the agents use to create the overall behavior of the model)

## HOW TO USE IT

(how to use the model, including a description of each of the items in the Interface tab)

## THINGS TO NOTICE

(suggested things for the user to notice while running the model)

## THINGS TO TRY

(suggested things for the user to try to do (move sliders, switches, etc.) with the model)

## EXTENDING THE MODEL

(suggested things to add or change in the Code tab to make the model more complicated, detailed, accurate, etc.)

## NETLOGO FEATURES

(interesting or unusual features of NetLogo that the model uses, particularly in the Code tab; or where workarounds were needed for missing features)

## RELATED MODELS

(models in the NetLogo Models Library and elsewhere which are of related interest)

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

boar
false
0
Polygon -16777216 true false 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -1 true false 73 210 86 251 62 249 48 208
Polygon -1 true false 25 114 16 195 9 204 23 213 25 200 39 123

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

building
false
0
Rectangle -11221820 true false 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -2674135 true false 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

cat
false
0
Line -7500403 true 285 240 210 240
Line -7500403 true 195 300 165 255
Line -7500403 true 15 240 90 240
Line -7500403 true 285 285 195 240
Line -7500403 true 105 300 135 255
Line -16777216 false 150 270 150 285
Line -16777216 false 15 75 15 120
Polygon -7500403 true true 300 15 285 30 255 30 225 75 195 60 255 15
Polygon -7500403 true true 285 135 210 135 180 150 180 45 285 90
Polygon -7500403 true true 120 45 120 210 180 210 180 45
Polygon -7500403 true true 180 195 165 300 240 285 255 225 285 195
Polygon -7500403 true true 180 225 195 285 165 300 150 300 150 255 165 225
Polygon -7500403 true true 195 195 195 165 225 150 255 135 285 135 285 195
Polygon -7500403 true true 15 135 90 135 120 150 120 45 15 90
Polygon -7500403 true true 120 195 135 300 60 285 45 225 15 195
Polygon -7500403 true true 120 225 105 285 135 300 150 300 150 255 135 225
Polygon -7500403 true true 105 195 105 165 75 150 45 135 15 135 15 195
Polygon -7500403 true true 285 120 270 90 285 15 300 15
Line -7500403 true 15 285 105 240
Polygon -7500403 true true 15 120 30 90 15 15 0 15
Polygon -7500403 true true 0 15 15 30 45 30 75 75 105 60 45 15
Line -16777216 false 164 262 209 262
Line -16777216 false 223 231 208 261
Line -16777216 false 136 262 91 262
Line -16777216 false 77 231 92 261

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cub
false
0
Line -7500403 true 285 240 210 240
Line -7500403 true 195 300 165 255
Line -7500403 true 15 240 90 240
Line -7500403 true 285 285 195 240
Line -7500403 true 105 300 135 255
Line -16777216 false 150 270 150 285
Line -16777216 false 15 75 15 120
Polygon -955883 true false 300 15 285 30 255 30 225 75 195 60 255 15
Polygon -16777216 true false 285 135 210 135 180 150 180 45 285 90
Polygon -1184463 true false 120 45 120 210 180 210 180 45
Polygon -1184463 true false 180 195 165 300 240 285 255 225 285 195
Polygon -955883 true false 180 225 195 285 165 300 150 300 150 255 165 225
Polygon -1184463 true false 195 195 195 165 225 150 255 135 285 135 285 195
Polygon -16777216 true false 15 135 90 135 120 150 120 45 15 90
Polygon -1184463 true false 120 195 135 300 60 285 45 225 15 195
Polygon -955883 true false 120 225 105 285 135 300 150 300 150 255 135 225
Polygon -1184463 true false 105 195 105 165 75 150 45 135 15 135 15 195
Polygon -955883 true false 285 120 270 90 285 15 300 15
Line -7500403 true 15 285 105 240
Polygon -955883 true false 15 120 30 90 15 15 0 15
Polygon -955883 true false 0 15 15 30 45 30 75 75 105 60 45 15
Line -16777216 false 164 262 209 262
Line -16777216 false 223 231 208 261
Line -16777216 false 136 262 91 262
Line -16777216 false 77 231 92 261

cylinder
false
0
Circle -7500403 true true 0 0 300

deer
false
0
Polygon -6459832 true false 196 228 198 297 180 297 178 244 166 213 136 213 106 213 79 227 73 259 50 257 49 229 38 197 26 168 26 137 46 120 101 122 147 102 181 111 217 121 256 136 294 151 286 169 256 169 241 198 211 188
Polygon -1 true false 74 258 87 299 63 297 49 256
Polygon -1 true false 25 135 15 186 10 200 23 217 25 188 35 141
Polygon -1184463 true false 270 150 253 100 231 94 213 100 208 135
Polygon -16777216 true false 225 120 204 66 207 29 185 56 178 27 171 59 150 45 165 90
Polygon -16777216 true false 225 120 249 61 241 31 265 56 272 27 280 59 300 45 285 90

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

moose
false
0
Polygon -7500403 true true 196 228 198 297 180 297 178 244 166 213 136 213 106 213 79 227 73 259 50 257 49 229 38 197 26 168 26 137 46 120 101 122 147 102 181 111 217 121 256 136 294 151 286 169 256 169 241 198 211 188
Polygon -7500403 true true 74 258 87 299 63 297 49 256
Polygon -7500403 true true 25 135 15 186 10 200 23 217 25 188 35 141
Polygon -7500403 true true 270 150 253 100 231 94 213 100 208 135
Polygon -7500403 true true 225 120 204 66 207 29 185 56 178 27 171 59 150 45 165 90
Polygon -7500403 true true 225 120 249 61 241 31 265 56 272 27 280 59 300 45 285 90

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -6459832 true false 110 5 80
Polygon -13345367 true false 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105
Line -7500403 true 120 30 180 30
Circle -16777216 true false 120 30 0
Polygon -16777216 true false 105 30 105 30 135 30 105 30 150 0 180 15 180 30 135 30
Polygon -16777216 true false 225 75 225 75 225 165 240 150 240 75 225 75

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

rabbit
false
0
Polygon -7500403 true true 61 150 76 180 91 195 103 214 91 240 76 255 61 270 76 270 106 255 132 209 151 210 181 210 211 240 196 255 181 255 166 247 151 255 166 270 211 270 241 255 240 210 270 225 285 165 256 135 226 105 166 90 91 105
Polygon -7500403 true true 75 164 94 104 70 82 45 89 19 104 4 149 19 164 37 162 59 153
Polygon -7500403 true true 64 98 96 87 138 26 130 15 97 36 54 86
Polygon -7500403 true true 49 89 57 47 78 4 89 20 70 88
Circle -16777216 true false 37 103 16
Line -16777216 false 44 150 104 150
Line -16777216 false 39 158 84 175
Line -16777216 false 29 159 57 195
Polygon -5825686 true false 0 150 15 165 15 150
Polygon -5825686 true false 76 90 97 47 130 32
Line -16777216 false 180 210 165 180
Line -16777216 false 165 180 180 165
Line -16777216 false 180 165 225 165
Line -16777216 false 180 210 210 240

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tiger-female
false
0
Line -7500403 true 285 240 210 240
Line -7500403 true 195 300 165 255
Line -7500403 true 15 240 90 240
Line -7500403 true 285 285 195 240
Line -7500403 true 105 300 135 255
Line -16777216 false 150 270 150 285
Line -16777216 false 15 75 15 120
Polygon -2674135 true false 300 15 285 30 255 30 225 75 195 60 255 15
Polygon -16777216 true false 285 135 210 135 180 150 180 45 285 90
Polygon -955883 true false 120 45 120 210 180 210 180 45
Polygon -955883 true false 180 195 165 300 240 285 255 225 285 195
Polygon -2674135 true false 180 225 195 285 165 300 150 300 150 255 165 225
Polygon -955883 true false 195 195 195 165 225 150 255 135 285 135 285 195
Polygon -16777216 true false 15 135 90 135 120 150 120 45 15 90
Polygon -955883 true false 120 195 135 300 60 285 45 225 15 195
Polygon -2674135 true false 120 225 105 285 135 300 150 300 150 255 135 225
Polygon -955883 true false 105 195 105 165 75 150 45 135 15 135 15 195
Polygon -2674135 true false 285 120 270 90 285 15 300 15
Line -7500403 true 15 285 105 240
Polygon -2674135 true false 15 120 30 90 15 15 0 15
Polygon -2674135 true false 0 15 15 30 45 30 75 75 105 60 45 15
Line -16777216 false 164 262 209 262
Line -16777216 false 223 231 208 261
Line -16777216 false 136 262 91 262
Line -16777216 false 77 231 92 261

tiger-male
false
0
Line -7500403 true 285 240 210 240
Line -7500403 true 195 300 165 255
Line -7500403 true 15 240 90 240
Line -7500403 true 285 285 195 240
Line -7500403 true 105 300 135 255
Line -16777216 false 150 270 150 285
Line -16777216 false 15 75 15 120
Polygon -955883 true false 300 15 285 30 255 30 225 75 195 60 255 15
Polygon -16777216 true false 285 135 210 135 180 150 180 45 285 90
Polygon -2674135 true false 120 45 120 210 180 210 180 45
Polygon -2674135 true false 180 195 165 300 240 285 255 225 285 195
Polygon -2674135 true false 180 225 195 285 165 300 150 300 150 255 165 225
Polygon -2674135 true false 195 195 195 165 225 150 255 135 285 135 285 195
Polygon -16777216 true false 15 135 90 135 120 150 120 45 15 90
Polygon -2674135 true false 120 195 135 300 60 285 45 225 15 195
Polygon -2674135 true false 120 225 105 285 135 300 150 300 150 255 135 225
Polygon -2674135 true false 105 195 105 165 75 150 45 135 15 135 15 195
Polygon -955883 true false 285 120 270 90 285 15 300 15
Line -7500403 true 15 285 105 240
Polygon -955883 true false 15 120 30 90 15 15 0 15
Polygon -955883 true false 0 15 15 30 45 30 75 75 105 60 45 15
Line -16777216 false 164 262 209 262
Line -16777216 false 223 231 208 261
Line -16777216 false 136 262 91 262
Line -16777216 false 77 231 92 261

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
