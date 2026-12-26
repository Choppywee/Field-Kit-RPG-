"""Render the actual mock-host draw commands, not live game screenshots."""
from pathlib import Path
import subprocess, sys
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
trace=Path(sys.argv[1]).read_text() if len(sys.argv)>1 else subprocess.check_output([sys.executable,str(root/"tests/run_unified_tests.py"),"--lua53","--preview"],text=True)
def rgb(channels):
    return tuple(max(0,min(255,round(float(n)*255))) for n in channels[:3])
for label,num in zip(("CHARACTER","TALENTS","INVENTORY","PARTY","PETS","GARAGE","WEAPON","CLOTHING","AUTO_AMMO"),range(5,14)):
    im=Image.new("RGB",(1600,900),(13,17,18));d=ImageDraw.Draw(im);fonts={}; count=0; draws=0
    for line in trace.splitlines():
        if not line.startswith("COMPANION_"+label+"|"):continue
        v=line.split("|")[1:]; draws+=1
        if v[0]=="R":
            _,x,y,w,h,r,g,b,a,*rad=v
            x,y,w,h=map(float,(x,y,w,h))
            d.rounded_rectangle((x,y,x+w,y+h),radius=float(rad[0]) if rad else 0,fill=rgb([r,g,b]))
        elif v[0]=="L":
            _,x,y,x2,y2,r,g,b,a,*th=v
            d.line((float(x),float(y),float(x2),float(y2)),fill=rgb([r,g,b]),width=max(1,round(float(th[0]))) if th else 1)
        elif v[0]=="T":
            _,x,y,st,size,r,g,b,a,bold,align=v
            key=(max(1,round(float(size))),int(bold)!=0)
            if key not in fonts:fonts[key]=ImageFont.truetype("DejaVuSans-Bold.ttf" if key[1] else "DejaVuSans.ttf",key[0])
            d.text((float(x),float(y)),st,font=fonts[key],fill=rgb([r,g,b]),anchor={0:"lt",1:"mt",2:"rt"}[int(align)])
        elif v[0]=="I":
            _,path,x,y,w,h,*_=v
            icon=Image.open(root/"scripts"/path).convert("RGBA").resize((round(float(w)),round(float(h))),Image.Resampling.LANCZOS)
            im.paste(icon,(round(float(x)),round(float(y))),icon);count+=1
    assert draws>25,f"Missing menu capture: {label}"
    if num>10:
        im.save(root/"docs"/("Preview_Auto_Ammo.png" if label=="AUTO_AMMO" else "Preview_"+label.title()+"_Upgrades.png"))
        print(label,draws,"draw operations,",count,"image draws")
        continue
    # Keep the full original menu readable and clear of the loading caption.
    canvas=Image.new("RGB",(1920,1080),(13,20,21))
    panel=im.resize((1728,972),Image.Resampling.LANCZOS)
    canvas.paste(panel,(96,8))
    canvas.save(root/"scripts/fieldkit_assets/loading"/f"{num:02}.jpg",quality=94,subsampling=0)
    print(label,draws,"draw operations,",count,"image draws")
