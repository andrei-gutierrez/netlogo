; =============================================================================
; Circle Traffic Simulation (NetLogo)
; =============================================================================

breed [cars car]

globals [
  track-radius           ; Radius of the circular road in patches
  track-circumference    ; Total circumference of the circular track
  avg-speed              ; Real-time average speed of all cars (for monitor & plot)
  
  ; Global variables for per-tick random variation percentage (e.g., 1% to 5%)
  random-variation-min-pct
  random-variation-max-pct
  
  ; Internal state to synchronize paired Slider and Numerical Input widgets
  prev-num-cars-slider
  prev-num-cars-input
  prev-car-speed-slider
  prev-car-speed-input
  prev-decel-slider
  prev-decel-input
  prev-crit-dist-slider
  prev-crit-dist-input
  prev-restart-dist-slider
  prev-restart-dist-input
]

cars-own [
  angle                  ; Angular position on the circle in degrees [0, 360)
  speed                  ; Current speed (patches per tick)
  max-speed              ; Target / maximum speed for this car (prepared for randomness)
  decel-rate             ; Deceleration factor when approaching critical distance (prepared for randomness)
  accel-rate             ; Acceleration rate when resuming movement (prepared for randomness)
  critical-dist          ; Distance threshold where the car must reach 0 speed (prepared for randomness)
  restart-dist           ; Minimum distance required for a stopped car to start moving again (prepared for randomness)
  stopped?               ; Boolean flag indicating if the car is currently in a stopped state
  car-ahead              ; Reference to the car directly in front on the circular track
]

; =============================================================================
; SETUP PROCEDURES
; =============================================================================

to setup
  clear-all
  
  ; Initialize per-tick random variation bounds (in percent: 1% to 5%)
  set random-variation-min-pct 100
  set random-variation-max-pct 500
  
  ; Define circular track geometry based on world dimensions
  set track-radius (min (list max-pxcor max-pycor)) * 0.8
  set track-circumference 2 * pi * track-radius
  
  ; Sync sliders and numerical inputs (supports both slider and input box controls)
  sync-controls
  
  draw-track
  setup-cars
  update-metrics
  
  reset-ticks
end

to draw-track
  ; Color background and draw a circular road of width ~2.5 patches
  ask patches [
    let d distancexy 0 0
    ifelse abs (d - track-radius) <= 1.2 [
      set pcolor grey - 2
    ] [
      ifelse abs (d - track-radius) <= 1.5 [
        set pcolor white ; Road borders
      ] [
        set pcolor green - 3
      ]
    ]
  ]
end

; Helper reporter for patch distance to center
to-report distance-to-center
  report sqrt ((pxcor ^ 2) + (pycor ^ 2))
end

to setup-cars
  ; Ensure we don't spawn at the exact same spot; space cars evenly around the circle
  if num-cars <= 0 [ stop ]
  
  let angle-step 360 / num-cars
  let i 0
  
  create-cars num-cars [
    set shape "car"
    set size 2
    set color (15 + (i * 10)) ; Distinct colors to easily track individual cars
    
    ; Evenly distribute initial angular positions (clockwise motion: angle increases)
    set angle (i * angle-step) mod 360
    
    ; Initialize car-specific parameters via helper reporters
    ; (Prepared for future randomness without changing main simulation logic)
    set max-speed get-initial-max-speed
    set speed 0 ; Cars start from zero and gradually accelerate to max-speed
    set decel-rate get-initial-decel-rate
    set accel-rate get-initial-accel-rate
    set critical-dist get-initial-critical-dist
    set restart-dist get-initial-restart-dist
    set stopped? false
    
    update-car-position
    set i i + 1
  ]
  
  ; Link each car to the car immediately in front of it in the circle
  let sorted-cars sort-on [angle] cars
  let n length sorted-cars
  let idx 0
  while [idx < n] [
    let current-car item idx sorted-cars
    let next-car item ((idx + 1) mod n) sorted-cars
    ask current-car [
      set car-ahead next-car
    ]
    set idx idx + 1
  ]
end

; =============================================================================
; RANDOMNESS PREPARATION HOOKS (Currently deterministic from UI controls)
; =============================================================================
; Note: To introduce randomness later, add a randomness factor (e.g. random-normal
; or random-float) inside these reporters while keeping the rest of the code intact.

to-report get-initial-max-speed
  ; Prepared for eventual randomness, e.g.:
  ; report max (list 0.05 (car-speed + random-normal 0 noise-speed))
  report car-speed
end

to-report get-initial-decel-rate
  ; Prepared for eventual randomness
  report deceleration-rate
end

to-report get-initial-accel-rate
  ; Prepared for eventual randomness
  report deceleration-rate * 0.5
end

to-report get-initial-critical-dist
  ; Prepared for eventual randomness
  report critical-distance
end

to-report get-initial-restart-dist
  ; Prepared for eventual randomness
  ; Ensures restart-dist is at least critical-dist
  report max (list critical-distance min-restart-distance)
end

to-report get-random-variation-multiplier
  ; Computes a random multiplier based on global variables random-variation-min-pct and random-variation-max-pct
  ; e.g., for 1% to 5%, returns a random factor uniformly between 1.01 and 1.05
  let low-pct min (list random-variation-min-pct random-variation-max-pct)
  let high-pct max (list random-variation-min-pct random-variation-max-pct)
  let pct low-pct + random-float (high-pct - low-pct)
  report 1 + (pct / 100)
end

to-report get-tick-accel-step [base-accel]
  ; Every tick, vary the acceleration increase randomly using the global variation bounds
  report base-accel * get-random-variation-multiplier
end

to-report get-tick-decel-step [base-decel]
  ; Every tick, vary the deceleration step randomly using the global variation bounds
  ; Used when braking or dynamically adjusting down to a lower speed limit
  report base-decel * get-random-variation-multiplier
end

to-report apply-runtime-fluctuation [current-spd]
  ; Hook for stochastic runtime perturbations (e.g., Nagel-Schreckenberg dawdling)
  report current-spd
end

; =============================================================================
; RUNTIME / GO PROCEDURES
; =============================================================================

to go
  if not any? cars [ stop ]
  
  sync-controls
  
  ; 1. Calculate new speeds for all cars synchronously based on current gaps
  ask cars [
    ; Allow live updates from UI controls (while keeping per-car variables ready for randomness)
    set max-speed get-initial-max-speed
    set decel-rate get-initial-decel-rate
    set accel-rate get-initial-accel-rate
    set critical-dist get-initial-critical-dist
    set restart-dist get-initial-restart-dist
    
    adjust-speed
  ]
  
  ; 2. Move all cars along the circular track
  ask cars [
    move-on-circle
  ]
  
  ; 3. Update real-time monitors and plots
  update-metrics
  
  tick
end

to adjust-speed
  let gap distance-to-car-ahead
  let slowing-zone critical-dist + (max-speed / (max (list 0.001 decel-rate))) * 2
  let step-accel get-tick-accel-step accel-rate
  let step-decel get-tick-decel-step decel-rate
  
  ifelse stopped? [
    ; Car is currently stopped: wait until distance to car ahead >= restart-dist
    ifelse gap >= restart-dist [
      set stopped? false
      set speed min (list max-speed (speed + step-accel))
    ] [
      set speed 0
    ]
  ] [
    ; Car is moving: check if within critical distance or slowing zone
    ifelse gap <= critical-dist [
      ; Reached critical distance -> stop completely
      set speed 0
      set stopped? true
    ] [
      ifelse gap < slowing-zone [
        ; Inside braking zone: smoothly decrease acceleration/speed down to zero at critical-dist
        ; Proportional braking based on remaining distance to critical-dist + randomized decel step
        let dist-margin gap - critical-dist
        let max-safe-speed (dist-margin / (slowing-zone - critical-dist)) * max-speed
        let braked-speed speed - step-decel
        set speed max (list 0 (min (list speed max-safe-speed braked-speed)))
        
        if speed <= 0.001 [
          set speed 0
          set stopped? true
        ]
      ] [
        ; Clear road ahead: dynamically adjust towards current max-speed (speed limit)
        ; using 1% to 5% random variation whether speeding up or slowing down
        ifelse speed < max-speed [
          ; Speed limit is higher than current speed -> gradually accelerate up to max-speed
          set speed min (list max-speed (speed + step-accel))
        ] [
          if speed > max-speed [
            ; Speed limit was lowered dynamically -> gradually decelerate down to new max-speed
            set speed max (list max-speed (speed - step-decel))
          ]
        ]
      ]
    ]
  ]
  
  ; Apply optional runtime randomness hook
  set speed apply-runtime-fluctuation speed
end

to-report distance-to-car-ahead
  if car-ahead = nobody or car-ahead = self [
    report track-circumference
  ]
  ; Calculate angular difference in degrees (0 to 360]
  let delta-angle ([angle] of car-ahead - angle) mod 360
  if delta-angle = 0 [ set delta-angle 360 ]
  
  ; Convert angular distance to arc length in patches
  report (delta-angle / 360) * track-circumference
end

to move-on-circle
  ; Convert linear speed (patches/tick) to angular displacement (degrees/tick)
  let delta-angle (speed / track-circumference) * 360
  set angle (angle + delta-angle) mod 360
  update-car-position
end

to update-car-position
  ; Place car on the circle using NetLogo's degree-based sin and cos
  ; Angle 0 is at the top (12 o'clock), moving clockwise
  let deg (90 - angle)
  setxy (track-radius * cos deg) (track-radius * sin deg)
  ; Point car tangent to the circle in clockwise direction
  set heading (angle + 90) mod 360
end

to update-metrics
  ifelse any? cars [
    set avg-speed mean [speed] of cars
  ] [
    set avg-speed 0
  ]
end

to sync-controls
  ; Synchronize paired Slider and Numerical Input widgets so editing either updates the other
  
  ; 1. Number of cars
  ifelse num-cars != prev-num-cars-slider and prev-num-cars-slider != 0 [
    set num-cars-input num-cars
  ] [
    if num-cars-input != prev-num-cars-input and prev-num-cars-input != 0 [
      set num-cars max (list 1 round num-cars-input)
    ]
  ]
  set prev-num-cars-slider num-cars
  set prev-num-cars-input num-cars-input

  ; 2. Car speed
  ifelse car-speed != prev-car-speed-slider and prev-car-speed-slider != 0 [
    set car-speed-input car-speed
  ] [
    if car-speed-input != prev-car-speed-input and prev-car-speed-input != 0 [
      set car-speed max (list 0.01 car-speed-input)
    ]
  ]
  set prev-car-speed-slider car-speed
  set prev-car-speed-input car-speed-input

  ; 3. Deceleration rate
  ifelse deceleration-rate != prev-decel-slider and prev-decel-slider != 0 [
    set deceleration-rate-input deceleration-rate
  ] [
    if deceleration-rate-input != prev-decel-input and prev-decel-input != 0 [
      set deceleration-rate max (list 0.001 deceleration-rate-input)
    ]
  ]
  set prev-decel-slider deceleration-rate
  set prev-decel-input deceleration-rate-input

  ; 4. Critical distance
  ifelse critical-distance != prev-crit-dist-slider and prev-crit-dist-slider != 0 [
    set critical-distance-input critical-distance
  ] [
    if critical-distance-input != prev-crit-dist-input and prev-crit-dist-input != 0 [
      set critical-distance max (list 0.5 critical-distance-input)
    ]
  ]
  set prev-crit-dist-slider critical-distance
  set prev-crit-dist-input critical-distance-input

  ; 5. Minimum restart distance
  ifelse min-restart-distance != prev-restart-dist-slider and prev-restart-dist-slider != 0 [
    set min-restart-distance-input min-restart-distance
  ] [
    if min-restart-distance-input != prev-restart-dist-input and prev-restart-dist-input != 0 [
      set min-restart-distance max (list critical-distance min-restart-distance-input)
    ]
  ]
  set prev-restart-dist-slider min-restart-distance
  set prev-restart-dist-input min-restart-distance-input
end
@#$#@#$#@
GRAPHICS-WINDOW
235
10
675
451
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
-16
16
-16
16
1
1
1
ticks
30.0

BUTTON
10
10
110
45
Setup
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
120
10
220
45
Go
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

SLIDER
10
60
150
93
num-cars
num-cars
1
40
15.0
1
1
NIL
HORIZONTAL

INPUTBOX
155
60
225
120
num-cars-input
15.0
1
0
Number

SLIDER
10
130
150
163
car-speed
car-speed
0.05
1.5
0.5
0.05
1
NIL
HORIZONTAL

INPUTBOX
155
130
225
190
car-speed-input
0.5
1
0
Number

SLIDER
10
200
150
233
deceleration-rate
deceleration-rate
0.01
0.5
0.08
0.01
1
NIL
HORIZONTAL

INPUTBOX
155
200
225
260
deceleration-rate-input
0.08
1
0
Number

SLIDER
10
270
150
303
critical-distance
critical-distance
1.0
10.0
2.5
0.5
1
NIL
HORIZONTAL

INPUTBOX
155
270
225
330
critical-distance-input
2.5
1
0
Number

SLIDER
10
340
150
373
min-restart-distance
min-restart-distance
1.0
15.0
4.5
0.5
1
NIL
HORIZONTAL

INPUTBOX
155
340
225
400
min-restart-distance-input
4.5
1
0
Number

MONITOR
690
10
810
55
Average Speed
avg-speed
3
1
11

MONITOR
820
10
940
55
Stopped Cars
count cars with [stopped?]
0
1
11

PLOT
690
65
990
265
Real-Time Average Speed
Time (ticks)
Avg Speed
0.0
100.0
0.0
1.0
true
true
"" ""
PENS
"Average Speed" 1.0 0 -16777216 true "" "plot avg-speed"
"Target Max Speed" 1.0 0 -2674135 true "" "plot car-speed"

@#$#@#$#@
## WHAT IS IT?

This model simulates cars traveling in a single-lane circular track to study traffic flow, braking waves, and phantom traffic jams.

## HOW IT WORKS

- **Circular Track**: Cars move clockwise around a ring road of fixed radius.
- **Braking / Deceleration**: As a car approaches the car ahead of it, it begins decelerating based on `deceleration-rate` so its speed reaches `0` when the gap hits `critical-distance`.
- **Restart Hysteresis**: Once a car comes to a complete stop (`stopped? = true`), it remains stopped until the car in front pulls away to at least `min-restart-distance`, at which point it accelerates back up to `car-speed`.
- **Prepared for Randomness**: All car parameters (`max-speed`, `decel-rate`, `accel-rate`, `critical-dist`, `restart-dist`) and runtime speed updates are routed through dedicated initialization and runtime reporter hooks (`get-initial-*` and `apply-runtime-fluctuation`) so stochasticity can be enabled later without restructuring the simulation.

## HOW TO USE IT

1. Adjust the controls (using either the **Sliders** or the **Numerical Input Boxes**):
   - `num-cars`: Number of cars on the circular road.
   - `car-speed`: Target maximum speed of the cars.
   - `deceleration-rate`: Rate at which acceleration/speed decreases before reaching the critical distance.
   - `critical-distance`: Distance to the car in front at which the following car must reach zero speed.
   - `min-restart-distance`: Minimum distance required before a stopped car begins moving and accelerating again.
2. Click **Setup** to place the cars on the circular track.
3. Click **Go** to run the simulation and watch the **Average Speed** monitor and **Real-Time Average Speed** plot.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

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
