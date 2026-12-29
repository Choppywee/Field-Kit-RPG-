"""Validate added Korean dictionary and shared assets without touching old locales."""
from pathlib import Path
import json,re,copy,sys
from PIL import Image
from fontTools.ttLib import TTFont
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
assets=root/'scripts/fieldkit_assets/fonts'
rows=dict(x.split('\t') for x in (root/'tools/locale_ko.tsv').read_text().splitlines())
assert len(rows)>=1800
s=(lib/'fieldkit_settings.luau').read_text()
base=s.split('for row in ([[\n',1)[1].split('\n]]):gmatch',1)[0].splitlines()
exp=(lib/'fieldkit_locale180.luau').read_text().split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()
keys={x.split('|')[0].upper() for x in base}|{x.split('\t')[0].upper() for x in exp}
assert keys<=rows.keys(),keys-rows.keys()
for key,value in rows.items():
 assert sorted(re.findall(r'\{\d+\}',key))==sorted(re.findall(r'\{\d+\}',value)),key
words={json.loads(k):json.loads(v) for k,v in re.findall(r'\[("(?:[^"\\]|\\.)*")\]=("(?:[^"\\]|\\.)*"),',(lib/'fieldkit_ko.luau').read_text())}
assert words==rows
glyphs=set(map(int,re.findall(r'\[(\d+)\]=',(lib/'fieldkit_glyphs_ko.luau').read_text())))
font=set(TTFont(assets/'FieldKitSansKO.otf').getBestCmap())
assert glyphs<=font and all(ord(c) in glyphs for v in rows.values() for c in v)
art={}
for label,name,w,h in re.findall(r'\[("(?:[^"\\]|\\.)*")\]=\{"([^"]+)",(\d+),(\d+)\}',(lib/'fieldkit_ko_art.luau').read_text()):
 label=json.loads(label);art[label]=name
 with Image.open(assets/name) as im:
  assert im.size==(int(w),int(h)) and im.mode=='RGBA';im.verify()
assert set(art)=={v for v in rows.values() if any(ord(c)>127 for c in v) and not re.search(r'\{\d+\}',v)}
assert len(art)>1500
# Existing sample and 8-locale registry remain exactly byte compatible.
sys.path.insert(0,str(root/'tools'))
import prepare_addons as compiler
maps=compiler.glyphs(root)
raw=compiler.read_json(root/'addons/supply_workshop.json')
old=compiler.validate(raw,maps)
assert len(old['name'])==8 and compiler.compile_registry(root)[0]==(root/compiler.REGISTRY).read_bytes()
custom=copy.deepcopy(raw);custom['name']['ko-KR']='보급품 작업장';custom['description']['ko-KR']='보급품 제작';custom['recipes'][0]['name']['ko-KR']='구급상자 제작'
new=compiler.validate(custom,maps);assert len(new['name'])==9 and new['name'][8]=='보급품 작업장' and old['fingerprint']!=new['fingerprint']
custom['name']['ko-KR']='🦄'
try:compiler.validate(custom,maps)
except ValueError:pass
else:raise AssertionError('unchecked Korean glyph accepted')
ps=(root/'installer/FieldKit_Setup.ps1').read_bytes();assert ps.startswith(b'\xef\xbb\xbf')
assert all(x in ps.decode('utf-8-sig') for x in ('한국어',"'ko-KR'=9","'ko'=9","^[0-9]$","[1-9]:[a-f0-9]"))
print(f'PASS 2.1 Korean source: {len(keys)} existing keys + {len(rows)-len(keys)} additional entries, {len(art)} raster labels, {len(glyphs)} glyphs, installer choices and backward-compatible optional add-on localization')
