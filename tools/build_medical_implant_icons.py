"""Create original small raster item art for FieldKit's medical and implant registries."""
from PIL import Image, ImageDraw
from pathlib import Path
from math import sin,cos,pi
import random
root=Path(__file__).resolve().parents[1]/'scripts/fieldkit_assets/items'
S=192
def canvas():
    im=Image.new('RGB',(S,S),(13,23,28))
    d=ImageDraw.Draw(im)
    for y in range(S):
        d.line((0,y,S,y),fill=(13+y//35,23+y//24,28+y//20))
    for x in range(0,S,24):d.line((x,0,x,S),fill=(24,39,42),width=1)
    for y in range(0,S,24):d.line((0,y,S,y),fill=(24,39,42),width=1)
    d.rounded_rectangle((7,7,S-8,S-8),12,outline=(48,74,76),width=2)
    return im,d
def save(im,name): im.resize((96,96),Image.Resampling.LANCZOS).save(root/(name+'.png'),optimize=True)
def metal(d,box,fill=(106,128,135),radius=8):
    d.rounded_rectangle(box,radius,fill=fill,outline=(183,208,209),width=3)
    x,y,X,Y=box;d.line((x+8,y+6,X-8,y+6),fill=(215,226,224),width=2)
def circle(d,x,y,r,fill,outline=(157,195,196)):
    d.ellipse((x-r,y-r,x+r,y+r),fill=fill,outline=outline,width=2)
def tube(d,points,col,width=9):
    d.line(points,fill=(15,24,30),width=width+6,joint='curve');d.line(points,fill=col,width=width,joint='curve')
for slot in range(1,9):
 for tier in range(1,6):
    im,d=canvas()
    col=[(158,172,172),(78,206,122),(70,150,244),(190,93,242),(249,191,65)][tier-1]
    d.rounded_rectangle((16,16,176,176),13,outline=col,width=2)
    dark=(37,57,62);bright=(120,148,151)
    if slot==1:
        metal(d,(39,41,153,142),dark)
        for a in range(4): 
            x=51+a*28;d.line((x,28,x,42),fill=col,width=5);d.line((x,143,x,161),fill=bright,width=5)
        metal(d,(61,63,131,120),(46,74,75))
        for j in range(tier+2):d.arc((72+j*4,73+j*3,119-j*3,113-j*3),15,280,fill=col,width=2)
    elif slot==2:
        circle(d,96,95,58,dark);circle(d,96,95,43,bright);circle(d,96,95,35,(20,42,56),col);circle(d,96,95,21,col);circle(d,96,95,12,(10,27,40))
        d.ellipse((82,80,94,89),fill=(220,240,237))
        for a in range(0,360,45): 
            x,y=96+int(50*cos(a*pi/180)),95+int(50*sin(a*pi/180));circle(d,x,y,3,col)
    elif slot==3:
        metal(d,(38,54,151,147),dark,22);circle(d,94,101,36,col);circle(d,94,101,27,(27,63,66),col)
        tube(d,[(65,54),(65,34),(91,34),(91,20)],bright,13);tube(d,[(125,54),(125,32),(151,32)],col,11)
        d.line([(57,101),(76,101),(83,82),(98,120),(111,95),(136,95)],fill=(226,249,240),width=4)
    elif slot==4:
        for j in range(3):
            x=45+j*48;metal(d,(x-14,57,x+14,139),bright,12)
            d.rounded_rectangle((x-9,80,x+9,121),6,fill=col)
        tube(d,[(45,57),(45,39),(141,39),(141,57)],col,8)
        tube(d,[(45,139),(45,154),(141,154),(141,139)],bright,8)
    elif slot==5:
        for j in range(4):
            for k in range(4):
                x=30+j*34+(k%2)*5;y=32+k*33
                d.polygon([(x,y+10),(x+13,y),(x+28,y+10),(x+28,y+26),(x+13,y+34),(x,y+26)],fill=dark,outline=bright,width=2)
                d.line((x+4,y+12,x+13,y+5,x+24,y+12),fill=col,width=3)
    elif slot==6:
        for j in (0,1):
            x=58+j*68;metal(d,(x-15,42,x+14,135),bright,12);circle(d,x,49,16,dark,col);circle(d,x,139,16,dark,col);d.rectangle((x-6,68,x+6,119),fill=col)
        tube(d,[(58,50),(96,30),(126,50)],col,8)
    elif slot==7:
        for j in (0,1):
            x=54+j*68;metal(d,(x-16,30,x+16,100),dark,9);circle(d,x,100,18,bright,col);tube(d,[(x,103),(x-10,132),(x+7,155)],bright,14);d.line((x-13,155,x+25,155),fill=col,width=9)
            d.rectangle((x-7,45,x+7,76),fill=col)
    else:
        metal(d,(47,34,145,157),dark,18)
        for j in range(5):
            y=47+j*22;d.rounded_rectangle((60,y,132,y+14),6,fill=(37,89,82),outline=col,width=2)
            circle(d,70+j*12,y+7,4,col)
    for j in range(tier):d.rectangle((24+j*10,166,30+j*10,171),fill=col)
    save(im,f'implant_{slot}_{tier}')
for name in ['blood_pack','surgical_kit','prosthetic_kit','lazarus_serum','lazarus_matrix']:
 im,d=canvas()
 if name=='blood_pack':
    metal(d,(49,30,143,149),(89,109,111),13);d.rounded_rectangle((57,67,135,138),9,fill=(154,34,54));d.rectangle((70,38,122,65),fill=(217,220,205));tube(d,[(96,150),(96,164),(124,164)],(185,52,65),6);d.line((83,51,109,51),fill=(150,40,57),width=5)
 elif name=='surgical_kit':
    metal(d,(29,54,163,149),(61,103,105),10);metal(d,(74,35,119,52),(101,134,134));d.rectangle((85,76,106,124),fill=(214,224,215));d.rectangle((73,89,118,111),fill=(214,224,215))
 elif name=='prosthetic_kit':
    metal(d,(78,24,119,75));circle(d,97,79,23,(44,70,75));tube(d,[(97,101),(80,132),(99,155)],(130,160,165),18);d.line((78,158,133,158),fill=(87,208,192),width=9)
 elif name=='lazarus_serum':
    metal(d,(70,30,122,52),(137,150,155));d.rounded_rectangle((60,54,132,157),14,fill=(40,106,88),outline=(193,229,218),width=3);d.rounded_rectangle((67,84,125,149),9,fill=(48,217,164));d.line((76,63,76,141),fill=(215,255,228),width=4)
 else:
    d.polygon([(96,21),(144,59),(136,128),(96,168),(50,128),(48,59)],fill=(83,48,139),outline=(212,173,255),width=4)
    d.polygon([(96,21),(96,95),(144,59)],fill=(185,133,251));d.polygon([(96,95),(96,168),(136,128)],fill=(151,87,223));d.line((48,59,96,95,136,128),fill=(230,204,255),width=2)
 save(im,'s_'+name)
