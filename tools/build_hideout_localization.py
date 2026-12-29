"""Add new Hideout/Medical navigation translations and CJK/Cyrillic fallback art."""
from pathlib import Path
import re
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
p=root/'packages/fieldkit_inventory/scripts/lib/fieldkit_settings.luau'
s=p.read_text()
rows = """GENERATOR FUEL|发电机燃料|GENERATOR-KRAFTSTOFF|COMBUSTIBLE DEL GENERADOR|CARBURANT DU GÉNÉRATEUR|ТОПЛИВО ГЕНЕРАТОРА
FUEL IN BACKPACK|背包内燃料|KRAFTSTOFF IM RUCKSACK|COMBUSTIBLE EN MOCHILA|CARBURANT DANS LE SAC|ТОПЛИВО В РЮКЗАКЕ
INSERT 1|注入1罐|1 EINFÜLLEN|AÑADIR 1|AJOUTER 1|ЗАЛИТЬ 1
FILL TANK|加满油箱|TANK FÜLLEN|LLENAR DEPÓSITO|REMPLIR LE RÉSERVOIR|ЗАПОЛНИТЬ БАК
BUILD POWER PLANT FIRST|请先建造发电站|ZUERST KRAFTWERK BAUEN|CONSTRUYE EL GENERADOR|CONSTRUIRE LA CENTRALE|СНАЧАЛА ПОСТРОЙТЕ СТАНЦИЮ
ENTER / A TRANSFER|回车 / A 转移|ENTER / A EINFÜLLEN|ENTER / A TRANSFERIR|ENTRÉE / A TRANSFÉRER|ENTER / A ПЕРЕНЕСТИ
UP / D-PAD UP FUEL INPUT|上键 / 十字键上 加油|HOCH / STEUERKREUZ TANKEN|ARRIBA / CRUCETA REPOSTAR|HAUT / CROIX RAVITAILLER|ВВЕРХ / КРЕСТОВИНА ЗАПРАВКА
MODULES|设施|MODULE|MÓDULOS|MODULES|МОДУЛИ
INPUT|注入|EINFÜLLEN|ENTRADA|ENTRÉE|ЗАПРАВКА
LOCKED|未解锁|GESPERRT|BLOQUEADO|VERROUILLÉ|ЗАКРЫТО
IDLE|空闲|BEREIT|INACTIVO|INACTIF|ПРОСТОЙ
READY|就绪|FERTIG|LISTO|PRÊT|ГОТОВО
BUILT|已建造|GEBAUT|CONSTRUIDOS|CONSTRUITS|ПОСТРОЕНО
MAX LEVEL|最高等级|MAX. STUFE|NIVEL MÁXIMO|NIVEAU MAX.|МАКС. УРОВЕНЬ
BODY REGION SELECTED|已选择身体部位|KÖRPERREGION GEWÄHLT|REGIÓN DEL CUERPO SELECCIONADA|ZONE DU CORPS SÉLECTIONNÉE|ВЫБРАНА ОБЛАСТЬ ТЕЛА
ESC / B VENDORS|ESC / B 返回商人|ESC / B HÄNDLER|ESC / B VENDEDORES|ESC / B MARCHANDS|ESC / B ТОРГОВЦЫ
LEFT/RIGHT MODULES  •  UP FUEL / DOWN MODULES  •  ENTER/A ACTION  •  Y/RMB UPGRADE OR FILL|左右选择设施 • 上键加油 / 下键设施 • 回车/A 操作 • Y/右键升级或加满|LINKS/RECHTS MODULE • HOCH TANKEN / RUNTER MODULE • ENTER/A AKTION • Y/RMT AUFWERTEN ODER FÜLLEN|IZQ./DER. MÓDULOS • ARRIBA COMBUSTIBLE / ABAJO MÓDULOS • ENTER/A ACCIÓN • Y/RATÓN DER. MEJORAR O LLENAR|GAUCHE/DROITE MODULES • HAUT CARBURANT / BAS MODULES • ENTRÉE/A ACTION • Y/CLIC DROIT AMÉLIORER OU REMPLIR|ВЛЕВО/ВПРАВО МОДУЛИ • ВВЕРХ ТОПЛИВО / ВНИЗ МОДУЛИ • ENTER/A ДЕЙСТВИЕ • Y/ПКМ УЛУЧШИТЬ ИЛИ ЗАПРАВИТЬ
UP/DOWN REGION  •  RIGHT / ENTER / A TREATMENTS|上下选择部位 • 右键 / 回车 / A 返回治疗|HOCH/RUNTER REGION • RECHTS / ENTER / A BEHANDLUNGEN|ARRIBA/ABAJO REGIÓN • DERECHA / ENTER / A TRATAMIENTOS|HAUT/BAS ZONE • DROITE / ENTRÉE / A SOINS|ВВЕРХ/ВНИЗ ОБЛАСТЬ • ВПРАВО / ENTER / A ЛЕЧЕНИЕ
ARROWS / D-PAD MOVE  •  UP FROM TOP: REGIONS  •  ENTER / A APPLY|方向键 / 十字键移动 • 顶行向上选择部位 • 回车 / A 治疗|PFEILE / STEUERKREUZ NAVIGATION • OBEN: REGIONEN • ENTER / A ANWENDEN|FLECHAS / CRUCETA MOVER • ARRIBA DESDE PRIMERA FILA: REGIONES • ENTER / A APLICAR|FLÈCHES / CROIX NAVIGUER • HAUT DEPUIS LE SOMMET : ZONES • ENTRÉE / A APPLIQUER|СТРЕЛКИ / КРЕСТОВИНА • ВВЕРХ С ВЕРХНЕГО РЯДА: ОБЛАСТИ • ENTER / A ПРИМЕНИТЬ"""
# Fail if duplicate or partial translations are accidentally authored.
parsed=[x.split('|') for x in rows.splitlines()];assert all(len(x)==6 for x in parsed)
assert len({x[0].upper() for x in parsed})==len(parsed)
anchor='First-Person View|第一人称|Egoansicht|Primera persona|Vue subjective|Вид от первого лица'
existing={line.split('|',1)[0].upper() for line in s.splitlines() if line.count('|')==5}
missing=[row for row in parsed if row[0].upper() not in existing]
assert anchor in s
if missing:s=s.replace(anchor,anchor+'\n'+'\n'.join('|'.join(row) for row in missing),1)
parsed=missing
fontdir=root/'scripts/fieldkit_assets/fonts'
zh=ImageFont.truetype('/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',32,index=2)
ru=ImageFont.truetype('/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf',32)
known=set(re.findall(r'\["([^"]+)"\]=\{\d+,\d+,\d+\}',s))
i=max(map(int,re.findall(r'\["[^"]+"\]=\{(\d+),\d+,\d+\}',s)))
new=[]
for row in parsed:
    for v,font in ((row[1],zh),(row[5],ru)):
        if v in known: continue
        i+=1;known.add(v);l,t,r,b=font.getbbox(v);w=r-l+4;h=b-t+4
        im=Image.new('RGBA',(w,h));ImageDraw.Draw(im).text((2-l,2-t),v,font=font,fill='white')
        im.save(fontdir/f'label_{i:04d}.png',optimize=True)
        new.append(f' ["{v}"]={{{i},{w},{h}}},')
if new:s=s.replace('\n}\nlocal fonts={}', '\n'+'\n'.join(new)+'\n}\nlocal fonts={}',1)
p.write_text(s)
print(f'{len(parsed)} new UI translations, {len(new)} new CJK/Cyrillic raster labels')
