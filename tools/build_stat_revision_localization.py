"""1.7.6: generate only new character telemetry/navigation label artwork and glyph coverage."""
from pathlib import Path
import re,json
from PIL import Image,ImageDraw,ImageFont
from fontTools.ttLib import TTFont
from fontTools import subset
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
asset=root/'scripts/fieldkit_assets/fonts'
fontpath='/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
settings=lib/'fieldkit_settings.luau';s=settings.read_text()
hant=lib/'fieldkit_hant.luau';h=hant.read_text()
rows=[v.split('|') for v in s[s.index('Health cap requested|'):s.index('Equip or unlock items to populate|')].splitlines()]
keys={v[0].upper() for v in rows}
hs={k:(a,b) for k,a,b in re.findall(r'H.words\["([^"]+)"\]=\{"([^"]+)","([^"]+)"\}',h) if k in keys}
q=lambda v:json.dumps(v,ensure_ascii=False)
def raster(name,v,face):
    font=ImageFont.truetype(fontpath,32,index=face);l,t,r,b=font.getbbox(v);w=r-l+4;hh=b-t+4
    im=Image.new('RGBA',(w,hh));ImageDraw.Draw(im).text((2-l,2-t),v,font=font,fill='white')
    im.save(asset/name,optimize=True);return w,hh
def extend(fname,face,values):
    path=asset/fname;old=set(TTFont(path).getBestCmap())
    new=old|{ord(c) for v in values for c in v}
    f=TTFont(fontpath,fontNumber=face);cov=set(f.getBestCmap());o=subset.Options();o.name_IDs=['*'];o.name_legacy=True;o.name_languages=['*']
    sub=subset.Subsetter(options=o);sub.populate(unicodes=new&cov);sub.subset(f);f.save(path)
    assert old<=set(TTFont(path).getBestCmap())
values=set(v for r in rows for v in (r[1],r[-1]))
known=set(re.findall(r' \["([^"]+)"\]=\{\d+,\d+,\d+\},',s))
i=max(int(p.stem.split('_')[-1]) for p in asset.glob('label_*.png'))
lines=[]
for v in sorted(values-known):
    i+=1;w,hh=raster(f'label_{i:04d}.png',v,2);lines.append(f' [{q(v)}]={{{i},{w},{hh}}},')
s=s.replace('\n}\nlocal fonts={}','\n'+'\n'.join(lines)+'\n}\nlocal fonts={}')
settings.write_text(s);extend('FieldKitSans.otf',2,values)
lines=[]
for idx,(region,face) in enumerate((('TW',3),('HK',4)),1):
    vals=sorted({v[idx-1] for v in hs.values()})
    for j,v in enumerate(vals,1):
        name=f'stat176_{region}_{j:02d}.png';w,hh=raster(name,v,face);lines.append(f'H.art[{idx}][{q(v)}]={{{q(name)},{w},{hh}}}')
    extend(f'FieldKitSans{region}.otf',face,vals)
hant.write_text(h.replace('return H\n','\n'.join(lines)+'\nreturn H\n'))
print(f'New localized stat phrases: {len(rows)}; exact artwork and all three regional font subsets')
