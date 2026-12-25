"""Paints the cast of Ashes of the Inner Dark with the Mossgrove pack's painting rig.

Outputs (game/art/):
  <name>.png       sprite sheet (rows per animation)
  <name>.json      {"w","h","origin":[x,y],"anims":{name:{fps,loop,frames:[[x,y,w,h]...]}}}
  portraits/<name>.png  256 x 256 dialogue portraits

Run from the project root:  python tools/art/paint_cast.py
Everything is painted at 4x and box-filtered down (soft painted gradients, clean edges).
"""
import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "asset_packs", "mossgrove", "tools"))

import paint  # noqa: E402
import characters as ch  # noqa: E402
from paint import hexc, lerp, shade, glow, layer, down, save, S  # noqa: E402

OUT = os.path.join(ROOT, "game", "art")
INK = ch.INK


def F(w, h, origin, lean=0.0, pivot=(0, -12)):
    return ch.Frame(w, h, origin, lean, pivot)


def flash(img, amount):
    img[..., :3] = lerp(img[..., :3], np.ones(3), amount)
    return img


def sheet(name, anims, w, h, origin, cols=8):
    img, table = ch.strip_sheet(anims, w, h, cols)
    save(down(img), os.path.join(OUT, name + ".png"))
    with open(os.path.join(OUT, name + ".json"), "w") as fh:
        json.dump({"w": w, "h": h, "origin": list(origin), "anims": table}, fh, indent=1)
    print("painted", name, {k: len(v[0]) for k, v in anims.items()})


# --- Wren and her shadow (the Wanderer rig, repainted) -------------------------------------------

WREN = dict(CLOAK=hexc("#4b4652"), CLOAK_DARK=hexc("#1c1820"), LINING=hexc("#b8492a"), MASK=hexc("#efe6d6"),
            MASK_SHADOW=hexc("#8f7f86"), SCARF=hexc("#f08a3c"), SCARF_DARK=hexc("#7a2a14"), LEGS=hexc("#1c1a22"),
            NEEDLE=hexc("#ffe2b8"), RIM=hexc("#ffc27a"))
HOLLOW = dict(CLOAK=hexc("#14121c"), CLOAK_DARK=hexc("#050409"), LINING=hexc("#3c2466"), MASK=hexc("#cfc9dc"),
              MASK_SHADOW=hexc("#4e4566"), SCARF=hexc("#2c2840"), SCARF_DARK=hexc("#0c0a14"), LEGS=hexc("#08070c"),
              NEEDLE=hexc("#cdb6ff"), RIM=hexc("#b48cff"))


def use_palette(p):
    for k, v in p.items():
        setattr(ch, k, v)


def lantern_on(f, pose, warm=True):
    """The lamplighter's lantern swinging at the hip (painted over the cloak)."""
    sw = np.sin(pose.get("phase", 0.0) * 2) * 1.2
    top = (-5.5, -17)
    bot = (-6.0 + sw, -11.5)
    chain = f.line([top, (bot[0], bot[1] - 3.2)], 0.45)
    f.put(layer(hexc("#3a3230")[:3], chain.astype(float)))
    body = f.poly([(bot[0] - 2.2, bot[1] - 3), (bot[0] + 2.2, bot[1] - 3), (bot[0] + 2.6, bot[1] + 2.2), (bot[0] - 2.6, bot[1] + 2.2)])
    core = f.ellipse(bot[0], bot[1] - 0.3, 1.4, 1.8)
    if warm:
        f.put(glow(core, hexc("#ffb050", 0.55), 2.6))
        f.put(shade(body, hexc("#6a4a30"), outline=INK, outline_w=0.5))
        f.put(layer(hexc("#ffd890")[:3], core.astype(float)))
    else:
        f.put(shade(body, hexc("#2a2436"), outline=INK, outline_w=0.5))
        f.put(layer(hexc("#3b2f55")[:3], core.astype(float)))


def wren_frame(pose, warm=True):
    img = ch.wanderer(pose)
    # Paint the lantern over the finished figure: rebuild a frame sharing the same transform.
    f = F(64, 64, (30, 60 + pose.get("bob", 0)), pose.get("lean", 0))
    f.img = img
    lantern_on(f, pose, warm)
    return f.img


def wren_anims(warm=True):
    base = ch.player_anims()  # uses ch.wanderer with the palette in effect
    anims = {}
    # Re-paint each pose with the lantern: rebuild from the same pose tables.
    poses = _player_poses()
    for name, (plist, fps, loop) in poses.items():
        anims[name] = ([wren_frame(p, warm) for p in plist], fps, loop)
    del base
    return anims


def _player_poses():
    """The Wanderer's pose tables (as in characters.player_anims), plus glide."""
    P = {}
    P["idle"] = ([{"phase": 2 * np.pi * i / 6, "bob": np.sin(2 * np.pi * i / 6) * 0.7, "flare": 1 + np.sin(2 * np.pi * i / 6) * 0.4,
                   "antenna": np.sin(2 * np.pi * i / 6) * 0.08, "scarf": (1.6, 1.0, 0.9)} for i in range(6)], 8, True)
    run = []
    for i in range(8):
        ph = 2 * np.pi * i / 8
        run.append({"phase": ph * 1.5, "bob": -abs(np.sin(ph)) * 1.4, "lean": 0.2, "feet": ch.walk_feet(ph), "flare": 2.2,
                    "cloak_back": 3.0, "scarf": (0.4, 1.8, 1.15), "antenna": -0.18, "blade": 1.55, "hilt": (4, -17)})
    P["run"] = (run, 12, True)
    P["jump"] = ([{"phase": i, "lean": -0.05, "feet": ((-3, -5 + i), (3, -6 + i)), "flare": 0.2, "hem": -9,
                   "scarf": (2.4, 0.8, 0.95), "antenna": -0.25, "blade": 1.4} for i in range(3)], 10, False)
    P["fall"] = ([{"phase": i * 1.3, "lean": 0.02, "feet": ((-3, 1), (3.5, 0)), "flare": 3.4 + i * 0.4, "hem": -10,
                   "scarf": (-1.6, 1.2, 0.95), "antenna": 0.25, "blade": 1.2} for i in range(3)], 10, True)
    P["glide"] = ([{"phase": i * 1.1, "lean": 0.12, "feet": ((-4, -2), (2, -3)), "flare": 6.5 + np.sin(i * 1.6) * 0.8, "hem": -12,
                    "cloak_back": 4.0, "scarf": (-0.4, 1.6, 1.25), "antenna": 0.35, "blade": 1.3} for i in range(4)], 8, True)
    P["dash"] = ([{"phase": i * 2, "lean": 0.5, "bob": 1, "feet": ((-7, -2), (-2, -1)), "flare": 1.0, "cloak_back": 6 + i,
                   "scarf": (0.0, 0.6, 1.4), "antenna": -0.4, "blade": 3.0, "hilt": (-2, -15)} for i in range(4)], 16, False)
    sweep = [-2.5, -1.7, -0.3, 0.7, 1.15]
    P["attack"] = ([{"phase": i, "lean": [-0.1, -0.05, 0.18, 0.22, 0.12][i], "feet": ((-4, 0), (5, 0)), "flare": 1.6,
                     "cloak_back": 1.5, "scarf": (0.8, 1.0, 1.0), "blade": a, "hilt": (4 + i * 1.2, -21 + i * 1.5)}
                    for i, a in enumerate(sweep)], 18, False)
    P["hurt"] = ([{"phase": i, "lean": -0.35, "bob": -1, "feet": ((-5, -1), (1, -2)), "flare": 2.5, "cloak_back": -2,
                   "scarf": (-0.5, 1.4, 1.0), "antenna": 0.4, "blade": 2.2, "flash": 0.55 if i == 0 else 0.0} for i in range(2)], 10, False)
    P["wall_slide"] = ([{"phase": i * 1.5, "lean": 0.0, "feet": ((1, -4), (4, 0)), "flare": 2.2, "hem": -9,
                         "scarf": (-1.0, 0.8, 0.9), "antenna": 0.15, "blade": 1.7, "hilt": (2, -16)} for i in range(2)], 6, True)
    P["rest"] = ([{"phase": i * 0.6, "bob": 7, "feet": ((-6, -2), (5, -1)), "knees": ((-6, -9), (6, -8)), "flare": 3.2,
                   "hem": -4, "scarf": (2.0, 0.6, 0.8), "antenna": 0.1 + 0.05 * np.sin(i), "blade": 1.0, "hilt": (7, -12)} for i in range(4)], 4, True)
    return P


def portrait_of(paint_fn, size=256, sup=16, crop=None):
    """Paints paint_fn() with a finer supersample (sup/4 times bigger), downsampled to a portrait."""
    old = paint.S, ch.S
    paint.S = sup
    ch.S = sup
    try:
        img = paint_fn()
    finally:
        paint.S, ch.S = old
    big = down(img, 4)
    h, w, _ = big.shape
    if crop:
        x0, y0, cw, chh = [int(v * (sup // 4)) for v in crop]
        big = big[y0:y0 + chh, x0:x0 + cw]
    # Fit into size x size, centred.
    from PIL import Image
    im = Image.fromarray((np.clip(big, 0, 1) * 255).astype(np.uint8), "RGBA")
    im.thumbnail((size, size), Image.LANCZOS)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(im, ((size - im.width) // 2, (size - im.height) // 2))
    out.save(os.path.join(OUT, "portraits", paint_fn.__name__.replace("_portrait", "") + ".png"))
    print("portrait", paint_fn.__name__)


# --- Dread, the Cinder Hound (Fear) ------------------------------------------------------------

def hound(i, attack=False, n=6):
    f = F(208, 128, (104, 122))
    ph = 2 * np.pi * i / n
    breathe = np.sin(ph) * 1.2
    lunge = 8 if attack else 0
    jaw = (0.55 + 0.25 * np.sin(ph)) if attack else 0.12 + 0.05 * np.sin(ph)
    body_c = hexc("#2b2128")
    smoke = hexc("#3b2f35")
    ember = hexc("#ff6a2a")
    # Smoke tail.
    tail = [(-52, -58)]
    for k in range(1, 9):
        tail.append((-52 - k * 4.5, -58 - k * 2.2 + np.sin(ph * 2 + k * 0.8) * 3))
    t = f.tube(tail, 16, 3)
    f.put(glow(t, hexc("#ff5a1a", 0.3), 4))
    f.put(shade(t, smoke, outline=INK, outline_w=1.0, shadow=hexc("#120d10")))
    # Far legs.
    for x, ph0 in ((-38, 0.0), (26 + lunge, 1.6)):
        sw = np.sin(ph + ph0) * (6 if attack else 2)
        leg = f.tube([(x, -50), (x - 4 + sw, -24), (x + 2 + sw, 0)], 11, 7)
        f.put(shade(leg, body_c * np.array([0.7, 0.7, 0.75, 1]), outline=INK, outline_w=1.0))
    # Body.
    bod = f.ellipse(-8 + lunge * 0.4, -58 + breathe, 50, 25, rot=-0.08 - (0.12 if attack else 0))
    f.put(glow(bod, hexc("#ff4a10", 0.35), 7))
    f.put(shade(bod, body_c, outline=INK, outline_w=1.4, rim=hexc("#ff8a40"), rim_dir=(0.3, -0.9), shadow=hexc("#0d080b")))
    # Mane of spikes along the back.
    mane = []
    for k in range(13):
        tt = k / 12
        x = -46 + tt * 84 + lunge * 0.5
        y = -78 - np.sin(np.pi * tt) * 10 + breathe
        mane.append((x, y + (0 if k % 2 else -16 - 6 * np.sin(ph + k))))
    mane = [(-50, -66)] + mane + [(44 + lunge, -70)]
    m = f.poly(mane)
    f.put(shade(m, smoke * np.array([1.2, 1.1, 1.1, 1]), outline=INK, outline_w=1.0, rim=hexc("#ff9a50"), rim_dir=(0, -1)))
    # Ember cracks.
    rng = np.random.default_rng(4)
    for k in range(6):
        x0 = -40 + k * 13 + lunge * 0.4
        y0 = -64 + rng.uniform(-8, 8) + breathe
        crack = f.line([(x0, y0), (x0 + 5, y0 + 4), (x0 + 3, y0 + 10)], 1.4)
        a = 0.7 + 0.3 * np.sin(ph * 2 + k)
        f.put(glow(crack, hexc("#ff6a1a", 0.8 * a), 2.5))
        f.put(layer(hexc("#ffc060")[:3], crack.astype(float) * a))
    # Near legs.
    for x, ph0 in ((-26, 3.1), (36 + lunge, 4.7)):
        sw = np.sin(ph + ph0) * (6 if attack else 2)
        leg = f.tube([(x, -48), (x - 5 + sw, -22), (x + 3 + sw, 0)], 14, 8)
        f.put(shade(leg, body_c, outline=INK, outline_w=1.1, rim=hexc("#ff8a40"), rim_dir=(0.9, 0)))
        claw = f.poly([(x + sw, -3), (x + 12 + sw, -2), (x + 9 + sw, 1), (x - 1 + sw, 1)])
        f.put(layer(hexc("#d9c7b0")[:3], claw.astype(float)))
    # Head: a long wolf wedge with an opening jaw.
    hx, hy = 50 + lunge, -74 + breathe
    skull = f.poly([(hx - 22, hy - 14), (hx + 6, hy - 18), (hx + 34, hy - 6), (hx + 36, hy + 2), (hx + 8, hy + 6), (hx - 20, hy + 12)])
    lower = f.poly([(hx - 14, hy + 6), (hx + 30, hy + 4 + jaw * 22), (hx + 26, hy + 10 + jaw * 24), (hx - 10, hy + 16)])
    mouth = f.poly([(hx - 6, hy + 3), (hx + 32, hy + 2), (hx + 28, hy + 4 + jaw * 22), (hx - 8, hy + 10)])
    f.put(glow(mouth, hexc("#ff7a20", 0.8), 5 if attack else 2))
    f.put(layer(hexc("#ffb050")[:3], mouth.astype(float)))
    f.put(shade(lower, body_c, outline=INK, outline_w=1.1, rim=hexc("#ff8a40")))
    for k in range(5):
        tx = hx + 2 + k * 6
        tooth = f.poly([(tx, hy + 2), (tx + 3, hy + 2), (tx + 1.5, hy + 8)])
        f.put(layer(hexc("#efe2cf")[:3], tooth.astype(float)))
    f.put(shade(skull, body_c * np.array([1.15, 1.1, 1.1, 1]), outline=INK, outline_w=1.3, rim=hexc("#ff9a50"), rim_dir=(0.2, -1)))
    for k, (ex, ey) in enumerate(((hx - 14, hy - 16), (hx - 4, hy - 19))):
        ear = f.poly([(ex - 5, ey + 4), (ex + 5, ey + 3), (ex - 3 - k * 2, ey - 16)])
        f.put(shade(ear, smoke, outline=INK, outline_w=1.0))
    eye = f.poly(ch._almond((hx + 6, hy - 7), -0.25, 11, 2.6))
    f.put(glow(eye, hexc("#ffdc3a", 1.0), 4))
    f.put(layer(hexc("#fff0a0")[:3], eye.astype(float)))
    return f.img


def dread_portrait():
    return hound(1)


# --- Murmur, the Thousand Whispers (Doubt) -----------------------------------------------------

def murmur(i, attack=False, n=6):
    f = F(160, 160, (80, 84))
    ph = 2 * np.pi * i / n
    veil = hexc("#33402f")
    lip = hexc("#9cff6a")
    # Tattered hem: long strips swaying below.
    for k in range(9):
        x = -40 + k * 10
        pts = [(x, 10)]
        for j in range(1, 6):
            pts.append((x + np.sin(ph + k * 0.7 + j * 0.6) * (3 + j * 1.5), 10 + j * 11 + (k % 3) * 3))
        strip = f.tube(pts, 10, 1)
        f.put(shade(strip, veil * np.array([0.8, 0.85, 0.8, 1]), outline=INK, outline_w=0.8))
    # The hood / shroud.
    w = 46 + (6 if attack else 0) + np.sin(ph) * 2
    hood = [(0, -70 + np.sin(ph) * 2)]
    for k in range(1, 17):
        t = k / 16
        a = np.pi * t
        hood.append((np.sin(a) * w * (0.4 + 0.6 * t), -70 + (1 - np.cos(a)) * 44))
    hood += [(-x, y) for x, y in hood[::-1]]
    hm = f.poly(hood)
    f.put(glow(hm, hexc("#7cff4a", 0.25), 8))
    f.put(shade(hm, veil, outline=INK, outline_w=1.5, rim=hexc("#b4ff8a"), rim_dir=(0.6, -0.6), shadow=hexc("#0e140c")))
    # The void inside.
    void = f.ellipse(0, -28, 26 + (4 if attack else 0), 34)
    f.put(layer(hexc("#050806")[:3], void.astype(float)))
    # Mouths whispering in the void.
    rng = np.random.default_rng(11)
    for k in range(9):
        cx, cy = rng.uniform(-16, 16), rng.uniform(-50, -6)
        open_ = 0.5 + 0.5 * np.sin(ph * 2 + k * 1.3)
        if attack:
            open_ = 1.0
        mw = rng.uniform(5, 9)
        top = f.poly([(cx - mw, cy), (cx, cy - 1.5 - open_ * 2), (cx + mw, cy), (cx, cy + 0.5)])
        bot = f.poly([(cx - mw, cy), (cx, cy + 1.5 + open_ * 3), (cx + mw, cy), (cx, cy - 0.5)])
        f.put(glow(bot, hexc("#7cff4a", 0.5), 1.5))
        f.put(layer(lip[:3], top.astype(float) * 0.9))
        f.put(layer(lip[:3] * 0.7, bot.astype(float) * 0.9))
        inner = f.ellipse(cx, cy + 0.6, mw * 0.6, 0.6 + open_ * 1.4)
        f.put(layer(hexc("#0b1a06")[:3], inner.astype(float)))
    # Two thin grasping arms.
    for side in (-1, 1):
        reach = 16 if attack else 4
        arm = [(side * 30, -30), (side * (44 + reach), -14 + np.sin(ph + side) * 4), (side * (52 + reach * 1.6), -2)]
        a = f.tube(arm, 5, 2)
        f.put(shade(a, hexc("#c7d4b8"), outline=INK, outline_w=0.7))
        for j in range(3):
            fing = f.line([arm[-1], (arm[-1][0] + side * (4 + j), arm[-1][1] + 3 + j * 2.5)], 1.0)
            f.put(layer(hexc("#c7d4b8")[:3], fing.astype(float)))
    return f.img


def murmur_portrait():
    return murmur(1)


# --- Wrath, the Thorn Knight (Anger) -----------------------------------------------------------

def thorn_knight(i, attack=False, n=6):
    f = F(144, 128, (60, 124), lean=0.12 if attack else 0.0)
    ph = 2 * np.pi * i / n
    armor = hexc("#4c3438")
    dark = hexc("#1c1012")
    thorn = hexc("#2f4226")
    eye = hexc("#ff2a3a")
    breathe = np.sin(ph) * 0.8
    # Cape of briars.
    cape = [(-10, -78 + breathe), (8, -78 + breathe)]
    for k in range(7):
        t = k / 6
        cape.append((10 - t * 40 - (6 if attack else 0), -6 - np.sin(np.pi * t) * 6 + (4 if k % 2 else 0) + np.sin(ph + k) * 2))
    c = f.poly(cape)
    f.put(shade(c, hexc("#3a1a1e"), outline=INK, outline_w=1.0, shadow=hexc("#12060a")))
    # Legs.
    for x, k in ((-8, 0), (8, 1)):
        stride = (np.sin(ph + k * np.pi) * 3) if not attack else (10 if k else -8)
        leg = f.tube([(x, -42), (x + stride * 0.5, -22), (x + stride, 0)], 11, 9)
        f.put(shade(leg, armor * np.array([0.8, 0.8, 0.8, 1]), outline=INK, outline_w=1.1, rim=hexc("#ff6a5a"), rim_dir=(0.9, 0)))
    # Torso plate.
    torso = f.poly([(-16, -80 + breathe), (16, -80 + breathe), (13, -40), (-13, -40)])
    f.put(shade(torso, armor, outline=INK, outline_w=1.3, rim=hexc("#ff6a5a"), rim_dir=(0.8, -0.3), shadow=dark))
    # Pauldrons with spikes.
    for side in (-1, 1):
        pd = f.ellipse(side * 17, -76 + breathe, 10, 7)
        f.put(shade(pd, armor * np.array([1.15, 1.1, 1.1, 1]), outline=INK, outline_w=1.1, rim=hexc("#ff6a5a")))
        sp = f.poly([(side * 12, -80 + breathe), (side * 20, -80 + breathe), (side * 22, -96 + breathe)])
        f.put(shade(sp, hexc("#cfc0b0"), outline=INK, outline_w=0.7))
    # Thorn vines wrapped around him.
    for k in range(3):
        pts = []
        for j in range(12):
            t = j / 11
            pts.append((-16 + 32 * t, -74 + k * 12 + np.sin(t * 9 + k + ph) * 3 + breathe))
        v = f.tube(pts, 2.4, 2.4)
        f.put(layer(thorn[:3], v.astype(float)))
        for j in range(1, 11, 2):
            q = pts[j]
            sp = f.poly([(q[0] - 1.2, q[1]), (q[0] + 1.2, q[1]), (q[0], q[1] - 4.5)])
            f.put(layer(hexc("#5a7a40")[:3], sp.astype(float)))
    # Helm with horns.
    hx, hy = 2, -94 + breathe
    helm = f.poly([(hx - 11, hy + 8), (hx - 10, hy - 8), (hx, hy - 13), (hx + 11, hy - 8), (hx + 12, hy + 8), (hx, hy + 13)])
    f.put(shade(helm, armor * np.array([1.2, 1.15, 1.15, 1]), outline=INK, outline_w=1.3, rim=hexc("#ff7a6a"), rim_dir=(0.6, -0.6), shadow=dark))
    for side in (-1, 1):
        horn = f.tube([(hx + side * 8, hy - 6), (hx + side * 17, hy - 16), (hx + side * 16, hy - 28)], 5, 1)
        f.put(shade(horn, hexc("#d8c8b4"), outline=INK, outline_w=0.8))
    visor = f.poly(ch._almond((hx + 4, hy), 0.0, 14, 2.0))
    f.put(glow(visor, eye, 3))
    f.put(layer(hexc("#ffb0a0")[:3], visor.astype(float)))
    # The thorn blade, raised to strike or held low.
    if attack:
        hilt, ang = (16, -70), -0.35
    else:
        hilt, ang = (16, -52), 1.15 + np.sin(ph) * 0.05
    tip = (hilt[0] + np.cos(ang) * 58, hilt[1] + np.sin(ang) * 58)
    blade = f.tube([hilt, tip], 6, 1)
    f.put(glow(blade, hexc("#ff3a3a", 0.45), 2.5))
    f.put(shade(blade, hexc("#6b8a52"), outline=INK, outline_w=0.8, rim=hexc("#ffd0c0")))
    for j in range(1, 8):
        t = j / 8
        q = (hilt[0] + np.cos(ang) * 58 * t, hilt[1] + np.sin(ang) * 58 * t)
        nx, ny = -np.sin(ang), np.cos(ang)
        side = 1 if j % 2 else -1
        sp = f.poly([(q[0] - np.cos(ang) * 2, q[1] - np.sin(ang) * 2), (q[0] + np.cos(ang) * 2, q[1] + np.sin(ang) * 2), (q[0] + nx * side * 6, q[1] + ny * side * 6)])
        f.put(layer(hexc("#88aa66")[:3], sp.astype(float)))
    gauntlet = f.ellipse(hilt[0], hilt[1], 6, 5)
    f.put(shade(gauntlet, armor, outline=INK, outline_w=1.0))
    return f.img


def wrath_portrait():
    return thorn_knight(0)


# --- Lament, the Drowned Mother (Grief) --------------------------------------------------------

def lament(i, attack=False, n=6):
    f = F(176, 208, (88, 96))
    ph = 2 * np.pi * i / n
    skin = hexc("#a9c2d0")
    veil = hexc("#253654")
    glowc = hexc("#7fd0ff")
    # Hair and veil streaming down from the ceiling (above the frame).
    for k in range(14):
        x = -54 + k * 8.3
        pts = [(x * 0.5, -96)]
        for j in range(1, 9):
            pts.append((x * (0.5 + j * 0.07) + np.sin(ph + k * 0.5 + j * 0.5) * (1 + j * 0.7), -96 + j * 21))
        strand = f.tube(pts, 9 if k % 3 else 12, 2)
        tone = veil if k % 2 else hexc("#1a2640")
        f.put(shade(strand, tone, outline=INK, outline_w=0.8, rim=hexc("#9ad8ff"), rim_dir=(0.5, 0.5)))
    # Body hanging upside-down is unsettling; she hangs upright, sunk in her veil.
    torso = f.poly([(-18, -40), (18, -40), (24, 30), (-24, 30)])
    f.put(shade(torso, veil * np.array([1.2, 1.2, 1.25, 1]), outline=INK, outline_w=1.2, rim=hexc("#9ad8ff"), shadow=hexc("#0a1222")))
    # Face: pale, eyes closed, tears glowing.
    face = f.ellipse(0, -54, 13, 16)
    f.put(glow(face, hexc("#9fe0ff", 0.35), 6))
    f.put(shade(face, skin, outline=INK, outline_w=1.1, rim=hexc("#e8fbff"), shadow=hexc("#5a6a88")))
    for side in (-1, 1):
        lid = f.line([(side * 3, -55), (side * 8, -53.5)], 1.2)
        f.put(layer(INK[:3], lid.astype(float)))
        tear = [(side * 6, -52)]
        for j in range(1, 6):
            tear.append((side * 6 + np.sin(j + ph) * 0.6, -52 + j * 5 + (3 if attack else 0)))
        t = f.tube(tear, 1.6, 0.8)
        f.put(glow(t, glowc, 2))
        f.put(layer(hexc("#d8f6ff")[:3], t.astype(float)))
    hood = f.poly([(-17, -62), (-12, -76), (0, -82), (12, -76), (17, -62), (14, -40), (8, -66), (-8, -66), (-14, -40)])
    f.put(shade(hood, veil, outline=INK, outline_w=1.1, rim=hexc("#9ad8ff")))
    # Long arms reaching down (further when she attacks).
    reach = 36 if attack else 8 + np.sin(ph) * 3
    for side in (-1, 1):
        arm = [(side * 18, -30), (side * 34, 4 + reach * 0.4), (side * 30, 34 + reach)]
        a = f.tube(arm, 7, 4)
        f.put(shade(a, skin, outline=INK, outline_w=0.9, rim=hexc("#e8fbff")))
        hand = arm[-1]
        for j in range(4):
            fing = f.tube([hand, (hand[0] + side * (j - 1.5) * 2.5, hand[1] + 9 + (j % 2) * 3)], 2.2, 0.8)
            f.put(shade(fing, skin, outline=INK, outline_w=0.6))
    # Drops falling.
    for k in range(5):
        y = ((ph / (2 * np.pi) + k / 5) % 1) * 90 + 20
        d = f.ellipse(-30 + k * 15, y, 1.6, 2.6)
        f.put(glow(d, glowc, 2))
        f.put(layer(hexc("#e0f8ff")[:3], d.astype(float)))
    return f.img


def lament_portrait():
    return lament(2)


# --- Vesper, the Mirror Wraith (Shame) ----------------------------------------------------------

def vesper(i, attack=False, n=6):
    f = F(160, 160, (80, 84))
    ph = 2 * np.pi * i / n
    glass = hexc("#b9a6e8")
    dark = hexc("#22183a")
    glowc = hexc("#d08bff")
    # Orbiting shards.
    for k in range(7):
        a = ph * (1 if k % 2 else -1) * 0.5 + k * 2 * np.pi / 7
        r = 56 + (14 if attack else 0) + 4 * np.sin(ph + k)
        cx, cy = np.cos(a) * r, np.sin(a) * r * 0.55 - 8
        sh = f.poly([(cx, cy - 9), (cx + 4, cy), (cx, cy + 9), (cx - 3, cy + 1)])
        f.put(glow(sh, hexc("#c88bff", 0.4), 2))
        f.put(shade(sh, glass, outline=INK, outline_w=0.7, rim=hexc("#ffffff")))
    # The body: a tall cracked mirror pane, gowned.
    gown = f.poly([(-14, -30), (14, -30), (34, 48), (10, 40), (0, 54), (-12, 40), (-34, 48)])
    f.put(shade(gown, dark, outline=INK, outline_w=1.3, rim=glowc, rim_dir=(0.7, -0.4), shadow=hexc("#0a0614")))
    pane = f.poly([(0, -84), (22, -56), (18, -20), (0, -6), (-18, -20), (-22, -56)])
    f.put(glow(pane, hexc("#b070ff", 0.45), 7))
    f.put(shade(pane, glass, outline=INK, outline_w=1.4, rim=hexc("#ffffff"), shadow=hexc("#5a4a8a")))
    # A mocking face in the glass (a reflection of a mask).
    for side in (-1, 1):
        e = f.poly(ch._almond((side * 7, -52), side * 0.35, 9, 2.0))
        f.put(layer(INK[:3], e.astype(float)))
        p = f.ellipse(side * 7, -52, 1.2, 1.2)
        f.put(glow(p, glowc, 1.5))
    smile = f.tube([(-9, -36), (-4, -32 - (3 if attack else 0)), (4, -32 - (3 if attack else 0)), (9, -36)], 1.6, 1.6)
    f.put(layer(INK[:3], smile.astype(float)))
    # Cracks.
    for pts in (((0, -84), (-4, -66), (3, -58), (-2, -44)), ((22, -56), (10, -50), (12, -38)), ((-18, -20), (-8, -28), (-12, -40))):
        c = f.line(list(pts), 0.8)
        f.put(layer(hexc("#ffffff")[:3], c.astype(float) * 0.85))
    # Slender arms.
    for side in (-1, 1):
        reach = 22 if attack else 0
        arm = [(side * 14, -28), (side * (30 + reach), -10 + np.sin(ph) * 3), (side * (40 + reach * 1.4), -24)]
        a = f.tube(arm, 4, 2)
        f.put(shade(a, glass * np.array([0.8, 0.8, 0.9, 1]), outline=INK, outline_w=0.6))
    return f.img


def vesper_portrait():
    return vesper(0)


# --- The Archivist (Regret) ---------------------------------------------------------------------

def archivist(i, attack=False, n=6):
    f = F(160, 176, (80, 170))
    ph = 2 * np.pi * i / n
    robe = hexc("#3a2c22")
    root = hexc("#5a4630")
    page = hexc("#eadfc4")
    amber = hexc("#ffb347")
    sway = np.sin(ph) * 1.5
    # Root arms behind, holding pages.
    for k in range(6):
        side = -1 if k % 2 else 1
        lift = (30 if attack else 0) * (1 if k < 2 else 0.5)
        base = (side * 10, -100)
        mid = (side * (32 + k * 5), -120 - k * 6 - lift + np.sin(ph + k) * 5)
        tip = (side * (46 + k * 6), -96 - k * 12 - lift + np.sin(ph * 1.3 + k) * 6)
        r = f.tube([base, mid, tip], 6, 1.5)
        f.put(shade(r, root, outline=INK, outline_w=0.8, rim=hexc("#ffcf8a")))
        pg = f.poly([(tip[0] - 6, tip[1] - 4), (tip[0] + 6, tip[1] - 6), (tip[0] + 7, tip[1] + 5), (tip[0] - 5, tip[1] + 7)])
        f.put(shade(pg, page, outline=INK, outline_w=0.6))
        f.put(layer(hexc("#8a7a60")[:3], f.line([(tip[0] - 3, tip[1] - 1), (tip[0] + 3, tip[1] - 2)], 0.5).astype(float)))
    # Tall hunched robe.
    rb = f.poly([(-14 + sway, -128), (14 + sway, -128), (30, -10), (24, 0), (-24, 0), (-30, -10)])
    f.put(shade(rb, robe, outline=INK, outline_w=1.4, rim=hexc("#ffbf70"), rim_dir=(0.8, -0.3), shadow=hexc("#120c08")))
    # Bark-like ridges.
    for k in range(5):
        ridge = f.line([(-16 + k * 8, -110), (-20 + k * 10, -6)], 1.0)
        f.put(layer(hexc("#1e1610")[:3], ridge.astype(float) * 0.8))
    # Head: an open book with a single eye in the gutter.
    hx, hy = sway, -142
    open_ = 0.35 + (0.4 if attack else 0.1 * np.sin(ph))
    for side in (-1, 1):
        cover = f.poly([(hx, hy + 12), (hx + side * 22, hy + 6 - open_ * 10), (hx + side * 24, hy - 16 - open_ * 8), (hx, hy - 12)])
        f.put(shade(cover, hexc("#6a2a24"), outline=INK, outline_w=1.0, rim=hexc("#ffbf70")))
        leaves = f.poly([(hx, hy + 9), (hx + side * 19, hy + 4 - open_ * 9), (hx + side * 21, hy - 14 - open_ * 7), (hx, hy - 10)])
        f.put(shade(leaves, page, outline=INK, outline_w=0.7, shadow=hexc("#a08a6a")))
        for j in range(3):
            ln = f.line([(hx + side * 4, hy - 6 + j * 5), (hx + side * 16, hy - 9 - open_ * 8 + j * 5)], 0.5)
            f.put(layer(hexc("#7a6a50")[:3], ln.astype(float)))
    eye = f.ellipse(hx, hy - 1, 4.5, 6.5)
    f.put(glow(eye, amber, 5))
    f.put(layer(hexc("#ffe0a0")[:3], eye.astype(float)))
    pupil = f.ellipse(hx + 0.5, hy - 1, 1.2, 4)
    f.put(layer(INK[:3], pupil.astype(float)))
    # A hanging lantern of trapped memories.
    lx, ly = 30 + sway, -64 + np.sin(ph) * 2
    chain = f.line([(18, -96), (lx, ly - 8)], 0.8)
    f.put(layer(hexc("#2a2018")[:3], chain.astype(float)))
    lan = f.poly([(lx - 6, ly - 8), (lx + 6, ly - 8), (lx + 7, ly + 8), (lx - 7, ly + 8)])
    core = f.ellipse(lx, ly, 3.5, 5)
    f.put(glow(core, amber, 6))
    f.put(shade(lan, hexc("#4a3a26"), outline=INK, outline_w=0.8))
    f.put(layer(hexc("#ffd890")[:3], core.astype(float)))
    return f.img


def archivist_portrait():
    return archivist(0)


# --- Shadowspawn enemies -------------------------------------------------------------------------

def horned_shade(i, n=4):
    """Charger: a low horned beast of smoke."""
    f = F(80, 56, (40, 52))
    ph = 2 * np.pi * i / n
    body = hexc("#33303c")
    for k, off in enumerate((-14, -4, 8, 18)):
        sw = np.sin(ph + k * 1.7) * 4
        leg = f.tube([(off, -14), (off + sw, -6), (off + sw + 2, 0)], 5, 3)
        f.put(layer(hexc("#15131a")[:3], leg.astype(float)))
    b = f.ellipse(0, -20 + np.sin(ph * 2) * 0.8, 24, 12)
    f.put(shade(b, body, outline=INK, outline_w=1.0, rim=hexc("#9ad6ff"), rim_dir=(0.3, -1)))
    head = f.ellipse(22, -20, 9, 8)
    f.put(shade(head, body * np.array([1.2, 1.2, 1.2, 1]), outline=INK, outline_w=1.0))
    for k in (0, 1):
        horn = f.tube([(20 + k * 4, -26), (30 + k * 3, -36), (38 + k * 2, -34)], 4, 1)
        f.put(shade(horn, hexc("#e2d6c4"), outline=INK, outline_w=0.6))
    e = f.ellipse(26, -21, 1.6, 1.6)
    f.put(glow(e, hexc("#ffffff", 0.9), 1.5))
    f.put(layer(hexc("#ffffff")[:3], e.astype(float)))
    for k in range(4):
        spike = f.poly([(-16 + k * 8, -28), (-12 + k * 8, -28), (-15 + k * 8, -38 - 2 * np.sin(ph + k))])
        f.put(layer(hexc("#1e1b24")[:3], spike.astype(float)))
    return f.img


def gloom_eye(i, n=4):
    """Turret: an eye in a thorny pod rooted to the wall."""
    f = F(64, 64, (32, 34))
    ph = 2 * np.pi * i / n
    for k in range(8):
        a = k * np.pi / 4 + ph * 0.1
        th = f.poly([(np.cos(a) * 14, np.sin(a) * 14), (np.cos(a + 0.25) * 14, np.sin(a + 0.25) * 14), (np.cos(a + 0.12) * 26, np.sin(a + 0.12) * 26)])
        f.put(shade(th, hexc("#3b3046"), outline=INK, outline_w=0.6))
    pod = f.ellipse(0, 0, 17, 15)
    f.put(shade(pod, hexc("#4a3c58"), outline=INK, outline_w=1.0, rim=hexc("#c9a0ff")))
    lid = 0.25 + 0.75 * abs(np.cos(ph))
    white = f.ellipse(0, 0, 11, 9 * lid)
    f.put(layer(hexc("#f2ecdf")[:3], white.astype(float)))
    iris = f.ellipse(2, 0, 4.5, 4.5 * lid)
    f.put(glow(iris, hexc("#ff5adc", 0.9), 2.5))
    f.put(layer(hexc("#e03ab0")[:3], iris.astype(float)))
    pupil = f.ellipse(2.5, 0, 1.6, 3 * lid)
    f.put(layer(INK[:3], pupil.astype(float)))
    return f.img


def grasp(i, n=4):
    """Ambusher: a shadow hand clawing up out of the ground."""
    f = F(64, 72, (32, 68))
    ph = i / (n - 1)
    rise = 12 + ph * 36
    arm = f.tube([(0, 2), (2, -rise * 0.5), (-1, -rise)], 12, 9)
    f.put(glow(arm, hexc("#8a5aff", 0.35), 3))
    f.put(shade(arm, hexc("#1b1726"), outline=INK, outline_w=0.9, rim=hexc("#b48cff")))
    palm = f.ellipse(-1, -rise - 6, 9, 7)
    f.put(shade(palm, hexc("#1f1a2c"), outline=INK, outline_w=0.9, rim=hexc("#b48cff")))
    for k in range(5):
        a = -np.pi / 2 + (k - 2) * 0.38
        curl = 0.4 + 0.5 * ph
        base = (-1 + np.cos(a) * 7, -rise - 6 + np.sin(a) * 6)
        mid = (base[0] + np.cos(a) * 8, base[1] + np.sin(a) * 8)
        tip = (mid[0] + np.cos(a + curl * (1 if k < 2 else -1) * 0.8) * 7, mid[1] + np.sin(a + curl) * 7 * 0.5)
        fg = f.tube([base, mid, tip], 3.6, 1.2)
        f.put(shade(fg, hexc("#231d33"), outline=INK, outline_w=0.6, rim=hexc("#b48cff")))
    e = f.ellipse(-1, -rise - 6, 2.2, 2.2)
    f.put(glow(e, hexc("#d6a8ff", 0.9), 2))
    mound = f.ellipse(0, 1, 16, 4)
    f.put(shade(mound, hexc("#2a2430"), outline=INK, outline_w=0.6))
    return f.img


# --- Pip and Old Brannoc -------------------------------------------------------------------------

def pip(i, n=6, size=48):
    f = F(size, size, (size / 2, size * 0.66))
    ph = 2 * np.pi * i / n
    s = size / 48
    flame = []
    for k in range(25):
        t = k / 24
        a = np.pi * 2 * t
        r = 9 * s
        x = np.sin(a) * r
        y = -np.cos(a) * r
        if y < 0:
            y *= 1.9 + 0.25 * np.sin(ph + x)
            x *= 1 - 0.25 * (-y / (r * 2.2))
        flame.append((x + np.sin(ph * 2 + t * 6) * 0.8 * s * (-y / (r * 2)), y))
    fm = f.poly(flame)
    f.put(glow(fm, hexc("#ff9a30", 0.9), 6 * s))
    f.put(shade(fm, hexc("#ffa040"), outline=hexc("#7a2a0a"), outline_w=0.8 * s, rim=hexc("#fff0b0"), rim_dir=(0, -1)))
    core = f.ellipse(0, 1 * s, 5.5 * s, 5 * s)
    f.put(layer(hexc("#ffe6a0")[:3], core.astype(float)))
    blink = abs(np.sin(ph * 0.5 + 0.3)) > 0.12
    for side in (-1, 1):
        e = f.ellipse(side * 2.6 * s, 0.5 * s, 1.5 * s, (2.0 if blink else 0.35) * s)
        f.put(layer(hexc("#3a1606")[:3], e.astype(float)))
        if blink:
            sp = f.ellipse(side * 2.6 * s + 0.5 * s, -0.3 * s, 0.5 * s, 0.5 * s)
            f.put(layer(np.ones(3), sp.astype(float)))
    smile = f.line([(-1.6 * s, 3.4 * s), (0, 4.4 * s), (1.6 * s, 3.4 * s)], 0.5 * s)
    f.put(layer(hexc("#3a1606")[:3], smile.astype(float)))
    return f.img


def pip_portrait():
    return pip(1, size=64)


def brannoc(i, n=4):
    f = F(72, 96, (36, 92))
    ph = 2 * np.pi * i / n
    cloak = hexc("#4a4034")
    breathe = np.sin(ph) * 0.6
    # Staff with a lamp hook.
    staff = f.line([(16, 0), (18, -78)], 2.2)
    f.put(layer(hexc("#5a3e26")[:3], staff.astype(float)))
    hook = f.line([(18, -78), (24, -82), (26, -76)], 1.2)
    f.put(layer(hexc("#2a2420")[:3], hook.astype(float)))
    lx, ly = 26 + np.sin(ph) * 0.8, -70
    lamp = f.poly([(lx - 4, ly - 4), (lx + 4, ly - 4), (lx + 5, ly + 6), (lx - 5, ly + 6)])
    core = f.ellipse(lx, ly + 1, 2.4, 3.2)
    f.put(glow(core, hexc("#ffb050", 0.85), 6))
    f.put(shade(lamp, hexc("#5a4630"), outline=INK, outline_w=0.6))
    f.put(layer(hexc("#ffe0a0")[:3], core.astype(float)))
    # Robe.
    robe = f.poly([(-12, -58 + breathe), (10, -58 + breathe), (18, 0), (-20, 0)])
    f.put(shade(robe, cloak, outline=INK, outline_w=1.1, rim=hexc("#ffc27a"), rim_dir=(0.8, -0.2), shadow=hexc("#18140f")))
    belt = f.line([(-15, -24), (14, -24)], 2)
    f.put(layer(hexc("#2a2018")[:3], belt.astype(float)))
    # Hood and beard.
    hood = f.poly([(-14, -56 + breathe), (-10, -76 + breathe), (2, -82 + breathe), (12, -74 + breathe), (12, -54 + breathe)])
    f.put(shade(hood, cloak * np.array([1.1, 1.05, 1.0, 1]), outline=INK, outline_w=1.1, rim=hexc("#ffc27a")))
    face = f.ellipse(3, -64 + breathe, 6, 7)
    f.put(layer(hexc("#2a201a")[:3], face.astype(float)))
    beard = f.poly([(-2, -62 + breathe), (9, -62 + breathe), (6, -44 + breathe), (2, -40 + breathe)])
    f.put(shade(beard, hexc("#d8d0c4"), outline=INK, outline_w=0.7))
    for side in (-1, 1):
        e = f.ellipse(3 + side * 2.4, -66 + breathe, 0.9, 0.9)
        f.put(glow(e, hexc("#ffcf80", 0.9), 1))
    hand = f.ellipse(16, -40, 3, 3)
    f.put(shade(hand, hexc("#c9a888"), outline=INK, outline_w=0.5))
    return f.img


def brannoc_portrait():
    return brannoc(0)


def wren_portrait():
    use_palette(WREN)
    return wren_frame({"phase": 0.5, "bob": 0, "flare": 1.0, "antenna": 0.05, "scarf": (1.6, 1.0, 0.9)})


def hollow_portrait():
    use_palette(HOLLOW)
    img = wren_frame({"phase": 0.5, "bob": 0, "flare": 1.0, "antenna": -0.15, "scarf": (2.2, 0.6, 0.9)}, warm=False)
    use_palette(WREN)
    return img


def anims_of(fn, n_idle=6, n_attack=3, idle_fps=8, attack_fps=10):
    idle = [fn(i, False, n_idle) for i in range(n_idle)]
    attack = [fn(i, True, n_attack) for i in range(n_attack)]
    hurt = [flash(fn(0, False, n_idle).copy(), 0.6)]
    return {"idle": (idle, idle_fps, True), "attack": (attack, attack_fps, True), "hurt": (hurt, 10, False)}


def main(which=None):
    os.makedirs(os.path.join(OUT, "portraits"), exist_ok=True)
    todo = which or ["wren", "hollow", "dread", "murmur", "wrath", "lament", "vesper", "archivist",
                     "spawn", "pip", "brannoc", "portraits"]
    if "wren" in todo:
        use_palette(WREN)
        sheet("wren", wren_anims(True), 64, 64, (30, 60))
    if "hollow" in todo:
        use_palette(HOLLOW)
        a = wren_anims(False)
        sheet("hollow", {"idle": a["idle"], "attack": a["attack"], "run": a["run"], "dash": a["dash"], "hurt": a["hurt"], "fall": a["fall"]}, 64, 64, (30, 60))
        use_palette(WREN)
    if "dread" in todo:
        sheet("dread", anims_of(hound), 208, 128, (104, 122), cols=6)
    if "murmur" in todo:
        sheet("murmur", anims_of(murmur), 160, 160, (80, 84), cols=6)
    if "wrath" in todo:
        sheet("wrath", anims_of(thorn_knight), 144, 128, (60, 124), cols=6)
    if "lament" in todo:
        sheet("lament", anims_of(lament), 176, 208, (88, 96), cols=6)
    if "vesper" in todo:
        sheet("vesper", anims_of(vesper), 160, 160, (80, 84), cols=6)
    if "archivist" in todo:
        sheet("archivist", anims_of(archivist), 160, 176, (80, 170), cols=6)
    if "spawn" in todo:
        sheet("horned_shade", {"idle": ([horned_shade(i) for i in range(4)], 10, True)}, 80, 56, (40, 52))
        sheet("gloom_eye", {"idle": ([gloom_eye(i) for i in range(4)], 5, True)}, 64, 64, (32, 34))
        sheet("grasp", {"idle": ([grasp(i) for i in range(4)], 8, False)}, 64, 72, (32, 68))
    if "pip" in todo:
        sheet("pip", {"idle": ([pip(i) for i in range(6)], 9, True)}, 48, 48, (24, 32))
    if "brannoc" in todo:
        sheet("brannoc", {"idle": ([brannoc(i) for i in range(4)], 4, True)}, 72, 96, (36, 92))
    if "portraits" in todo:
        portrait_of(wren_portrait, crop=(8, 8, 48, 48))
        portrait_of(hollow_portrait, crop=(8, 8, 48, 48))
        portrait_of(pip_portrait)
        portrait_of(brannoc_portrait, crop=(8, 4, 56, 56))
        portrait_of(dread_portrait, crop=(92, 4, 116, 116))
        portrait_of(murmur_portrait, crop=(16, 6, 128, 128))
        portrait_of(wrath_portrait, crop=(10, 0, 110, 110))
        portrait_of(lament_portrait, crop=(28, 0, 120, 120))
        portrait_of(vesper_portrait, crop=(20, 0, 120, 120))
        portrait_of(archivist_portrait, crop=(28, 0, 104, 104))


if __name__ == "__main__":
    main(sys.argv[1:] or None)
