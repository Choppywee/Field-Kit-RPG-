"""Generate original illustrated, hash-identified inventory icons; no game art."""
from pathlib import Path
import re, hashlib, math, random
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
out=root/'scripts/fieldkit_assets/items'
out.mkdir(exist_ok=True)
lib=root/'scripts/lib'
catalog=(lib/'fieldkit_catalog.luau').read_text()
clothes=re.findall(r'\[0x([0-9A-Fa-f]+)\]="([^"]+)"',catalog)
weapons=re.findall(r'\{hash=0x([0-9A-Fa-f]+), kind="([^"]+)", category="([^"]+)", ordinal=(\d+), label="([^"]+)"',catalog)
supply=re.findall(r'\{id="([^"]+)",label="([^"]+)",kind="([^"]+)"',(lib/'fieldkit_backpack.luau').read_text())
native=re.findall(r'\{label="([^"]+)",kind="([^"]+)",name="([^"]+)"',(root/'scripts/fieldkit_inventory.luau').read_text())
font=ImageFont.load_default()
colors={"food":"#e1bc77","drink":"#8fcdde","medical":"#e89591","drug":"#b39bd5","valuable":"#e5ca77","ammo":"#d8c48f","misc":"#a3c8ba","throw":"#c0a17b"}
base={}
for key in ['long','side','melee','pack','armor','top','outer','legs','feet','hands','helmet','food','drink','medical','ammo','bandage']:
 p=out/(key+'.png')
 if p.exists():base[key]=Image.open(p).convert('RGB').resize((68,68),Image.Resampling.LANCZOS)
def tile(k,tag="",seed=""):
 col=colors.get(k,"#bcd2c8");bg=(20,30,32)
 im=Image.new('RGB',(96,96),bg);d=ImageDraw.Draw(im)
 d.rounded_rectangle((2,2,93,93),radius=7,outline="#364847",width=1)
 d.line((6,6,26,6),fill=col,width=2)
 d.line((69,89,88,89),fill="#435653",width=1)
 if tag:d.text((48,81),tag,anchor="mm",font=font,fill="#b4c7c0")
 return im,d,col
def poly(d,pts,fill,outline="#637b76"):d.polygon(pts,fill=fill,outline=outline,width=2)
def icon(k,variant="",tag="",seed=""):
 im,d,c=tile(k,tag,seed);gray="#839d96";edge="#455752";white="#d6e4db"
 if k in base and k not in ['long','side','melee','food','drink','medical','ammo'] and not variant:
  im.paste(base[k],(14,9));return im
 if k in ("long","side","melee","throw","utility"):
  rng=random.Random(seed or variant)
  if k=="throw":
   if "Molotov" in variant:
    d.rounded_rectangle((35,29,60,69),radius=8,fill="#577968",outline=white,width=2);d.rectangle((43,17,52,31),fill=gray);poly(d,[(44,17),(36,8),(52,12),(60,24),(49,25)],"#ccb58c")
   elif "Sticky" in variant:
    d.rounded_rectangle((24,23,72,63),radius=5,fill="#777e65",outline=white,width=2);d.rectangle((45,29,65,45),fill="#192827");d.ellipse((50,32,55,37),fill="#ea826c")
    d.line((31,29,37,56,65,54),fill="#e0a078",width=2)
   else:
    d.rounded_rectangle((33,21,62,68),radius=12 if "Frag" in variant else 5,fill="#7d9679",outline=white,width=2);d.rectangle((43,14,52,23),fill=gray)
    d.ellipse((51,11,64,24),outline=white,width=2);d.line((56,21,67,32,63,47),fill=white,width=2)
    for y in [36,46,56]:d.line((36,y,59,y),fill=edge,width=2)
  elif k=="long":
   # Generic fictional silhouettes, not copies of specific game models.
   cat=variant.split('|')[0];stock=rng.randint(13,22);bar=77 if cat in ('smgs','heavy') else 89
   poly(d,[(8,38),(stock,31),(33,36),(33,48),(stock,49),(8,61)],gray);d.rounded_rectangle((31,34,65,48),radius=2,fill="#849792",outline=white,width=1)
   d.rectangle((61,37,bar,42),fill=gray);d.rectangle((bar-5,35,bar,44),fill=white)
   poly(d,[(42,48),(49,48),(53,65),(44,66)],"#64796f")
   if cat in ('shotguns','snipers'):d.rectangle((62,46,78,50),fill=gray)
   elif cat=='heavy':d.rounded_rectangle((47,48,68,66),radius=4,fill=gray,outline=white)
   else:poly(d,[(54,47),(62,47),(65,62),(58,65)],gray)
   if cat=='snipers' or rng.randrange(3)==0:d.rounded_rectangle((38,25,63,30),radius=2,fill=gray,outline=white)
   d.line((35,37,60,37),fill=white,width=1)
  elif k=="side":
   rev="revolvers" in variant
   d.rounded_rectangle((27,25,79,38),radius=2,fill=gray,outline=white,width=2);poly(d,[(31,38),(50,40),(44,68),(30,66)],"#799088")
   if rev:d.ellipse((44,30,62,48),fill="#afc2b9",outline=edge,width=2)
   else:d.rectangle((30,27,68,31),fill=white)
   d.arc((45,38,65,55),0,235,fill=white,width=2)
  elif k=="melee":
   v=variant.lower()
   if any(x in v for x in ('bat','baton','crowbar','hammer','wrench','pipe','club')):
    d.line((27,67,69,22),fill=gray,width=9);d.line((27,67,43,50),fill="#a4b9ae",width=10)
    if 'hammer' in v:d.rounded_rectangle((55,12,83,29),radius=2,fill=white,outline=edge)
   else:poly(d,[(28,68),(37,50),(69,15),(77,14),(66,37),(44,56),(37,72)],white);d.line((28,68,43,53),fill="#749080",width=7)
  else:
   d.rounded_rectangle((29,21,67,68),radius=6,fill=gray,outline=white,width=2);d.rectangle((35,28,61,44),fill="#223536");d.line((39,55,57,55),fill=white,width=2)
 elif k=="ammo":
  if variant=="ammo_throw":
   d.rounded_rectangle((31,28,66,66),radius=11,fill="#7d9679",outline=white,width=2);d.ellipse((47,15,62,30),outline=white,width=2)
  else:
   shell=variant=="ammo_shell";heavy=variant=="ammo_heavy"; xs=[26,43,60] if not heavy else [32,54]
   for x in xs:
    w=13 if shell or heavy else 10; y=22 if shell else 16 if variant in ("ammo_rifle","ammo_precision","ammo_heavy") else 28
    d.rounded_rectangle((x,y+10,x+w,67),radius=2,fill="#bdab75" if not shell else "#a55f4b",outline="#e6d4a1",width=1)
    poly(d,[(x,y+11),(x+w//2,y),(x+w,y+11)],"#d1cead");d.rectangle((x-1,62,x+w+1,67),fill="#e0c788")
 elif k in ("food","drink","medical","drug","valuable","misc"):
  v=variant.lower()
  if any(x in v for x in ("cash","marked_bills","wallet")):
   for j in [0,5,10]:d.rounded_rectangle((19+j,29+j,68+j,53+j),radius=2,fill="#789b79",outline=white,width=1)
   d.ellipse((39,39,60,59),outline="#d5e2c2",width=2);d.text((49,49),"$",anchor="mm",font=font,fill=white)
  elif "diamond" in v or "jewelry" in v:
   poly(d,[(23,34),(33,23),(63,23),(75,34),(48,67)],"#b9dace" if "diamond" in v else "#dfbf72");d.line((23,34,75,34),fill=white,width=2);d.line((33,23,48,67,63,23),fill=white,width=1)
  elif k=="drink":
   d.rounded_rectangle((33,25,63,69),radius=8,fill="#709eac",outline=white,width=2);d.rectangle((42,15,54,25),fill=gray);d.rectangle((34,40,62,53),fill="#b5dce0")
  elif any(x in v for x in ("adrenaline","antidote","injection","bullshark")):
   d.line((29,63,67,25),fill=white,width=3);poly(d,[(37,53),(31,47),(55,23),(65,33),(41,57)],"#83b6b7");d.line((56,21,68,33),fill=white,width=3)
  elif any(x in v for x in ("pills","manifestick","zombix","candy","meth","cocaine","heroin","weed")):
   d.rounded_rectangle((27,22,69,68),radius=5,fill="#6e8380",outline=white,width=2)
   for x,y in [(37,36),(55,36),(37,53),(55,53)]:d.ellipse((x-5,y-4,x+5,y+4),fill=c)
  elif "bandage" in v:
   d.rounded_rectangle((24,29,72,62),radius=9,fill="#b9ac8d",outline=white,width=2);d.rectangle((40,30,56,61),fill="#dbd0b5")
  elif k=="medical":
   d.rounded_rectangle((21,28,75,65),radius=5,fill="#8b605a",outline=white,width=2); d.rectangle((41,34,54,58),fill=white);d.rectangle((34,40,61,51),fill=white)
  elif k=="food":
   d.rounded_rectangle((24,28,72,64),radius=6,fill="#b6a06b",outline=white,width=2);d.rectangle((28,38,68,53),fill="#706a51");d.line((31,31,65,31),fill=white,width=1)
  elif "battery" in v:
   for x in (33,51):d.rounded_rectangle((x,22,x+12,67),radius=3,fill="#9c9f91",outline=white);d.rectangle((x+3,18,x+9,22),fill=white)
  elif "ammo" in v:
   d.rounded_rectangle((20,29,76,65),radius=3,fill="#77856c",outline=white,width=2);d.line((20,40,76,40),fill=white,width=2)
  else:
   d.rounded_rectangle((24,25,72,67),radius=5,fill="#748b82",outline=white,width=2);d.line((31,40,65,40),fill=white,width=2);d.line((31,52,58,52),fill=white,width=2)
 elif k=="eyes":
  for x in (19,53):d.rounded_rectangle((x,31,x+25,53),radius=6,fill="#5a7875",outline=white,width=2)
  d.line((44,38,53,38),fill=white,width=2)
 elif k=="head":
  d.pieslice((24,19,71,64),180,360,fill=gray,outline=white,width=2);d.ellipse((25,42,82,52),fill=gray,outline=white)
 elif k=="wrist":
  d.rounded_rectangle((40,13,56,70),radius=4,fill=gray);d.ellipse((31,25,65,59),fill="#36504d",outline=white,width=2);d.line((48,42,48,31),fill=white,width=2)
 elif k=="ears":
  d.arc((23,15,73,68),180,360,fill=white,width=4)
  for x in [22,61]:d.rounded_rectangle((x,38,x+13,66),radius=4,fill=gray,outline=white)
 elif k=="face":
  poly(d,[(25,26),(70,26),(77,47),(48,68),(19,47)],gray);d.line((26,43,70,43),fill=white,width=2)
 elif k=="neck":
  d.arc((22,14,74,65),0,180,fill=white,width=3);d.ellipse((43,59,53,69),fill=c)
 elif k=="socks":
  poly(d,[(36,15),(57,15),(57,48),(69,59),(65,69),(33,69),(30,60),(36,48)],gray)
 elif k=="outfit":
  poly(d,[(34,17),(62,17),(76,33),(65,43),(60,40),(59,70),(49,70),(48,48),(46,70),(35,70),(35,40),(30,43),(20,32)],gray)
 else:
  poly(d,[(34,19),(43,25),(53,25),(62,19),(78,34),(67,45),(60,39),(60,68),(36,68),(36,39),(28,45),(18,34)],gray)
 return im
def save(name,k,v="",tag="",seed=""):
 icon(k,v,tag,seed).save(out/(name+'.png'),optimize=True)
for k in ['throw','utility','head','eyes','wrist','ears','face','neck','socks','outfit','other','misc','drug','valuable','cash']:
 save(k,'misc' if k=='cash' else k,k)
for n in ['ammo_side','ammo_revolver','ammo_smg','ammo_shell','ammo_rifle','ammo_precision','ammo_heavy','ammo_throw']:
 save(n,'ammo',n)
for id,label,k in supply:save('s_'+id,k,id,seed=id)
for label,k,name in native:save('n_'+name,k,name,seed=name)
for h,k,cat,ordinal,label in weapons:save('w'+h.upper(),k,cat+'|'+label,h[-4:],h)
# Known wardrobe hashes receive individual neutral illustrative category thumbnails.
# We lack per-hash meshes/colour metadata, so category silhouette + identity tag is honest.
for h,k in clothes:save('c'+h.upper(),k,'',h[-4:],h)
print(f"Generated {len(clothes)} clothing, {len(weapons)} weapon, {len(supply)} supply, {len(native)} native-item icons + categories/ammo")
# Small contact sheet of representative generated art for review.
names=['wC24E18BF','w82ACE2D4','w517AB3F0','w25EAE03C','ammo_shell','ammo_rifle','ammo_side','ammo_heavy','s_medkit','s_bandage','s_adrenaline','s_diamond','s_ration','s_water','s_marked_bills','s_ammo_cache','head','eyes','wrist','cash']
im=Image.new('RGB',(5*128,4*132),'#121c1d');d=ImageDraw.Draw(im)
for i,n in enumerate(names):
 x=i%5*128;y=i//5*132;im.paste(Image.open(out/(n+'.png')),(x+16,y+7));d.text((x+64,y+113),n.replace('s_','').replace('ammo_','ammo '),anchor='mm',fill='#d3e1da',font=font)
im.save(root/'docs/item-icon-preview.png')
