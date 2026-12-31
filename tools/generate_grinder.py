"""Original 1x pixel sprites for the approved faded-pastel camping grinder.

Run with Python/Pillow from the project root. No external images or inputs.
Coordinates are logical pixels; all sprites retain hard edges and transparency.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "assets/sprites/coffee/grinder"
OUT.mkdir(parents=True, exist_ok=True)

# Muted palette. Taupe outline retains readable silhouette without black.
INK = "#795c51"
WOOD_DARK = "#aa786b"
WOOD = "#ca9584"
WOOD_LIGHT = "#dfad99"
WOOD_HI = "#e9bca7"
IVORY = "#fff0d8"
METAL = "#e9d5b9"
METAL_DARK = "#bda08d"
BOWL_RIM = "#907466"
BOWL = "#71564a"
BOWL_LIGHT = "#876b5d"
BEAN_EDGE = "#8b6152"
BEAN = "#b4836e"
BEAN_LIGHT = "#cf9d82"
BEAN_HI = "#f6dac0"
CREAM = "#f6e4cd"
SAGE = "#b6bda0"
SAGE_DARK = "#929e80"
HONEY = "#e0b677"
HONEY_LIGHT = "#f1d296"
HONEY_DARK = "#b89462"


def blank(size):
    return Image.new("RGBA", size, (0, 0, 0, 0))


def disk(draw, cx, cy, radius, fill):
    """Stepped pixel disk without anti-aliasing."""
    for y in range(cy - radius, cy + radius + 1):
        extent = int((radius * radius - (y - cy) ** 2) ** 0.5)
        draw.line((cx - extent, y, cx + extent, y), fill=fill)


# Wooden housing and open hopper, same pivot at (32, 32) as the gameplay.
body = blank((64, 64))
d = ImageDraw.Draw(body)
disk(d, 33, 35, 28, "#c9af9b")
disk(d, 32, 34, 28, INK)
disk(d, 32, 34, 27, WOOD_DARK)
disk(d, 32, 31, 27, INK)
disk(d, 32, 31, 26, WOOD)
disk(d, 32, 30, 24, WOOD_LIGHT)
# Broad planar wooden bands, sparse grain. The hopper layers cover the center.
d.rectangle((8, 29, 10, 37), fill=WOOD_HI)
d.rectangle((12, 13, 15, 14), fill=WOOD_HI)
d.rectangle((49, 12, 52, 13), fill=WOOD_HI)
d.rectangle((48, 48, 51, 50), fill=WOOD_DARK)
d.rectangle((12, 47, 15, 48), fill=WOOD_DARK)
# Cream metal lip and recessed bowl. All concentric with the central pivot.
disk(d, 32, 32, 23, INK)
disk(d, 32, 32, 22, METAL_DARK)
disk(d, 32, 31, 21, IVORY)
disk(d, 32, 32, 19, METAL)
disk(d, 32, 32, 18, BOWL_RIM)
disk(d, 32, 32, 17, BOWL)
# Upper inner ring shade and small stepped rim highlights.
d.line((23, 12, 36, 12), fill="#fff7e8")
d.line((14, 24, 14, 28), fill="#fff7e8")
d.line((46, 46, 47, 45), fill=IVORY)
# Very subtle exposed burr/machine floor when the last bean disappears.
disk(d, 32, 32, 7, BOWL_LIGHT)
d.rectangle((30, 26, 33, 28), fill=BOWL_RIM)
d.rectangle((35, 31, 38, 33), fill=BOWL_RIM)
d.rectangle((30, 36, 33, 38), fill=BOWL_RIM)
d.rectangle((26, 31, 29, 33), fill=BOWL_RIM)
body.save(OUT / "body.png")


# Three bean colors and four discrete orientations baked into a tiny atlas.
# Rotated variants remain true pixel art (nearest, no antialias).
atlas = blank((48, 12))
for i in range(4):
    bean = blank((12, 12))
    bd = ImageDraw.Draw(bean)
    bd.polygon([(4, 1), (7, 1), (9, 3), (10, 5), (10, 7),
                (8, 9), (5, 10), (3, 9), (2, 7), (2, 4)], fill=BEAN_EDGE)
    bd.polygon([(4, 2), (7, 2), (9, 4), (9, 7), (7, 9),
                (5, 9), (3, 7), (3, 4)], fill=BEAN)
    bd.line((4, 3, 6, 3), fill=BEAN_HI)
    bd.point((4, 4), fill=BEAN_HI)
    bd.line((8, 4, 6, 6), fill=BEAN_EDGE, width=1)
    bd.line((6, 6, 5, 8), fill=BEAN_EDGE, width=1)
    bd.line((8, 6, 7, 8), fill=BEAN_LIGHT)
    bean = bean.rotate(i * 45, resample=Image.Resampling.NEAREST, expand=False)
    atlas.alpha_composite(bean, (i * 12, 0))
atlas.save(OUT / "beans.png")


# Radial crank arm. Origin (4, 4), extends +X to knob at (29, 4).
arm = blank((32, 9))
ad = ImageDraw.Draw(arm)
ad.polygon([(1, 2), (4, 0), (27, 1), (30, 3), (30, 6),
            (27, 8), (3, 8), (0, 5)], fill=INK)
ad.polygon([(3, 2), (27, 2), (29, 3), (29, 6), (27, 7),
            (3, 7), (1, 5)], fill=METAL_DARK)
ad.rectangle((4, 2, 28, 5), fill=IVORY)
ad.rectangle((5, 3, 26, 3), fill="#fff8ea")
arm.save(OUT / "crank.png")

hub = blank((16, 16))
hd = ImageDraw.Draw(hub)
disk(hd, 8, 8, 7, INK)
disk(hd, 8, 8, 6, METAL_DARK)
disk(hd, 8, 7, 5, IVORY)
disk(hd, 8, 7, 3, "#f3dfc4")
hub.save(OUT / "hub.png")

knob = blank((14, 14))
kd = ImageDraw.Draw(knob)
disk(kd, 7, 8, 5, INK)
disk(kd, 7, 7, 6, INK)
disk(kd, 7, 7, 5, HONEY_DARK)
disk(kd, 7, 6, 5, HONEY)
disk(kd, 7, 5, 3, HONEY_LIGHT)
kd.rectangle((4, 3, 5, 4), fill="#fff0ce")
kd.point((8, 8), fill=INK)
kd.point((8, 9), fill=METAL_DARK)
knob.save(OUT / "knob.png")


# Soft folded sage gingham napkin for the upper right corner.
cloth = blank((48, 48))
cd = ImageDraw.Draw(cloth)
poly = [(17, 0), (47, 0), (47, 47), (42, 47), (0, 18), (0, 14)]
cd.polygon(poly, fill=INK)
# Interior checked pattern clipped to original cloth shape.
mask = Image.new("L", (48, 48))
md = ImageDraw.Draw(mask)
md.polygon([(19, 0), (47, 0), (47, 44), (43, 44), (2, 17), (2, 15)], fill=255)
checks = blank((48, 48))
ch = ImageDraw.Draw(checks)
for y in range(0, 48, 6):
    for x in range(0, 48, 6):
        shade = [CREAM, SAGE, SAGE_DARK][((x//6)%2)+((y//6)%2)]
        ch.rectangle((x,y,x+5,y+5), fill=shade)
# Slight diagonal fold, no texture or AA.
ch.line((6, 17, 46, 39), fill="#a9aa92", width=2)
cloth.paste(checks, (0, 0), mask)
cloth.save(OUT / "cloth.png")
