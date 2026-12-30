from PIL import Image, ImageDraw, ImageColor
from pathlib import Path
import random, math

ROOT=Path(__file__).resolve().parent
SPRITES=ROOT.parent/'assets/sprites'
N=13
# Original palette, tuned against Pine & Shelter.
PAL={
    'day': {'grass':['#768e62','#7d9467','#82976b','#748b60'], 'grassdark':'#607e53','grasslight':'#96a773','dirt':['#ab9474','#b19a78','#b69f7e','#ad9576'],'dirtlight':'#c8b291','dirtdark':'#918064','water':['#608d92','#659398','#69959a','#628f94'],'waterlight':'#95b6b3','waterdark':'#527e85','shore':'#b7af83','shore2':'#8d9d7c','shallow':'#82a8a3','background':'#233d3b','side':'#415b48','side2':'#314c41','rock':'#a39e89','rockdark':'#727b6b','flower':'#e8d1a0'},
    'night':{'grass':['#3d574d','#425c50','#455f52','#3b544a'],'grassdark':'#30473f','grasslight':'#58705b','dirt':['#6c6958','#726d5a','#77715e','#6f6a58'],'dirtlight':'#91836c','dirtdark':'#575649','water':['#344e60','#385669','#3b596b','#365263'],'waterlight':'#638795','waterdark':'#2b4353','shore':'#747d69','shore2':'#516c62','shallow':'#527b83','background':'#172a32','side':'#30463e','side2':'#243a34','rock':'#7b8576','rockdark':'#4e6158','flower':'#ccad79'}
}
def iso(x,y): return (16*(x-y),8*(x+y))
def tile(kind,variant,period,edges=(),seed=0):
    p=PAL[period]; im=Image.new('RGBA',(32,16)); pix=im.load(); r=random.Random(seed)
    for y in range(16):
        for x in range(32):
            dx=(x+.5-16)/16; dy=(y+.5-8)/8
            u=(dx+dy)/2; v=(dy-dx)/2
            if abs(u)>.5 or abs(v)>.5: continue
            dist=min([{'E':.5-u,'W':.5+u,'S':.5-v,'N':.5+v}[e] for e in edges],default=1)
            color=p[kind][variant]
            if kind=='grass' and dist<.16:
                color=p['shore'] if dist<.07 else p['shore2']
            elif kind=='water' and dist<.18: color=p['shallow'] if dist<.09 else p['waterlight'] if r.random()<.15 else p['water'][variant]
            elif kind=='grass':
                if r.random()<.055: color=p['grassdark']
                elif r.random()<.055: color=p['grasslight']
            elif kind=='dirt':
                if r.random()<.065: color=p['dirtdark']
                elif r.random()<.055: color=p['dirtlight']
            pix[x,y]=ImageColor.getrgb(color)+(255,)
    d=ImageDraw.Draw(im)
    if kind=='grass' and not edges:
        for i in range(3):
            x=r.randint(7,24);y=r.randint(5,10)
            if pix[x,y][3] and pix[x-1,y-1][3] and pix[x+1,y-1][3]:
                d.point((x,y),fill=p['grassdark'])
                d.point((x-1,y-1),fill=p['grasslight'])
                d.point((x+1,y-1),fill=p['grassdark'])
        if variant==2:
            d.point((14,5),fill=p['flower'])
    if kind=='water' and variant in (1,3):
        d.line((8,8,13,8),fill=p['waterlight']);d.line((17,10,20,10),fill=p['waterdark'])
        if variant==3: d.line((18,5,22,5),fill=p['waterlight'])
    return im


if __name__ == '__main__':
    out=ROOT.parent/'assets/tiles'
    out.mkdir(parents=True,exist_ok=True)
    # 16 columns. Rows 0..3 grass variants, 4..7 water variants, 8 dirt, 9..11 road lanes.
    # Column = edges bitmask (E,W,S,N); dirt uses column = variant.
    for period in ('day','night'):
        atlas=Image.new('RGBA',(512,192))
        for variant in range(4):
            for mask in range(16):
                edges=[e for i,e in enumerate(('E','W','S','N')) if mask & (1<<i)]
                for kind,row in [('grass',variant),('water',4+variant)]:
                    atlas.alpha_composite(tile(kind,variant,period,edges,300+variant*43+mask*11),(mask*32,row*16))
            atlas.alpha_composite(tile('dirt',variant,period,(),500+variant*43),(variant*32,128))
            # Road runs along grid x. Parallel ruts in the two outer lanes.
            for lane in range(3):
                road = tile('dirt',variant,period,(),500+variant*43)
                pix = road.load()
                for y in range(16):
                    for x in range(32):
                        red,green,blue,alpha = pix[x,y]
                        if not alpha: continue
                        v = ((y+.5-8)/8-(x+.5-16)/16)/2
                        rut = (lane==0 and abs(v-.06)<.095) or (lane==2 and abs(v+.06)<.095)
                        add = -20 if rut else (3 if lane==1 else -4)
                        pix[x,y] = tuple(max(0,min(255,c+add)) for c in (red,green,blue))+(alpha,)
                atlas.alpha_composite(road,(variant*32,(9+lane)*16))
        atlas.save(out/f'terrain_{period}.png')
