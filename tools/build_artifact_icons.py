"""Original illustrated artifact icons; deterministic, no outside art."""
from PIL import Image,ImageDraw,ImageFilter,ImageFont
from pathlib import Path
import math,random,re
root=Path(__file__).resolve().parents[1];src=(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_artifacts.luau').read_text()
items=re.findall(r'\{"([^"]+)","([LM])","([^"]+)"',src);assert len(items)==28
out=root/'scripts/fieldkit_assets/artifacts';out.mkdir(exist_ok=True)
F='/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf'
def f(n):return ImageFont.truetype(F,n)
W=320
for i,(name,t,_) in enumerate(items,1):
 rng=random.Random(40+i);a=(250,191,83) if t=='L' else (255,69,100);ink=(13,19,30)
 im=Image.new('RGB',(W,W),ink);d=ImageDraw.Draw(im)
 for rr in range(150,0,-1):
  k=(1-rr/150)**2;col=tuple(int(ink[j]+(a[j]-ink[j])*k*.32) for j in range(3))
  d.ellipse((160-rr,151-rr,160+rr,151+rr),fill=col)
 for j in range(40):
  x,y=rng.randrange(22,298),rng.randrange(30,250);rr=rng.choice([1,1,2]);d.ellipse((x,y,x+rr,y+rr),fill=a)
 d.ellipse((51,37,269,255),outline=tuple(v//2 for v in a),width=1);d.ellipse((64,50,256,242),outline=tuple(v//3 for v in a),width=1)
 for j in range(12):
  ang=j*math.pi/6;d.line((160+110*math.cos(ang),146+110*math.sin(ang),160+116*math.cos(ang),146+116*math.sin(ang)),fill=a,width=2)
 # bespoke item silhouette with metallic facets
 art=Image.new('RGBA',(W,W));q=ImageDraw.Draw(art)
 light=tuple(min(255,v+50) for v in a);dark=tuple(int(v*.34) for v in a);edge=(10,12,20)
 def poly(pts,c=a):q.polygon(pts,fill=c,outline=edge,width=3)
 def ell(box,c=a):q.ellipse(box,fill=c,outline=edge,width=3)
 def line(pts,c=a,w=10):q.line(pts,fill=edge,width=w+4,joint='curve');q.line(pts,fill=c,width=w,joint='curve')
 if i in (1,11):
  poly([(160,225),(88,152),(78,105),(117,66),(157,98),(194,67),(239,102),(231,151)],a);poly([(160,225),(158,99),(194,67),(239,102),(231,151)],dark);line([(99,138),(133,138),(144,111),(164,172),(183,135),(218,135)],light,6)
 elif i==2:
  poly([(69,146),(116,105),(160,90),(204,105),(251,146),(205,186),(160,202),(115,185)],dark);ell((116,102,204,190),a);ell((144,106,176,186),edge);ell((151,119,161,129),light)
 elif i in (3,8,14,23,28):
  pts=[(160,55),(218,116),(204,194),(160,231),(113,195),(102,118)]
  if i==3:pts=[(160,48),(212,162),(195,205),(160,224),(125,205),(108,162)]
  poly(pts,dark);poly([pts[0],pts[1],(160,143),pts[-1]],light);poly([pts[0],(160,143),pts[3],pts[-1]],a);poly([(160,143),pts[1],pts[2],pts[3]],dark);line([(160,58),(160,143),(160,220)],light,3)
 elif i==4:
  q.arc((78,92,242,202),20,320,fill=light,width=22);poly([(178,80),(194,52),(202,89)],a);poly([(220,200),(248,181),(247,216)],a)
 elif i==5:
  q.ellipse((69,93,186,210),outline=edge,width=24);q.ellipse((69,93,186,210),outline=a,width=17);q.ellipse((137,83,254,200),outline=edge,width=24);q.ellipse((137,83,254,200),outline=light,width=17);ell((142,131,179,168),a)
 elif i==6:
  poly([(160,54),(222,105),(239,165),(200,223),(118,223),(80,160),(101,99)],dark);poly([(160,54),(222,105),(160,146),(101,99)],light);poly([(101,99),(160,146),(118,223),(80,160)],a);poly([(222,105),(239,165),(200,223),(160,146)],a)
 elif i==7:
  poly([(113,61),(207,61),(199,79),(184,124),(170,145),(193,175),(207,222),(113,222),(127,175),(150,145),(135,124),(121,79)],dark);line([(120,66),(200,66)],a,14);line([(120,219),(200,219)],a,14);poly([(132,82),(188,82),(160,134)],light);poly([(160,164),(190,209),(130,209)],a)
 elif i==9:
  # Tomas's actual shoe: worn high-top sneaker, gold sole and lacing.
  poly([(75,159),(94,104),(118,88),(166,97),(182,145),(212,160),(251,171),(260,195),(243,215),(73,215),(58,195)],(111,90,66));poly([(65,188),(258,190),(260,200),(243,215),(73,215),(58,201)],light);poly([(94,104),(118,88),(166,97),(182,145),(118,159)],a)
  for k in range(5):line([(112+k*3,115+k*9),(162+k*3,110+k*9)],(246,230,191),4)
  poly([(187,151),(222,161),(210,170),(175,160)],dark)
 elif i==10:
  for j in range(7):ell((135-(j%2)*4,65+j*23,184+(j%2)*4,91+j*23),light if j%2 else a);line([(160,69+j*23),(160,88+j*23)],dark,4)
 elif i==12:
  poly([(160,52),(235,84),(225,171),(160,235),(95,171),(85,84)],dark);poly([(160,66),(220,91),(210,162),(160,217),(110,162),(100,91)],a);poly([(160,80),(196,142),(160,205),(124,142)],light)
 elif i==13:
  poly([(109,65),(193,65),(213,89),(208,191),(183,228),(117,228),(106,205)],dark);poly([(119,84),(186,84),(194,102),(186,198),(171,214),(121,214)],a)
  for j in range(5):line([(132,111+j*16),(177,111+j*16)],light,4)
 elif i==15:
  poly([(99,229),(122,142),(150,85),(236,54),(220,112),(194,161),(135,216)],a)
  line([(94,236),(211,76)],light,6)
  for k in range(5):line([(124+k*15,191-k*22),(176+k*10,195-k*28)],dark,3)
 elif i==16:
  poly([(68,98),(117,139),(121,78),(160,125),(199,78),(203,139),(252,98),(231,198),(89,198)],a);line([(89,198),(231,198)],light,12)
  for x in (115,160,205):ell((x-8,172,x+8,188),light)
 elif i==17:
  ell((76,65,244,233),dark);ell((87,76,233,222),a);ell((100,89,220,209),dark);q.text((160,151),"$",font=f(78),fill=light,anchor='mm')
 elif i==18:
  poly([(79,78),(150,88),(160,111),(170,88),(240,78),(240,207),(170,221),(160,231),(150,221),(79,207)],a)
  for x in (91,178):
   for k in range(5):line([(x,111+k*17),(x+48,116+k*17)],dark,3)
 elif i==19:
  ell((88,64,160,136),a);ell((104,80,144,120),dark);poly([(133,120),(148,108),(230,190),(226,220),(209,222),(207,205),(194,208),(178,187)],light)
 elif i==20:
  poly([(160,62),(221,103),(245,220),(194,205),(162,227),(126,203),(76,220),(99,105)],dark);poly([(160,62),(205,103),(193,153),(126,153),(115,103)],a);ell((132,114,146,126),edge);ell((174,114,188,126),edge)
 elif i in (21,26):
  poly([(95,63),(186,77),(225,111),(202,194),(144,235),(163,170),(139,125)],a);poly([(95,63),(186,77),(225,111),(161,113)],light)
  if i==21:poly([(182,53),(135,127),(167,127),(135,208),(219,111),(182,111)],light)
 elif i==22:
  poly([(158,50),(191,106),(204,91),(232,157),(212,210),(160,232),(108,210),(88,157),(121,101),(128,142)],a);poly([(160,130),(193,177),(185,208),(160,219),(135,208),(126,177)],light)
 elif i==24:
  poly([(160,53),(221,94),(239,151),(207,211),(160,237),(113,211),(81,151),(99,94)],dark)
  for j in range(3):
   for k in range(3):ell((106+k*39+(j%2)*12,88+j*40,139+k*39+(j%2)*12,128+j*40),a if (j+k)%2 else light)
 elif i==25:
  ell((136,53,184,101),a);line([(160,100),(160,221)],light,20);line([(102,133),(218,133)],a,14);line([(80,170),(105,205),(160,231),(215,205),(240,170)],a,17);poly([(65,181),(82,145),(99,185)],light);poly([(221,185),(238,145),(255,181)],light)
 elif i==27:
  poly([(87,64),(233,64),(233,225),(87,225)],dark);line([(105,200),(105,106),(160,79),(215,106),(215,200),(105,200)],a,5);line([(160,79),(160,200)],light,4);line([(105,146),(215,146)],light,4)
 else:
  poly([(160,55),(225,108),(225,189),(160,235),(95,189),(95,108)],a)
 glow=art.getchannel('A').filter(ImageFilter.GaussianBlur(15));halo=Image.new('RGBA',(W,W),a+(0,));halo.putalpha(glow.point(lambda n:int(n*.65)));im=Image.alpha_composite(im.convert('RGBA'),halo);im=Image.alpha_composite(im,art)
 d=ImageDraw.Draw(im);d.rounded_rectangle((5,5,315,315),radius=13,outline=a,width=3);d.rectangle((10,259,310,309),fill=(13,19,30));d.line((20,261,300,261),fill=a,width=1);d.text((160,277),name,font=f(18 if len(name)<21 else 16),fill=(242,245,248),anchor='mm');d.text((160,298),('MYTHIC' if t=='M' else 'LEGENDARY')+f' / {i:02d}',font=f(12),fill=a,anchor='mm');im.convert('RGB').save(out/f'a{i:02d}.png',optimize=True)
print('Generated',len(items),'original artifacts')
