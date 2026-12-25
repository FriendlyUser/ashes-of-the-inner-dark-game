"""Synthesizes Ashes of the Inner Dark's music and sound effects (numpy + scipy), encoded to OGG
Vorbis with ffmpeg into game/audio/music and game/audio/sfx.

    python tools/audio/synth.py            # everything
    python tools/audio/synth.py music      # or: sfx, or a track name

Every track is a seamless loop: rendered with a reverb tail that is folded back onto its start.
Fixed seeds, so the same files come out each time.
"""
import os
import subprocess
import sys
import tempfile

import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 32000
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
MUSIC = os.path.join(ROOT, "game", "audio", "music")
SFX = os.path.join(ROOT, "game", "audio", "sfx")


def hz(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def t_of(dur):
    return np.arange(int(dur * SR)) / SR


def env(n, a=0.01, d=0.1, s=0.7, r=0.2):
    """ADSR over n samples (r is taken from the end)."""
    e = np.ones(n) * s
    A, D, R = int(a * SR), int(d * SR), int(r * SR)
    A = min(A, n)
    e[:A] = np.linspace(0, 1, A, endpoint=False) if A else e[:A]
    D = min(D, max(0, n - A))
    e[A:A + D] = np.linspace(1, s, D, endpoint=False) if D else e[A:A + D]
    R = min(R, n)
    if R:
        e[n - R:] *= np.linspace(1, 0, R)
    return e


def lowpass(x, cutoff, order=2):
    b, a = signal.butter(order, min(cutoff / (SR / 2), 0.99), "low")
    return signal.lfilter(b, a, x)


def highpass(x, cutoff, order=2):
    b, a = signal.butter(order, min(cutoff / (SR / 2), 0.99), "high")
    return signal.lfilter(b, a, x)


def bandpass(x, lo, hi, order=2):
    b, a = signal.butter(order, [lo / (SR / 2), min(hi / (SR / 2), 0.99)], "band")
    return signal.lfilter(b, a, x)


# --- Instruments -----------------------------------------------------------------------------

def saw(f, t, phase=0.0):
    return 2.0 * ((f * t + phase) % 1.0) - 1.0


def pad(notes, dur, cutoff=1400, detune=0.12, a=1.2, r=1.4, bright=0.0, rng=None):
    rng = rng or np.random.default_rng(0)
    t = t_of(dur)
    x = np.zeros_like(t)
    for n in notes:
        for d in (-detune, 0, detune):
            f = hz(n + d)
            x += saw(f, t, rng.random()) * 0.33 + np.sin(2 * np.pi * f * t) * 0.4
    x /= max(1, len(notes))
    lfo = 1 + 0.25 * np.sin(2 * np.pi * 0.15 * t + rng.random() * 6)
    x = lowpass(x, cutoff * lfo.mean() + bright, 2)
    return x * env(len(t), a, 0.5, 0.85, r)


def pluck(n, dur, decay=0.996, bright=0.5, rng=None):
    rng = rng or np.random.default_rng(int(n * 7))
    f = hz(n)
    N = max(2, int(SR / f))
    total = int(dur * SR)
    burst = rng.uniform(-1, 1, N)
    burst = lowpass(burst, 2000 + bright * 6000, 1)
    x = np.zeros(total)
    x[:N] = burst
    # y[n] = x[n] + decay * 0.5 * (y[n-N] + y[n-N-1])
    a = np.zeros(N + 2)
    a[0] = 1
    a[N] = -decay * 0.5
    a[N + 1] = -decay * 0.5
    y = signal.lfilter([1.0], a, x)
    return y * env(total, 0.002, 0.05, 1.0, 0.08) * 0.8


def bell(n, dur, ratio=3.5, index=2.5, decay=2.2):
    t = t_of(dur)
    f = hz(n)
    I = index * np.exp(-t * 3.0)
    x = np.sin(2 * np.pi * f * t + I * np.sin(2 * np.pi * f * ratio * t))
    x += 0.3 * np.sin(2 * np.pi * f * 2.0 * t) * np.exp(-t * 4)
    return x * np.exp(-t * decay) * env(len(t), 0.003, 0.0, 1.0, 0.05) * 0.5


def organ(notes, dur, a=0.08, r=0.4):
    t = t_of(dur)
    x = np.zeros_like(t)
    for n in notes:
        f = hz(n)
        for h, g in ((1, 1.0), (2, 0.5), (3, 0.25), (4, 0.18), (6, 0.08)):
            x += g * np.sin(2 * np.pi * f * h * t)
    x /= max(1, len(notes)) * 2.0
    return lowpass(x, 3000) * env(len(t), a, 0.2, 0.9, r)


def bass(n, dur, cutoff=500):
    t = t_of(dur)
    f = hz(n)
    x = 0.6 * np.sin(2 * np.pi * f * t) + 0.4 * saw(f, t)
    return lowpass(x, cutoff) * env(len(t), 0.01, 0.2, 0.75, 0.15)


def choir(notes, dur, a=1.0, r=1.2):
    t = t_of(dur)
    x = np.zeros_like(t)
    rng = np.random.default_rng(5)
    for n in notes:
        f = hz(n)
        vib = 1 + 0.004 * np.sin(2 * np.pi * 5.2 * t + rng.random() * 6)
        ph = 2 * np.pi * np.cumsum(f * vib) / SR
        src = saw(1, ph / (2 * np.pi)) * 0.6 + np.sin(ph) * 0.4
        # vowel formants ("ah")
        v = bandpass(src, 650, 1100) * 1.2 + bandpass(src, 250, 450) * 0.8 + bandpass(src, 2400, 2900) * 0.3
        x += v
    x /= max(1, len(notes))
    return x * env(len(t), a, 0.3, 0.9, r)


def kick(dur=0.5, f0=110, f1=42):
    t = t_of(dur)
    f = f1 + (f0 - f1) * np.exp(-t * 18)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR)
    return x * np.exp(-t * 7) * 1.1


def drum(dur=0.6, f0=170, f1=80, noise=0.3, decay=6):
    rng = np.random.default_rng(int(f0))
    t = t_of(dur)
    f = f1 + (f0 - f1) * np.exp(-t * 25)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) + noise * lowpass(rng.uniform(-1, 1, len(t)), 1800)
    return x * np.exp(-t * decay)


def snare(dur=0.3):
    rng = np.random.default_rng(3)
    t = t_of(dur)
    x = highpass(rng.uniform(-1, 1, len(t)), 1200) * np.exp(-t * 18) * 0.7
    x += np.sin(2 * np.pi * 190 * t) * np.exp(-t * 25) * 0.5
    return x


def hat(dur=0.08, open_=False):
    rng = np.random.default_rng(9)
    t = t_of(dur if not open_ else 0.3)
    return highpass(rng.uniform(-1, 1, len(t)), 6000) * np.exp(-t * (60 if not open_ else 12)) * 0.35


def noise_bed(dur, lo, hi, amp, rng=None, crackle=0.0):
    rng = rng or np.random.default_rng(1)
    t = t_of(dur)
    x = bandpass(rng.uniform(-1, 1, len(t)), lo, hi) * amp
    x *= 0.7 + 0.3 * np.sin(2 * np.pi * 0.07 * t)
    if crackle:
        pops = (rng.random(len(t)) < crackle / SR) * rng.uniform(0.3, 1.0, len(t))
        x += lowpass(pops, 3000) * 2.0
    return x


# --- Mixing ----------------------------------------------------------------------------------

def place(buf, x, at, gain=1.0, pan=0.0):
    i = int(at * SR)
    if i >= buf.shape[0]:
        return
    n = min(len(x), buf.shape[0] - i)
    l = np.cos((pan + 1) * np.pi / 4)
    r = np.sin((pan + 1) * np.pi / 4)
    buf[i:i + n, 0] += x[:n] * gain * l * 1.41
    buf[i:i + n, 1] += x[:n] * gain * r * 1.41


def reverb(buf, secs=2.6, mix=0.3, tone=5000, seed=4):
    rng = np.random.default_rng(seed)
    n = int(secs * SR)
    t = np.arange(n) / SR
    out = buf * (1 - mix * 0.5)
    for ch in range(2):
        ir = rng.uniform(-1, 1, n) * np.exp(-t * 6.9 / secs)
        ir = lowpass(ir, tone, 1)
        ir[:int(0.012 * SR)] *= np.linspace(0, 1, int(0.012 * SR))
        ir /= np.sqrt(np.sum(ir ** 2))
        wet = signal.fftconvolve(buf[:, ch], ir)[: buf.shape[0]]
        out[:, ch] += wet * mix
    return out


def fold_loop(buf, loop_len):
    """buf has a tail beyond loop_len: add it back onto the start for a seamless loop."""
    n = int(loop_len * SR)
    out = buf[:n].copy()
    tail = buf[n:]
    m = min(len(tail), n)
    out[:m] += tail[:m]
    return out


def master(buf, target_rms=0.12, ceiling=0.92):
    buf = buf - buf.mean(axis=0)
    rms = np.sqrt(np.mean(buf ** 2)) + 1e-9
    buf = buf * (target_rms / rms)
    buf = np.tanh(buf * 1.1) / np.tanh(1.1)
    peak = np.abs(buf).max()
    if peak > ceiling:
        buf *= ceiling / peak
    return buf


def write_ogg(buf, path, quality=2, mono=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = (np.clip(buf, -1, 1) * 32767).astype(np.int16)
    if mono and data.ndim == 2:
        data = data.mean(axis=1).astype(np.int16)
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
        wavfile.write(tmp.name, SR, data)
        name = tmp.name
    try:
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", name, "-c:a", "libvorbis", "-q:a", str(quality), path], check=True)
    finally:
        os.remove(name)
    print("wrote", os.path.relpath(path, ROOT), "%.1f s" % (len(data) / SR))


# --- Composition helpers -----------------------------------------------------------------------

SCALES = {
    "minor": [0, 2, 3, 5, 7, 8, 10], "dorian": [0, 2, 3, 5, 7, 9, 10], "phrygian": [0, 1, 3, 5, 7, 8, 10],
    "major": [0, 2, 4, 5, 7, 9, 11], "lydian": [0, 2, 4, 6, 7, 9, 11], "harmonic": [0, 2, 3, 5, 7, 8, 11],
}


def degree(root, scale, d, octave=0):
    s = SCALES[scale]
    return root + s[d % 7] + 12 * (d // 7 + octave)


def triad(root, scale, d, octave=0, seventh=False):
    ns = [degree(root, scale, d + i, octave) for i in ((0, 2, 4, 6) if seventh else (0, 2, 4))]
    return ns


def melody(rng, root, scale, chords, beats_per_chord, beat, density=0.5, octave=1, span=4, step_bias=0.75):
    """Notes as (time, midi, length): a seeded walk over the scale, leaning on chord tones."""
    out = []
    d = chords[0] + 7
    t = 0.0
    for ci, c in enumerate(chords):
        for b in range(beats_per_chord * 2):
            if rng.random() < density:
                if rng.random() < step_bias:
                    d += rng.choice([-1, 1])
                else:
                    d = c + rng.choice([0, 2, 4]) + 7
                d = int(np.clip(d, c + 7 - span, c + 7 + span))
                ln = beat * rng.choice([0.5, 1.0, 1.0, 1.5, 2.0])
                out.append((t + b * beat * 0.5, degree(root, scale, d, octave - 1), ln))
        t += beats_per_chord * beat
    return out


# --- Tracks ------------------------------------------------------------------------------------

def track(name, bpm, root, scale, chords, beats=4, repeats=4, seed=1, parts=("pad", "bass", "melody"),
          inst="pluck", cutoff=1200, density=0.45, verb=(3.0, 0.35), drums=None, extra=None, octave=1,
          mel_gain=0.5, pad_gain=0.6):
    rng = np.random.default_rng(seed)
    beat = 60.0 / bpm
    bar = beats * beat
    prog = list(chords) * repeats
    length = bar * len(prog)
    tail = verb[0] + 2.0
    buf = np.zeros((int((length + tail) * SR), 2))
    for i, c in enumerate(prog):
        at = i * bar
        if "pad" in parts:
            place(buf, pad(triad(root, scale, c, 0, seventh=(i % 2 == 1)), bar + 1.2, cutoff=cutoff, rng=rng), at, pad_gain, rng.uniform(-0.3, 0.3))
        if "organ" in parts:
            place(buf, organ(triad(root, scale, c, 0), bar), at, 0.6)
        if "choir" in parts:
            place(buf, choir(triad(root, scale, c, 1), bar + 0.8), at, 0.5, 0.0)
        if "bass" in parts:
            for b in range(beats if drums else 1):
                place(buf, bass(degree(root, scale, c, -2), (beat if drums else bar) * 0.95), at + b * (beat if drums else bar), 0.55)
        if "drone" in parts:
            place(buf, pad([degree(root, scale, 0, -2), degree(root, scale, 4, -2)], bar + 1.5, cutoff=300, a=0.8, r=1.5, rng=rng), at, 0.7)
        if "arp" in parts:
            tones = triad(root, scale, c, 1) + [triad(root, scale, c, 2)[0]]
            for k in range(beats * 2):
                n = tones[[0, 1, 2, 3, 2, 1][k % 6]]
                place(buf, pluck(n, beat * 1.5, decay=0.994, rng=rng), at + k * beat * 0.5, 0.28, -0.4 + 0.8 * (k % 2))
    if "melody" in parts:
        for (tm, n, ln) in melody(rng, root, scale, prog, beats, beat, density, octave):
            x = bell(n, ln + 1.5) if inst == "bell" else pluck(n, ln + 1.0, decay=0.997, rng=rng)
            place(buf, x, tm, mel_gain, rng.uniform(-0.5, 0.5))
    if drums:
        drums(buf, prog, bar, beat, rng)
    if extra:
        extra(buf, length, rng)
    buf = reverb(buf, verb[0], verb[1])
    buf = fold_loop(buf, length)
    out = master(buf)
    write_ogg(out, os.path.join(MUSIC, name + ".ogg"))


def boss_drums(intensity=1.0):
    def f(buf, prog, bar, beat, rng):
        for i in range(len(prog)):
            at = i * bar
            for b in range(4):
                place(buf, kick(), at + b * beat, 0.8)
                if b % 2 == 1:
                    place(buf, snare(), at + b * beat, 0.45 * intensity)
                for h in range(2):
                    place(buf, hat(), at + b * beat + h * beat * 0.5, 0.25, 0.3)
            if i % 2 == 1:
                for k, off in enumerate((2.5, 3.0, 3.25, 3.5, 3.75)):
                    place(buf, drum(0.5, 220 - k * 25, 90 - k * 8), at + off * beat, 0.45 * intensity, -0.4 + k * 0.2)
    return f


def heartbeat(buf, length, rng):
    t = 0.0
    while t < length:
        place(buf, kick(0.4, 70, 38), t, 0.55)
        place(buf, kick(0.4, 60, 34), t + 0.28, 0.35)
        t += 1.6


def crackle(buf, length, rng):
    x = noise_bed(length, 800, 4000, 0.02, rng, crackle=6.0)
    place(buf, x, 0, 1.0, 0.2)


def water(buf, length, rng):
    x = noise_bed(length, 200, 900, 0.05, rng)
    place(buf, x, 0, 1.0, -0.2)
    t = 0.0
    while t < length:
        place(buf, bell(int(rng.integers(84, 96)), 0.6, ratio=1.0, index=0.3, decay=9) * 0.4, t, 0.25, rng.uniform(-0.8, 0.8))
        t += rng.uniform(0.6, 2.4)


def glass(buf, length, rng):
    t = 0.0
    while t < length:
        place(buf, bell(int(rng.integers(88, 100)), 2.0, ratio=7.1, index=1.2, decay=3), t, 0.12, rng.uniform(-0.9, 0.9))
        t += rng.uniform(0.3, 1.2)


def wind(buf, length, rng):
    place(buf, noise_bed(length, 300, 1400, 0.035, rng), 0, 1.0)


def music(which=None):
    tracks = {
        "title": lambda: track("title", 64, 50, "minor", [0, 5, 3, 4], seed=11, parts=("pad", "melody", "drone"), inst="bell", density=0.32, verb=(4.0, 0.45), cutoff=1100),
        "lanes": lambda: track("lanes", 70, 57, "minor", [0, 5, 6, 4], seed=12, parts=("pad", "melody", "drone"), density=0.4, verb=(3.2, 0.38), extra=crackle, cutoff=900),
        "murk": lambda: track("murk", 66, 52, "phrygian", [0, 1, 0, 6], seed=13, parts=("drone", "arp", "melody"), density=0.3, inst="bell", verb=(3.5, 0.42), extra=wind),
        "thorn": lambda: track("thorn", 76, 50, "harmonic", [0, 5, 3, 4], seed=14, parts=("organ", "bass", "melody", "choir"), density=0.35, verb=(4.2, 0.48)),
        "drown": lambda: track("drown", 60, 53, "minor", [0, 3, 5, 4], seed=15, parts=("pad", "melody"), inst="bell", density=0.28, verb=(5.0, 0.55), extra=water, cutoff=800),
        "mirror": lambda: track("mirror", 72, 59, "lydian", [0, 1, 5, 4], seed=16, parts=("pad", "arp", "melody"), inst="bell", density=0.35, verb=(4.0, 0.5), extra=glass, cutoff=1600),
        "root": lambda: track("root", 74, 48, "dorian", [0, 3, 6, 4], seed=17, parts=("pad", "arp", "melody", "bass"), density=0.42, verb=(3.0, 0.36), cutoff=1300),
        "hollow": lambda: track("hollow", 52, 45, "phrygian", [0, 1, 5, 0], seed=18, parts=("drone", "choir", "melody"), inst="bell", density=0.18, verb=(5.5, 0.55), extra=heartbeat),
        "boss": lambda: track("boss", 138, 45, "harmonic", [0, 0, 5, 4], repeats=8, seed=19, parts=("bass", "organ", "melody"), density=0.55, verb=(2.0, 0.25), drums=boss_drums(1.0), mel_gain=0.4),
        "final_boss": lambda: track("final_boss", 132, 44, "phrygian", [0, 1, 5, 4], repeats=8, seed=20, parts=("bass", "choir", "pad", "melody"), inst="bell", density=0.5, verb=(2.6, 0.3), drums=boss_drums(1.3)),
        "dawn": lambda: track("dawn", 68, 48, "major", [0, 4, 5, 3], seed=21, parts=("pad", "arp", "melody", "choir"), density=0.4, verb=(4.0, 0.45), cutoff=1800),
    }
    for name, fn in tracks.items():
        if which in (None, "music", name):
            fn()


# --- Sound effects -----------------------------------------------------------------------------

def sfx_one(name, x, mono=True, verb=None):
    buf = np.stack([x, x], 1)
    if verb:
        buf = np.concatenate([buf, np.zeros((int(verb[0] * SR), 2))])
        buf = reverb(buf, verb[0], verb[1])
    peak = np.abs(buf).max() + 1e-9
    buf = buf / peak * 0.85
    fade = min(len(buf), int(0.01 * SR))
    buf[-fade:] *= np.linspace(1, 0, fade)[:, None]
    write_ogg(buf, os.path.join(SFX, name + ".ogg"), quality=3, mono=mono)


def sweep(f0, f1, dur, shape="sine", curve=3.0):
    t = t_of(dur)
    f = f1 + (f0 - f1) * np.exp(-t * curve / dur)
    ph = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(ph) if shape == "sine" else saw(1, ph / (2 * np.pi))


def bells_seq(notes, gap, total, dur=1.0, ratio=3.5, index=1.5, decay=3.5):
    out = np.zeros(int(total * SR))
    for i, n_ in enumerate(notes):
        x = bell(n_, dur, ratio, index, decay)
        at = int(i * gap * SR)
        m = min(len(x), len(out) - at)
        if m > 0:
            out[at:at + m] += x[:m]
    return out


def fit(x, total):
    out = np.zeros(int(total * SR))
    m = min(len(x), len(out))
    out[:m] = x[:m]
    return out


def sfx(which=None):
    rng = np.random.default_rng(42)
    n = lambda d: rng.uniform(-1, 1, int(d * SR))
    S = {}
    t = t_of(0.18)
    S["jump"] = lambda: sfx_one("jump", bandpass(n(0.18), 500, 2600) * np.exp(-t * 18) * 0.6 + sweep(300, 620, 0.18) * np.exp(-t * 14) * 0.4)
    S["land"] = lambda: sfx_one("land", lowpass(n(0.12), 600) * np.exp(-t_of(0.12) * 30) + fit(kick(0.12, 90, 50), 0.12) * 0.5)
    S["swing"] = lambda: sfx_one("swing", bandpass(n(0.22), 900, 4800) * np.sin(np.pi * np.linspace(0, 1, int(0.22 * SR))) ** 2)
    S["hit"] = lambda: sfx_one("hit", (lowpass(n(0.2), 2500) * np.exp(-t_of(0.2) * 22) + fit(kick(0.2, 180, 60), 0.2) * 0.8 + fit(bell(79, 0.2, 2.7, 1.5, 14), 0.2) * 0.3))
    S["hurt"] = lambda: sfx_one("hurt", sweep(520, 180, 0.35, "saw", 2.0) * np.exp(-t_of(0.35) * 6) * 0.5 + lowpass(n(0.35), 1200) * np.exp(-t_of(0.35) * 12) * 0.5)
    S["dash"] = lambda: sfx_one("dash", bandpass(n(0.3), 300, 3000) * np.sin(np.pi * np.linspace(0, 1, int(0.3 * SR))) * np.linspace(1, 0.3, int(0.3 * SR)) + lowpass(n(0.3), 400) * 0.3 * np.exp(-t_of(0.3) * 8))
    S["pickup"] = lambda: sfx_one("pickup", bell(91, 0.25, 2.0, 1.0, 12))
    S["shard"] = lambda: sfx_one("shard", bells_seq((79, 83, 86, 91), 0.08, 1.4) * 0.6, verb=(1.5, 0.35))
    S["ability"] = lambda: sfx_one("ability", (fit(pad([62, 66, 69, 74], 2.6, cutoff=2400, a=0.3, r=1.4), 2.6) * 0.8 + bells_seq((74, 78, 81, 86), 0.15, 2.6, 2.0, 3.5, 2.5, 2.2)), mono=False, verb=(2.5, 0.45))
    S["roar"] = lambda: sfx_one("roar", lowpass(n(1.6), 500) * env(int(1.6 * SR), 0.15, 0.3, 0.8, 0.6) * 1.2 + sweep(140, 55, 1.6, "saw", 1.5) * env(int(1.6 * SR), 0.1, 0.3, 0.7, 0.6) * 0.6 + np.pad(drum(1.2, 90, 40, 0.5, 2.5), (0, int(0.4 * SR)))[: int(1.6 * SR)] * 0.8, verb=(1.8, 0.3))
    S["lantern"] = lambda: sfx_one("lantern", (fit(choir([62, 69, 74, 78], 3.5, 0.4, 1.8), 3.5) * 0.9 + bells_seq((74, 78, 81, 86, 90), 0.22, 3.5, 2.8, 3.5, 2.0, 1.6)), mono=False, verb=(3.0, 0.5))
    S["rest"] = lambda: sfx_one("rest", fit(pad([57, 61, 64], 1.8, cutoff=1500, a=0.2, r=1.0), 1.8) + fit(bell(81, 1.8, 2.0, 0.8, 2.5), 1.8) * 0.6, verb=(2.0, 0.4))
    S["death"] = lambda: sfx_one("death", sweep(400, 60, 1.4, "saw", 1.2) * env(int(1.4 * SR), 0.01, 0.4, 0.5, 0.6) * 0.5 + lowpass(n(1.4), 700) * np.exp(-t_of(1.4) * 2.5) * 0.6, verb=(2.2, 0.4))
    for k, fn in S.items():
        if which in (None, "sfx", k):
            fn()


if __name__ == "__main__":
    arg = sys.argv[1] if len(sys.argv) > 1 else None
    if arg in (None, "music") or arg not in (None, "sfx", "music") and not arg in ("jump", "land", "swing", "hit", "hurt", "dash", "pickup", "shard", "ability", "roar", "lantern", "rest", "death"):
        music(arg)
    if arg in (None, "sfx") or arg in ("jump", "land", "swing", "hit", "hurt", "dash", "pickup", "shard", "ability", "roar", "lantern", "rest", "death"):
        sfx(arg)
