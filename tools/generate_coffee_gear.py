"""Original low-detail 1x isometric coffee table and hand-carried bag.

Run with Pillow from the project root. Table atlas: four 64x56 frames,
E base + kit, Y base + kit; pivot (32,40) is the FIRST cell center.
All art is transparent and uses hard pixel edges; no terrain baked in.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "assets/sprites/equipment"
OUT.mkdir(parents=True, exist_ok=True)
FRAME = (64, 56)
ANCHOR = (32, 40)

DAY = {
    "outline": "#59483b", "shadow": "#27382b45", "leg_dark": "#8e694c",
    "leg": "#b88a60", "leg_lit": "#d2a374", "wood_side": "#9f7654",
    "wood_end": "#aa805b", "wood_top": "#cfaa7d", "wood_lit": "#e0bd92",
    "wood_mark": "#b68c62", "brown_dark": "#6f4c39", "brown": "#a97a58",
    "brown_lit": "#c29168", "coffee_dark": "#755343", "cream": "#e9d6b4",
    "cream_lit": "#fae9cb", "cream_shadow": "#b7a38a", "sage_dark": "#526950",
    "sage": "#809377", "sage_lit": "#a5ae8d", "canvas_dark": "#79543e",
    "canvas": "#a87957", "canvas_lit": "#c99d73", "strap": "#8a6a51",
    "buckle": "#d8ba82"
}
NIGHT = {
    "outline": "#43403c", "shadow": "#172e3045", "leg_dark": "#6d594c",
    "leg": "#8b715b", "leg_lit": "#ad9072", "wood_side": "#7d6756",
    "wood_end": "#89715b", "wood_top": "#a58f72", "wood_lit": "#baaa8c",
    "wood_mark": "#8e775f", "brown_dark": "#584a40", "brown": "#806655",
    "brown_lit": "#a3896f", "coffee_dark": "#58483e", "cream": "#b8ad95",
    "cream_lit": "#cec5ac", "cream_shadow": "#908a7c", "sage_dark": "#3f5a55",
    "sage": "#637e70", "sage_lit": "#88988b", "canvas_dark": "#645044",
    "canvas": "#8d7058", "canvas_lit": "#ab9073", "strap": "#75675a",
    "buckle": "#b9ab82"
}


def project(u, v, z, rotated):
    # 2-by-1 local footprint: 32x16 terrain grid, centers one tile apart.
    x, y = (v, u) if rotated else (u, v)
    return (round(ANCHOR[0]+16*(x-y)), round(ANCHOR[1]+8*(x+y)-z))


def table(p, rotated, kit=False):
    img = Image.new("RGBA", FRAME)
    d = ImageDraw.Draw(img)
    def P(u,v,z=0): return project(u,v,z,rotated)
    def face(points,col): d.polygon([P(*a) for a in points], fill=p[col])
    def line(points,col,w=1): d.line([P(*a) for a in points], fill=p[col],width=w)
    def rect(x,y,w,h,col):
        d.rectangle((x,y,x+w-1,y+h-1),fill=p[col])

    if not kit:
        u0,u1,v0,v1=-0.40,1.40,-0.38,0.38
        # Restrained translucent shadow fits the actual two cells. No grass.
        face([(u0,v0,0),(u1,v0,0),(u1,v1,0),(u0,v1,0)],"shadow")
        # Four legs; paint nearest last. Little folding cross braces.
        feet=[(-.29,-.27),(-.29,.27),(1.29,-.27),(1.29,.27)]
        for u,v in sorted(feet,key=lambda q:q[0]+q[1]):
            x,y=P(u,v,1)
            rect(x-1,y-14,4,16,"outline")
            rect(x,y-13,2,13,"leg")
            rect(x,y-13,1,10,"leg_lit")
            rect(x,y-1,2,2,"leg_dark")
        line([(-.29,.27,5),(1.29,.27,7)],"leg_dark",2)
        line([(-.29,.27,7),(1.29,.27,9)],"leg",1)
        # End support, nearer fold brace.
        line([(1.29,-.27,5),(1.29,.27,8)],"leg_dark",2)
        line([(1.29,-.27,6),(1.29,.27,8)],"leg_lit",1)
        # Actual horizontal board, front-facing vertical thickness.
        face([(u0,v1,12),(u1,v1,12),(u1,v1,15),(u0,v1,15)],
             "wood_end" if rotated else "wood_side")
        face([(u1,v0,12),(u1,v1,12),(u1,v1,15),(u1,v0,15)],
             "wood_side" if rotated else "wood_end")
        face([(u0,v0,15),(u1,v0,15),(u1,v1,15),(u0,v1,15)],"wood_top")
        line([(u0,v1,12),(u1,v1,12),(u1,v0,12)],"outline")
        line([(u0,v1,15),(u1,v1,15),(u1,v0,15)],"wood_lit")
        line([(u0,v0,15),(u1,v0,15)],"wood_mark")
        # A single quiet slat line, parallel with the long axis.
        line([(u0+.04,.02,15),(u1-.04,.02,15)],"wood_mark")
        return img

    # Tools are a separate layer. Order along the long axis mirrors naturally.
    # Individual chunky silhouettes deliberately remain tiny at gameplay scale.
    # Beans jar.
    x,y=P(-.25,-.04,15)
    rect(x-2,y-7,5,8,"outline")
    rect(x-1,y-6,3,6,"cream")
    rect(x-2,y-8,5,2,"cream_lit")
    rect(x,y-4,2,2,"coffee_dark")
    # Manual grinder; wood body, darker collar, sage open top, tiny crank.
    x,y=P(.20,-.04,15)
    rect(x-3,y-6,7,7,"outline")
    rect(x-2,y-5,5,5,"brown")
    rect(x-2,y-5,1,4,"brown_lit")
    rect(x-3,y-7,7,2,"brown_dark")
    rect(x-2,y-9,5,2,"sage")
    rect(x,y-11,1,3,"cream_shadow")
    rect(x,y-11,3,1,"cream_shadow")
    rect(x+2,y-12,2,2,"brown_lit")
    # Cup and ivory dripper funnel.
    x,y=P(.70,-.04,15)
    rect(x-3,y-3,6,4,"outline")
    rect(x-2,y-3,4,3,"cream")
    rect(x+3,y-2,2,2,"cream_shadow")
    rect(x+4,y-2,1,1,"cream_lit")
    d.polygon([(x-4,y-8),(x+3,y-8),(x+1,y-4),(x-2,y-4)],
              fill=p["cream"])
    rect(x-4,y-8,8,1,"cream_lit")
    rect(x-2,y-5,4,1,"cream_shadow")
    # Small green stove body and gooseneck kettle. Outward-facing spout
    # follows the long axis, away from adjacent cup.
    x,y=P(1.14,-.03,15)
    rect(x-3,y-3,7,4,"outline")
    rect(x-2,y-3,5,3,"sage")
    rect(x-2,y-3,5,1,"sage_lit")
    rect(x-3,y-8,7,5,"cream_shadow")
    rect(x-2,y-8,5,4,"cream")
    rect(x-2,y-9,5,2,"cream_lit")
    rect(x,y-10,2,1,"brown_lit")
    s=-1 if rotated else 1
    d.line([(x+s*2,y-4),(x+s*4,y-4),(x+s*5,y-7),(x+s*6,y-8)],
           fill=p["cream_lit"],width=1)
    d.line([(x-s*2,y-8),(x-s*4,y-8),(x-s*4,y-5)],
           fill=p["brown_dark"],width=1)
    return img


def bag(p):
    # Canvas satchel B: little grip handle above a warm muted brown flap,
    # a small brass buckle, dark seam and softly stepped body silhouette.
    img=Image.new("RGBA",(14,14))
    d=ImageDraw.Draw(img)
    d.line([(4,4),(4,2),(5,1),(8,1),(9,2),(9,4)],
           fill=p["outline"],width=2)
    d.line([(5,2),(8,2)],fill=p["canvas_lit"],width=1)
    d.polygon([(2,4),(11,4),(12,5),(12,12),(11,13),(2,13),(1,12),(1,5)],
              fill=p["outline"])
    d.rectangle((2,5,11,12),fill=p["canvas_dark"])
    d.rectangle((2,5,10,11),fill=p["canvas"])
    d.rectangle((2,5,11,8),fill=p["canvas_lit"])
    d.line([(2,5),(11,5)],fill=p["wood_lit"],width=1)
    d.line([(2,8),(11,8)],fill=p["canvas_dark"])
    d.rectangle((5,8,8,11),fill=p["strap"])
    d.rectangle((6,9,7,10),fill=p["buckle"])
    d.point((2,11),fill=p["canvas_lit"])
    return img


for period,palette in (("day",DAY),("night",NIGHT)):
    atlas = Image.new("RGBA",(FRAME[0]*4,FRAME[1]))
    for index,(rotated,kit) in enumerate(((False,False),(False,True),(True,False),(True,True))):
        atlas.alpha_composite(table(palette,rotated,kit),(index*FRAME[0],0))
    atlas.save(OUT/f"coffee_table_{period}.png")
    bag(palette).save(OUT/f"coffee_bag_{period}.png")
