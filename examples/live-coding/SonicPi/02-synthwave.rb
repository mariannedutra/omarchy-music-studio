# Synthwave — Sonic Pi
use_bpm 100
fx = File.expand_path("~/Music/Studio/Samples/Loops/Studio-CC0-Synthwave-FX/") + "/"
kit = File.expand_path("~/Music/Studio/Samples/Drums/Studio-CC0-Machine-909ish/") + "/"

live_loop :beat do
  sample kit + "BD_909ish.wav"; sleep 1
  sample fx + "Gated_Snare.wav", amp: 0.8; sleep 1
end

live_loop :bass, sync: :beat do
  use_synth :saw
  with_fx :lpf, cutoff: 75 do
    [:a1, :a1, :f1, :g1].each { |n| 8.times { play n, release: 0.2, amp: 0.7; sleep 0.5 } }
  end
end

live_loop :pad, sync: :beat do
  use_synth :prophet
  with_fx :reverb, room: 0.9, mix: 0.5 do
    [chord(:a3, :minor), chord(:f3, :major), chord(:g3, :major), chord(:e3, :minor)].each { |c| play c, attack: 1, release: 4, amp: 0.4; sleep 4 }
  end
end
