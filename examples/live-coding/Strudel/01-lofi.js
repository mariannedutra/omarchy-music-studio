// Strudel — paste into strudel.cc (or local Strudel) and press Ctrl+Enter.
setcpm(80/4)
stack(
  s("bd ~ [~ bd] ~, ~ sd ~ sd").bank("RolandTR808").gain(0.9),
  s("hh*8").gain("0.4 0.25").swingBy(1/6, 8),
  note("<[d3,f3,a3,c4] [g2,b2,d3,f3] [c3,e3,g3,b3] [a2,c3,e3,g3]>")
    .s("gm_epiano1").room(0.5).lpf(1800).slow(1),
  note("<d2 g1 c2 a1>").s("sawtooth").lpf(400).decay(0.3).sustain(0)
)
