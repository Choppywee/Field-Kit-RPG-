"""Rasterize Chinese and Russian interface labels; leave prior art intact."""
from pathlib import Path
import re
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
p=root/'packages/fieldkit_inventory/scripts/lib/fieldkit_settings.luau'
s=p.read_text()
rows = """FIELDKIT / TALENT TREE|FIELDKIT / 天赋树|FIELDKIT / ДЕРЕВО ТАЛАНТОВ
TALENT POINTS|天赋点|Очки талантов
PRESTIGE|转生|Престиж
SPENT|已花费|Потрачено
BRANCHES|天赋分支|Ветки талантов
No enabled talents|暂无可用天赋|Нет доступных талантов
PAGE|页|Страница
No talents match this filter|没有符合筛选条件的天赋|Нет талантов по этому фильтру
RANK|等级|Ранг
CURRENT RANK|当前等级|Текущий ранг
REQUIRES|前置条件|Требования
COOLDOWN|冷却时间|Перезарядка
No talent selected|未选择天赋|Талант не выбран
MAXIMUM RANK|最高等级|Максимальный ранг
NEXT RANK|下一级|Следующий ранг
LV|等级|Ур.
Level|等级|Уровень
PROTECTED STORY VIEW|剧情保护模式|Защищённый режим сюжета
Live services are suspended during this sequence.|此剧情期间暂停实时功能。|Во время этой сцены игровые функции приостановлены.
Resume gameplay and reopen FieldKit to perform actions.|恢复游戏后重新打开 FieldKit 执行操作。|Вернитесь в игровой режим и снова откройте FieldKit.
FIELDKIT / SHOP|FIELDKIT / 商店|FIELDKIT / МАГАЗИН
WALLET|现金|Наличные
DEL / X   RETURN|DEL / X 返回|DEL / X — назад
BUILT|已建造|Построено
Fuel:|燃料：|Топливо:
Input:|投入：|Вход:
+5 kg pack capacity per level|每级增加 5 公斤背包容量|+5 кг к вместимости за уровень
+10% expedition speed per level|每级增加 10% 远征速度|+10% к скорости экспедиции за уровень
Lv 2 reduces batch fuel by 1|升至 2 级后每批生产少消耗 1 单位燃料|Ур. 2 снижает расход топлива на партию на 1
BLEED|出血|Кровотечение
FRACTURE|骨折|Перелом
LOST|缺失|Утрачено
BLOOD|血量|Объём крови
TRAUMA|创伤|Травма
FIELDKIT / MEDICAL|FIELDKIT / 医疗|FIELDKIT / МЕДИЦИНА
NATIVE HEALTH|游戏生命值|Здоровье персонажа
FIELDKIT / LAZARUS IMPLANTS|FIELDKIT / LAZARUS 植入体|FIELDKIT / ИМПЛАНТЫ LAZARUS
EMPTY / OFFLINE|空槽 / 未启用|Пусто / отключено
Upgrade +|升级 +|Улучшить +
FIELDKIT / PARTY|FIELDKIT / 队伍|FIELDKIT / ОТРЯД
SURVIVORS|幸存者|Выжившие
NEXT CIVILIAN|下一位平民|Следующий гражданский
YOUR PARTY|你的队伍|Ваш отряд
RECRUIT NPC|招募 NPC|Нанять NPC
SPAWN RANDOM AVAILABLE MODEL|随机生成可用角色模型|Создать случайную доступную модель
ADD RECRUIT|添加队员|Добавить бойца
NEARBY CIVILIAN|附近的平民|Гражданский поблизости
RECRUIT|招募|Нанять
No recruited survivors|尚未招募幸存者|Нет нанятых выживших
No eligible civilians nearby|附近没有可招募的平民|Поблизости нет подходящих гражданских
Party disabled in FieldKit General settings|队伍功能已在常规设置中关闭|Отряд отключён в общих настройках FieldKit
FIELDKIT / FINANCE|FIELDKIT / 金融|FIELDKIT / ФИНАНСЫ
SIMULATED MARKET    /    DAY|模拟市场 / 第|Симуляция рынка / День
14 DAYS    /    SIMULATED HISTORY|14 天 / 模拟历史|14 дней / Симулированная история
7 DAYS    /    RANDOM SCENARIO|7 天 / 随机预测|7 дней / Случайный сценарий
TODAY|今天|Сегодня
HELD|持有|В наличии
PROGRESS|进度|Прогресс
SITE|地点|Место
Standing|声望|Репутация
Nearby claim projections  /  240 m sectors|附近领地预测 / 240 米区域|Ближайшие территории / секторы 240 м
Territory map available in free roam.|自由活动时可查看领地地图。|Карта территорий доступна в свободной игре.
Kill infected near living survivors: +2 per faction.  Kill a survivor: -12 with their faction.|在幸存者附近击杀感染者：相关派系声望 +2；击杀幸存者：其派系声望 -12。|Убийство заражённых рядом с выжившими: +2 к фракции. Убийство выжившего: −12 к его фракции.
Configure territory warfare under Settings > Outbreak. Infected cannot become allies.|在设置 > 疫情中配置领地冲突。感染者无法成为盟友。|Настройте борьбу за территории в разделе «Вспышка». Заражённые не могут стать союзниками.
Main tab previous|上一个主标签|Предыдущая вкладка
Main tab next|下一个主标签|Следующая вкладка
Character / talents|角色 / 天赋|Персонаж / таланты
Character / quest XP|角色 / 任务经验|Персонаж / опыт заданий
Character / cancel quest XP|角色 / 取消任务经验|Персонаж / отмена опыта заданий
Talents / previous branch|天赋 / 上一分支|Таланты / предыдущая ветка
Talents / next branch|天赋 / 下一分支|Таланты / следующая ветка
Talents / filter|天赋 / 筛选|Таланты / фильтр
Talents / respec|天赋 / 重置|Таланты / сброс
Talents / prestige|天赋 / 转生|Таланты / престиж
Shop / sort|商店 / 排序|Магазин / сортировка
Shop / text entry|商店 / 文字输入|Магазин / ввод текста
Shop / custom ammo decrease|商店 / 减少自定义弹药数量|Магазин / уменьшить количество патронов
Building / scan nearby prop|建造 / 扫描附近物体|Стройка / сканировать объект рядом
Building / favorite|建造 / 收藏|Стройка / избранное
Wall / fence grip (hold)|墙壁 / 围栏攀爬（按住）|Захват стены / ограды (удерживать)
Expanded medical|扩展医疗|Расширенная медицина
Blood reserve, internal trauma, wound infections, prosthetics and research drops.|血量储备、内伤、伤口感染、义肢以及研究物品掉落。|Запас крови, внутренние травмы, инфекции ран, протезы и находки для исследований.
LAZARUS implants|LAZARUS 植入体|Импланты LAZARUS
Enable installed biomechanical enhancements and implant purchasing.|启用已安装的生物机械强化以及植入体购买。|Включить установленные биомеханические усиления и покупку имплантов.
Repeatable cash contracts using the existing world and save systems.|使用现有世界与存档系统的可重复现金合约。|Повторяемые денежные контракты в существующем мире и системе сохранений.
Show tracked contract progress and completion banners.|显示追踪合约的进度及完成横幅。|Показывать прогресс отслеживаемого контракта и уведомление о завершении.
Mark the tracked objective if supported by VISE.|在 VISE 支持时标记追踪目标。|Отмечать отслеживаемую цель, если VISE это поддерживает.
Story view protects missions; medical care is available in safe gameplay. Off allows other live actions.|剧情保护模式可保护任务；安全游戏状态下可进行医疗操作。关闭后允许其他实时操作。|Защищённый режим сохраняет ход сюжета; лечение доступно в безопасном состоянии. Выкл. разрешает другие игровые действия.
Show and allow the inventory shortcut.|显示并启用物品栏快捷键。|Показывать и разрешать открытие инвентаря.
Show and allow the character screen.|显示并启用角色界面。|Показывать и разрешать экран персонажа.
Recruit civilian allies and deploy your saved roster in free roam.|招募平民盟友并在自由活动时部署已保存的队员。|Нанимать гражданских союзников и развёртывать сохранённый отряд в свободной игре.
Purchase, train and deploy animals from a persistent roster.|购买、训练及部署持久保存的宠物。|Покупать, тренировать и выпускать животных из сохранённого списка.
Track driven vehicles and enable verified vehicle services and tuning.|追踪驾驶过的车辆，并启用可用的车辆服务与改装。|Отслеживать использованные машины и включать поддерживаемые услуги и тюнинг.
Keep inventory open when hurt or wanted; pursuit may override the mission flag for Inventory only.|受伤或被通缉时保持物品栏可用；追捕状态仅可覆盖物品栏的任务限制。|Разрешать инвентарь при ранении или розыске; погоня может снять ограничение миссии только для инвентаря.
Suspend the mod; retain all saved items and points.|暂停模组，保留所有已保存物品和点数。|Приостановить мод, сохранив предметы и очки.
Show FieldKit gameplay messages.|显示 FieldKit 游戏消息。|Показывать игровые уведомления FieldKit.
Optional persistent regional injuries; simulated hit location, native HP intact.|可选的持久分部伤害；模拟命中位置，保留游戏原生生命值。|Опциональные постоянные травмы частей тела; имитация попадания без замены штатной шкалы здоровья.
Untreated wounds deteriorate and drain native health every five seconds.|未处理的伤口会恶化，并每五秒减少生命值。|Необработанные раны ухудшаются и снижают здоровье каждые пять секунд.
Severe limb injuries require splints.|严重肢体损伤需要夹板。|Тяжёлые травмы конечностей требуют шин.
Damaged legs slow running; injured arms reduce melee power.|腿部损伤降低奔跑速度；手臂受伤降低近战威力。|Травмы ног замедляют бег; травмы рук снижают силу ближнего боя.
Small real-time injury silhouette next to the minimap.|小地图旁显示小型实时伤害人体图。|Компактная схема травм рядом с мини-картой в реальном времени.
Outdoor radiation depletes health unless a mask has filter life.|户外辐射会降低生命值，佩戴仍有滤芯寿命的面罩可防护。|На улице радиация снижает здоровье, если маска не защищена рабочим фильтром.
Use native weather during radiation mode.|辐射模式下使用游戏原生天气。|Использовать штатную погоду в режиме радиации.
Use a supported native hurricane or thunderstorm instead of fog.|使用受支持的原生飓风或雷暴代替雾天。|Использовать поддерживаемый ураган или грозу вместо тумана.
Exposed non-infected ambient humans lose health; radiation victims do not reanimate.|暴露于辐射的非感染平民会失去生命值；辐射死者不会复活。|Незаражённые NPC теряют здоровье от облучения; погибшие не оживают.
Nearby outdoor civilians affected by radiation.|受辐射影响的附近户外平民。|Гражданские рядом на открытом воздухе, подверженные радиации.
Higher intensity accelerates dose and filter drain.|强度越高，累积辐射剂量和滤芯消耗越快。|Рост интенсивности ускоряет облучение и расход фильтра."""
rows += """
Tab / shoulder wheel shortcut|Tab / 肩键武器轮快捷键|Tab / бамперы: меню оружия
Artifacts of Lazarus|LAZARUS 遗物|Артефакты LAZARUS
Normal artifact drop (%)|普通感染者遗物掉率（%）|Артефакты с обычных заражённых (%)
Fast artifact drop (%)|快速感染者遗物掉率（%）|Артефакты с быстрых заражённых (%)
Elite artifact drop (%)|精英感染者遗物掉率（%）|Артефакты с элитных заражённых (%)
Boss artifact drop (%)|首领遗物掉率（%）|Артефакты с боссов (%)
Fracture artifact drop (%)|裂变狩猎遗物掉率（%）|Артефакты с охоты Fracture (%)
Collectible cards|收藏卡牌|Коллекционные карты
Normal card drop (%)|普通感染者卡牌掉率（%）|Карты с обычных заражённых (%)
Fast card drop (%)|快速感染者卡牌掉率（%）|Карты с быстрых заражённых (%)
Elite card drop (%)|精英感染者卡牌掉率（%）|Карты с элитных заражённых (%)
Boss card drop (%)|首领卡牌掉率（%）|Карты с боссов (%)
Experimental UFO appearances|实验性 UFO 外观|Экспериментальный внешний вид НЛО
Learn radio OFF|识别电台关闭状态|Запомнить отключённое радио
Native score suppression|抑制游戏原声配乐|Подавление штатной фоновой музыки
Leave camera to VISE|由 VISE 控制相机|Передать камеру VISE
Flight / land|飞行 / 降落|Полёт / посадка
Trade with targeted civilian|与目标平民交易|Торговать с выбранным гражданским
Emergency stop|紧急停止|Аварийная остановка
Previous local category|上一个分类|Предыдущая категория
Next local category|下一个分类|Следующая категория
Menu up|菜单向上|Меню вверх
Menu down|菜单向下|Меню вниз
Menu left|菜单向左|Меню влево
Menu right|菜单向右|Меню вправо
Previous inventory page|物品栏上一页|Предыдущая страница инвентаря
Next inventory page|物品栏下一页|Следующая страница инвентаря
Flight forward|向前飞行|Полёт вперёд
Flight backward|向后飞行|Полёт назад
Flight left|向左飞行|Полёт влево
Flight right|向右飞行|Полёт вправо
Flight ascend / jump|飞行上升 / 跳跃|Полёт вверх / прыжок
Flight descend|飞行下降|Полёт вниз
Flight boost|飞行加速|Ускорение полёта
Build / Place|建造 / 放置|Стройка / разместить
Build / Next prop|建造 / 下一个物体|Стройка / следующий объект
Build / Copy target|建造 / 复制目标|Стройка / копировать цель
Build / Shelter|建造 / 避难所|Стройка / убежище
Build / Undo|建造 / 撤销|Стройка / отменить
Build / Redo|建造 / 重做|Стройка / повторить
Build / Grid|建造 / 网格|Стройка / сетка
Build / Fine|建造 / 精细调整|Стройка / точная настройка
Build / Rotate left|建造 / 向左旋转|Стройка / повернуть влево
Build / Rotate right|建造 / 向右旋转|Стройка / повернуть вправо
Build / Farther|建造 / 移远|Стройка / дальше
Build / Closer|建造 / 移近|Стройка / ближе
Build / Raise|建造 / 升高|Стройка / поднять
Build / Lower|建造 / 降低|Стройка / опустить
Build / Guard type|建造 / 守卫类型|Стройка / тип охранника
Build / Post guard|建造 / 设置守卫|Стройка / поставить охранника
Build / Undo guard|建造 / 移除守卫|Стройка / убрать охранника
Build / Duplicate last|建造 / 复制上一个|Стройка / дублировать последний объект
Build / Move last|建造 / 移动上一个|Стройка / переместить последний объект
Build / Placement toggle / exit|建造 / 切换或退出放置|Стройка / переключить или выйти из размещения"""
rows="\n".join("|".join((en,zh,en,en,en,ru)) for en,zh,ru in (line.split("|") for line in rows.splitlines()))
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
print(f'{len(parsed)} interface translations, {len(new)} new CJK/Cyrillic raster labels')
