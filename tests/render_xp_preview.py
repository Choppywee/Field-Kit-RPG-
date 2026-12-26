"""Render actual mocked gameplay-XP HUD draw calls onto a neutral canvas.
Usage: python tests/render_xp_preview.py /path/to/luau
Requires Pillow. The preview is a layout test, not an in-game capture.
"""
from pathlib import Path
import subprocess
import sys
from PIL import Image, ImageDraw, ImageFont

root=Path(__file__).resolve().parents[1]
cli=sys.argv[1] if len(sys.argv)>1 else 'luau'
trace=subprocess.check_output([sys.executable, str(root/'tests/run_tests.py'), cli, '--preview'], text=True)
def render(prefix):
    im=Image.new('RGBA',(1920,1080),(24,30,29,255))
    d=ImageDraw.Draw(im)
    # Neutral framing, intentionally no proprietary game HUD or gameplay image.
    d.text((960,500),'FIELDKIT',font=ImageFont.truetype('DejaVuSans-Bold.ttf',36),fill=(62,78,70),anchor='mt')
    d.text((960,557),'HUD layout test • neutral background',font=ImageFont.truetype('DejaVuSans.ttf',20),fill=(101,119,110),anchor='mt')
    for line in trace.splitlines():
        if not line.startswith(prefix+'|'):
            continue
        v=line.split('|')[1:]
        overlay=Image.new('RGBA',im.size)
        d=ImageDraw.Draw(overlay)
        if v[0]=='R':
            _,x,y,w,h,r,g,b,a,*rad=v
            x,y,w,h=map(float,(x,y,w,h))
            d.rounded_rectangle((x,y,x+w,y+h),radius=float(rad[0]) if rad else 0,fill=tuple(round(float(z)*255) for z in (r,g,b,a)))
        elif v[0]=='T':
            _,x,y,st,size,r,g,b,a,bold,align=v
            font=ImageFont.truetype('DejaVuSans-Bold.ttf' if int(bold) else 'DejaVuSans.ttf',round(float(size)))
            d.text((float(x),float(y)),st,font=font,fill=tuple(round(float(z)*255) for z in (r,g,b,a)),anchor={0:'lt',1:'mt',2:'rt'}[int(align)])
        im=Image.alpha_composite(im,overlay)
    return im.convert('RGB')
render('HUD_GAIN').save(root/'docs/xp-gain-preview.png')
render('HUD_LEVEL').save(root/'docs/xp-level-preview.png')
