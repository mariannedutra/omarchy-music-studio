// SuperCollider — synthwave pad + bass. In scide: Ctrl+Enter evaluates the block, Ctrl+. stops everything.
// The server uses JACK (pipewire-jack): it shows up in qpwgraph as "SuperCollider".
(
s.options.sampleRate = 48000;
s.options.hardwareBufferSize = 256;
s.waitForBoot {
  SynthDef(\pad, { |freq=220, amp=0.15, gate=1, cutoff=1800|
    var sig = Mix(Saw.ar(freq * [0.995, 1, 1.005, 2.002])) * 0.25;
    sig = RLPF.ar(sig, cutoff * LFTri.kr(0.1).range(0.6, 1.2), 0.4);
    sig = sig * EnvGen.kr(Env.asr(1.5, 1, 3), gate, doneAction: 2);
    Out.ar(0, FreeVerb.ar(Pan2.ar(sig, 0), 0.5, 0.9) * amp);
  }).add;
  SynthDef(\bass, { |freq=55, amp=0.3|
    var sig = Pulse.ar(freq, 0.3) + SinOsc.ar(freq / 2);
    sig = RLPF.ar(sig, XLine.kr(1600, 200, 0.25), 0.3) * EnvGen.kr(Env.perc(0.005, 0.35), doneAction: 2);
    Out.ar(0, (sig * amp) ! 2);
  }).add;
  s.sync;
  TempoClock.default.tempo = 100/60;
  Pdef(\pads, Pbind(\instrument, \pad, \midinote, Pseq([[57,60,64],[53,57,60],[55,59,62],[52,55,59]], inf), \dur, 4, \legato, 1)).play;
  Pdef(\bass, Pbind(\instrument, \bass, \midinote, Pseq([33,33,29,31].dupEach(8), inf), \dur, 0.5)).play;
};
)

// Record straight to ~/Music/Studio/Recordings:
// s.record(path: "~/Music/Studio/Recordings/sc-%.wav".format(Date.getDate.stamp).standardizePath);
// s.stopRecording;
