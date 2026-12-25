"""Draws a room's freeform shapes (collision) from its .tscn: python tools/debug/plot_room.py murk_trial"""
import re, sys, os
from PIL import Image, ImageDraw
root = os.path.dirname(os.path.abspath(__file__))
name = sys.argv[1]
src = open(os.path.join(root, "..", "..", "game", "rooms", name + ".tscn"), encoding="utf-8").read()
nodes = re.split(r"\n(?=\[node )", src)
W = 2304 if ("path" in name or "trial" in name) else (1728 if "lair" in name else 1152)
H = 864 if "lair" in name else 648
im = Image.new("RGB", (W, H), (20, 24, 34)); d = ImageDraw.Draw(im)
for n in nodes:
    m = re.match(r'\[node name="([^"]+)" type="(\w+)" parent="([^"]+)"', n)
    if not m: continue
    nm, typ, parent = m.groups()
    pts = re.search(r"points = PackedVector2Array\(([^)]*)\)", n)
    pos = re.search(r"position = Vector2\(([-\d.e]+), ([-\d.e]+)\)", n)
    px, py = (float(pos.group(1)), float(pos.group(2))) if pos else (0, 0)
    if pts and parent in ("Freeform",):
        v = [float(x) for x in pts.group(1).split(",") if x.strip()]
        poly = [(v[i] + px, v[i + 1] + py) for i in range(0, len(v), 2)]
        ledge = "Ledge" in nm or "collision_override" in n and "PLATFORM" in n
        d.polygon(poly, fill=(120, 110, 90) if not ledge else (90, 150, 90), outline=(200, 200, 200))
    elif pos and parent in (".",) and typ not in ("Node2D",):
        d.ellipse((px - 6, py - 6, px + 6, py + 6), outline=(255, 120, 60), width=2)
        d.text((px + 8, py - 8), nm, fill=(255, 180, 120))
for x in range(0, W, 100):
    d.line((x, 0, x, 6), fill=(255, 255, 255)); d.text((x + 2, 8), str(x), fill=(160, 160, 160))
for y in range(0, H, 100):
    d.line((0, y, 6, y), fill=(255, 255, 255)); d.text((8, y + 2), str(y), fill=(160, 160, 160))
out = os.path.join(root, "..", "art", "preview", name + ".png"); im.save(out); print(out)
