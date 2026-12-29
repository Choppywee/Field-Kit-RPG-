"""Bake missing Chinese/Russian main and settings tab labels with bundled font."""
from pathlib import Path
import re
from PIL import Image,ImageDraw,ImageFont
root=Path(__file__).resolve().parents[1]; lib=root/'packages/fieldkit_inventory/scripts/lib'
p=lib/'fieldkit_settings.luau'
s=p.read_text()
# New major tabs now have exact localized titles in all six languages.
anchor='CONTRACTS|合约|AUFTRÄGE|CONTRATOS|CONTRATS|КОНТРАКТЫ'
if 'RESEARCH|研究|' not in s:
 s=s.replace(anchor,anchor+'\nRESEARCH|研究|FORSCHUNG|INVESTIGACIÓN|RECHERCHE|Исследования\nIMPLANTS|植入体|IMPLANTATE|IMPLANTES|IMPLANTS|Импланты')
titles=re.findall(r'label="([^"]+)",color=', (lib/'fieldkit_screen.luau').read_text())
titles+=re.findall(r'"([A-Z]+)"',re.search(r'S.pages=\{[^\n]+',s)[0])
rows={line.split('|')[0].upper():line.split('|') for line in s.splitlines() if line.count('|')==5}
known=set(re.findall(r'\["([^"]+)"\]=\{\d+,\d+,\d+\}',s))
i=max(map(int,re.findall(r'\["[^"]+"\]=\{(\d+),\d+,\d+\}',s)))
fontdir=root/'scripts/fieldkit_assets/fonts';font=ImageFont.truetype(str(fontdir/'FieldKitSans.otf'),32)
new=[]
for title in titles:
 row=rows.get(title)
 if not row: continue
 for v in (row[1],row[5]):
  if v in known or v.isascii(): continue
  i+=1;known.add(v)
  l,t,r,b=font.getbbox(v);w=r-l+4;h=b-t+4
  im=Image.new('RGBA',(w,h));ImageDraw.Draw(im).text((2-l,2-t),v,font=font,fill=(255,255,255,255));im.save(fontdir/f'label_{i:04d}.png',optimize=True)
  new.append(f' ["{v}"]={{{i},{w},{h}}},')
if new:s=s.replace('\n}\nlocal fonts={}', '\n'+'\n'.join(new)+'\n}\nlocal fonts={}',1)
p.write_text(s)
print(f'{len(new)} new fixed-raster tab labels')
