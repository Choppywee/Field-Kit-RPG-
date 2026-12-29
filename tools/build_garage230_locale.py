from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from fontTools.ttLib import TTFont
from fontTools import subset
import json,re,subprocess,sys
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
asset=root/'scripts/fieldkit_assets/fonts'
rows=[x.split('\t') for x in (root/'tools/garage_locale230.tsv').read_text().splitlines()]
fontpath='/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
q=lambda x:json.dumps(x,ensure_ascii=False)
# Append new labels using distinct names to preserve older paths and pixels.
p=lib/'fieldkit_locale180_art.luau';s=p.read_text()
for lang in range(2,9):
 face=3 if lang==7 else 4 if lang==8 else 2
 font=ImageFont.truetype(fontpath,32,index=face)
 pattern=r'(\['+str(lang)+r'\]=\{\n)(.*?)(\n\},)'
 match=re.search(pattern,s,re.S);body=match[2]
 for i,r in enumerate(rows):
  v=r[lang-1]
  if "{1}" in r[0]:continue
  if not any(ord(c)>127 for c in v) or q(v)+'=' in body or '['+q(v)+']=' in body:continue
  name=f'garage230_{lang}_{i:02}.png'
  l,t,rr,b=font.getbbox(v);w,h=rr-l+4,b-t+4
  im=Image.new('RGBA',(w,h));ImageDraw.Draw(im).text((2-l,2-t),v,font=font,fill='white');im.save(asset/name,optimize=True)
  body+='\n['+q(v)+']={'+q(name)+f',{w},{h}'+'},'
 s=s[:match.start(2)]+body+s[match.end(2):]
p.write_text(s)
for fn,face,cols in [('FieldKitSans.otf',2,range(1,6)),('FieldKitSansTW.otf',3,[6]),('FieldKitSansHK.otf',4,[7]),('FieldKitSansKO.otf',1,[8])]:
 path=asset/fn;old=set(TTFont(path).getBestCmap());new=old|{ord(c) for r in rows for col in cols for c in r[col]}
 if new==old:continue
 f=TTFont(fontpath,fontNumber=face);assert new<=set(f.getBestCmap());o=subset.Options();o.name_IDs=['*'];o.name_legacy=True;o.name_languages=['*']
 sub=subset.Subsetter(options=o);sub.populate(unicodes=new);sub.subset(f);f.save(path)
# Append Korean raster entries without renumbering existing assets.
p=lib/'fieldkit_ko_art.luau';s=p.read_text();font=ImageFont.truetype(fontpath,32,index=1)
for i,r in enumerate(rows):
 v=r[8]
 if "{1}" in r[0]:continue
 if '['+q(v)+']=' in s or not any(ord(c)>127 for c in v):continue
 name=f'garage230_9_{i:02}.png';l,t,rr,b=font.getbbox(v);w,h=rr-l+4,b-t+4
 im=Image.new('RGBA',(w,h));ImageDraw.Draw(im).text((2-l,2-t),v,font=font,fill='white');im.save(asset/name,optimize=True)
 s=s.rstrip()[:-1]+'['+q(v)+']={'+q(name)+f',{w},{h}'+'},\n}\n'
p.write_text(s)
p=lib/'fieldkit_ko.luau';s=p.read_text()
p.write_text(s.rstrip()[:-1]+''.join('['+q(r[0].upper())+']='+q(r[8])+',\n' for r in rows if '['+q(r[0].upper())+']=' not in s)+'}\n')
subprocess.run([sys.executable,root/'tools/build_cjk_glyphs.py'],check=True)
# Only new Korean glyphs need to be appended, leaving prior bitmaps unchanged.
p=lib/'fieldkit_glyphs_ko.luau';s=p.read_text();old=set(map(int,re.findall(r'\[(\d+)\]=',s)))
font=ImageFont.truetype(str(asset/'FieldKitSansKO.otf'),20)
lines=[]
for cp in sorted(set(TTFont(asset/'FieldKitSansKO.otf').getBestCmap())-old):
 ch=chr(cp);im=Image.new('L',(24,24));ImageDraw.Draw(im).text((1,19),ch,font=font,fill=255,anchor='ls')
 advance=max(1,min(24,round(font.getlength(ch))))
 data=f'{advance:02x}'+''.join(f'{sum((im.getpixel((x,y))>=80) << (23-x) for x in range(24)):06x}' for y in range(24))
 lines.append(f'[{cp}]="{data}",')
p.write_text(s.rstrip()[:-1]+'\n'.join(lines)+'\n}\n')
print('Added',len(rows),'nine-language garage labels; old raster files preserved')
