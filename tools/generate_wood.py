"""Original 40×32 pixel wood sprites; atlas order stump, large, medium, small, axe."""
from pathlib import Path
from PIL import Image,ImageDraw
OUT=Path(__file__).resolve().parents[1]/'assets/sprites/wood'
OUT.mkdir(parents=True,exist_ok=True)
for mode in ['day','night']:
    colors=['#4b372e','#78533c','#a6794d','#c49a64','#e5ba7a','#efd2a0','#acb1a4'] if mode=='day' else ['#302b29','#5b4739','#8e6447','#b28257','#d1a571','#e2c28f','#81928f']
    edge,dark,bark,light,cut,ring,steel=colors
    a=Image.new('RGBA',(200,32));d=ImageDraw.Draw(a)
    def draw_log(i,length,width):
        x=i*40+20;y=23
        # Axis from upper-left to lower-right; flat cut faces.
        sx=x-length//2;sy=y-length//4
        ex=x+length//2;ey=y+length//4
        d.polygon([(sx-2,sy+2),(ex+2,ey+2),(ex+3,ey+4),(sx,sy+5)],fill=(16,28,25,100))
        d.polygon([(sx,sy-width//2),(ex,ey-width//2),(ex+2,ey+width//2),(sx,sy+width//2)],fill=edge)
        d.polygon([(sx+1,sy-width//2+1),(ex,ey-width//2+1),(ex,ey),(sx,sy)],fill=bark)
        d.line((sx+2,sy-width//2+2,ex-1,ey-width//2+2),fill=light)
        d.line((sx+3,sy+1,ex-1,ey+1),fill=dark)
        d.ellipse((ex-width//3,ey-width//2,ex+width//3,ey+width//2),fill=edge)
        d.ellipse((ex-width//3+1,ey-width//2+1,ex+width//3-1,ey+width//2-1),fill=cut)
        d.point((ex,ey),fill=dark)
        if width>=8:d.ellipse((ex-1,ey-2,ex+1,ey+2),outline=light)
    # stump
    d.polygon([(10,24),(20,19),(30,24),(20,29)], fill=(15,27,24,100))
    d.polygon([(13,15),(26,15),(27,24),(21,27),(12,24)],fill=edge)
    d.rectangle((14,18,17,24),fill=bark);d.rectangle((19,18,21,25),fill=dark)
    d.ellipse((12,12,27,20),fill=edge);d.ellipse((13,13,26,19),fill=cut)
    d.ellipse((16,14,23,18),outline=light);d.point((20,16),fill=dark)
    draw_log(1,26,10);draw_log(2,17,8);draw_log(3,10,6)
    # Axe illustration, used during swing.
    d.line((4*40+12,25,4*40+25,9),fill=edge,width=4)
    d.line((4*40+12,24,4*40+24,9),fill=light,width=2)
    d.polygon([(4*40+22,5),(4*40+29,8),(4*40+30,14),(4*40+25,15),(4*40+20,11)],fill=edge)
    d.polygon([(4*40+23,6),(4*40+28,9),(4*40+29,13),(4*40+25,14),(4*40+22,10)],fill=steel)
    a.save(OUT/f'wood_{mode}.png')
