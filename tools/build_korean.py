"""Bake Korean dictionary, static labels and font-independent glyph fallback.
Uses the installed OFL Noto Sans CJK Korean face, never alters older locale assets.
"""
from pathlib import Path
import json,re
from PIL import Image,ImageDraw,ImageFont
from fontTools import subset
from fontTools.ttLib import TTFont
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
assets=root/'scripts/fieldkit_assets/fonts'
rows=[line.split('\t') for line in (root/'tools/locale_ko.tsv').read_text().splitlines()]
assert all(len(r)==2 and r[0] and r[1] for r in rows)
assert len({r[0] for r in rows})==len(rows)
q=lambda t:json.dumps(t,ensure_ascii=False)
words=['-- Generated Korean (ko-KR) dictionary. English keys are unchanged.','return {']
words += ['['+q(k)+']='+q(v)+',' for k,v in rows]
words+=['}']
(lib/'fieldkit_ko.luau').write_text('\n'.join(words)+'\n')
fontpath='/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
face=1
f=TTFont(fontpath,fontNumber=face)
cov=set(f.getBestCmap())
chars=set(range(32,127))|{ord(c) for _,v in rows for c in v}
assert chars<=cov,chars-cov
o=subset.Options();o.name_IDs=['*'];o.name_legacy=True;o.name_languages=['*']
sub=subset.Subsetter(options=o);sub.populate(unicodes=chars);sub.subset(f);f.save(assets/'FieldKitSansKO.otf')
# Pre-render static text; numeric/dynamic phrases use the same bitmap glyphs.
font=ImageFont.truetype(fontpath,32,index=face)
m=['-- Korean fast-path label raster registry.','return {']
for i,s in enumerate(sorted({v for _,v in rows if re.search(r'[^\x00-\x7f]',v) and not re.search(r'\{\d+\}',v)}),1):
 name=f'locale_ko_{i:04}.png'
 l,t,r,b=font.getbbox(s);w,h=r-l+4,b-t+4
 im=Image.new('RGBA',(w,h));ImageDraw.Draw(im).text((2-l,2-t),s,font=font,fill='white')
 im.save(assets/name,optimize=True)
 m.append('['+q(s)+']={'+q(name)+f',{w},{h}'+'},')
m.append('}');(lib/'fieldkit_ko_art.luau').write_text('\n'.join(m)+'\n')
# Same 24 x 24 encoding as the existing CJK font-independent fallback.
font=ImageFont.truetype(str(assets/'FieldKitSansKO.otf'),20)
g=['-- Generated bitmap glyphs from OFL Noto Sans CJK Korean subset.','return {']
for cp in sorted(chars):
 ch=chr(cp);im=Image.new('L',(24,24));ImageDraw.Draw(im).text((1,19),ch,font=font,fill=255,anchor='ls')
 advance=max(1,min(24,round(font.getlength(ch))))
 data=f'{advance:02x}'+''.join(f'{sum((im.getpixel((x,y))>=80) << (23-x) for x in range(24)):06x}' for y in range(24))
 g.append(f'[{cp}]="{data}",')
g.append('}');(lib/'fieldkit_glyphs_ko.luau').write_text('\n'.join(g)+'\n')
for name in ('fieldkit_ko','fieldkit_ko_art','fieldkit_glyphs_ko'):
 p=lib/(name+'.luau');assert p.stat().st_size<=262144,(name,p.stat().st_size)
print(f'{len(rows)} phrases, {len(m)-3} Korean raster labels, {len(chars)} glyphs')
