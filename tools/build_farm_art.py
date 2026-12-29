"""Original top-down pixel tiles in FieldKit's existing shared artwork directory."""
from pathlib import Path
from PIL import Image, ImageDraw
import random
out=Path(__file__).resolve().parents[1]/'scripts/fieldkit_assets/settlement'
out.mkdir(parents=True,exist_ok=True)
def base(pen=False):
    im=Image.new('RGB',(56,56),(29,42,33) if pen else (54,41,31));d=ImageDraw.Draw(im)
    r=random.Random(54 if pen else 23)
    d.rectangle((2,2,53,53),fill=(66,91,50) if pen else (108,77,48))
    for _ in range(170):
        x=r.randrange(3,53);y=r.randrange(3,53)
        d.point((x,y),fill=r.choice([(88,111,60),(45,74,43),(74,98,55)] if pen else [(90,61,39),(131,93,51),(83,57,38)]))
    if pen:
        for y in (4,50):
            d.rectangle((4,y-1,51,y+1),fill=(153,126,84))
        for x in (4,50):d.rectangle((x-1,4,x+1,51),fill=(126,100,68))
        for x,y in ((4,4),(50,4),(4,50),(50,50),(27,4),(27,50)):
            d.rectangle((x-2,y-2,x+2,y+2),fill=(184,154,105))
        d.rectangle((39,40,47,45),fill=(34,49,42));d.rectangle((40,41,46,43),fill=(88,147,158))
    else:
        for y in (10,22,34,46):
            d.rectangle((5,y-3,50,y+3),fill=(82,54,35));d.line((5,y-3,50,y-3),fill=(146,101,56),width=1)
            d.line((5,y+2,50,y+2),fill=(68,48,34),width=2)
    return im,d
def save(im,name):
    im.resize((112,112),Image.Resampling.NEAREST).save(out/f'farm_{name}.png',optimize=True)
im,d=base();save(im,'soil')
im,d=base(True);save(im,'pen')
for crop in ('corn','wheat','potato','tomato','carrot','cotton'):
 for stage in (1,2,3):
    im,d=base()
    for row in range(4):
      for col in range(4):
        x=10+12*col+row%2;y=10+12*row
        if stage==1:
            d.ellipse((x-2,y-2,x+2,y+2),fill=(49,39,25));d.ellipse((x-1,y-1,x+1,y+1),fill={'corn':(232,190,67),'wheat':(180,142,67),'potato':(154,113,70),'tomato':(188,103,69),'carrot':(218,144,69),'cotton':(225,218,184)}[crop]);d.point((x-1,y-2),fill=(110,151,68));continue
        d.ellipse((x-4,y-3,x+4,y+3),fill=(58,47,29))
        if crop in ('corn','wheat'):
            d.line((x,y+3,x,y-5),fill=(83,140,50),width=2)
            d.polygon([(x,y),(x-5,y-2),(x-3,y+2)],fill=(76,141,47))
            d.polygon([(x,y-2),(x+5,y-4),(x+2,y+1)],fill=(114,170,60))
            if stage==2 and crop=='wheat':d.line((x-1,y-4,x+1,y-6),fill=(173,157,73),width=2)
            if stage==3:
                if crop=='corn':
                    d.ellipse((x-1,y-7,x+3,y-1),fill=(230,188,66));d.line((x+1,y-6,x+1,y-2),fill=(255,221,111))
                else:
                    for z in (-2,0,2):d.ellipse((x+z-1,y-6,x+z+1,y-3),fill=(223,170,76))
        elif crop=='carrot':
            if stage==3:d.polygon([(x-2,y),(x+3,y),(x,y+6)],fill=(231,117,47))
            d.line((x,y,x-3,y-5),fill=(106,176,70),width=2);d.line((x,y,x+4,y-4),fill=(72,148,57),width=2)
        else:
            for dx,dy in ((-3,-1),(2,-2),(-1,2),(3,2)):
                d.ellipse((x+dx-2,y+dy-2,x+dx+2,y+dy+2),fill={'tomato':(48,110,43),'potato':(68,128,46),'cotton':(54,123,83)}[crop],outline=(93,151,59))
            if stage==3:
                color={'tomato':(208,56,42),'potato':(189,145,87),'cotton':(237,230,205)}[crop]
                for dx,dy in ((-2,1),(2,-1)):
                    d.ellipse((x+dx-2,y+dy-2,x+dx+2,y+dy+2),fill=color)
                    d.point((x+dx-1,y+dy-1),fill=(255,237,176))
    save(im,f'{crop}_{stage}')
def animal(d,x,y,species):
    # Rounded overhead body, four legs, head, ears and species-specific markings.
    colors={'chicken':(235,216,177),'cow':(228,216,188),'goat':(179,158,119),'pig':(214,151,146),'sheep':(232,222,194),'rabbit':(163,142,116)}
    col=colors[species];outline=(52,46,38)
    if species=='chicken':
        d.ellipse((x-5,y-3,x+5,y+4),fill=(47,63,36))
        d.ellipse((x-5,y-4,x+3,y+3),fill=col,outline=outline);d.ellipse((x+1,y-3,x+5,y+1),fill=(245,225,182))
        d.polygon([(x+5,y-2),(x+8,y),(x+5,y+1)],fill=(220,158,50));d.point((x+3,y-2),fill=(167,45,31));d.point((x+4,y),fill=outline);return
    w,h=(13,7) if species=='cow' else (10,6) if species in ('pig','sheep','goat') else (7,5)
    d.ellipse((x-w,y-h+2,x+w,y+h+2),fill=(41,65,38))
    for dx in (-w+3,w-4):
        for dy in (-h,h):d.rectangle((x+dx-1,y+dy-1,x+dx+1,y+dy+1),fill=outline)
    d.ellipse((x-w,y-h,x+w-4,y+h),fill=col,outline=outline)
    if species=='cow':
        d.ellipse((x-w+2,y-h+1,x-w+9,y+1),fill=(66,57,47));d.ellipse((x-1,y-2,x+5,y+4),fill=(66,57,47))
    if species=='sheep':
        for dx,dy in ((-6,-2),(-2,-3),(2,-2),(-7,2),(-2,2),(2,2)):
            d.ellipse((x+dx-3,y+dy-3,x+dx+3,y+dy+3),fill=(220,211,183),outline=(190,181,156))
    d.ellipse((x+w-6,y-4,x+w+1,y+4),fill=col if species!='sheep' else (100,90,74),outline=outline)
    if species=='pig':d.ellipse((x+w-2,y-2,x+w+3,y+2),fill=(235,174,161),outline=(130,85,85))
    if species=='goat':
        d.line((x+w-4,y-3,x+w-7,y-7),fill=(230,214,172),width=2);d.line((x+w-4,y+3,x+w-6,y+7),fill=(230,214,172),width=2)
    if species=='rabbit':
        d.ellipse((x+w-5,y-8,x+w-2,y-1),fill=col,outline=outline);d.ellipse((x+w-5,y+1,x+w-2,y+8),fill=col,outline=outline)
        d.ellipse((x-w-2,y-2,x-w+2,y+2),fill=(232,217,199))
    d.point((x+w-1,y-2),fill=outline);d.point((x+w-1,y+2),fill=outline)
for species in ('chicken','cow','goat','pig','sheep','rabbit'):
    im,d=base(True)
    if species in ('chicken','rabbit'):
        for x,y in ((15,15),(33,13),(22,32),(38,29)):animal(d,x,y,species)
    else:
        animal(d,23,17,species);animal(d,30,34,species)
    save(im,species)
print('Generated 26 original top-down farm tiles')
