// Strudel — synthwave
setcpm(100/4)
stack(
  s("bd*4, ~ sd").bank("RolandTR909"),
  s("~ hh").fast(4).gain(0.3),
  note("a1*8 a1*8 f1*8 g1*8".slow(4)).s("sawtooth").lpf(sine.range(300, 1200).slow(8)).decay(0.15).sustain(0),
  note("<[a3,c4,e4] [f3,a3,c4] [g3,b3,d4] [e3,g3,b3]>").s("supersaw").attack(0.5).release(2).room(0.8).gain(0.5)
)
