from pathlib import Path
from PIL import Image
import re
root=Path(__file__).resolve().parents[1]
lib=root/'packages/fieldkit_inventory/scripts/lib'
art=root/'scripts/fieldkit_assets/settlement'
files=list(art.glob('farm_*.png'))
assert len(files)==26
assert len({p.read_bytes() for p in files})==26
for p in files:
    with Image.open(p) as im:
        assert im.size==(112,112) and im.mode=='RGB',p
        im.verify()
source=(lib/'fieldkit_locale180.luau').read_text()
actual={r.split('\t')[0].upper():r.split('\t') for r in source.split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()}
rows=[r.split('\t') for r in (root/'tools/farm_locale190.tsv').read_text().splitlines()]
for r in rows:
    assert r[0].upper() in actual, r[0]
    assert len(r)==8 and all(r),r
    assert all(sorted(re.findall(r'\{\d+\}',r[0]))==sorted(re.findall(r'\{\d+\}',v)) for v in r)
ui=(lib/'fieldkit_farm_ui.luau').read_text()
for n in re.findall(r'cb\.notice\("([^"]+)"\)',ui):
    assert n.upper() in actual,n
for n in re.findall(r'cb\.commit\(n,"([^"]+)"\)',ui):
    assert n.upper() in actual,n
print(f'PASS 1.9 farm art: {len(files)} unique 112px sprites; {len(rows)} eight-language keys, templates and direct status messages')
