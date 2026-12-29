from pathlib import Path
from PIL import Image,ImageDraw
from math import sin,cos,pi
out=Path(__file__).resolve().parents[1]/"scripts/fieldkit_assets/items"
out.mkdir(exist_ok=True,parents=True)
def layers():
    im=Image.new("RGBA",(384,384),(0,0,0,0));return im,ImageDraw.Draw(im)
def save(im,n): im.resize((192,192),Image.Resampling.LANCZOS).save(out/(n+".png"),optimize=True)
def shape(d,pts,fill,edge=(27,35,33,255),w=5):
    d.polygon(pts,fill=fill);d.line(pts+[pts[0]],fill=edge,width=w,joint="curve")
def can(d,x,y,w,h,col):
    d.rounded_rectangle((x,y,x+w,y+h),radius=15,fill=(35,43,40),outline=(108,120,100),width=5)
    d.rounded_rectangle((x+6,y+5,x+w-6,y+h-5),radius=10,fill=col)
    for i in range(5):d.line((x+10,y+18+i*9,x+w-10,y+18+i*9),fill=(31,40,36),width=4)
for i,col in enumerate([(117,127,110),(86,101,84),(182,153,84),(99,116,127)],1):
    im,d=layers()
    # angular webbing and a layered rubber seal with two clear lenses
    d.arc((45,32,339,300),180,360,fill=(88,95,82,255),width=22)
    for x in (60,302):d.rounded_rectangle((x-15,106,x+15,254),radius=6,fill=(54,62,55),outline=(105,116,102),width=4)
    shape(d,[(90,92),(137,56),(247,56),(294,92),(304,173),(272,254),(224,292),(160,292),(112,254),(80,173)],(35,46,42,255))
    shape(d,[(99,99),(143,70),(241,70),(285,99),(293,171),(263,242),(219,274),(165,274),(121,242),(91,171)],col+(255,))
    for x in (106,202):
        d.rounded_rectangle((x,100,x+77,160),radius=14,fill=(22,34,37),outline=(184,198,181),width=5)
        d.rounded_rectangle((x+8,108,x+69,151),radius=9,fill=(71,110,118))
        d.line((x+16,117,x+55,117),fill=(188,231,210),width=4)
    shape(d,[(158,161),(226,161),(253,217),(224,260),(160,260),(131,217)],(33,42,40,255))
    d.ellipse((163,197,221,255),fill=(62,73,65),outline=(149,158,129),width=5)
    if i==1:can(d,150,248,84,73,(129,144,112))
    else:
        can(d,83,200,76,94,col);can(d,225,200,76,94,col)
    d.rectangle((164,174,220,181),fill=(190,205,152) if i<4 else (129,226,210))
    save(im,f"rad_mask{i}")
im,d=layers();can(d,110,95,165,210,(147,157,100))
for y in (112,279):d.rounded_rectangle((105,y,280,y+19),radius=7,fill=(66,80,61),outline=(162,173,127),width=3)
d.rectangle((133,178,252,228),fill=(214,192,90));d.ellipse((181,189,204,212),fill=(33,40,35))
for i in range(3):
 a=i*2*pi/3-pi/2;pts=[(192+int(r*cos(a+t)),200+int(r*sin(a+t))) for r,t in [(10,-.48),(40,-.48),(40,.48),(10,.48)]]
 d.polygon(pts,fill=(33,40,35))
save(im,"rad_filter")
im,d=layers()
d.rounded_rectangle((95,80,290,323),radius=23,fill=(48,81,71),outline=(151,186,148),width=6)
d.rounded_rectangle((110,48,275,104),radius=13,fill=(52,63,60),outline=(146,155,127),width=5)
for x in range(125,270,18):d.line((x,57,x,93),fill=(32,43,38),width=5)
d.rounded_rectangle((109,154,276,272),radius=9,fill=(226,222,174))
d.rectangle((109,154,276,177),fill=(91,132,86))
d.ellipse((150,181,234,265),fill=(189,206,116),outline=(65,87,53),width=4)
d.rectangle((185,190,199,256),fill=(46,80,55));d.rectangle((159,216,225,230),fill=(46,80,55))
save(im,"rad_pill")
