"""Original FieldKit equipment glyph artwork, no third-party game artwork."""
from pathlib import Path
from PIL import Image, ImageDraw
target=Path(__file__).resolve().parents[1]/'scripts/fieldkit_assets/items'
for name,kind,metal,stone in [
 ('skyfall','boot','#53706f','#ffc45f'),('gravitas','boot','#556376','#b38aec'),('seraph','boot','#b9c6c4','#64e8db'),
 ('covenant_signet','ring','#c6a568','#58f5d2'),('covenant_seal','ring','#e4ce98','#92d6ae'),
 ('eternal_pendant','pendant','#d9ba7c','#62edc8'),('obsidian_vow','ring','#758b9b','#b06fff'),
 ('void_circuit','ring','#9ca6af','#55cbee'),('lazarus_reliquary','pendant','#78929b','#bb7aff')]:
 im=Image.new('RGBA',(384,384));d=ImageDraw.Draw(im)
 # Each piece has an independent outline and tier-colored core.
 if kind=='boot':
  shape=[(121,49),(243,49),(253,176),(300,209),(336,226),(345,273),(311,297),(83,297),(62,274),(76,238),(99,179)]
  d.polygon(shape,fill='#18252d',outline=metal,width=13)
  d.line([(82,267),(333,267)],fill=stone,width=13)
  for y in [95,129,163,196]:d.line([(130,y),(235,y+12)],fill=metal,width=12)
  d.polygon([(105,213),(146,177),(175,208),(140,246)],fill=stone)
 elif kind=='ring':
  d.ellipse((86,97,298,330),fill=metal,outline='#e7e8e2',width=5)
  d.ellipse((113,125,271,305),fill=(0,0,0,0))
  d.polygon([(124,100),(151,57),(233,57),(260,100),(230,140),(154,140)],fill='#243039',outline=metal,width=12)
  d.polygon([(153,96),(173,74),(211,74),(231,96),(209,124),(175,124)],fill=stone)
  d.line([(171,75),(209,124)],fill='#f4ffff',width=3)
 else:
  d.arc((63,26,321,281),0,180,fill=metal,width=13)
  d.arc((63,26,321,281),180,360,fill=metal,width=8)
  d.polygon([(192,190),(249,237),(192,335),(135,237)],fill='#263840',outline=metal,width=13)
  d.polygon([(192,214),(227,243),(192,303),(157,243)],fill=stone)
  d.line([(192,214),(192,303)],fill='#e0f9f6',width=4)
 im.resize((192,192),Image.Resampling.LANCZOS).save(target/(name+'.png'),optimize=True)
