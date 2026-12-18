import sys
from PIL import Image, ImageDraw, ImageFilter

S = 1024
out = sys.argv[1]

img = Image.new("RGB", (S, S))
px = img.load()
for y in range(S):
  for x in range(S):
    t = (x + y) / (2 * S)
    r = int(14 + 18 * t)
    g = int(16 + 10 * t)
    b = int(28 + 40 * t)
    px[x, y] = (r, g, b)

glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow)
gd.ellipse((262, 262, 762, 762), fill=(124, 147, 249, 90))
glow = glow.filter(ImageFilter.GaussianBlur(90))
img.paste(glow, (0, 0), glow)

layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(layer)
cx, cy = S / 2, S / 2

# tilted orbit ring
ring = Image.new("RGBA", (S, S), (0, 0, 0, 0))
rd = ImageDraw.Draw(ring)
rd.ellipse((132, 382, 892, 642), outline=(120, 220, 255, 255), width=34)
ring = ring.rotate(-28, resample=Image.BICUBIC, center=(cx, cy))
layer.alpha_composite(ring)

# floating core
d.ellipse((cx - 150, cy - 190, cx + 150, cy + 110), fill=(150, 130, 255, 255))
d.ellipse((cx - 95, cy - 150, cx + 20, cy - 45), fill=(220, 215, 255, 170))

# satellite on the orbit
sx, sy = cx + 300, cy - 120
d.ellipse((sx - 46, sy - 46, sx + 46, sy + 46), fill=(120, 220, 255, 255))

# shadow below the core
sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
sd = ImageDraw.Draw(sh)
sd.ellipse((cx - 120, cy + 250, cx + 120, cy + 290), fill=(0, 0, 0, 120))
sh = sh.filter(ImageFilter.GaussianBlur(14))

img = img.convert("RGBA")
img.alpha_composite(sh)
img.alpha_composite(layer)
img.convert("RGB").save(out)
