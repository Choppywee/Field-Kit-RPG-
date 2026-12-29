"""Expand existing OFL Noto Sans SC subset for all shipped locale strings.
Preserve earlier glyphs; do not ship a full CJK font or an oversized atlas.
"""
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools import subset
root=Path(__file__).resolve().parents[1]
target=root/'scripts/fieldkit_assets/fonts/FieldKitSans.otf'
old=TTFont(target)
chars=set(old.getBestCmap())
settings=(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_settings.luau').read_text()
rows=[line.split('|') for line in settings.splitlines() if line.count('|')==5 and not line.startswith(' ')]
for row in rows:
    chars.update(map(ord,row[1]+' '+row[-1]))
chars.update(range(0x20,0x7f))
chars.update(map(ord,"简体中文俄罗斯中国美国英语德语法语西班牙语俄语新加坡（／）"))
chars.update(range(0x400,0x500))
chars.update(range(0x3000,0x3040))
chars.update(range(0xff00,0xffef))
font=TTFont('/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',fontNumber=2)
coverage=set(font.getBestCmap())
opt=subset.Options()
opt.name_IDs=['*']; opt.name_legacy=True; opt.name_languages=['*']
sub=subset.Subsetter(options=opt)
sub.populate(unicodes=chars & coverage)
sub.subset(font)
font.save(target)
new=set(TTFont(target).getBestCmap())
assert set(old.getBestCmap())<=new
required={ord(c) for r in rows for c in r[1]+r[-1]} & coverage
assert required<=new
print(f'Font glyph coverage {len(old.getBestCmap())} -> {len(new)}; {sum(0x4e00<=c<0xa000 for c in new)} Chinese ideographs; {len(required)} required characters present')
