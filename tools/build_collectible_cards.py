"""Deterministic original Leonida Wilds card artwork. No third-party creature art."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import random, math, re, colorsys
root=Path(__file__).resolve().parents[1]
src=(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_cards.luau').read_text()
names=re.findall(r'"([^"]+)"',src.split('C.names={',1)[1].split('}',1)[0])
assert len(names)==100 and len(set(names))==100
out=root/'scripts/fieldkit_assets/cards';out.mkdir(exist_ok=True)
fontdir=Path('/usr/share/fonts/truetype/dejavu')
def font(size, bold=False):return ImageFont.truetype(str(fontdir/('DejaVuSansCondensed-Bold.ttf' if bold else 'DejaVuSans.ttf')),size)
def color(h,s,v):return tuple(int(255*x) for x in colorsys.hsv_to_rgb(h%1,s,v))
def mix(a,b,t):return tuple(int(x+(y-x)*t) for x,y in zip(a,b))
tiers=['COMMON','UNCOMMON','RARE','EPIC','LEGENDARY']; accents=[(168,183,190),(92,218,150),(80,167,255),(193,133,255),(255,196,87)]
W,H=400,560
for i,name in enumerate(names,1):
 r=random.Random(81032+i);tier=0 if i<=40 else 1 if i<=65 else 2 if i<=85 else 3 if i<=95 else 4
 a=accents[tier];h=(i*.61803398875)%1;glow=color(h,.65,.96);base=color(h,.48,.62);light=color(h+.045,.4,.95);shadow=color(h+.96,.72,.30);ink=(10,17,28)
 im=Image.new('RGB',(W,H),ink);d=ImageDraw.Draw(im)
 d.rounded_rectangle((6,6,394,554),radius=18,fill=(19,30,42),outline=a,width=4)
 d.rounded_rectangle((16,16,384,544),radius=12,outline=mix(a,ink,.6),width=1)
 d.text((25,23),'LEONIDA WILDS',font=font(17,True),fill=a)
 d.text((375,26),f'{i:03d}/100',font=font(13),anchor='ra',fill=(182,196,211))
 # Illustrated nocturnal field habitat.
 for y in range(54,425):
  q=(y-54)/371;d.line((20,y,380,y),fill=mix(color(h,.68,.26),color(h+.13,.62,.09),q))
 cx,cy=200+r.randint(-40,40),118+r.randint(-15,25);rad=45+r.randrange(24)
 d.ellipse((cx-rad,cy-rad,cx+rad,cy+rad),fill=mix(glow,(236,237,218),.65))
 for j in range(50):
  x=r.randrange(25,376);y=r.randrange(62,270);rr=r.choice([1,1,2]);d.ellipse((x,y,x+rr,y+rr),fill=mix(light,(224,232,225),.45))
 for layer in range(3):
  yy=278+layer*41;points=[(20,424),(20,yy)]
  for x in range(20,381,24):points.append((x,yy-r.randrange(10,75)))
  points += [(380,424)]
  d.polygon(points,fill=mix(color(h+.12,.5,.22),ink,layer*.22))
 for j in range(12):
  x=r.randrange(24,376);yy=r.randrange(330,422);ch=r.randrange(18,65);d.line((x,425,x,yy-ch),fill=(15,31,39),width=3)
  d.line((x,yy-ch+20,x-12,yy-ch+5),fill=(15,31,39),width=3)
 d.ellipse((65,366,335,416),fill=(11,20,28))
 # Select anatomy by subject, and vary geometry for every individual.
 n=name.lower()
 def contains(*v):return any(s in n.split() for s in v)
 def ell(x,y,rx,ry,fill=base,outline=ink,w=3):d.ellipse((int(x-rx),int(y-ry),int(x+rx),int(y+ry)),fill=fill,outline=outline,width=w)
 def poly(pts,fill=base,outline=ink):d.polygon(pts,fill=fill,outline=outline,width=3)
 def line(pts,fill=shadow,w=12):d.line(pts,fill=ink,width=w+5,joint='curve');d.line(pts,fill=fill,width=w,joint='curve')
 def eye(x,y,sz=6):ell(x,y,sz+3,sz+2,ink,ink,1);ell(x,y,sz,sz,glow,ink,1);ell(x+2,y-2,2,2,(245,255,250),None,1)
 if contains('moth','finch','crow','kite','tern','rook','roc','kestrel','harrier','phoenix','starling','glider','midge'):
  span=r.randint(110,157);wing=r.randint(95,148)
  for side in [-1,1]:
   poly([(200,259),(200+side*span,145),(200+side*(span-18),250),(200+side*(span-4),307),(200+side*41,327)],shadow)
   for k in range(5):
    x=200+side*(45+k*20);poly([(200,277),(x,190+k*8-r.randrange(20)),(x+side*14,310-k*3)],mix(base,light,k*.13))
  poly([(180,308),(200,391),(220,308)],shadow);ell(200,277,37,64);ell(200,224,33,30,light);poly([(214,228),(261,244),(220,250)],a);eye(209,217)
 elif contains('ray','squid','kraken','leviathan','minnow','reef','darter','serpent','wyrm'):
  for k in range(7): 
   x=128+k*24;line([(x,300),(x-20+r.randrange(40),339),(x+22-r.randrange(44),376),(x+18,394)],base,10+r.randrange(8))
  poly([(200,183),(344,270),(267,302),(200,340),(133,302),(56,270)],shadow)
  ell(200,264,89+r.randrange(10),66,base);ell(200,231,54,43,light)
  for x in (177,223):eye(x,237,8)
  for k in range(5):ell(152+k*24,285,6,8,glow)
 elif contains('sprout','frond','bloom','orchid','mycelium','fern','spore','root','warden','lantern','wisp'):
  for k in range(5):
   t=k*math.pi*2/5+r.random()*.3;x=200+math.cos(t)*92;y=248+math.sin(t)*77
   line([(200,334),(200+math.cos(t)*34,290),(x,y)],shadow,12)
   poly([(x,y-29),(x+32,y+8),(x,y+30),(x-32,y+8)],base)
   ell(x,y,12,12,glow)
  ell(200,326,50,52,shadow)
  for k in range(8):
   x=146+k*15;line([(200,343),(x,382),(x+r.randrange(-12,13),396)],base,7)
  ell(200,255,53,49,light);eye(182,253,8);eye(218,253,8)
 elif contains('beetle','mantis','scarab','crawler','skitter','cricket','tick','weaver','carapace','scuttler','slug','snail','sapper'):
  for side in [-1,1]:
   for k in range(3):
    yy=253+k*37;line([(200+side*32,yy),(200+side*(74+k*9),yy-24),(200+side*(122+k*5),yy+33)],base,10)
   line([(200+side*20,217),(200+side*55,177),(200+side*69,158)],light,7)
  ell(200,300,72,78,shadow);ell(200,296,59,66,base);d.line((200,233,200,351),fill=ink,width=3)
  for k in range(5):
   ell(176,252+k*19,7,5,light);ell(224,252+k*19,7,5,light)
  ell(200,227,40,32,light);eye(179,222);eye(221,222)
 elif contains('golem','colossus','titan','oracle','sovereign','cyclops','monarch','meridian','dawn'):
  for side in [-1,1]:
   poly([(200+side*26,290),(200+side*74,291),(200+side*87,382),(200+side*25,390)],shadow)
   poly([(200+side*45,220),(200+side*115,245),(200+side*129,324),(200+side*80,337),(200+side*54,269)],base)
  poly([(145,221),(256,221),(284,289),(245,335),(157,330),(122,280)],base)
  poly([(165,184),(235,184),(260,228),(200,260),(140,228)],light)
  eye(200,219,12);poly([(200,266),(217,281),(200,312),(183,281)],glow)
  for k in range(4):d.line((155+k*30,265,169+k*21,310),fill=shadow,width=3)
 elif contains('drake','wyvern','basilisk','chimera','gecko'):
  for side in [-1,1]:
   poly([(200,267),(200+side*148,176+r.randrange(30)),(200+side*113,299),(200+side*45,318)],shadow)
   for k in range(4):line([(200,265),(200+side*(60+k*21),202+k*18)],base,5)
  line([(162,315),(103,351),(49,327),(37,281)],base,22)
  ell(185,302,74,46);ell(235,245,35,62,shadow)
  for x in (136,205):line([(x,316),(x-19,366),(x+20,380)],base,18)
  poly([(210,223),(228,171),(239,221),(256,171),(272,237)],light)
  ell(244,228,40,31,light);poly([(265,231),(307,247),(265,262)],base);eye(257,223,8)
 elif contains('toad','hopper','hare','nibbler','otter','burrower','grazer','stag','tusk','hound','jackal','slink','strider','walker','hunter'):
  if contains('toad','hopper'):
   ell(123,327,55,43,shadow);ell(277,327,55,43,shadow)
   ell(200,300,91,74);ell(160,239,29,32,light);ell(240,239,29,32,light)
   eye(160,238,10);eye(240,238,10);d.arc((157,263,243,309),0,180,fill=ink,width=4)
   for x in (139,261):line([(x,319),(x-14,372),(x+27,379)],light,12)
  else:
   for x in (130,170,230,270):
    v=r.randrange(16,40);line([(x,290),(x-10,328),(x+v-20,385)],shadow,13);ell(x+v-20,386,15,8,base)
   ell(190,280,90,53)
   line([(121,269),(76,249),(55,220)],base,15)
   ell(252,240,47,43,light);ell(282,258,31,20,base);eye(263,231,7)
   if contains('stag','tusk'):
    for side in [-1,1]:
     x=247+side*16;line([(x,216),(x+side*32,178),(x+side*48,125)],light,8)
     line([(x+side*32,178),(x+side*62,150)],light,6)
   else:
    for x in (226,262):ell(x,200,12,32+r.randrange(20),base)
   for k in range(5):poly([(141+k*21,253),(147+k*21,281),(153+k*21,253)],light)
 else:
  # Four-legged marsh beasts and horned reptiles.
  for side in [-1,1]:
   for k in range(2):
    x=200+side*(33+k*52);line([(x,300),(x+side*18,348),(x+side*8,386)],shadow,20)
    ell(x+side*8,387,22,9,base)
  line([(135,295),(89,279),(55,245),(63,212)],base,15)
  ell(186,296,85,53);ell(237,251,46,61,shadow)
  for side in [-1,1]:
   poly([(241+side*12,220),(241+side*(22+r.randrange(20)),158),(241+side*37,235)],light)
  ell(247,246,45,44,light);ell(272,267,32,21,base);eye(252,238,8)
  for j in range(6):ell(133+j*17,285+r.randrange(-10,12),7,6,glow)
 # Unique markings, etched constellation, rarity motifs.
 for j in range(6+tier*2):
  x=r.randrange(38,363);y=r.randrange(74,398)
  if x<92 or x>309:
   rr=r.choice([2,3,4]);d.polygon([(x,y-rr),(x+rr,y),(x,y+rr),(x-rr,y)],fill=mix(a,light,.45))
 d.rectangle((20,54,380,425),outline=mix(a,ink,.25),width=2)
 d.text((26,440),name,font=font(25 if len(name)<20 else 22,True),fill=(235,242,246))
 d.text((26,476),tiers[tier]+'  /  FIELD SPECIMEN',font=font(13,True),fill=a)
 d.line((25,506,375,506),fill=mix(a,ink,.55),width=1)
 for j in range(5):
  x=28+j*20;d.polygon([(x,524),(x+7,517),(x+14,524),(x+7,531)],fill=a if j<=tier else (48,62,76))
 d.text((375,518),'LAZARUS ARCHIVE',font=font(12),fill=(154,171,182),anchor='ra')
 im.save(out/f'{i:03d}.png',optimize=True)
print('Generated',len(names),'original cards')
