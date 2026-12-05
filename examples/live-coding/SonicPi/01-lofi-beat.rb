# Lo-fi beat — Sonic Pi. Run with Alt+R, stop with Alt+S.
# Uses the studio samples (install.sh samples); change `lib` if you moved the folder.
use_bpm 80
lib = File.expand_path("~/Music/Studio/Samples/Drums/Studio-CC0-Machine-808ish") + "/"
vinyl = File.expand_path("~/Music/Studio/Samples/Ambient/Studio-CC0-Textures/Vinyl_Crackle_20s.wav")

live_loop :vinyl do
  sample vinyl, amp: 0.4
  sleep 20 * 80 / 60.0
end

live_loop :drums do
  sample lib + "BD_808ish_Short.wav", amp: 1.2
  sleep 0.75
  sample lib + "BD_808ish_Short.wav", amp: 0.7
  sleep 0.25
  sample lib + "SD_808ish.wav", amp: 0.9
  sleep 1
  sample lib + "BD_808ish_Short.wav"
  sleep 1
  sample lib + "SD_808ish.wav", amp: 0.9
  sleep 1
end

live_loop :hats, sync: :drums do
  8.times { |i| sample lib + "CH_808ish.wav", amp: (i.odd? ? 0.3 : 0.5); sleep 0.5 + (i.odd? ? -0.04 : 0.04) }
end

live_loop :keys, sync: :drums do
  use_synth :rhodey
  with_fx :lpf, cutoff: 90 do
    with_fx :reverb, room: 0.6, mix: 0.4 do
      [chord(:d3, :m9), chord(:g3, :dom9), chord(:c3, :maj9), chord(:a2, :m7)].each do |c|
        play c, release: 3.5, amp: 0.5
        sleep 4
      end
    end
  end
end
