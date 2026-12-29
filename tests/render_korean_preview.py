"""Render actual simulated native draw calls, not an in-game screenshot.
Usage: python tests/run_packaged_tests.py --preview > /tmp/fieldkit.log
       python tests/render_korean_preview.py /tmp/fieldkit.log
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageChops
import sys
root=Path(__file__).resolve().parents[1]
trace=Path(sys.argv[1]).read_text()
im=Image.new('RGB',(1600,900),(13,17,18));d=ImageDraw.Draw(im);fonts={};count=0;text_count=0
def rgb(ch):return tuple(max(0,min(255,round(float(n)*255))) for n in ch[:3])
for line in trace.splitlines():
    if not line.startswith('KOREAN_PREVIEW|'):continue
    v=line.split('|')[1:]
    if v[0]=='R':
        _,x,y,w,h,r,g,b,a,*rad=v;x,y,w,h=map(float,(x,y,w,h))
        if w>0 and h>0:d.rounded_rectangle((x,y,x+w,y+h),radius=float(rad[0]) if rad else 0,fill=rgb([r,g,b]))
    elif v[0]=='L':
        _,x,y,x2,y2,r,g,b,a,*th=v;d.line((float(x),float(y),float(x2),float(y2)),fill=rgb([r,g,b]),width=max(1,round(float(th[0]))) if th else 1)
    elif v[0]=='T':
        _,x,y,st,size,r,g,b,a,bold,align=v
        text_count+=1
        k=(max(1,round(float(size))),int(bold)!=0)
        if k not in fonts:fonts[k]=ImageFont.truetype('DejaVuSans-Bold.ttf' if k[1] else 'DejaVuSans.ttf',k[0])
        d.text((float(x),float(y)),st.replace('¦','|'),font=fonts[k],fill=rgb([r,g,b]),anchor={0:'lt',1:'mt',2:'rt'}[int(align)])
    elif v[0]=='I':
        _,path,x,y,w,h,*color=v;icon=Image.open(root/'scripts'/path).convert('RGBA').resize((max(1,round(float(w))),max(1,round(float(h)))),Image.Resampling.LANCZOS)
        if "locale_ko_" in path and len(color)>=4:
            alpha=icon.getchannel("A").point(lambda a:round(a*float(color[3])));icon=Image.new("RGBA",icon.size,rgb(color)+ (255,));icon.putalpha(alpha)
        im.paste(icon,(round(float(x)),round(float(y))),icon);count+=1
assert count>=20,count
im.save(root/'docs/korean-preview.png')
print(text_count,'actual mock text draws; rendered docs/korean-preview.png')
