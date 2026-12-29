"""Rasterize only newly added Chinese/Russian camera labels; leave prior art intact."""
from pathlib import Path
import re
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
p=root/'packages/fieldkit_inventory/scripts/lib/fieldkit_settings.luau'
s=p.read_text()
rows = """Bodycam FPS|随身相机第一人称|Bodycam-Egoansicht|Primera persona táctica|Vue subjective bodycam|Вид от нагрудной камеры
Enter / A toggles. Close settings to activate in safe free roam.|回车/A切换，关闭菜单后在自由活动时启用。|Enter/A schaltet um. Menü schließen und frei spielen.|Enter/A cambia el modo. Cierra el menú para activarlo en juego libre.|Entrée/A pour activer. Fermez le menu en mode libre.|Enter/A включает режим. Закройте меню в свободной игре.
Chest-mounted rig|胸部相机|Brustkamera|Cámara pectoral|Caméra thoracique|Нагрудная камера
Experimental upper-torso camera. Off uses VISE First-Person View.|实验性胸部相机，关闭后使用VISE第一人称。|Experimentelle Brustkamera. Aus: VISE-Egoansicht.|Cámara experimental en el pecho. Desactivada: vista VISE.|Caméra expérimentale au torse. Désactivée : vue VISE.|Экспериментальная камера на груди. Выкл.: вид VISE.
Wide lens / camera FOV|广角镜头 / 视野|Weitwinkel / Sichtfeld|Gran angular / campo visual|Grand-angle / champ de vision|Широкоугольный объектив / FOV
Scripted chest camera only; native VISE FPS uses its own lens.|仅胸部相机，VISE第一人称使用自身视野。|Nur Brustkamera; VISE nutzt das eigene Sichtfeld.|Solo cámara pectoral; VISE usa su propio campo visual.|Caméra thoracique seulement ; VISE utilise son propre champ.|Только нагрудная камера; VISE использует свой угол обзора.
Rotation lag (ms)|旋转延迟（毫秒）|Drehverzögerung (ms)|Retardo de giro (ms)|Retard de rotation (ms)|Задержка поворота (мс)
Small bounded look delay; disabled while aiming.|轻微视角延迟，瞄准时关闭。|Kleine begrenzte Verzögerung; beim Zielen aus.|Retardo leve limitado; se desactiva al apuntar.|Léger retard limité, désactivé en visée.|Небольшая задержка; при прицеливании отключается.
Camera motion (%)|相机晃动（%）|Kamerabewegung (%)|Movimiento de cámara (%)|Mouvement caméra (%)|Движение камеры (%)
Footsteps, breathing and recoil response. Zero for stable view.|脚步、呼吸和后坐力效果，零为稳定视角。|Schritte, Atmung und Rückstoß. Null für stabile Ansicht.|Pasos, respiración y retroceso. Cero para vista estable.|Pas, respiration et recul. Zéro pour une vue stable.|Шаги, дыхание и отдача. Ноль для стабильного вида.
Use native aim camera|使用原生瞄准相机|Native Zielkamera|Usar cámara de puntería nativa|Utiliser la visée native|Штатная камера прицеливания
Temporary chest-rig release while aiming. Safer alignment and scopes.|瞄准时暂停胸部相机，保持原生瞄具。|Brustkamera beim Zielen pausiert; native Optik.|Pausa la cámara pectoral al apuntar; usa las miras nativas.|Met la caméra en pause en visée ; optique native.|Пауза нагрудной камеры при прицеливании; штатные прицелы.
Lens edges (%)|镜头边缘（%）|Objektivrand (%)|Bordes del objetivo (%)|Bords de l’objectif (%)|Края объектива (%)
Soft vignette, faint smudges and optical edge tint.|柔和暗角、轻微污渍与边缘色调。|Sanfte Vignette, leichte Flecken und Randtönung.|Viñeta suave, manchas leves y tinte en bordes.|Vignette douce, légères traces et teinte des bords.|Мягкая виньетка, лёгкие пятна и оттенок краёв.
Sensor grain (%)|传感器噪点（%）|Sensorkörnung (%)|Grano del sensor (%)|Grain du capteur (%)|Зернистость сенсора (%)
Subtle simulated digital sensor noise. Zero disables it.|模拟轻微数字噪点，零为关闭。|Leichtes digitales Sensorrauschen. Null schaltet es aus.|Ruido digital simulado leve. Cero lo apaga.|Bruit numérique simulé léger. Zéro le désactive.|Лёгкий цифровой шум. Ноль отключает эффект.
Bodycam timestamp|随身相机时间戳|Bodycam-Zeitstempel|Marca temporal bodycam|Horodatage bodycam|Время нагрудной камеры
Simulated live feed indicator and UTC timestamp; no recording.|模拟实时指示与UTC时间戳，不录制视频。|Live-Anzeige und UTC-Zeit; keine Aufzeichnung.|Indicador en directo y hora UTC; no graba vídeo.|Indicateur direct et heure UTC ; aucun enregistrement.|Индикатор трансляции и время UTC; записи нет.
ON / close menu to activate|开启 / 关闭菜单后启用|AN / Menü schließen|ACTIVO / cierra el menú|ACTIF / fermer le menu|ВКЛ / закройте меню
ON / safe on-foot only|开启 / 仅安全步行状态|AN / nur sicher zu Fuß|ACTIVO / solo a pie|ACTIF / à pied uniquement|ВКЛ / только безопасно пешком
Chest rig / active|胸部相机 / 已启用|Brustkamera / aktiv|Cámara pectoral / activa|Caméra thoracique / active|Нагрудная камера / активна
VISE FPS / active|VISE第一人称 / 已启用|VISE-Egoansicht / aktiv|VISE FPS / activa|VISE FPS / active|VISE FPS / активен
VISE FPS / existing view|VISE第一人称 / 原有视角|VISE / vorhandene Ansicht|VISE FPS / vista previa|VISE FPS / vue existante|VISE FPS / прежний вид
Native aim / chest paused|原生瞄准 / 胸部相机暂停|Native Visierung / Pause|Puntería nativa / pausa|Visée native / pause|Штатный прицел / пауза
Checking camera / waiting|正在检查相机 / 请稍候|Kamera wird geprüft|Comprobando cámara|Vérification caméra|Проверка камеры
Checking VISE camera|正在检查VISE相机|VISE-Kamera prüfen|Comprobando VISE|Vérification VISE|Проверка камеры VISE
Checking camera ownership|正在检查相机控制权|Kamerasteuerung prüfen|Comprobando control de cámara|Vérifier le contrôle caméra|Проверка управления камерой
Restoring previous view|正在恢复原有视角|Vorherige Ansicht wiederherstellen|Restaurando vista anterior|Rétablissement de la vue|Возврат прежнего вида
Restoring camera|正在恢复相机|Kamera wiederherstellen|Restaurando cámara|Rétablissement caméra|Восстановление камеры
Enabling VISE FPS|正在启用VISE第一人称|VISE-Egoansicht aktivieren|Activando VISE FPS|Activation VISE FPS|Включение VISE FPS
Enable VISE Local Control Pipe|请启用VISE本地控制通道|VISE-Steuerkanal aktivieren|Activa el canal de control VISE|Activer le canal VISE|Включите канал управления VISE
Enable Local Control Pipe in VISE|请启用VISE本地控制通道|VISE-Steuerkanal aktivieren|Activa el canal de control VISE|Activer le canal VISE|Включите канал управления VISE
FPS ownership unconfirmed; retry|控制权未确认，请重试|Kamerasteuerung unbestätigt|Control no confirmado; reintenta|Contrôle non confirmé ; réessayer|Управление не подтверждено; повторите
FPS release unconfirmed; retry|视角恢复未确认，请重试|Rückgabe unbestätigt; erneut|Restauración no confirmada|Rétablissement non confirmé|Возврат не подтверждён; повторите
VISE FPS unavailable|VISE第一人称不可用|VISE-Egoansicht nicht verfügbar|VISE FPS no disponible|VISE FPS indisponible|VISE FPS недоступен
VISE bridge unavailable|VISE连接不可用|VISE-Verbindung nicht verfügbar|Conexión VISE no disponible|Connexion VISE indisponible|Связь с VISE недоступна
Bodycam profile|随身相机预设|Bodycam-Profil|Perfil de cámara|Profil bodycam|Профиль нагрудной камеры
Left / right or Enter / A applies a bodycam profile without enabling it.|左右键或回车/A应用预设，不自动开启。|Links/rechts oder Enter/A übernimmt Profil, ohne es zu aktivieren.|Izquierda/derecha o Enter/A aplica el perfil sin activar la cámara.|Gauche/droite ou Entrée/A applique le profil sans activer la caméra.|Влево/вправо или Enter/A применяет профиль без включения.
Bodycam|随身相机|Bodycam|Cámara corporal|Bodycam|Нагрудная камера
Tactical FPS|战术第一人称|Taktische Egoansicht|Primera persona táctica|Vue tactique|Тактический вид
Immersive FPS|沉浸第一人称|Immersive Egoansicht|Primera persona inmersiva|Vue immersive|Иммерсивный вид
Bodycam forward offset (cm)|相机前移（厘米）|Kameraabstand (cm)|Distancia frontal (cm)|Décalage avant (cm)|Вынос камеры (см)
Distance in front of the upper torso; larger values clear more of the arms.|上身前方距离，增大可减少手臂穿模。|Abstand vor dem Oberkörper; größer für mehr Armfreiheit.|Distancia delante del torso; más distancia evita brazos.|Distance devant le torse ; plus grande pour dégager les bras.|Расстояние перед торсом; большее значение освобождает обзор.
Bodycam height (cm)|相机高度（厘米）|Kamerahöhe (cm)|Altura de cámara (cm)|Hauteur caméra (cm)|Высота камеры (см)
Vertical offset above or below the upper spine.|上脊柱的垂直偏移。|Vertikaler Versatz zur oberen Wirbelsäule.|Desplazamiento vertical desde la columna superior.|Décalage vertical par rapport au haut du dos.|Вертикальный сдвиг относительно верхней части спины.
Bodycam shoulder offset (cm)|相机肩部偏移（厘米）|Schulterversatz (cm)|Desplazamiento lateral (cm)|Décalage épaule (cm)|Боковой сдвиг (см)
Negative left, zero centre, positive right.|负值向左，零居中，正值向右。|Negativ links, null Mitte, positiv rechts.|Negativo izquierda, cero centro, positivo derecha.|Négatif gauche, zéro centre, positif droite.|Минус влево, ноль по центру, плюс вправо.
Adaptive body clearance|自适应防穿模|Adaptive Körperfreiheit|Separación corporal adaptativa|Dégagement adaptatif|Адаптивный зазор тела
Adjust the mount around sampled head and upper-arm bones.|根据头部和上臂骨骼调整位置。|Position an Kopf- und Oberarmknochen anpassen.|Ajusta la posición según cabeza y brazos.|Ajuste la position selon la tête et les bras.|Корректирует положение по костям головы и рук.
Native view / look angle|原生视角 / 角度限制|Native Ansicht / Blickwinkel|Vista nativa / ángulo|Vue native / angle|Штатный вид / угол
Native view / body clearance|原生视角 / 身体避让|Native Ansicht / Körperfreiheit|Vista nativa / cuerpo|Vue native / dégagement|Штатный вид / зазор тела
Native view / obstacle check|原生视角 / 障碍检测|Native Ansicht / Hindernisprüfung|Vista nativa / obstáculo|Vue native / obstacle|Штатный вид / препятствие"""
# Fail if duplicate or partial translations are accidentally authored.
parsed=[x.split('|') for x in rows.splitlines()];assert all(len(x)==6 for x in parsed)
assert len({x[0].upper() for x in parsed})==len(parsed)
anchor='First-Person View|第一人称|Egoansicht|Primera persona|Vue subjective|Вид от первого лица'
existing={x.split('|')[0].upper() for x in s.splitlines() if x.count('|')==5}
missing='\n'.join('|'.join(x) for x in parsed if x[0].upper() not in existing)
if missing:
    assert anchor in s
    s=s.replace(anchor,anchor+'\n'+missing,1)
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
print(f'{len(parsed)} camera translations, {len(new)} new CJK/Cyrillic raster labels')
