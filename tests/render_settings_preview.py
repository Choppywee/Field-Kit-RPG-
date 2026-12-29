"""Render the mock host's actual Control Center HUD drawing command stream.
Usage: python tests/render_settings_preview.py /path/to/luau
Requires Pillow; example data is not a game screenshot.
"""
from pathlib import Path
import subprocess
import sys
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parents[1]
cli = sys.argv[1] if len(sys.argv)>1 else "luau"
trace = subprocess.check_output([sys.executable, str(root/"tests/run_tests.py"), cli, "--preview"],text=True)
im=Image.new("RGB",(1920,1080),(13,17,18))
d=ImageDraw.Draw(im)
fonts={}
def rgb(v):
    return tuple(round(float(n)*255) for n in v[:3])
for line in trace.splitlines():
    if not line.startswith("SETTINGS|"):
        continue
    v=line.split("|")[1:]
    if v[0]=="R":
        _,x,y,w,h,r,g,b,a,*rad=v
        x,y,w,h=map(float,(x,y,w,h))
        d.rounded_rectangle((x,y,x+w,y+h),radius=float(rad[0]) if rad else 0,fill=rgb([r,g,b]))
    elif v[0]=="L":
        _,x,y,x2,y2,r,g,b,a,*th=v
        d.line((float(x),float(y),float(x2),float(y2)),fill=rgb([r,g,b]),width=max(1,round(float(th[0]))) if th else 1)
    elif v[0]=="T":
        _,x,y,st,size,r,g,b,a,bold,align=v
        size=round(float(size)); bold=int(bold)!=0; align=int(align)
        key=(size,bold)
        if key not in fonts:
            fonts[key]=ImageFont.truetype("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf",size)
        d.text((float(x),float(y)),st,font=fonts[key],fill=rgb([r,g,b]),anchor={0:"lt",1:"mt",2:"rt"}[align])
im.save(root/"docs/settings-preview.png")
