"""Produce separate Taiwan and Hong Kong/Macau locale tables.
ICU supplies the character-conversion baseline; region-specific game terms
are deliberately localized separately. Runtime never needs ICU.
"""
from pathlib import Path
import ctypes as C, ctypes.util, re, json
from PIL import Image, ImageFont, ImageDraw
from fontTools import subset
from fontTools.ttLib import TTFont
root=Path(__file__).resolve().parents[1]
lib=C.CDLL(ctypes.util.find_library('icui18n'))
version=re.search(r'\.so\.(\d+)',ctypes.util.find_library('icui18n')).group(1)
def api(n):return getattr(lib,n+'_'+version)
U=C.c_uint16; I=C.c_int32
op=api('utrans_openU');op.argtypes=[C.POINTER(U),I,I,C.POINTER(U),I,C.c_void_p,C.POINTER(I)];op.restype=C.c_void_p
trans=api('utrans_transUChars');trans.argtypes=[C.c_void_p,C.POINTER(U),C.POINTER(I),I,I,C.POINTER(I),C.POINTER(I)]
def u(s):return (U*(len(s.encode('utf-16-le'))//2)).from_buffer_copy(s.encode('utf-16-le'))
name=u('Hans-Hant');err=I();conv=op(name,len(name),0,None,0,None,C.byref(err));assert conv and err.value<=0
def hant(s):
 a=u(s); b=(U*(max(128,len(a)*4+64)))();C.memmove(b,a,len(a)*2)
 n=I(len(a));limit=I(len(a));err=I()
 trans(conv,b,C.byref(n),len(b),0,C.byref(limit),C.byref(err))
 assert err.value<=0
 return C.string_at(b,n.value*2).decode('utf-16-le')
# Dialect-aware terminology, longest matches applied first. UI navigation
# labels and installation names are manually authored, not converted.
common={'設置':'設定','默認':'預設','重置':'重設','網絡':'網路','視頻':'影片','內存':'記憶體','程序':'程式','加載':'載入','卸載':'解除安裝','閃退':'當機','數據':'資料','數據庫':'資料庫','鼠標':'滑鼠','光標':'游標','選項卡':'分頁','存檔':'存檔','用戶':'使用者','信息':'資訊','屏蔽':'停用','步槍':'步槍','刷新':'重新整理','標籤頁':'分頁','界面':'介面','激活':'啟用','啟動器':'啟動程式','當前':'目前','生命值':'生命值','稀有度':'稀有度'}
tw={'快捷鍵':'快速鍵','手柄':'控制器','手掣':'控制器','屏幕':'螢幕','視屏':'螢幕','角色面板':'角色資訊','服裝':'服飾','背包':'背包','遊標':'游標','網路':'網路','出租車':'計程車','信息':'資訊','短信':'簡訊','升級':'升級','按鈕':'按鈕','點擊':'點選','選擇':'選取','模組':'模組','菜單':'選單','回車':'Enter 鍵'}
hk={'快捷鍵':'快捷鍵','手柄':'手掣','控制器':'手掣','屏幕':'屏幕','螢幕':'屏幕','角色面板':'角色資料','服裝':'服裝','網路':'網絡','記憶體':'記憶體','程式':'程式','出租車':'的士','短信':'短訊','點擊':'按下','選擇':'選擇','模組':'模組','菜單':'選單','回車':'Enter 鍵','重新整理':'重新整理'}
manual={
 'INVENTORY':('物品欄','物品欄'),'SETTINGS':('設定','設定'),'LANGUAGE':('語言','語言'),
 'INTERFACE LANGUAGE':('介面語言','介面語言'),'CHARACTER SHEET':('角色資訊','角色資料'),
 'CHARACTER':('角色','角色'),'TALENTS':('天賦','天賦'),'SHOP':('商店','商店'),
 'CONTROLLER':('控制器','手掣'),'KEYBOARD':('鍵盤','鍵盤'),'OUTBREAK':('疫情爆發','疫症爆發'),
 'BUILDING':('建造','建造'),'MEDICAL':('醫療','醫療'),'FINANCE':('金融','金融'),
 'CODEX':('百科全書','百科全書'),'PARTY':('隊伍','隊伍'),'PETS':('寵物','寵物'),
 'MAIN TAB NEXT':('下一個主分頁','下一個主分頁'),'MAIN TAB PREVIOUS':('上一個主分頁','上一個主分頁'),
 'FIELDKIT / TALENT TREE':('FIELDKIT / 天賦樹','FIELDKIT / 天賦樹'),
 'SHOW AND ALLOW THE INVENTORY SHORTCUT.':('顯示並啟用物品欄快速鍵。','顯示及啟用物品欄快捷鍵。'),
 'SHOW AND ALLOW THE CHARACTER SCREEN.':('顯示並啟用角色介面。','顯示及啟用角色介面。'),
 'SIMPLIFIED CHINESE':('簡體中文','簡體中文'),
 'TRADITIONAL CHINESE (TAIWAN)':('繁體中文（台灣）','繁體中文（台灣）'),
 'TRADITIONAL CHINESE (HONG KONG / MACAU)':('繁體中文（香港／澳門）','繁體中文（香港／澳門）'),
 'LEFT / RIGHT TO CHANGE LANGUAGE':('向左／向右切換語言','向左／向右切換語言'),
}
def terms(s,reg):
 s=hant(s)
 for d in (common,reg):
  for a,b in sorted(d.items(),key=lambda p:-len(p[0])):s=s.replace(a,b)
 return s
source=(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_settings.luau').read_text()
rows={r[0].upper():r[1] for r in (l.split('|') for l in source.splitlines() if l.count('|')==5)}
rows.update({k:v[0] for k,v in manual.items() if k not in rows})
entries={k:manual.get(k,(terms(v,tw),terms(v,hk))) for k,v in rows.items()}
# Lua string literals, UTF-8.
q=lambda s:json.dumps(s,ensure_ascii=False)
lines=['-- Generated Traditional Chinese Taiwan and Hong Kong/Macau locales.','local H={words={},art={{},{}}}']
for k,(a,b) in entries.items():lines.append('H.words['+q(k)+']={'+q(a)+','+q(b)+'}')
fontdir=root/'scripts/fieldkit_assets/fonts';src='/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
for j,(region,face) in enumerate((('TW',3),('HK',4)),1):
 font=ImageFont.truetype(src,32,index=face)
 values=set(v[j-1] for v in entries.values())|{'繁體中文（台灣）','繁體中文（香港／澳門）','简体中文','简体中文（中国／新加坡）'}
 i=0
 for v in sorted(values):
  i+=1;l,t,r,b=font.getbbox(v);w=r-l+4;h=b-t+4
  im=Image.new('RGBA',(w,h));ImageDraw.Draw(im).text((2-l,2-t),v,font=font,fill='white')
  file=f'hant_{region}_{i:04d}.png';im.save(fontdir/file,optimize=True)
  lines.append(f'H.art[{j}][{q(v)}]={{{q(file)},{w},{h}}}')
 # Separate regional font subsets preserve region-specific glyph forms.
 f=TTFont(src,fontNumber=face);chars=set(range(32,127))|set(range(0x400,0x500))
 chars.update(ord(x) for v in values for x in v);chars.update(map(ord,'简体中文（中国／新加坡）繁體中文（台灣）繁體中文（香港／澳門）'))
 opt=subset.Options();opt.name_IDs=['*'];ss=subset.Subsetter(options=opt);ss.populate(unicodes=chars & set(f.getBestCmap()));ss.subset(f);f.save(fontdir/f'FieldKitSans{region}.otf')
lines.append('return H')
p=root/'packages/fieldkit_inventory/scripts/lib/fieldkit_hant.luau'
p.write_text('\n'.join(lines)+'\n')
assert p.stat().st_size<=262144,p.stat().st_size
print(f'{len(entries)} Traditional Chinese entries, two region-specific tables, raster and font assets')
