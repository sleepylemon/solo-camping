"""Generate original hand-pixeled forest & shelter sprites at game resolution.
Run with Python 3 + Pillow. This is an authoring tool; Godot uses the committed PNGs.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import random

ROOT = Path(__file__).resolve().parents[1]
FOREST = ROOT / "assets/sprites/forest"
CAMPING = ROOT / "assets/sprites/camping"
FOREST.mkdir(parents=True, exist_ok=True)
CAMPING.mkdir(parents=True, exist_ok=True)

def pine(variant, night):
    # Fixed canvas and bottom-center anchor (20, 58) for all tree sizes.
    im = Image.new("RGBA", (40, 64))
    d = ImageDraw.Draw(im)
    x, y = 20, 58
    cols = (
        ["#172f30", "#233e39", "#345249", "#4b6551", "#64816a", "#849080", "#55473b", "#77634b"]
        if night else
        ["#2a4137", "#395a43", "#527852", "#73925d", "#95aa73", "#b2ba85", "#66503d", "#907052"]
    )
    outline, dark, mid, lit, hi, tip, bark, barklight = cols
    d.polygon([(5,y),(19,y-5),(36,y),(22,y+5)],fill=(15,27,24,90))
    d.rectangle((x-3,y-15,x+2,y),fill=outline)
    d.rectangle((x-2,y-14,x,y-1),fill=barklight)
    d.rectangle((x+1,y-14,x+2,y-1),fill=bark)
    rng = random.Random(116+variant)
    # Each crown is drawn back-to-front as a stepped pixel silhouette.
    for i,(w,h) in enumerate([(16,23),(13,23),(10,21),(6,17)]):
        base=y-7-i*(8+variant)
        top=base-h
        w += variant-1
        pts=[(x,top),(x+2,top+4),(x+3,top+4),(x+4,top+9),
             (x+6,top+10),(x+8,top+14),(x+w-3,base-4),
             (x+w,base-2),(x+w,base),(x+w-5,base),
             (x+w-4,base+2),(x+4,base+1),(x,base+4),
             (x-5,base+1),(x-w+3,base+3),(x-w+3,base),
             (x-w,base),(x-w,base-2),(x-w+4,base-5),
             (x-7,top+12),(x-4,top+9),(x-3,top+5),(x-2,top+5)]
        # Small crown has smaller width; constrain points to silhouette width.
        pts=[(max(x-w,min(x+w,a)),b) for a,b in pts]
        d.polygon(pts,fill=outline)
        d.polygon([(x,top+2),(x+max(2,w-4),base-3),(x+w-2,base-1),
                   (x+2,base+2),(x,base+2)],fill=dark)
        d.polygon([(x,top+2),(x-2,top+7),(x-5,top+12),
                   (x-w+3,base-2),(x-4,base+1),(x,base+2)],fill=mid)
        d.line([(x,top+3),(x-2,top+8),(x-4,top+12),(x-w+5,base-3)],fill=lit,width=1)
        # Irregular needle clusters, never outside the colored silhouette.
        for _ in range(17):
            px=rng.randint(x-w+2,x+w-2)
            py=rng.randint(max(0,top+5),base)
            old=im.getpixel((px,py))
            if old in [Image.new("RGB",(1,1),z).getpixel((0,0))+(255,) for z in (mid,lit,dark)]:
                d.point((px,py),fill=hi if px<x and rng.random()<.35 else (lit if px<x else mid))
        d.line([(x-w+4,base-1),(x-w+7,base-1)],fill=lit)
        if i==3:
            d.point((x,top+1),fill=tip)
    return im

def tent(night):
    # 44 x 44, contact anchor (22,35). A-frame facing down-right.
    im=Image.new("RGBA",(44,44))
    d=ImageDraw.Draw(im)
    c=(
        ["#392c2c","#6d493b","#a45d40","#d28e54","#edb978","#ffe0a0","#3b3431","#795d4c","#deccb0"]
        if night else
        ["#584037","#815039","#c47b4a","#eaa961","#f8c584","#ffe3ac","#59453b","#97765b","#efe0bf"]
    )
    edge,dark,side,front,light,highlight,door,inner,cord=c
    d.polygon([(1,32),(15,24),(42,34),(27,43)],fill=(19,32,29,100))
    # Rectangular base in isometric projection; ridge runs northwest/southeast.
    d.polygon([(3,30),(12,8),(13,6),(26,12),(41,34),(26,42)],fill=edge)
    d.polygon([(4,29),(13,8),(26,14),(16,36)],fill=light)
    d.polygon([(13,8),(26,14),(39,33),(29,39),(27,40),(16,35)],fill=side)
    d.polygon([(16,35),(26,14),(39,33),(28,40)],fill=front)
    # Dark seam at the ridge and the triangle entrance.
    d.line([(13,8),(26,14),(39,33)],fill=dark,width=1)
    d.line([(4,29),(16,35),(28,40),(39,33)],fill=edge,width=1)
    d.polygon([(20,35),(26,22),(33,36),(28,39)],fill=door)
    d.polygon([(24,36),(27,27),(30,36),(28,38)],fill=inner)
    # Light catches fold, seam and zipper. Keep crisp one-pixel details.
    d.line([(12,10),(7,22),(5,28)],fill=highlight)
    d.line([(16,11),(13,20),(11,27)],fill=front)
    d.line([(25,16),(19,30)],fill=highlight)
    d.line([(26,23),(21,35)],fill=dark)
    d.point((26,31),fill=highlight)
    d.line([(7,30),(2,34)],fill=cord)
    d.line([(38,33),(42,36)],fill=cord)
    d.point((1,35),fill=highlight)
    d.point((42,37),fill=highlight)
    d.rectangle((9,29,11,30),fill=dark)
    return im

if __name__ == "__main__":
    for night in (False,True):
        period="night" if night else "day"
        for i in range(3):
            pine(i,night).save(FOREST/f"pine_{i+1}_{period}.png")
        tent(night).save(CAMPING/f"tent_{period}.png")
    # A preview created exclusively from our own sprites, at integer scale.
    sheet=Image.new("RGBA",(400,150),"#243a37")
    draw=ImageDraw.Draw(sheet)
    draw.rectangle((0,75,399,149),fill="#182e29")
    for row,night in enumerate((False,True)):
        draw.text((10,row*75+5),"NIGHT" if night else "DAY",fill="#f3dfb9")
        for i in range(3):
            sheet.alpha_composite(pine(i,night),(55+i*55,row*75+6))
        sheet.alpha_composite(tent(night),(250,row*75+24))
        draw.text((307,row*75+30),"Pine & Shelter",fill="#f3dfb9")
    sheet.resize((1200,450),Image.Resampling.NEAREST).convert("RGB").save(ROOT/"docs/forest-pack-preview.png")
