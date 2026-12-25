"""Preview a sheet on a dark backdrop: python tools/art/preview.py name [scale]"""
import sys, os
from PIL import Image
root = os.path.dirname(os.path.abspath(__file__))
name = sys.argv[1]; s = int(sys.argv[2]) if len(sys.argv) > 2 else 1
src = os.path.join(root, "..", "..", "game", "art", name + ".png")
im = Image.open(src).convert("RGBA")
bg = Image.new("RGBA", im.size, (38, 46, 60, 255)); bg.alpha_composite(im)
bg = bg.resize((im.width * s, im.height * s), Image.NEAREST)
out = os.path.join(root, "preview", name.replace("/", "_") + ".png"); bg.save(out); print(out, im.size)
