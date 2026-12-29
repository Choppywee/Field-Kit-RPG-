from pathlib import Path
import re
from fontTools.ttLib import TTFont
from PIL import Image
root=Path(__file__).resolve().parents[1]
fontdir=root/'scripts/fieldkit_assets/fonts'
s=(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_settings.luau').read_text()
mapping=re.findall(r'\["([^"]+)"\]=\{(\d+),(\d+),(\d+)\}',s)
assert len({r[0] for r in mapping})==len(mapping)
for name,i,w,h in mapping:
    with Image.open(fontdir/f'label_{int(i):04d}.png') as img:
        assert img.size==(int(w),int(h)),name
c=TTFont(fontdir/'FieldKitSans.otf').getBestCmap()
missing=set()
for line in s.splitlines():
    if line.count('|')!=5:continue
    row=line.split('|')
    missing.update(x for x in row[1]+row[-1] if ord(x)>127 and ord(x) not in c)
assert not missing,missing
assert all(ord(x) in c for x in '树俄罗斯简体中文ЁёЙйЩщЪъ')
assert (fontdir/'LICENSE.txt').is_file()
ps=(root/'installer/FieldKit_Setup.ps1').read_bytes()
assert ps.startswith(b'\xef\xbb\xbf')
assert all(x in ps.decode('utf-8-sig') for x in ['简体中文','Русский',"'zh-CN'=2","'ru'=6","'zh-Hans'=2","'zh-Hant-TW'=7","'zh-Hant-HK'=8"])
print(f'PASS {len(mapping)} localized raster dimensions; {len(c)} glyphs; all translated Chinese/Russian characters; installer UTF-8 BOM and eight languages')

h=(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_hant.luau').read_text()
for i,reg in ((1,'TW'),(2,'HK')):
    cmap=TTFont(fontdir/f'FieldKitSans{reg}.otf').getBestCmap()
    art=re.findall(r'H\.art\['+str(i)+r'\]\["([^"]+)"\]=\{"([^"]+)",(\d+),(\d+)\}',h)
    assert len(art)>400
    for phrase,name,w,height in art:
        with Image.open(fontdir/name) as im:assert im.size==(int(w),int(height))
        assert all(ord(ch) in cmap for ch in phrase),phrase
    print(f'PASS {reg}: {len(art)} localized images and region-specific font coverage')
new=s.split('local newWords=')[1].split('local function localized')[0]
for suffix,cols in [('',[1,5]),('TW',[6]),('HK',[7])]:
    cmap=TTFont(fontdir/f'FieldKitSans{suffix}.otf').getBestCmap()
    for line in new.splitlines():
        if line.startswith(' ['):
            fields=re.findall(r'"([^"]+)"',line)
            for col in cols:
                assert all(ord(c) in cmap for c in fields[col+1]),fields[col+1]
for name,region in [('sc',''),('tw','TW'),('hk','HK')]:
    source=(root/f'packages/fieldkit_inventory/scripts/lib/fieldkit_glyphs_{name}.luau').read_text()
    points={int(cp) for cp,data in re.findall(r'\[(\d+)\]="([0-9a-f]{146})",',source)}
    cmap=TTFont(fontdir/f'FieldKitSans{region}.otf').getBestCmap()
    assert points=={cp for cp in cmap if cp>=32 and cp!=127}
    assert len(source.encode())<262144
print('PASS every bundled font glyph encoded for atlas-independent rendering; added battery and control labels covered')
