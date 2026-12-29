"""Original shaded field-guide pictograms for animals and vehicle categories.
No game screenshots or extracted textures. A model-specific catalog label is
separate from the illustrative silhouette.
"""
from pathlib import Path
import re, math, random
from PIL import Image,ImageDraw,ImageFilter
ROOT=Path(__file__).resolve().parents[1]
A=ROOT/'scripts/fieldkit_assets'
S=3
N=128
def shade(c,f):return tuple(max(0,min(255,round(x*f))) for x in c)
def make(kind,seed,name=''):
    rng=random.Random(seed)
    im=Image.new('RGBA',(N*S,N*S));d=ImageDraw.Draw(im)
    def ps(points):return [(round(x*S),round(y*S)) for x,y in points]
    def box(b):return tuple(round(v*S) for v in b)
    def el(b,c,ol=None,w=1):d.ellipse(box(b),fill=c,outline=ol,width=w*S)
    def poly(v,c):d.polygon(ps(v),fill=c)
    def ln(v,c,w=3):d.line(ps(v),fill=c,width=w*S,joint='curve')
    def rr(b,r,c,ol=None,w=1):d.rounded_rectangle(box(b),radius=r*S,fill=c,outline=ol,width=w*S)
    rr((2,2,126,126),11,(27,39,39,255),(63,85,75,255))
    # Soft gradient and an intentional frame for consistent item tile contrast.
    for y in range(7,120):
        v=int(10*(1-y/120));ln([(8,y),(120,y)],(26+v,36+v,36+v),1)
    el((13,97,115,113),(17,26,26))
    c=(rng.randrange(117,191),rng.randrange(105,157),rng.randrange(75,125))
    if 'polar' in name or 'maltese' in name or 'cockatoo' in name:c=(218,219,209)
    if 'black' in name or 'panther' in name or 'rottweiler' in name:c=(65,73,73)
    if 'scarlet' in name or 'red_iguana' in name:c=(205,74,59)
    if 'macawblue' in name:c=(60,139,186)
    if 'flamingo' in name:c=(222,125,144)
    if 'snake' in kind or 'croc' in kind or kind=='lizard':c=(112,157,89)
    dark=shade(c,.61);light=shade(c,1.22);edge=(25,33,31)
    if kind in ('dog','cat','fox','bigcat','bear','wild','rabbit'):
        # Side-facing body, articulated legs and distinct head/tail profiles.
        low=kind in ('wild','rabbit'); big=kind=='bear'; feline=kind in ('cat','bigcat','fox')
        if kind in ('cat','bigcat'):ln([(36,63),(17,55),(12,36),(19,26)],dark,9)
        elif kind=='fox':poly([(39,64),(15,43),(7,47),(23,77),(42,79)],light)
        elif kind=='dog':ln([(37,65),(18,54),(12,62)],dark,8)
        elif kind=='rabbit':el((17,59,38,79),light)
        else:ln([(34,65),(18,72)],dark,8)
        for x in (39,78):
            poly([(x,75),(x+12,75),(x+10,99),(x+16,104),(x-1,104),(x-4,99)],dark)
        el((25,46 if big else 56,91,87),dark)
        el((29,49 if big else 58,87,81),c)
        el((34,53 if big else 61,76,68),light)
        for x in (47,83):
            poly([(x,73),(x+11,73),(x+7,99),(x+14,105),(x-1,105),(x-4,100)],c)
        if kind=='rabbit':
            el((76,46,105,74),c);el((81,16,91,53),light);el((93,12,103,53),c);el((98,61,113,72),c)
        elif big:
            el((73,38,106,71),c);el((75,31,88,46),dark);el((97,31,109,47),dark);el((97,54,115,68),light)
        elif feline:
            el((77,37,107,70),c);poly([(81,42),(80,20),(94,39)],light);poly([(97,40),(109,25),(108,49)],dark);poly([(102,49),(117,58),(108,67)],light)
        else:
            el((77,38,106,74),c);el((79,35,90,61),dark);poly([(98,48),(119,53),(114,66),(100,68)],light)
        el((98,47,102,51),(22,28,26));el((112,57,118,62),edge)
        if 'tiger' in name or kind=='wild':
            for x in range(44,84,11):ln([(x,59),(x+5,72),(x+1,79)],dark,3)
        if 'dalmat' in name or 'collie' in name or 'shepherd' in name:el((42,58,66,74),dark)
    elif kind=='primate':
        el((34,42,92,92),dark);el((40,44,86,85),c);el((45,21,83,58),dark);el((51,26,79,55),light);el((39,31,49,45),c);el((79,31,89,45),c)
        ln([(40,54),(25,78),(19,98)],c,12);ln([(88,54),(105,83),(109,99)],c,12);ln([(50,81),(35,103)],dark,13);ln([(76,83),(89,103)],dark,13)
        el((56,37,61,42),edge);el((70,37,75,42),edge);ln([(58,48),(72,48)],dark,2)
    elif kind=='bird':
        long='flamingo' in name
        if long:
            ln([(58,89),(58,106),(49,109)],light,3);ln([(76,85),(76,107),(85,109)],light,3)
            el((26,64,83,92),c);ln([(73,73),(88,44),(80,27),(93,21)],c,11);el((85,13,103,31),light);poly([(99,23),(118,27),(103,35)],dark)
        else:
            el((30,45,96,90),c);poly([(38,65),(12,97),(47,83),(82,68)],dark);el((47,50,82,78),light);el((80,26,108,55),c)
            poly([(103,39),(120,43),(109,52)],(207,163,70));ln([(66,84),(61,99),(53,102)],light,3);ln([(82,84),(86,99),(94,102)],light,3)
            if 'cockatoo' in name:poly([(87,30),(78,9),(95,16),(103,34)],(220,186,75))
            if 'owl' in name:el((83,29,107,52),light);el((86,35,94,43),edge);el((98,35,106,43),edge)
        el((95,21 if long else 36,99,25 if long else 40),edge)
    elif kind in ('croc','lizard'):
        poly([(15,88),(36,64),(81,55),(111,55),(122,65),(110,72),(85,68),(53,83),(25,94)],dark)
        el((35,48,96,78),c);poly([(79,54),(120,57),(124,66),(84,69)],light)
        for x in (46,77):
            ln([(x,68),(x-7,91),(x-18,95)],dark,7);ln([(x+10,68),(x+19,88),(x+29,94)],c,6)
        for x in range(44,88,9):poly([(x,53),(x+4,42),(x+8,55)],light)
        el((94,52,99,57),edge)
    elif kind=='snake':
        pts=[(17,87),(35,102),(62,96),(78,81),(63,69),(40,71),(33,56),(50,40),(78,45),(92,55),(104,39)]
        ln(pts,dark,16);ln(pts,light,11);el((97,26,119,43),c)
        for x,y in pts[1::2]:el((x-4,y-4,x+4,y+4),dark)
        el((111,31,115,35),edge);ln([(119,36),(126,35)],(196,77,69),2)
    elif kind=='turtle':
        for b in [(35,74,55,102),(74,75,96,102),(25,54,44,70),(85,55,106,71)]:el(b,dark)
        el((36,35,98,91),dark);el((40,39,94,86),c);poly([(66,43),(86,53),(84,76),(65,84),(44,73),(47,53)],light)
        ln([(66,43),(65,84)],dark,2);ln([(48,53),(84,76)],dark,2);ln([(86,53),(44,73)],dark,2)
        el((91,47,116,65),c);el((108,51,112,55),edge)
    elif kind in ('car','vehicle','bike','boat','heli','plane','train'):
        c=(123,164,151);light=shade(c,1.24);dark=shade(c,.60)
        if kind in ('car','vehicle'):
            poly([(12,76),(19,63),(36,60),(49,42),(84,39),(103,58),(115,64),(120,82),(113,91),(16,91)],dark)
            poly([(19,66),(39,63),(52,45),(83,43),(100,63),(114,67),(118,80),(15,80)],c)
            poly([(48,63),(57,49),(81,47),(95,63)],(45,70,75));ln([(73,48),(73,64)],light,2)
            ln([(17,74),(111,74)],light,3)
            for x in (35,95):el((x-12,75,x+12,99),edge);el((x-7,80,x+7,94),(112,128,124));el((x-3,84,x+3,90),dark)
            rr((108,66,117,73),2,(233,219,145))
        elif kind=='bike':
            for x in (31,96):el((x-17,65,x+17,99),edge);el((x-11,71,x+11,93),light);el((x-8,74,x+8,90),dark)
            ln([(31,82),(54,59),(70,82),(31,82),(96,82),(78,37),(96,82)],c,5);rr((49,51,75,59),3,dark);ln([(78,37),(91,33)],light,4)
        elif kind=='boat':
            poly([(10,75),(118,65),(103,94),(32,96)],c);poly([(34,74),(46,50),(86,50),(100,69)],light);poly([(51,54),(80,54),(89,66),(46,66)],(40,70,75));ln([(9,99),(117,99)],(85,129,145),3)
        elif kind=='heli':
            el((61,53,112,82),c);poly([(68,65),(15,48),(14,55),(68,75)],dark);ln([(83,55),(83,34)],light,4);ln([(24,32),(119,32)],light,3);ln([(18,40),(18,63)],c,3);ln([(70,89),(108,89)],light,4)
        elif kind=='plane':
            poly([(10,66),(52,60),(70,20),(79,20),(68,58),(115,62),(126,68),(110,74),(67,73),(80,105),(72,106),(51,76),(12,73)],c)
            ln([(17,68),(113,68)],light,3)
        else:
            rr((14,42,114,90),6,c);rr((22,50,52,69),2,(48,76,81));rr((60,50,102,69),2,(48,76,81))
            for x in (32,88):el((x-10,82,x+10,102),edge)
            ln([(10,104),(120,104)],dark,4)
    else:
        for x,y in [(45,38),(61,32),(78,38),(88,51)]:el((x-8,y-8,x+8,y+8),c)
        el((42,53,86,94),c);el((51,61,77,82),light)
    return im.resize((128,128),Image.Resampling.LANCZOS)
pets=A/'pets';garage=A/'garage';pets.mkdir(parents=True,exist_ok=True);garage.mkdir(parents=True,exist_ok=True)
rows=re.findall(r'name="([^"]+)",label="([^"]+)",kind="([^"]+)",price=\d+,art="([^"]+)"',(ROOT/'scripts/lib/fieldkit_pet_catalog.luau').read_text())
for i,(name,label,kind,art) in enumerate(rows,1):make(kind,i,name).save(pets/f'{art}.png')
make('unknown',999).save(pets/'unknown.png')
for i,k in enumerate(('car','bike','boat','heli','plane','train','vehicle')):make(k,i).save(garage/f'{k}.png')
print(f'generated {len(rows)+1} pet icons and 7 vehicle icons')
