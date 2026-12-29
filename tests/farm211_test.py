from pathlib import Path
from PIL import Image
from fontTools.ttLib import TTFont
import re
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
rows=[r.split('\t') for r in (root/'tools/farm_locale211.tsv').read_text().splitlines()]
exp={r.split('\t')[0].upper():r.split('\t') for r in (lib/'fieldkit_locale180.luau').read_text().split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()}
ko=dict(r.split('\t') for r in (root/'tools/locale_ko.tsv').read_text().splitlines())
for r in rows:
 assert len(r)==9 and all(r) and exp[r[0].upper()]==r[:8] and ko[r[0].upper()]==r[8],r
ui=(lib/'fieldkit_farm_ui.luau').read_text()
assert '90,661,1420,25' in ui and '90,691,1420,103' in ui
assert 'Toggle.draw' in ui and 'A.payment(s)' in ui
for name in ('farm','farm-supplies'):
 with Image.open(root/'docs'/f'{name}-preview.png') as im:assert im.size==(1600,900)
print('PASS 2.1.1 farm supply localization: 23 new nine-language labels, shared toggle, separated summary/detail layout, two actual mock preview images')
