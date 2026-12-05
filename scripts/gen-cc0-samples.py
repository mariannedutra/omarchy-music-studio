#!/usr/bin/env python3
"""gen-cc0-samples.py — synthesize original (CC0) samples for the studio.

Everything here is synthesized from scratch (oscillators + noise + filters), with no
third-party material, so it can be dedicated to the public domain (CC0 1.0).
Python standard library only. Output: WAV 48 kHz / 24 bit.

Usage: gen-cc0-samples.py [--out ~/Music/Studio/Samples] [--seed 7]
"""
import argparse, math, os, random, struct, wave

SR = 48000
OUT = "."  # set in main(); only used to print short paths
TAU = 2 * math.pi


# ---------------------------------------------------------------- utilities
def write(path, data, ch=1):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    peak = max(1e-9, max(abs(x) for x in data))
    g = 0.89 / peak  # normalize to ~-1 dBFS
    with wave.open(path, "wb") as w:
        w.setnchannels(ch); w.setsampwidth(3); w.setframerate(SR)
        buf = bytearray()
        for x in data:
            v = int(max(-1.0, min(1.0, x * g)) * 8388607)
            buf += struct.pack("<i", v)[:3]
        w.writeframes(bytes(buf))
    print("  ", os.path.relpath(path, OUT))


def n(sec): return int(sec * SR)
def env_exp(i, tau): return math.exp(-i / (tau * SR))
def noise(): return random.uniform(-1, 1)


class Biquad:  # RBJ cookbook
    def __init__(self, kind, f, q=0.707):
        self.kind = kind
        self.x1 = self.x2 = self.y1 = self.y2 = 0.0
        self.set(f, q)

    def set(self, f, q=0.707):  # change coefficients without resetting state (no clicks)
        kind = self.kind
        w = TAU * f / SR; a = math.sin(w) / (2 * q); c = math.cos(w)
        if kind == "lp":   b = ((1 - c) / 2, 1 - c, (1 - c) / 2)
        elif kind == "hp": b = ((1 + c) / 2, -(1 + c), (1 + c) / 2)
        else:              b = (a, 0.0, -a)  # band-pass (0 dB peak)
        a0 = 1 + a
        self.b = [x / a0 for x in b]; self.a = [-2 * c / a0, (1 - a) / a0]

    def __call__(self, x):
        y = self.b[0]*x + self.b[1]*self.x1 + self.b[2]*self.x2 - self.a[0]*self.y1 - self.a[1]*self.y2
        self.x2, self.x1, self.y2, self.y1 = self.x1, x, self.y1, y
        return y


def softclip(x, d=1.5): return math.tanh(x * d) / math.tanh(d)


def mix(dst, src, at, gain=1.0):
    for i, x in enumerate(src):
        j = at + i
        if j < len(dst): dst[j] += x * gain


# ---------------------------------------------------------------- drums
def kick(f0=160, f1=46, sweep=0.045, decay=0.45, click=0.0, drive=1.2, length=0.9):
    out, ph = [], 0.0
    lp = Biquad("lp", 3000)
    for i in range(n(length)):
        t = i / SR
        f = f1 + (f0 - f1) * math.exp(-t / sweep)
        ph += TAU * f / SR
        x = math.sin(ph) * env_exp(i, decay)
        if click: x += lp(noise()) * click * env_exp(i, 0.003)
        out.append(softclip(x, drive))
    return out


def snare(tone=185, tone_amt=0.5, noise_amt=0.8, decay=0.16, hp=900, length=0.5):
    out, ph = [], 0.0
    h, b = Biquad("hp", hp), Biquad("bp", 4500, 0.6)
    for i in range(n(length)):
        ph += TAU * tone * (1 + 0.6 * env_exp(i, 0.01)) / SR
        t = math.sin(ph) * env_exp(i, 0.06) * tone_amt
        s = noise(); s = (h(s) + 0.5 * b(s)) * env_exp(i, decay) * noise_amt
        out.append(t + s)
    return out


def clap(length=0.6):
    out = [0.0] * n(length)
    bp = Biquad("bp", 1200, 1.2)
    for k, off in enumerate((0.0, 0.011, 0.022, 0.031)):
        tail = 0.2 if k == 3 else 0.008
        for i in range(n(length) - n(off)):
            out[n(off) + i] += noise() * env_exp(i, tail)
    return [bp(x) for x in out]


METAL = (205.3, 304.4, 369.6, 522.7, 540.0, 800.0)  # 808-style inharmonic partials


def hat(decay=0.045, length=0.25, metal=True):
    out, phs = [], [0.0] * len(METAL)
    h1, h2, bp = Biquad("hp", 7000), Biquad("hp", 7000), Biquad("bp", 10000, 0.8)
    for i in range(n(length)):
        x = noise() * 0.6
        if metal:
            sq = 0.0
            for k, f in enumerate(METAL):
                phs[k] += f * 1.7 / SR
                sq += 1.0 if (phs[k] % 1.0) < 0.5 else -1.0
            x += sq / len(METAL)
        y = h2(h1(x)) + 0.4 * bp(x)
        out.append(y * env_exp(i, decay))
    return out


def tom(f=110, decay=0.25):
    out, ph = [], 0.0
    for i in range(n(decay * 4)):
        ph += TAU * f * (1 + 0.35 * env_exp(i, 0.04)) / SR
        out.append(math.sin(ph) * env_exp(i, decay) + noise() * 0.05 * env_exp(i, 0.01))
    return out


def cowbell():
    out, p1, p2 = [], 0.0, 0.0
    bp = Biquad("bp", 700, 2.5)
    for i in range(n(0.5)):
        p1 += 540 / SR; p2 += 800 / SR
        x = (1 if p1 % 1 < .5 else -1) + (1 if p2 % 1 < .5 else -1)
        e = 0.6 * env_exp(i, 0.012) + 0.4 * env_exp(i, 0.12)
        out.append(bp(x) * e)
    return out


def rim():
    out, ph = [], 0.0
    bp = Biquad("bp", 1700, 3)
    for i in range(n(0.12)):
        ph += TAU * 1700 / SR
        out.append(bp(math.sin(ph) + noise() * 0.6) * env_exp(i, 0.012))
    return out


def kit_808(d):
    write(f"{d}/BD_808ish_Long.wav", kick(decay=0.6, length=1.6))
    write(f"{d}/BD_808ish_Short.wav", kick(decay=0.18, length=0.6))
    write(f"{d}/BD_808ish_Sub_Distorted.wav", kick(f0=120, f1=42, decay=0.8, drive=3.0, length=1.8))
    write(f"{d}/SD_808ish.wav", snare())
    write(f"{d}/SD_808ish_Snappy.wav", snare(tone_amt=0.3, noise_amt=1.0, decay=0.22))
    write(f"{d}/CP_808ish.wav", clap())
    write(f"{d}/CH_808ish.wav", hat(decay=0.03, length=0.15))
    write(f"{d}/OH_808ish.wav", hat(decay=0.25, length=0.9))
    write(f"{d}/LT_808ish.wav", tom(90)); write(f"{d}/MT_808ish.wav", tom(130)); write(f"{d}/HT_808ish.wav", tom(185))
    write(f"{d}/CB_808ish.wav", cowbell())
    write(f"{d}/RS_808ish.wav", rim())


def kit_909(d):
    write(f"{d}/BD_909ish.wav", kick(f0=230, f1=52, sweep=0.02, decay=0.22, click=0.8, drive=2.2, length=0.7))
    write(f"{d}/BD_909ish_Hard.wav", kick(f0=260, f1=55, sweep=0.015, decay=0.3, click=1.2, drive=3.5, length=0.8))
    write(f"{d}/SD_909ish.wav", snare(tone=220, tone_amt=0.6, noise_amt=1.0, decay=0.12, hp=1500))
    write(f"{d}/CP_909ish.wav", clap())
    write(f"{d}/CH_909ish.wav", hat(decay=0.02, length=0.12, metal=False))
    write(f"{d}/OH_909ish.wav", hat(decay=0.18, length=0.7, metal=False))
    write(f"{d}/RIDE_909ish.wav", hat(decay=0.6, length=2.0))
    write(f"{d}/LT_909ish.wav", tom(100, 0.18)); write(f"{d}/HT_909ish.wav", tom(170, 0.15))


# ---------------------------------------------------------------- textures
def vinyl(sec=20):
    out, lp, hp = [], Biquad("lp", 6000), Biquad("hp", 300)
    for i in range(n(sec)):
        x = hp(lp(noise())) * 0.03
        if random.random() < 0.0009: x += random.uniform(-1, 1) * 0.9       # pops
        if random.random() < 0.02:   x += random.uniform(-1, 1) * 0.12      # crackle
        out.append(x)
    return out


def tape_hiss(sec=20):
    lp, hp = Biquad("lp", 9000), Biquad("hp", 2000)
    return [hp(lp(noise())) * (0.8 + 0.2 * math.sin(TAU * 0.3 * i / SR)) for i in range(n(sec))]


def wind(sec=30):
    out, bp = [], Biquad("bp", 350, 1.5)
    for i in range(n(sec)):
        if i % 256 == 0:
            bp.set(350 + 300 * math.sin(TAU * 0.05 * i / SR) + 150 * math.sin(TAU * 0.13 * i / SR), 1.5)
        out.append(bp(noise()) * (0.6 + 0.4 * math.sin(TAU * 0.07 * i / SR)))
    return out


def drone(freqs, sec=40, cutoff=900):
    voices = [(f * d, random.random()) for f in freqs for d in (0.997, 1.0, 1.004)]
    phs = [p for _, p in voices]
    lp1, lp2, out = Biquad("lp", cutoff, 0.9), Biquad("lp", cutoff, 0.9), []
    fade = n(4)
    for i in range(n(sec)):
        x = 0.0
        for k, (f, _) in enumerate(voices):
            phs[k] = (phs[k] + f / SR) % 1.0
            x += 2 * phs[k] - 1  # saw
        lfo = 0.7 + 0.3 * math.sin(TAU * 0.08 * i / SR)
        y = lp2(lp1(x / len(voices))) * lfo
        g = min(1.0, i / fade, (n(sec) - i) / fade)
        out.append(y * g)
    return out


# ---------------------------------------------------------------- synthwave FX
def gated_snare():
    s = snare(tone=200, tone_amt=0.5, noise_amt=1.0, decay=0.5, length=0.5)
    lp = Biquad("lp", 5000)
    tail = [lp(noise()) * 0.5 for _ in range(n(0.35))]
    out = s[:]
    for i, x in enumerate(tail):
        if i < len(out): out[i] += x * (1.0 if i < n(0.3) else 0.0)  # hard gate
    return out


def riser(sec=4.0, up=True):
    out, bp = [], Biquad("bp", 200, 2.0)
    for i in range(n(sec)):
        t = i / n(sec); t = t if up else 1 - t
        if i % 128 == 0:
            bp.set(200 + 7000 * t * t, 2.0)
        out.append(bp(noise()) * (t ** 1.5 if up else t))
    return out


def boom():
    return [softclip(x, 2) for x in kick(f0=90, f1=30, sweep=0.2, decay=1.2, length=3.0)]


# ---------------------------------------------------------------- loops
def loop(bpm, bars, pattern, hits, swing=0.0):
    step = 60 / bpm / 4
    out = [0.0] * n(step * 16 * bars + 1.0)
    for bar in range(bars):
        for name, steps in pattern.items():
            for s, ch in enumerate(steps):
                if ch == ".": continue
                t = (bar * 16 + s) * step + (swing * step if s % 2 else 0)
                mix(out, hits[name], n(t), 0.6 if ch == "x" else 1.0)
    return out[: n(step * 16 * bars)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.expanduser("~/Music/Studio/Samples"))
    ap.add_argument("--seed", type=int, default=7)
    a = ap.parse_args(); random.seed(a.seed); O = a.out
    global OUT; OUT = O

    print("Kits:")
    kit_808(f"{O}/Drums/Studio-CC0-Machine-808ish")
    kit_909(f"{O}/Drums/Studio-CC0-Machine-909ish")

    print("Textures:")
    T = f"{O}/Ambient/Studio-CC0-Textures"
    write(f"{T}/Vinyl_Crackle_20s.wav", vinyl())
    write(f"{T}/Tape_Hiss_20s.wav", tape_hiss())
    write(f"{T}/Wind_Bed_30s.wav", wind())
    write(f"{T}/Drone_Am_Dark_40s.wav", drone([55, 110, 164.81, 261.63], cutoff=600))
    write(f"{T}/Drone_Fmaj7_Warm_40s.wav", drone([87.31, 174.61, 220, 261.63, 329.63], cutoff=1100))

    print("Synthwave FX:")
    F = f"{O}/Loops/Studio-CC0-Synthwave-FX"
    write(f"{F}/Gated_Snare.wav", gated_snare())
    write(f"{F}/Riser_4s.wav", riser())
    write(f"{F}/Downlifter_4s.wav", riser(up=False))
    write(f"{F}/Sub_Boom.wav", boom())

    print("Loops:")
    random.seed(a.seed)
    h = {"k": kick(decay=0.3, length=0.8), "s": snare(), "h": hat(decay=0.03, length=0.15),
         "o": hat(decay=0.2, length=0.6), "g": gated_snare()}
    L = f"{O}/Loops/Studio-CC0-Loops"
    lofi = loop(85, 2, {"k": "X......x..X.....", "s": "....X.......X...", "h": "x.x.x.x.x.x.x.xx"}, h, swing=0.18)
    vin = vinyl(len(lofi) / SR)
    write(f"{L}/LoFi_Beat_85bpm_2bars.wav", [d + 0.4 * v for d, v in zip(lofi, vin)])
    write(f"{L}/Synthwave_Beat_100bpm_2bars.wav",
          loop(100, 2, {"k": "X...X...X...X...", "g": "....X.......X...", "h": "..x...x...x...x."}, h))
    write(f"{L}/House_Beat_124bpm_2bars.wav",
          loop(124, 2, {"k": "X...X...X...X...", "s": "....X.......X...", "o": "..X...X...X...X."}, h))

    with open(f"{O}/STUDIO-CC0-GENERATED.txt", "w") as f:
        f.write("Studio-CC0-* folders: samples synthesized from scratch by scripts/gen-cc0-samples.py\n"
                "(omarchy-music-studio; no third-party material). Dedicated to the public domain: CC0 1.0.\n"
                "Regenerate a different variation with: gen-cc0-samples.py --seed N\n")


if __name__ == "__main__":
    main()
