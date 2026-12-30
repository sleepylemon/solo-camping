"""Original 8-direction, 5-frame camper pixel sprite atlas. Requires Pillow."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/sprites/camper'
OUT.mkdir(parents=True,exist_ok=True)
FRAME=(32,40)
ANCHOR=(16,35)
DIRECTIONS=['E','SE','S','SW','W','NW','N','NE']

def camper(direction,frame,night=False):
    # East-facing, southeast-facing, south-facing, north-facing and northeast-facing
    # originals, reflected for the three corresponding left directions.
    flip=direction in ('W','SW','NW')
    direction={'W':'E','SW':'SE','NW':'NE'}.get(direction,direction)
    side=direction in ('E','SE','NE')
    back=direction in ('N','NE')
    im=Image.new('RGBA',FRAME)
    d=ImageDraw.Draw(im)
    pal={
      'outline':'#302e2b','boot':'#4c3d34','bootlight':'#78604a',
      'pants':'#47565a','pantslight':'#667575','coat':'#637b57',
      'coatl':'#83966a','coatd':'#445a46','skin':'#d8a17c',
      'skinl':'#f0c5a0','skind':'#a96f57','hair':'#777570','hairl':'#b3aaa0',
      'hat':'#b76e47','hatl':'#da9960','hatd':'#8c4d37','scarf':'#e1be80',
      'pack':'#997052','packl':'#c19768','packd':'#624934','eye':'#343632',
    }
    if night:
        # Cool shadows while keeping the face, cap and scarf legible.
        for key,col in list(pal.items()):
            if key in ['eye','outline']: continue
            r,g,b=(int(col[i:i+2],16) for i in (1,3,5))
            pal[key]='#%02x%02x%02x'%(int(r*.82),int(g*.88),min(255,int(b*.92+9)))
    def rect(x,y,w,h,col):
        if w>0 and h>0:d.rectangle((x,y,x+w-1,y+h-1),fill=pal.get(col,col))
    def poly(points,col): d.polygon(points,fill=pal.get(col,col))
    bob=1 if frame in (2,4) else 0
    stride=[0,-2,0,2,0][frame]
    # Feet and coat. Main silhouette uses 1px rounded steps, not vector antialiasing.
    rect(10,32,6,3,'outline');rect(16,32,6,3,'outline')
    if side:
        rect(11-stride//2,29-bob,5,5,'pants')
        rect(16+stride//2,29-bob,5,5,'pantslight')
        rect(10-stride//2,32,7,3,'boot');rect(16+stride//2,32,7,3,'boot')
        rect(12-stride//2,32,4,1,'bootlight');rect(18+stride//2,32,4,1,'bootlight')
    else:
        rect(10,29-bob+(1 if stride<0 else 0),5,5,'pants')
        rect(17,29-bob+(1 if stride>0 else 0),5,5,'pantslight')
        rect(9,32+(1 if stride<0 else 0),7,3,'boot')
        rect(16,32+(1 if stride>0 else 0),7,3,'boot')
        rect(10,32+(1 if stride<0 else 0),4,1,'bootlight')
        rect(17,32+(1 if stride>0 else 0),4,1,'bootlight')
    # Backpack behind front quarter/side, bulky pack with straps and rolled mat.
    if side:
        rect(6,19-bob,8,11,'outline');rect(7,20-bob,6,9,'pack')
        rect(7,20-bob,6,3,'packl');rect(8,24-bob,4,2,'packd')
        rect(7,17-bob,7,3,'packd');rect(8,17-bob,5,1,'packl')
    poly([(10,17-bob),(21,17-bob),(24,20-bob),(24,29-bob),(21,31-bob),(10,31-bob),(8,28-bob),(8,20-bob)],'outline')
    rect(10,19-bob,12,11,'coat');rect(10,19-bob,3,10,'coatl');rect(21,21-bob,2,8,'coatd')
    if not back:
        rect(15,20-bob,1,10,'coatd');rect(16,23-bob,1,1,'scarf')
        rect(11,26-bob,3,2,'coatd');rect(19,26-bob,3,2,'coatd')
        rect(11,18-bob,10,3,'scarf');rect(14,21-bob,3,3,'scarf')
        if direction=='S':
            rect(10,20-bob,2,7,'packd');rect(21,20-bob,2,7,'packd')
    else:
        # Rear backpack dominates silhouette. The rolled blanket makes north readable.
        rect(10,19-bob,13 if direction=='N' else 10,11,'outline')
        rect(11,20-bob,11 if direction=='N' else 8,9,'pack')
        rect(11,20-bob,11 if direction=='N' else 8,3,'packl')
        rect(13,23-bob,6,4,'packd');rect(14,24-bob,4,2,'packl')
        rect(11,17-bob,12,3,'packd');rect(12,17-bob,10,1,'packl')
    # Visible hands subtly swing in walking frames.
    if side:
        ax=22+stride//2;ay=24-bob-int(abs(stride)/2)
        rect(ax,ay,3,4,'coatd');rect(ax,ay+3,3,2,'skin')
    else:
        rect(7,24-bob+stride//2,3,5,'coatd');rect(7,28-bob+stride//2,3,2,'skin')
        rect(22,24-bob-stride//2,3,5,'coatd');rect(22,28-bob-stride//2,3,2,'skin')
    # Oversized head, rounded cheeks, gray sideburns and a tiny mustache.
    headx=16+(2 if side else 0)
    x=headx;y=11-bob
    poly([(x-6,y-4),(x+5,y-4),(x+7,y-1),(x+7,y+5),(x+5,y+8),(x-5,y+8),(x-7,y+5),(x-7,y-1)],'outline')
    if back:
        rect(x-6,y-2,12,9,'hair');rect(x-5,y+4,10,3,'hairl')
        rect(x-4,y+7,8,1,'skind')
        if side:rect(x+5,y+1,2,4,'skin')
    else:
        rect(x-6,y-2,12,8,'skin')
        rect(x-5,y-2,9,8,'skinl')
        rect(x-4,y+6,8,1,'skin')
        rect(x-7,y+1,2,4,'skind');rect(x+6,y+1,2,3,'skin')
        rect(x-6,y-1,2,4,'hair');rect(x-6,y-1,1,3,'hairl')
        if direction=='S':
            rect(x+4,y-1,2,4,'hair');rect(x+5,y-1,1,3,'hairl')
            rect(x-3,y+1,1,2,'eye');rect(x+3,y+1,1,2,'eye')
            rect(x-1,y+3,2,1,'skind')
            rect(x-3,y+4,6,1,'hair');rect(x-2,y+5,4,1,'hairl')
            rect(x-1,y+6,2,1,'skind')
            rect(x-5,y+3,2,1,'skin')
            rect(x+4,y+3,2,1,'skin')
        else:
            rect(x+3,y+1,1,2,'eye')
            if direction=='SE':rect(x-1,y+1,1,2,'eye')
            rect(x+5,y+3,2,1,'skind')
            rect(x+1,y+4,5,1,'hair');rect(x+2,y+5,3,1,'hairl')
            rect(x+3,y+6,2,1,'skind')
    # Rib-knit ochre beanie: trademark silhouette with folded brim.
    poly([(x-7,y-1),(x-7,y-7),(x-5,y-9),(x-3,y-10),(x+3,y-10),(x+6,y-8),(x+7,y-6),(x+7,y-1)],'outline')
    rect(x-6,y-6,12,5,'hat');rect(x-5,y-8,10,2,'hat');rect(x-3,y-9,6,1,'hatl')
    rect(x-5,y-6,1,4,'hatl');rect(x-2,y-7,1,5,'hatl');rect(x+1,y-7,1,5,'hatd');rect(x+4,y-6,1,4,'hatd')
    rect(x-7,y-2,14,3,'hatd');rect(x-6,y-2,12,2,'hatl')
    for q in range(-5,6,2):rect(x+q,y-1,1,1,'hat')
    # Small one-pixel warm nose and rosy cheek, distinct from the original camper.
    if flip:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    return im

def render():
    for night in (False,True):
        period='night' if night else 'day'
        sheet=Image.new('RGBA',(32*5,40*8))
        for row,direction in enumerate(DIRECTIONS):
            for frame in range(5):sheet.alpha_composite(camper(direction,frame,night),(frame*32,row*40))
        sheet.save(OUT/f'uncle_{period}.png')
    # Render a clean preview of actual sprite frames at integer scale.
    canvas=Image.new('RGB',(960,410),'#213a36');d=ImageDraw.Draw(canvas)
    title=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',25)
    sub=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',16)
    d.text((22,10),'UNCLE CAMPER',font=title,fill='#eadbc2')
    d.text((22,43),'32 × 40 px • 8 directions • idle + 4 walk frames',font=sub,fill='#bdd0bd')
    for j,night in enumerate((False,True)):
        y=72+j*165
        if night:d.rectangle((0,y,959,y+165),fill='#182e32')
        d.text((22,y+10),'NIGHT' if night else 'DAY',font=sub,fill='#eadbc2')
        for i,direction in enumerate(['S','SE','E','NE','N','NW','W','SW']):
            sp=camper(direction,0,night).resize((96,120),Image.Resampling.NEAREST)
            x=65+i*110
            canvas.paste(sp,(x,y+20),sp)
            d.text((x+38,y+143),direction,font=sub,fill='#c4d2c3')
    canvas.save(ROOT/'docs/uncle-camper-preview.png')
if __name__=='__main__':render()
