"""Rasterize only newly added Chinese/Russian endgame labels; leave prior art intact."""
from pathlib import Path
import re
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
p=root/'packages/fieldkit_inventory/scripts/lib/fieldkit_settings.luau'
s=p.read_text()
rows = """HIDEOUT|藏身处|VERSTECK|REFUGIO|REFUGE|УБЕЖИЩЕ
FIELDKIT / BASE OF OPERATIONS|FIELDKIT / 行动基地|FIELDKIT / EINSATZBASIS|FIELDKIT / BASE DE OPERACIONES|FIELDKIT / BASE D’OPÉRATIONS|FIELDKIT / БАЗА ОПЕРАЦИЙ
FIELDKIT / PARTY / EXPEDITION|FIELDKIT / 小队 / 远征|FIELDKIT / TRUPP / EXPEDITION|FIELDKIT / EQUIPO / EXPEDICIÓN|FIELDKIT / ÉQUIPE / EXPÉDITION|FIELDKIT / ОТРЯД / ЭКСПЕДИЦИЯ
POWER|电力|ENERGIE|ENERGÍA|ÉNERGIE|ЭНЕРГИЯ
SUPPLIES|补给|VORRÄTE|SUMINISTROS|PROVISIONS|ПРИПАСЫ
SECURITY|安保|SICHERHEIT|SEGURIDAD|SÉCURITÉ|ОХРАНА
Power plant|发电站|Kraftwerk|Generador|Centrale|Электростанция
Ventilation|通风|Lüftung|Ventilación|Ventilation|Вентиляция
Water purifier|净水器|Wasserfilter|Depuradora|Purificateur|Водоочистка
Mess hall|食堂|Kantine|Comedor|Cantine|Столовая
Infirmary|医务室|Krankenstation|Enfermería|Infirmerie|Медпункт
Perimeter|防御外围|Perimeter|Perímetro|Périmètre|Периметр
Workshop|工坊|Werkstatt|Taller|Atelier|Мастерская
Supply depot|补给库|Vorratslager|Almacén|Entrepôt|Склад
Bunkroom|宿舍|Schlafraum|Dormitorio|Dortoir|Казарма
Heating|供暖|Heizung|Calefacción|Chauffage|Отопление
Lighting|照明|Beleuchtung|Iluminación|Éclairage|Освещение
Sanitation|卫生设施|Hygiene|Higiene|Hygiène|Санитария
Armory|军械库|Waffenkammer|Armería|Armurerie|Арсенал
Training range|训练场|Schießstand|Campo de tiro|Stand de tir|Полигон
Equipment rack|装备架|Ausrüstung|Equipo|Équipement|Стойка
Intelligence hub|情报中心|Aufklärung|Inteligencia|Renseignement|Разведцентр
Biolab|生物实验室|Biolabor|Biolaboratorio|Biolabo|Биолаборатория
Crypto rig|矿机|Mining-Rig|Equipo minero|Mineur|Майнинг
Salvage office|回收站|Bergung|Recuperación|Récupération|Утилизация
Solar array|太阳能阵列|Solaranlage|Panel solar|Panneaux solaires|Солнечные панели
Air filtration|空气过滤|Luftfilter|Filtro de aire|Filtre à air|Фильтрация
Archive|档案库|Archiv|Archivo|Archives|Архив
Fitness room|健身房|Fitnessraum|Gimnasio|Gymnase|Спортзал
Trophy gallery|战利品陈列|Trophäenraum|Trofeos|Trophées|Трофеи
Anomaly chamber|异常室|Anomaliekammer|Cámara anómala|Chambre anormale|Аномальная камера
Distillery|蒸馏室|Brennerei|Destilería|Distillerie|Дистиллятор
Field clinic|野战诊所|Feldklinik|Clínica de campo|Clinique de terrain|Полевая клиника
Seasonal cache|储备箱|Saisonlager|Reserva estacional|Réserve saisonnière|Резерв
PRODUCTION|生产|PRODUKTION|PRODUCCIÓN|PRODUCTION|ПРОИЗВОДСТВО
BUILD FACILITY|建造设施|BAUEN|CONSTRUIR|CONSTRUIRE|ПОСТРОИТЬ
START PRODUCTION|开始生产|PRODUKTION STARTEN|PRODUCIR|PRODUIRE|НАЧАТЬ
COLLECT OUTPUT|收取产出|ABHOLEN|RECOGER|RÉCUPÉRER|ЗАБРАТЬ
CONFIRM UPGRADE|确认升级|BESTÄTIGEN|CONFIRMAR MEJORA|CONFIRMER|ПОДТВЕРДИТЬ
OUTPUT READY|产出就绪|FERTIG|LISTO|PRÊT|ГОТОВО
PRODUCTION RUNNING|生产中|IN PRODUKTION|EN PRODUCCIÓN|EN PRODUCTION|В ПРОИЗВОДСТВЕ
SURVIVORS|幸存者|ÜBERLEBENDE|SUPERVIVIENTES|SURVIVANTS|ВЫЖИВШИЕ
AVAILABLE ASSIGNMENTS|可用任务|EINSÄTZE|MISIONES|MISSIONS|ЗАДАНИЯ
Scavenging|搜寻物资|Plündern|Saqueo|Récupération|Поиск припасов
Resource collection|资源收集|Ressourcen|Recursos|Ressources|Сбор ресурсов
Reconnaissance|侦察|Aufklärung|Reconocimiento|Reconnaissance|Разведка
Medical support|医疗支援|Sanitätsdienst|Apoyo médico|Soutien médical|Медподдержка
Settlement defense|定居点防御|Siedlungsschutz|Defensa de refugio|Défense du refuge|Защита поселения
Vehicle recovery|车辆回收|Fahrzeugbergung|Recuperar vehículo|Récupérer un véhicule|Поиск машин
Research missions|研究任务|Forschung|Investigación|Recherche|Исследования
Bounty hunting|赏金狩猎|Kopfgeldjagd|Cazarrecompensas|Chasse à la prime|Охота за головами
Supply transportation|补给运输|Versorgungstransport|Transporte|Transport|Перевозка
Territory patrols|领地巡逻|Gebietspatrouille|Patrulla territorial|Patrouille|Патруль
REWARDS READY|奖励就绪|BELOHNUNG BEREIT|RECOMPENSA LISTA|RÉCOMPENSE PRÊTE|НАГРАДА ГОТОВА
RECEIPT LOCKED|收据锁定|BELEG GESPERRT|RECIBO BLOQUEADO|REÇU BLOQUÉ|РАСЧЁТ ЗАБЛОК.
VENDORS / SELECT A SPECIALIST|商人 / 选择专家|HÄNDLER / AUSWAHL|VENDEDORES / ELEGIR|MARCHANDS / CHOISIR|ТОРГОВЦЫ / ВЫБОР
Trade network|交易网络|Handelsnetz|Red comercial|Réseau marchand|Торговая сеть
All merchandise|全部商品|Alle Waren|Todos los artículos|Tous les articles|Все товары
Weapons & ammunition|武器与弹药|Waffen & Munition|Armas y munición|Armes et munitions|Оружие и патроны
Armor & apparel|护甲与服装|Rüstung & Kleidung|Blindaje y ropa|Armures et tenues|Броня и одежда
Medical supplies|医疗用品|Medizinbedarf|Suministros médicos|Soins médicaux|Медтовары
Black market|黑市|Schwarzmarkt|Mercado negro|Marché noir|Чёрный рынок
Food & provisions|食品与补给|Essen & Vorräte|Comida y víveres|Nourriture|Еда и припасы
Equipment & salvage|装备与回收|Ausrüstung & Bergung|Equipo y rescate|Équipement|Снаряжение
LAZARUS technology|拉撒路技术|LAZARUS-Technik|Tecnología LAZARUS|Technologie LAZARUS|Технологии LAZARUS
Ascension & extraction|飞升与提取|Aufstieg & Extraktion|Ascensión y extracción|Ascension et extraction|Вознесение и обмен
NEW CONTACT|新联系人|NEUER KONTAKT|NUEVO CONTACTO|NOUVEAU CONTACT|НОВЫЙ КОНТАКТ
KNOWN|熟悉|BEKANNT|CONOCIDO|CONNU|ЗНАКОМЫЙ
TRUSTED|可信|VERTRAUT|DE CONFIANZA|DE CONFIANCE|ДОВЕРЕННЫЙ
ALLY|盟友|VERBÜNDETER|ALIADO|ALLIÉ|СОЮЗНИК
INNER CIRCLE|核心成员|INNERER KREIS|CÍRCULO ÍNTIMO|CERCLE PROCHE|БЛИЖНИЙ КРУГ
Generator fuel canister|发电机燃料罐|Kraftstoffkanister|Bidón de combustible|Bidon de carburant|Канистра топлива
Encrypted mining chip|加密矿机芯片|Mining-Chip|Chip de minería|Puce de minage|Шифрованный чип"""
# Fail if duplicate or partial translations are accidentally authored.
parsed=[x.split('|') for x in rows.splitlines()];assert all(len(x)==6 for x in parsed)
assert len({x[0].upper() for x in parsed})==len(parsed)
anchor='First-Person View|第一人称|Egoansicht|Primera persona|Vue subjective|Вид от первого лица'
if not any(x.startswith('HIDEOUT|') for x in s.splitlines()):
    assert anchor in s
    s=s.replace(anchor,anchor+'\n'+rows,1)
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
print(f'{len(parsed)} endgame translations, {len(new)} new CJK/Cyrillic raster labels')
