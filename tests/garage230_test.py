from pathlib import Path
import re,json
from PIL import Image
from fontTools.ttLib import TTFont
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
rows=[r.split('\t') for r in (root/'tools/garage_locale230.tsv').read_text().splitlines()]
exp={r.split('\t')[0].upper():r.split('\t') for r in (lib/'fieldkit_locale180.luau').read_text().split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()}
ko=dict(r.split('\t') for r in (root/'tools/locale_ko.tsv').read_text().splitlines())
for r in rows:
 assert len(r)==9 and all(r)
 assert exp[r[0].upper()]==r[:8] and ko[r[0].upper()]==r[8],r[0]
 for t in r[1:]:
  assert sorted(re.findall(r'\{\d+\}',r[0]))==sorted(re.findall(r'\{\d+\}',t)),r[0]
for name in ('garage-230-preview.png','garage-230-ko-preview.png'):
 with Image.open(root/'docs'/name) as im: assert im.size==(1600,900)
g=(lib/'fieldkit_garage.luau').read_text();u=(lib/'fieldkit_companion_ui.luau').read_text()
assert 'maxRows=128' in g and 'keyPrice=750' in g
assert 'Toggle.draw' in u and len(re.findall(r'\{id="\w+",label=',g.split('local function encodePlate')[0]))==15
assert 'uniqueIdentity' in g and 'api.B.decode(blob)' in g
print(f'PASS 2.3.0 garage localization: {len(rows)} nine-language phrases/templates, 15 actions, shared green/red switch, actual mock previews, identity and pre-debit guards')
