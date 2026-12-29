from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[1]
art=root/'scripts/fieldkit_assets/settlement'
portraits=sorted(art.glob('portrait_*.png'));icons=sorted(art.glob('icon_*.png'))
assert len(portraits)==32 and len(icons)==26
assert len({p.read_bytes() for p in portraits})==32
for p in portraits+icons:
    with Image.open(p) as im:
        assert im.size==((96,96) if p in portraits else (64,64)),p
        assert im.mode in ('RGB','RGBA','P'),p
source=(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_locale180.luau').read_text()
rows={s.split('\t')[0]:s.split('\t') for s in source.split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()}
for k in ('Karma HUD','Show the bottom karma bar without changing karma progression.','ATTACK','DEFENSE','EQUIPMENT','ASSIGNMENT','Recruit loyalty unavailable; no charge','GLOBAL WEAPON POWERS','MAX LEVEL','STAT SHEET','Damage multiplier','UP / DOWN SELECT  |  LEFT / RIGHT RANK  |  ENTER / A TOGGLE  |  Q / E OR LT / RT WORKSHOP'):
    assert len(rows[k])==8 and len(set(rows[k][:6]))>=4,k
print('PASS settlement/companion original portrait and icon registry, dimensions, unique portraits and eight-language new UI/loyalty keys')
