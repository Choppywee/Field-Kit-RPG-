"""Generate region-specific label images and extend OFL glyph coverage."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont
from fontTools import subset
import json
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
asset=root/'scripts/fieldkit_assets/fonts'
source=lib/'fieldkit_locale180.luau'
rows=[x.split('\t') for x in source.read_text().split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()]
assert all(len(x)==8 for x in rows),[x for x in rows if len(x)!=8]
fontpath='/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
q=lambda v:json.dumps(v,ensure_ascii=False)
lines=['-- Generated localized label images; OFL font license in shared assets.','return {']
for lang in range(2,9):
    face=3 if lang==7 else 4 if lang==8 else 2
    font=ImageFont.truetype(fontpath,32,index=face)
    vals=sorted({r[lang-1] for r in rows if '{' not in r[0] and any(ord(c)>127 for c in r[lang-1])})
    lines.append(f'[{lang}]={{')
    for i,v in enumerate(vals,1):
        name=f'locale181_{lang}_{i:03}.png'
        l,t,r,b=font.getbbox(v);w,h=r-l+4,b-t+4
        im=Image.new('RGBA',(w,h));ImageDraw.Draw(im).text((2-l,2-t),v,font=font,fill='white')
        im.save(asset/name,optimize=True)
        lines.append(f'[{q(v)}]={{{q(name)},{w},{h}}},')
    lines.append('},')
lines.append('}')
(lib/'fieldkit_locale180_art.luau').write_text('\n'.join(lines)+'\n')
for fname,face,cols in [('FieldKitSans.otf',2,[1,2,3,4,5]),('FieldKitSansTW.otf',3,[6]),('FieldKitSansHK.otf',4,[7])]:
    path=asset/fname;old=set(TTFont(path).getBestCmap())
    new=old|{ord(c) for r in rows for col in cols for c in r[col]}
    f=TTFont(fontpath,fontNumber=face);cov=set(f.getBestCmap());o=subset.Options();o.name_IDs=['*'];o.name_legacy=True;o.name_languages=['*']
    assert new<=cov,new-cov
    sub=subset.Subsetter(options=o);sub.populate(unicodes=new);sub.subset(f);f.save(path)
    assert new<=set(TTFont(path).getBestCmap())
    print(fname,len(old),len(new))
print(f'{len(rows)} phrases and {len(list(asset.glob("locale181_*.png")))} label images')
