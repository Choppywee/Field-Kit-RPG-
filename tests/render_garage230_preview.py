"""Render the actual main-script mock UI trace, not an in-game capture."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw, ImageFont, ImageChops
root=Path(__file__).resolve().parents[1]
trace=Path(sys.argv[1]).read_text()
def rgb(a):return tuple(max(0,min(255,round(float(n)*255))) for n in a[:3])
for label,file in [('GARAGE230','garage-230-preview.png'),('GARAGE230KO','garage-230-ko-preview.png')]:
 im=Image.new("RGB",(1600,900),(5,7,8));d=ImageDraw.Draw(im);fonts={};n=0
 for line in trace.splitlines():
  if not line.startswith("COMPANION_"+label+"|"):continue
  v=line.split("|")[1:];n+=1
  if v[0]=="R":
   _,x,y,w,h,r,g,b,a,*rad=v;x,y,w,h=map(float,(x,y,w,h))
   if w>0 and h>0:d.rounded_rectangle((x,y,x+w,y+h),radius=float(rad[0]) if rad else 0,fill=rgb([r,g,b]))
  elif v[0]=="L":
   _,x,y,x2,y2,r,g,b,a,*th=v;d.line((float(x),float(y),float(x2),float(y2)),fill=rgb([r,g,b]),width=max(1,round(float(th[0]))) if th else 1)
  elif v[0]=="T":
   _,x,y,st,size,r,g,b,a,bold,align=v;k=(max(1,round(float(size))),int(bold)!=0)
   if k not in fonts:fonts[k]=ImageFont.truetype("DejaVuSans-Bold.ttf" if k[1] else "DejaVuSans.ttf",k[0])
   d.text((float(x),float(y)),st,font=fonts[k],fill=rgb([r,g,b]),anchor={0:"lt",1:"mt",2:"rt"}[int(align)])
  elif v[0]=="I":
   _,path,x,y,w,h,*col=v
   sz=(max(1,round(float(w))),max(1,round(float(h))))
   icon=Image.open(root/"scripts"/path).convert("RGBA").resize(sz,Image.Resampling.LANCZOS)
   if path.startswith("fieldkit_assets/fonts/"):
    # The game tints white localized rasters with its text color.
    tint=Image.new("RGBA",sz,rgb(col)+(255,));tint.putalpha(icon.getchannel("A"));icon=tint
   im.paste(icon,(round(float(x)),round(float(y))),icon)
 assert n>50,(label,n)
 im.save(root/'docs'/file)
 print(label,n,"actual mock draw operations")
