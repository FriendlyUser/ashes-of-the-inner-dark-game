import json, os
from PIL import Image
root = os.path.dirname(os.path.abspath(__file__)); art = os.path.join(root, "..", "..", "game", "art")
names = ["hollow","dread","murmur","wrath","lament","vesper","archivist","horned_shade","gloom_eye","grasp","pip","brannoc"]
tiles = []
for n in names:
    t = json.load(open(os.path.join(art, n + ".json"))); im = Image.open(os.path.join(art, n + ".png"))
    for an in ("idle", "attack"):
        if an in t["anims"]:
            x, y, w, h = t["anims"][an]["frames"][0]; tiles.append(im.crop((x, y, x + w, y + h)))
ports = [Image.open(os.path.join(art, "portraits", f)) for f in sorted(os.listdir(os.path.join(art, "portraits"))) if f.endswith(".png")]
W = 1400; x = y = 0; rowh = 0; sheet = Image.new("RGBA", (W, 1100), (38, 46, 60, 255))
for t in tiles + [p.resize((160, 160)) for p in ports]:
    if x + t.width > W: x = 0; y += rowh + 6; rowh = 0
    sheet.alpha_composite(t, (x, y)); x += t.width + 6; rowh = max(rowh, t.height)
sheet = sheet.crop((0, 0, W, y + rowh)); sheet.save(os.path.join(root, "preview", "contact.png")); print(sheet.size)
