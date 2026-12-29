"""Validate the entire 1.8 expansion translation table and generated assets."""
from pathlib import Path
from PIL import Image
from fontTools.ttLib import TTFont
import re
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
assets=root/'scripts/fieldkit_assets/fonts'
source=(lib/'fieldkit_locale180.luau').read_text()
rows=[line.split('\t') for line in source.split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()]
assert len(rows)>=200
glyphmaps={i:set(TTFont(assets/('FieldKitSansTW.otf' if i==7 else 'FieldKitSansHK.otf' if i==8 else 'FieldKitSans.otf')).getBestCmap()) for i in range(2,9)}
images=set()
for row in rows:
    assert len(row)==8 and all(x.strip() for x in row),row
    for col,t in enumerate(row[1:],2):
        assert sorted(re.findall(r'\{\d+\}',row[0]))==sorted(re.findall(r'\{\d+\}',t)),(col,row)
        assert {ord(x) for x in t}<=glyphmaps[col],(col,t)
        if '{' not in row[0] and any(ord(c)>127 for c in t):images.add((col,t))
art=(lib/'fieldkit_locale180_art.luau').read_text()
count=0
for lang,entries in re.findall(r'\[(\d+)\]=\{\n(.*?)\n\},',art,re.S):
    for t,name,w,h in re.findall(r'\["([^"]+)"\]=\{"([^"]+)",(\d+),(\d+)\},',entries):
        assert (int(lang),t) in images,(lang,t)
        with Image.open(assets/name) as im:assert im.size==(int(w),int(h))
        count+=1;images.remove((int(lang),t))
assert not images,images
# Verify every direct notification from the new module and all shared role and facility keys.
keys={r[0] for r in rows}
for file in ('fieldkit_colony_ui.luau','fieldkit_expedition.luau'):
    s=(lib/file).read_text()
    for notice in re.findall(r'cb\.notice\("([^"]+)"\)',s):assert notice in keys,(file,notice)
for key in ('FIELDKIT / BUCK ME BANK','FIELDKIT / BASE OF OPERATIONS','FIELDKIT / COMPANION COMMAND','FIELDKIT / PARTY / EXPEDITION','Scavenging','Settlement defense','Medical support','Reconnaissance','Supply transportation','Housing','Food production','Water supply','Heating','Medical care','Radiation protection','Training','Fortifications'):
    assert key in keys,key
assert next(r for r in rows if r[0]=='SURVIVORS')[6]!=next(r for r in rows if r[0]=='SURVIVORS')[7]
print(f'PASS 1.8.1 localization table: {len(rows)} keys, {len(rows)*7} non-English entries, {count} label images, all placeholders and glyphs verified')
