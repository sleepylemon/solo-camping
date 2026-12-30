"""Original isometric SUV, parked trunk states and camping equipment. Pillow only."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/sprites/equipment';OUT.mkdir(parents=True,exist_ok=True)

def suv(night,opened):
    im=Image.new('RGBA',(96,64));d=ImageDraw.Draw(im)
    c={'shadow':'#19272788','outline':'#303731','dark':'#53665a','body':'#81947a','light':'#a6ad8b','roof':'#d1c9a6','glass':'#536974','glasslit':'#91a7a6','tire':'#293335','rim':'#9d9c87','rubber':'#414847','tail':'#d47a54','bumper':'#4e5852','wood':'#b28c61','bag':'#bd8958'}
    if night:
        c.update({'outline':'#273632','dark':'#3b514b','body':'#596c5f','light':'#788a75','roof':'#969d85','glass':'#3b5660','glasslit':'#6c8589','rim':'#7d8b80','tail':'#ca7857','bag':'#b27e51'})
    def p(x,y,z=0):return (round(48+16*(x-y)),round(45+8*(x+y)-z))
    def face(points,col): d.polygon([p(*q) for q in points],fill=c[col])
    def line(points,col,w=1):d.line([p(*q) for q in points],fill=c[col],width=w)
    # Long axis x; rear is x positive, facing the visible down-right end.
    face([(-1.5,-.9,0),(1.5,-.9,0),(1.5,.9,0),(-1.5,.9,0)],'shadow')
    # visible tyres and body sill
    for xx in [-.94,.93]:
        x,y=p(xx,.82,5);d.ellipse((x-6,y-8,x+6,y+7),fill=c['outline'])
        d.ellipse((x-5,y-7,x+5,y+6),fill=c['tire'])
        d.ellipse((x-3,y-4,x+3,y+3),fill=c['rim']);d.point((x,y),fill=c['rubber'])
    # body box with visible side and rear face
    face([(-1.45,.77,8),(1.45,.77,8),(1.45,.77,20),(-1.45,.77,20)],'outline')
    face([(-1.42,.78,9),(1.42,.78,9),(1.42,.78,19),(-1.42,.78,19)],'body')
    face([(1.45,-.77,8),(1.45,.77,8),(1.45,.77,20),(1.45,-.77,20)],'dark')
    face([(-1.45,-.77,20),(-1.45,.77,20),(-.56,.77,20),(-.56,-.77,20)],'light')
    # hood, cab roof and windows.
    face([(-.55,.77,20),(-.25,.70,32),(1.28,.70,32),(1.45,.77,20)],'dark')
    face([(-.45,.76,21),(-.18,.69,30),(.42,.69,30),(.42,.76,21)],'glass')
    face([(.53,.76,21),(.53,.69,30),(1.18,.69,30),(1.34,.76,21)],'glass')
    line([(-.27,.70,29),(.34,.70,29)],'glasslit');line([(.62,.70,29),(1.1,.70,29)],'glasslit')
    face([(-.25,-.70,32),(-.25,.70,32),(1.28,.70,32),(1.28,-.70,32)],'roof')
    face([(-.48,-.77,20),(-.25,-.70,32),(-.25,.70,32),(-.48,.77,20)],'glass')
    line([(-.20,-.60,33),(1.16,-.60,33)],'outline',2);line([(-.20,.60,33),(1.16,.60,33)],'outline',2)
    line([(-1.33,.79,13),(1.32,.79,13)],'light')
    line([(.44,.79,15),(.62,.79,15)],'outline',1)
    # rear trunk face and bumper.
    if not opened:
        face([(1.45,-.67,21),(1.28,-.66,31),(1.28,.66,31),(1.45,.67,21)],'glass')
        line([(1.28,-.55,30),(1.28,.55,30)],'glasslit')
        face([(1.46,-.64,11),(1.46,.64,11),(1.46,.64,20),(1.46,-.64,20)],'body')
        line([(1.47,-.19,17),(1.47,.19,17)],'outline',2)
    else:
        face([(1.46,-.67,11),(1.46,.67,11),(1.46,.67,30),(1.46,-.67,30)],'outline')
        face([(1.47,-.50,12),(1.47,.06,12),(1.47,.06,19),(1.47,-.50,19)],'bag')
        face([(1.47,.14,12),(1.47,.56,12),(1.47,.56,16),(1.47,.14,16)],'wood')
        # lifting hatch.
        face([(1.28,-.72,32),(1.28,.72,32),(2.08,.72,39),(2.08,-.72,39)],'light')
        line([(1.31,-.62,33),(2.0,-.62,39)],'outline')
        line([(1.31,.62,33),(2.0,.62,39)],'outline')
    face([(1.52,-.84,7),(1.52,.84,7),(1.52,.84,11),(1.52,-.84,11)],'bumper')
    for yy in [-.68,.68]:
        xx,yy2=p(1.47,yy,17);d.rectangle((xx-2,yy2-2,xx+2,yy2+2),fill=c['tail'])
    return im

def gear_art(night):
    # Frame catalogue: packed tent, fire kit, table, chair, table deployed, chair deployed.
    a=Image.new('RGBA',(40*6,40));d=ImageDraw.Draw(a)
    def rect(i,x,y,w,h,c):d.rectangle((i*40+x,y,i*40+x+w-1,y+h-1),fill=c)
    def poly(i,pts,c):d.polygon([(i*40+x,y) for x,y in pts],fill=c)
    dark='#3b332d';wood='#9c7651' if not night else '#795c49';lit='#c8a47b' if not night else '#a58b6c';green='#6f8c73' if not night else '#506b62';canvas='#cba56e' if not night else '#ac895e'
    # packed tent
    poly(0,[(7,23),(13,19),(31,26),(33,31),(27,35),(7,29)],dark)
    poly(0,[(8,23),(13,20),(30,27),(28,33),(8,28)],canvas)
    rect(0,13,23,2,7,dark);rect(0,24,27,2,6,dark)
    # fire kit
    poly(1,[(8,24),(20,18),(32,24),(32,31),(20,36),(8,31)],dark)
    poly(1,[(9,24),(20,19),(31,24),(20,29)],green)
    poly(1,[(9,25),(20,30),(20,35),(9,30)],wood)
    poly(1,[(20,30),(31,25),(31,30),(20,35)],lit)
    rect(1,16,21,8,2,dark)
    # folded table / chair
    for i in [2,3]:
        poly(i,[(8,22),(13,19),(32,28),(27,33),(8,26)],dark)
        poly(i,[(9,22),(13,20),(30,28),(26,31),(9,25)],wood if i==2 else green)
        rect(i,15,23,2,6,lit);rect(i,25,28,2,4,lit)
    # table: top diamond + legs
    for x,y in [(8,25),(20,30),(31,25),(20,19)]:rect(4,x,y,2,9,dark)
    poly(4,[(7,21),(20,14),(33,21),(20,29)],dark)
    poly(4,[(8,20),(20,14),(32,20),(20,27)],lit)
    d.line([(4*40+13,18),(4*40+25,24)],fill=wood,width=1)
    d.line([(4*40+18,15),(4*40+30,21)],fill=wood,width=1)
    # folding chair with canvas seat, backrest, x legs
    poly(5,[(11,23),(20,18),(30,23),(20,29)],dark)
    poly(5,[(12,23),(20,19),(29,23),(20,27)],green)
    poly(5,[(11,23),(9,9),(17,5),(20,19)],dark)
    poly(5,[(12,21),(10,10),(17,6),(19,18)],canvas)
    for x,y in [(11,25),(29,25)]:rect(5,x,y,2,10,wood)
    d.line([(5*40+12,29),(5*40+27,35)],fill=lit,width=1)
    return a

for night in (False,True):
    period='night' if night else 'day'
    s=Image.new('RGBA',(192,64))
    for i,o in enumerate((False,True)):s.alpha_composite(suv(night,o),(i*96,0))
    s.save(OUT/f'suv_{period}.png')
    gear_art(night).save(OUT/f'gear_{period}.png')
# Original pixel assets preview; integer upscale only.
preview=Image.new('RGB',(960,440),'#213a36');d=ImageDraw.Draw(preview)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',18)
for i,night in enumerate((False,True)):
    y=10+i*215
    d.text((20,y),'PARKED SUV — '+('NIGHT' if night else 'DAY'),font=font,fill='#eadbc2')
    for j,o in enumerate((False,True)):
        sp=suv(night,o).resize((288,192),Image.Resampling.NEAREST);preview.paste(sp,(10+j*265,y+20),sp)
    g=gear_art(night).resize((360,60),Image.Resampling.NEAREST);preview.paste(g,(585,y+90),g)
preview.save(ROOT/'docs/suv-equipment-preview.png')
