"""Original deterministic pixel art for the FieldKit command UI (no game assets)."""
from pathlib import Path
from PIL import Image,ImageDraw
import random
root=Path(__file__).resolve().parents[1]/'scripts/fieldkit_assets/settlement'
root.mkdir(parents=True,exist_ok=True)
def shade(c,d):return tuple(max(0,min(255,x+d)) for x in c)
def portrait(i):
 r=random.Random(18341+i*7919)
 im=Image.new('RGB',(48,48),(18,28,30));d=ImageDraw.Draw(im)
 skin=r.choice([(196,142,101),(222,173,129),(142,89,63),(105,69,54),(237,191,152),(169,115,83)])
 hair=r.choice([(41,32,29),(74,49,37),(124,81,47),(36,29,28),(162,144,123),(85,88,83)])
 jacket=r.choice([(85,111,90),(84,103,133),(151,110,71),(93,119,117),(116,87,105),(128,128,91)])
 # weathered backdrop, colored vertical wash and edge
 for y in range(48):
  c=shade((25,39,40),round(12*(1-y/48)))
  d.line((0,y,47,y),fill=c)
 for x in range(1,48,8):d.line((x,0,x,47),fill=(26,42,41))
 d.rectangle((1,1,46,46),outline=(62,83,77))
 d.rectangle((3,3,44,4),fill=shade(jacket,22));d.rectangle((4,41,43,43),fill=(18,27,29))
 # silhouette and layered practical clothing
 d.polygon([(4,47),(5,38),(11,33),(18,30),(30,30),(38,33),(44,38),(47,47)],fill=(14,20,23))
 d.polygon([(6,47),(8,39),(13,35),(20,32),(28,32),(36,35),(41,39),(43,47)],fill=jacket)
 d.polygon([(9,41),(13,36),(19,34),(16,47),(8,47)],fill=shade(jacket,-23))
 d.polygon([(29,33),(37,36),(41,41),(41,47),(34,47)],fill=shade(jacket,15))
 d.rectangle((20,28,28,34),fill=shade(skin,-30));d.polygon([(19,34),(24,38),(29,34),(27,44),(21,44)],fill=(31,41,42))
 d.line((24,38,24,47),fill=(180,179,147));d.rectangle((12,40,18,43),fill=shade(jacket,-20))
 d.rectangle((31,39,36,41),fill=shade(jacket,20))
 # pixel head shape, individually varied ears, chin, asymmetric lighting
 d.polygon([(13,13),(16,8),(31,8),(35,13),(36,24),(31,30),(27,32),(20,32),(15,28),(12,23)],fill=shade(skin,-42))
 d.polygon([(15,13),(18,10),(31,11),(34,15),(34,24),(30,29),(26,30),(21,30),(16,26)],fill=skin)
 d.polygon([(27,12),(32,14),(33,22),(30,28),(26,29),(27,24)],fill=shade(skin,-19))
 d.rectangle((11,18,14,23),fill=shade(skin,-15));d.rectangle((34,18,36,23),fill=shade(skin,-25))
 d.rectangle((16,16,21,17),fill=shade(hair,5));d.rectangle((27,16,32,17),fill=shade(hair,5))
 d.rectangle((17,19,20,20),fill=(224,222,196));d.rectangle((28,19,31,20),fill=(224,222,196))
 iris=r.choice([(53,71,55),(56,72,91),(62,47,42)])
 d.point((19,19),fill=iris);d.point((29,19),fill=iris)
 d.rectangle((23,19,24,23),fill=shade(skin,14));d.line((23,24,26,24),fill=shade(skin,-32))
 d.line((21,27,27,27),fill=shade(skin,-47));d.point((22,28),fill=shade(skin,14))
 style=i%6
 if style==0:
  d.polygon([(12,16),(12,10),(17,5),(29,5),(35,9),(36,15),(30,12),(23,10),(17,14)],fill=hair)
  d.line((17,7,28,7),fill=shade(hair,25))
 elif style==1:
  d.polygon([(12,12),(13,8),(17,5),(31,5),(35,8),(36,12),(33,15),(15,15)],fill=shade(jacket,-22))
  d.rectangle((11,13,36,15),fill=shade(jacket,13));d.line((18,6,29,6),fill=shade(jacket,24))
 elif style==2:
  d.polygon([(12,17),(13,9),(18,5),(30,6),(35,10),(35,30),(31,32),(33,14),(29,11),(23,14),(17,14),(15,31),(11,28)],fill=hair)
  d.line((13,17,13,29),fill=shade(hair,22))
 elif style==3:
  d.polygon([(12,14),(13,9),(18,7),(30,7),(34,11),(35,15),(15,14)],fill=shade(jacket,-9))
  d.rectangle((13,13,39,15),fill=shade(jacket,18));d.rectangle((25,11,30,13),fill=(189,190,155))
 elif style==4:
  d.polygon([(12,16),(13,11),(17,8),(31,8),(35,13),(34,16),(30,12),(20,11),(15,14)],fill=shade(hair,14))
  d.polygon([(15,25),(20,29),(24,28),(28,29),(33,24),(30,31),(25,33),(19,31)],fill=hair)
 else:
  d.polygon([(11,17),(11,10),(16,5),(31,5),(36,10),(37,17),(34,15),(31,11),(17,11),(14,16)],fill=(67,79,75))
  d.line((15,8,32,8),fill=(108,126,111));d.rectangle((21,6,27,8),fill=(145,150,126))
 if i%4==1:
  d.rectangle((15,18,21,21),outline=(37,43,42));d.rectangle((27,18,33,21),outline=(37,43,42));d.line((21,19,27,19),fill=(37,43,42))
 if i%7==3:d.line((31,22,29,25),fill=shade(skin,-59))
 im.resize((96,96),Image.Resampling.NEAREST).save(root/f'portrait_{i:02}.png',optimize=True)
for i in range(1,33):portrait(i)
# crisp monochrome/colored icon silhouettes at 32px; outlined and independently recognizable
icons={
 'people':([(8,9,14,15),(18,9,24,15),(5,19,16,27),(16,19,27,27)],[]),
 'housing':([(9,16,23,27),(14,20,18,27)],[[(4,16),(16,5),(28,16)]]),
 'food':([(6,12,11,27),(19,12,25,27)],[[(4,6),(8,13),(12,6),(12,15),(4,15)],[(19,5),(25,12),(19,16)]]),
 'water':([], [[(16,3),(8,13),(6,19),(9,25),(16,29),(23,25),(26,19),(24,13)]]),
 'heating':([], [[(16,3),(11,13),(7,17),(7,23),(11,28),(21,28),(25,23),(25,17),(20,12),(21,19),(16,15)]]),
 'medical':([(13,5,19,27),(5,13,27,19)],[]),
 'radiation':([(14,14,18,18)], [[(13,11),(7,4),(3,12),(5,16),(11,16)],[(19,11),(25,4),(29,12),(27,16),(21,16)],[(13,21),(8,28),(24,28),(19,21)]]),
 'training':([(5,11,9,22),(23,11,27,22),(10,14,22,19)],[]),
 'shield':([], [[(16,3),(28,7),(26,20),(22,26),(16,30),(10,26),(6,20),(4,7)]]),
 'attack':([(8,12,26,16),(25,11,29,14),(7,17,12,22),(14,17,18,20),(3,13,8,16)], [[(13,17),(18,17),(21,26),(16,26)]]),
 'heart':([], [[(16,28),(4,15),(4,9),(10,5),(16,10),(22,5),(28,9),(28,15)]]),
 'stress':([], [[(5,17),(12,7),(12,15),(20,15),(20,8),(28,18),(21,25),(21,20),(12,20),(12,27)]]),
 'recon':([(3,12,13,23),(19,12,29,23),(13,15,19,18),(6,8,10,12),(22,8,26,12)],[]),
 'transport':([(3,9,19,23),(19,14,28,23),(5,22,11,28),(21,22,27,28)],[]),
 'stash':([(4,9,28,26),(5,5,27,10),(13,15,19,18)],[]),
 'power':([], [[(18,3),(7,18),(15,18),(12,29),(26,12),(18,12)]]),
 'gear':([(4,13,28,19),(13,4,19,28),(9,9,23,23)],[]),
 'map':([], [[(4,5),(12,8),(20,5),(28,8),(28,27),(20,24),(12,27),(4,24)]]),
 'clock':([(15,7,18,17),(18,15,24,18)],[]),
 'up':([], [[(16,3),(29,16),(21,16),(21,28),(11,28),(11,16),(3,16)]]),
 'book':([(4,5,14,27),(18,5,28,27)],[]),
 'shirt':([], [[(10,5),(16,8),(22,5),(30,12),(25,19),(22,16),(22,28),(10,28),(10,16),(7,19),(2,12)]]),
 'flag':([(6,4,8,28),(9,5,25,17)],[]),
 'pack':([(8,10,24,28),(11,5,21,10),(10,17,22,25)],[]),
 'cash':([(3,7,29,25),(8,11,24,21)],[]),
 'star':([], [[(16,2),(20,11),(30,12),(23,19),(25,29),(16,24),(7,29),(9,19),(2,12),(12,11)]]),
}
for name,(rs,ps) in icons.items():
 im=Image.new('RGBA',(32,32));d=ImageDraw.Draw(im)
 ink=(208,224,211,255);dark=(30,47,45,255)
 for poly in ps:d.polygon(poly,fill=ink)
 for rect in rs:d.rectangle(rect,fill=ink)
 if name=='shield':d.polygon([(16,7),(24,10),(22,19),(16,25),(10,19),(8,10)],fill=dark);d.rectangle((14,12,18,20),fill=ink)
 if name=='housing':d.rectangle((14,20,18,28),fill=dark)
 if name=='cash':d.rectangle((7,11,25,21),fill=dark);d.ellipse((13,11,19,21),fill=ink)
 if name=='clock':d.ellipse((3,3,28,28),outline=ink,width=3);d.rectangle((15,7,18,16),fill=ink);d.rectangle((17,15,24,18),fill=ink)
 if name=='gear':d.ellipse((12,12,20,20),fill=dark)
 if name=='book':d.line((7,11,12,11),fill=dark);d.line((20,11,25,11),fill=dark)
 if name=='map':d.line((12,8,12,25),fill=dark,width=2);d.line((20,7,20,24),fill=dark,width=2)
 if name=='pack':d.rectangle((12,19,20,24),fill=dark)
 if name=='recon':
  d.rectangle((6,15,10,20),fill=dark);d.rectangle((22,15,26,20),fill=dark)
 if name=='water':d.line((11,19,13,23),fill=(112,146,143,255),width=2)
 im.resize((64,64),Image.Resampling.NEAREST).save(root/f'icon_{name}.png',optimize=True)
print('Original settlement pixel art:',len(list(root.glob('*.png'))),'images')
