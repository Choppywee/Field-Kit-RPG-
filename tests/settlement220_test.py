from pathlib import Path
from PIL import Image
import copy,sys,json,re
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
rows=[]
for name in ('settlement_locale220.tsv','settlement_batch220.tsv'):
 rows.extend(r.split('\t') for r in (root/'tools'/name).read_text().splitlines())
exp={r.split('\t')[0].upper():r.split('\t') for r in (lib/'fieldkit_locale180.luau').read_text().split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()}
ko=dict(r.split('\t') for r in (root/'tools/locale_ko.tsv').read_text().splitlines())
for r in rows:assert len(r)==9 and all(r) and exp[r[0].upper()]==r[:8] and ko[r[0].upper()]==r[8],r
screen=(lib/'fieldkit_screen.luau').read_text()
settings=(lib/'fieldkit_settings.luau').read_text()
tabs=re.findall(r'\{id="([^"]+)",label="[^"]+"',screen)
assert len(tabs)==20 and all('"tab_'+tab+'"' in settings for tab in tabs if tab!='settings') and '"tab_settings"' not in settings
assert 'Settings.Toggle.draw' in settings
for name in ('settlers','territory','factions','tabs'):
 with Image.open(root/'docs'/f'{name}-220-preview.png') as im:assert im.size==(1600,900)
sys.path.insert(0,str(root/'tools'))
import prepare_addons as compiler
maps=compiler.glyphs(root);raw=compiler.read_json(root/'addons/examples/settlement-support.json')
parsed=compiler.validate(raw,maps)
assert {r['destination'] for r in parsed['recipes']}=={'farm','settlement'}
assert compiler.compile_registry(root)[0]==(root/compiler.REGISTRY).read_bytes()
for dest,output in [('script',{'food':1}),('farm',{'medkit':1}),('settlement',{'cash':1}),('settlement',{'water':100}),('farm',{'seeds':3})]:
 m=copy.deepcopy(raw);m['recipes'][0]['destination']=dest;m['recipes'][0]['output']=output
 try:compiler.validate(m,maps)
 except ValueError:pass
 else:raise AssertionError((dest,output))
print(f'PASS 2.2.0 localization and preview: {len(rows)} new nine-language labels, all 19 tab switches, four actual mock screens, two approved add-on destinations and strict legacy-compatible compiler')
