"""Bake installed OFL font subsets into small portable bitmap glyph modules."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont
root=Path(__file__).resolve().parents[1]
out=root/'packages/fieldkit_inventory/scripts/lib'
fonts=root/'scripts/fieldkit_assets/fonts'
for region,suffix in [('sc',''),('tw','TW'),('hk','HK')]:
    path=fonts/f'FieldKitSans{suffix}.otf'
    cmap=TTFont(path).getBestCmap()
    font=ImageFont.truetype(str(path),20)
    lines=['-- Generated from bundled OFL Noto Sans font subset. See shared fonts/LICENSE.txt.','return {']
    for cp in sorted(cmap):
        if cp<32 or cp==127:continue
        ch=chr(cp)
        im=Image.new('L',(24,24))
        ImageDraw.Draw(im).text((1,19),ch,font=font,fill=255,anchor='ls')
        advance=max(1, min(24,round(font.getlength(ch))))
        data=f'{advance:02x}'+''.join(f'{sum((im.getpixel((x,y))>=80) << (23-x) for x in range(24)):06x}' for y in range(24))
        lines.append(f'[{cp}]="{data}",')
    lines.append('}')
    target=out/f'fieldkit_glyphs_{region}.luau'
    target.write_text('\n'.join(lines)+'\n')
    assert target.stat().st_size<262144,target
    print(region,len(cmap),target.stat().st_size)
