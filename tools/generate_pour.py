"""Author original 1x chunky pixel sprites for the pour-over mini game.

No outside image inputs: the approved faded-pastel palette is recreated as
small hand-authored sprites with hard edges. Run with Python/Pillow.
"""
from pathlib import Path
from PIL import Image, ImageDraw
from math import cos, sin, tau

OUT = Path(__file__).resolve().parents[1] / "assets/sprites/coffee/pour"
OUT.mkdir(parents=True, exist_ok=True)
INK = "#8a7265"
SHADOW = "#d3bca5"
CREAM = "#fff0d8"
CREAM_HI = "#fff8e9"
CERAMIC = "#ead6bb"
RIDGE = "#d2b89e"
FILTER = "#f6e8cf"
FILTER_DARK = "#e0cfb4"
COCOA = "#9a7059"
SAGE = "#b1b99b"
SAGE_HI = "#dce0c4"
SAGE_MID = "#c4cbb0"
SAGE_DARK = "#839078"
SAGE_INK = "#737d68"
HONEY = "#dfba87"


def blank(size):
    return Image.new("RGBA", size, (0, 0, 0, 0))


def disk(draw, cx, cy, radius, fill):
    """Pixel circle, with no antialiasing."""
    for y in range(cy-radius, cy+radius+1):
        dx = int((radius*radius-(y-cy)**2)**0.5)
        draw.line((cx-dx, y, cx+dx, y), fill=fill)


# Cream V-shaped dripper rim and actual visible filter. Small tab at bottom
# left gives recognizable silhouette without interfering with pouring area.
dripper = blank((64, 64))
d = ImageDraw.Draw(dripper)
disk(d, 33, 34, 27, SHADOW)
disk(d, 32, 32, 27, INK)
disk(d, 32, 32, 26, RIDGE)
disk(d, 32, 31, 25, CERAMIC)
disk(d, 32, 31, 24, CREAM)
# Broad flat porcelain rim, bright upper-left highlights.
d.line((17, 12, 25, 8), fill=CREAM_HI, width=2)
d.line((9, 22, 9, 28), fill=CREAM_HI, width=2)
d.line((39, 54, 45, 51), fill="#d7bda2", width=1)
# Radial ridged filter folds surrounding coffee bed. Interior is empty filter
# paper until the CoffeeSystem's grounds flag becomes true.
disk(d, 32, 32, 22, FILTER_DARK)
disk(d, 32, 32, 21, FILTER)
for i in range(16):
    a = i * tau / 16
    # The tapered folds lean a little clockwise to suggest the cone ridges.
    outer = (round(32+21*cos(a)), round(32+21*sin(a)))
    mid = (round(32+19*cos(a+0.04)), round(32+19*sin(a+0.04)))
    inner = (round(32+17*cos(a+0.10)), round(32+17*sin(a+0.10)))
    d.line([outer, mid, inner], fill=RIDGE, width=1)
    a += 0.055
    d.line([(round(32+20*cos(a)), round(32+20*sin(a))),
            (round(32+17*cos(a+0.10)), round(32+17*sin(a+0.10)))],
           fill=CREAM_HI, width=1)
# Interior tip for the no-grounds preview.
disk(d, 32, 32, 17, FILTER)
disk(d, 32, 32, 6, FILTER_DARK)
disk(d, 32, 32, 5, FILTER)
d.rectangle((31, 31, 33, 33), fill="#cab196")
dripper.save(OUT / "dripper.png")

# Sage kettle body, no baked spout: the view draws an independently aimed
# gooseneck and a little stream. Its +X side is the broad handle / rear.
kettle = blank((24, 20))
k = ImageDraw.Draw(kettle)
# Chunky rear loop handle with a transparent center.
k.polygon([(17, 4), (22, 4), (23, 6), (23, 14), (21, 16),
           (17, 16), (17, 13), (20, 13), (20, 7), (17, 7)],
          fill=SAGE_INK)
k.line((20, 5, 22, 5), fill=SAGE_DARK)
k.line((22, 6, 22, 13), fill=SAGE_DARK)
# Body centered (11,10), spout joins left side.
disk(k, 11, 11, 9, SHADOW)
disk(k, 11, 10, 9, SAGE_INK)
disk(k, 11, 10, 8, SAGE_DARK)
disk(k, 11, 9, 7, SAGE)
disk(k, 11, 9, 6, SAGE_MID)
k.line((6, 4, 9, 3), fill=SAGE_HI, width=1)
# Circular lid and warm small handle.
disk(k, 11, 9, 4, SAGE_DARK)
disk(k, 11, 9, 3, SAGE_HI)
disk(k, 11, 9, 2, SAGE_DARK)
k.rectangle((10, 7, 12, 9), fill=HONEY)
k.point((10, 7), fill="#f6dbac")
# Stepped inlet for moving gooseneck.
k.rectangle((1, 8, 4, 11), fill=SAGE_INK)
k.rectangle((1, 9, 4, 10), fill=SAGE_MID)
kettle.save(OUT / "kettle.png")

# Bed grain overlay. A sparse, transparent 38px patch with little angular
# cocoa flecks; alpha lets the per-sector wetness colors show through.
grain = blank((38, 38))
gd = ImageDraw.Draw(grain)
for y in range(1, 37):
    for x in range(1, 37):
        if (x-18.5)**2 + (y-18.5)**2 > 17.5**2:
            continue
        h = (x * 37 + y * 71 + x * y * 13) % 89
        if h < 6:
            gd.point((x, y), fill=(66, 43, 35, 91))
        elif h < 10:
            gd.point((x, y), fill=(252, 210, 173, 78))
grain.save(OUT / "grounds_grain.png")
