"""Build original FieldKit talent data and logos from the owner's supplied specification.
Run: python tools/build_talent_catalog.py /path/to/Pasted\ text.txt
"""
import re, json, csv, sys, math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT=Path(__file__).resolve().parents[1]
src=Path(sys.argv[1]).read_text()
cats=[]
rows=[]
category=None
for line in src.splitlines():
 m=re.match(r'### CATEGORY (\d+) — (.+?) \((\d+) TALENTS\)',line)
 if m:
  category=m.group(2).title();cats.append(category)
 m=re.match(r'(\d+)\. \*\*(.+?):\*\* (.+)$',line)
 if m and category and 1<=int(m.group(1))<=346:
  rows.append((int(m[1]),m[2],m[3],category))
assert len(rows)==346 and len(cats)==15
# id: (effect key, total max, level, precise implemented behavior, module, prerequisites)
F={
6:('medical',.30,1,'Up to 30% more healing from FieldKit medical supplies; does not alter native treatment speed.','inventory',[]),
13:('longAccuracy',.20,100,'Up to 20% reduced shot inaccuracy with a recognized long gun; applies to the long-gun group, not rifle-specific mechanics.','combat',[]),
28:('injuryAccuracy',.20,200,'Up to 20% shot inaccuracy reduction while below 40% maximum health.','combat',[13]),
30:('carry',50000,1,'Adds up to 50 kg to the original backpack weight limit.','inventory',[]),
31:('rareLoot',.15,50,'Up to 15 percentage points greater rare kit chance from FieldKit infected corpse caches.','outbreak',[30]),
32:('hunger',.12,1,'Up to 12% slower Outbreak hunger depletion; native food poisoning is not exposed.','outbreak',[]),
33:('staminaUse',.20,1,'Up to 20% stamina depletion reduction through the live stamina modifier.','stats',[]),
37:('lastStand',.25,200,'At 20% health or below, triggers up to 25% incoming damage reduction for 8 seconds; 90-second cooldown. Does not reverse fatal hits.','combat',[]),
39:('infection',.35,1,'Up to 35% less infection exposure from verified infected damage.','outbreak',[]),
40:('thirst',.25,50,'Up to 25% slower Outbreak hydration depletion.','outbreak',[]),
43:('hydration',.30,1,'Up to 30% more hydration restored by FieldKit drinks.','outbreak',[]),
44:('hunger',.25,100,'Up to 25% slower Outbreak hunger depletion.','outbreak',[32]),
52:('food',.20,50,'Up to 20% more hunger restored by food; consumes the same item count.','outbreak',[]),
55:('regen',.005,100,'Recover up to 0.5% max health every 5 seconds after 12 damage-free seconds, below 90% health.','stats',[]),
59:('outbreakResist',.15,400,'Up to 15% less Outbreak infection, hunger and thirst accumulation.','outbreak',[39,44]),
118:('buyDiscount',.10,1,'Up to 10% less cost on FieldKit supply purchases and 10% more on eligible civilian sales. Native shops excluded.','inventory',[]),
154:('wholesaleDiscount',.12,100,'Up to 12% off FieldKit drug and valuable wholesale supply purchases.','inventory',[118]),
179:('torque',.15,50,'Up to 15% more torque through the existing verified driven-vehicle power modifier.','stats',[]),
185:('noise',.20,1,'Up to 20% reduction in global player noise multiplier; individual footsteps are not exposed.','stats',[]),
205:('maxStamina',.15,50,'Up to 15% bonus to live maximum stamina rank, limited by the existing game cap.','stats',[33]),
207:('carry',15000,100,'Up to 15 kg additional backpack capacity; combined carry bonuses are capped.','inventory',[30]),
208:('melee',.20,1,'Up to 20% additional unarmed damage via the existing melee modifier.','stats',[]),
217:('jump',5.5,100,'Adds up to 5.5 m/s to the 5 m/s jump launch target (10.5 m/s max); retains stronger shoe upgrades.','stats',[]),
227:('medkit',.30,50,'Up to 30% additional FieldKit first-aid-kit healing.','inventory',[6]),
233:('food',.15,100,'Up to 15% more hunger restored by FieldKit food during Outbreak.','outbreak',[52]),
236:('criticalHeal',.30,200,'Up to 30% more medical healing while below 30% health.','inventory',[227]),
240:('medicalLoot',.20,100,'Up to 20 percentage points higher medical cache selection chance from infected corpse loot.','outbreak',[]),
337:('xpAll',.15,600,'Up to 15% more FieldKit XP from confirmed damage, kills and quests.','progress',[]),
340:('rareLoot',.25,800,'Up to 25 percentage points more rare upgrade kit chance from infected supply caches.','outbreak',[31]),
}
# Additional original talents use only existing supported integration paths.
extra=[
('Sidearm Specialist','Combat','sideDamage',.22,1,'Up to 22% additional damage with recognized sidearms.','combat',[]),
('Longarm Specialist','Combat','longDamage',.22,50,'Up to 22% additional damage with recognized long guns.','combat',[]),
('Pistol Precision','Combat','sideAccuracy',.20,50,'Up to 20% less shot inaccuracy with recognized sidearms.','combat',[347]),
('Combat Readiness','Combat','fullDamage',.12,200,'Up to 12% more firearm damage while at or above 90% health.','combat',[]),
('Desperation','Combat','criticalDamage',.15,200,'Up to 15% more firearm damage while below 30% health.','combat',[]),
('Reinforced Weave','Combat','resist',.12,100,'Up to 12% incoming damage resistance, composed with existing armor upgrades.','combat',[]),
('Iron Will','Combat','injuryResist',.15,400,'Up to 15% incoming damage resistance below 50% health.','combat',[352]),
('Focus Reserve','Combat','focus',.8,200,'Up to 0.8 Focus charge per second, only with unlocked inactive native Focus.','stats',[]),
('Ammunition Bearer','Survival','ammoReserve',200,50,'Adds up to 200 units of saved reserve ammunition per ammunition type.','inventory',[30]),
('Cache Recovery','Survival','ammoYield',.50,100,'Up to 50% more usable ammunition from a consumed mixed ammo cache.','inventory',[355]),
('Trail Cook','Survival','ration',.30,200,'Up to 30% extra hunger restoration from trail rations.','outbreak',[52]),
('Water Steward','Survival','hydration',.20,200,'Up to 20% additional hydration from drinks.','outbreak',[43]),
('Trauma Dressings','Medicine','bandage',.40,50,'Up to 40% additional health restored by FieldKit bandages.','inventory',[6]),
('Adrenaline Efficacy','Medicine','adrenaline',.30,200,'Up to 30% additional healing from FieldKit adrenaline shots.','inventory',[6]),
('Field Disinfection','Medicine','treatment',.30,50,'Up to 30% more infection exposure removed by FieldKit medical supplies.','outbreak',[39]),
('Quarantine Training','Medicine','infection',.20,400,'Up to 20% additional infection resistance.','outbreak',[361]),
('Horde Veteran','Survival','hordeXP',.30,400,'Up to 30% more FieldKit XP while an Outbreak horde window is active. Includes non-zombie awards earned in that window.','outbreak',[59]),
('Salvage Payout','Survival','cashLoot',.40,100,'Up to 40% larger cash caches from infected corpses.','outbreak',[31]),
('Supply Recovery','Survival','quantityLoot',2,200,'Up to two extra units in each non-cash infected corpse supply cache.','outbreak',[31]),
('Medical Purchasing','Medicine','medicalDiscount',.12,50,'Up to 12% off FieldKit medical supply purchases.','inventory',[6]),
('Ammo Supply Contract','Enterprise','ammoDiscount',.12,200,'Up to 12% off FieldKit mixed ammo cache purchases.','inventory',[355]),
('Valuable Appraiser','Influence','valueSale',.12,200,'Up to 12% more cash for FieldKit valuables sold to eligible civilians.','inventory',[118]),
('Street Connections','Criminal','drugSale',.12,200,'Up to 12% more game wallet cash from fictional FieldKit drug sales.','inventory',[118]),
('Night Watch','Survival','nightSurvival',.20,400,'Up to 20% less hunger and thirst accumulation during Outbreak night activity.','outbreak',[40,44]),
('Combat Scholar','Combat','xpCombat',.12,100,'Up to 12% more XP from verified damage and kills.','progress',[]),
('Quest Scholar','Exploration','xpQuest',.20,100,'Up to 20% more XP from verified or manually confirmed quest completions.','progress',[]),
('Quiet Operator','Stealth','noise',.15,200,'Up to 15% additional player noise reduction through the existing native noise owner.','stats',[185]),
('Cache Reach','Exploration','pickupReach',1.5,50,'Up to 1.5 m additional reach for persistent FieldKit ground caches.','inventory',[]),
('Fortified Vitality','Athletics','maxHealth',.15,200,'Up to 15% bonus to actual maximum health, within FieldKit native cap.','stats',[]),
('Long Haul','Athletics','staminaUse',.15,400,'Up to 15% additional stamina depletion reduction.','stats',[33]),
('Seasoned Survivor','Legendary','hordeLoot',.25,600,'Up to 25 percentage points extra zombie corpse loot chance during active horde windows.','outbreak',[59]),
('Ascendant Recovery','Legendary','regen',.005,1000,'Up to 0.5% additional passive health recovery per five seconds; requires damage-free interval. Retained through prestige.','stats',[55]),
('Ascendant Arsenal','Legendary','firearmDamage',.15,1000,'Up to 15% additional firearm damage, capped with other talent damage. Retained through prestige.','combat',[347,348]),
('Master Quartermaster','Legendary','carry',15000,800,'Up to 15 kg more backpack capacity subject to the global carry cap.','inventory',[207]),
('Mythic Endurance','Legendary','maxStamina',.12,800,'Up to 12% additional live max stamina bonus within native cap.','stats',[205]),
]
for i,(n,c,k,m,l,d,mod,pre) in enumerate(extra,347):
 rows.append((i,n,d,c));F[i]=(k,m,l,d,mod,pre)
# Repair prerequisite IDs programmatically to ensure semantic, functional-only paths.
for n,pre in {353:[352],356:[355],361:[39],362:[361],363:[59],364:[31],365:[31],367:[355]}.items():
 if n in F:
  a=list(F[n]);a[-1]=pre;F[n]=tuple(a)
# Assign explicit late tier ranks. IDs stable. Unsupported entries are reference only.
tiers=[(1,'Novice'),(50,'Apprentice'),(100,'Experienced'),(200,'Expert'),(400,'Master'),(600,'Legendary'),(800,'Mythic'),(1000,'Ascendant')]
def tier(l):return [n for k,n in tiers if l>=k][-1]
module_by_cat={'Engineering':'crafting / engineering','Enterprise':'businesses','Technology':'technology','Safehouses':'persistent properties / bunkers','Leadership':'companions / factions','Criminal':'criminal missions / interactions','Influence':'dialogue / reputation','Exploration':'world exploration','Driving':'vehicle handling APIs','Medicine':'medical / injury systems','Stealth':'stealth APIs','Survival':'survival systems','Combat':'combat APIs','Athletics':'movement / animation APIs','Legendary':'advanced gameplay'}
defs=[]
for i,name,desc,cat in rows:
 if i in F:
  key,v,lv,e,mod,pr=F[i]
  valid_pre=[p for p in pr if p in F and p!=i and F[p][2]<=lv]
  status='Functional with limitations' if ('not ' in e or 'only ' in e or 'rather' in e or 'recognized' in e or 'native cap' in e or 'FieldKit' in e or mod in ['stats','combat','outbreak']) else 'Functional'
  levelRanks=[lv, min(1000,lv+10),min(1000,lv+25),min(1000,lv+50),min(1000,lv+100)]
  if i==30:levelRanks=[1,10,20,50,100]
  if lv==1000:levelRanks=[1000]*5
  typ='Active' if key=='lastStand' else 'Passive'
 else:
  key='none';v=0;lv=[1,50,100,200,400,600,800,1000][min(7,((i-1)%24)//3)];e='Not implemented: no verified effect path in current FieldKit. No points can be spent.'
  mod=module_by_cat[cat];valid_pre=[];status='Requires another gameplay module' if cat in ['Engineering','Enterprise','Technology','Safehouses','Leadership','Excursion'] else 'Registered but not implemented'
  levelRanks=[lv]*5;typ='Unlock' if desc.startswith(('Unlock','Access','Discover','Reveal','Construct','Install','Craft','Hire','Recruit','Operate','Assign','Establish','Generate')) else 'Passive'
 defs.append(dict(id=i,name=name,description=desc,category=cat,icon=f't{i:03d}',tier=tier(lv),type=typ,level=lv,rankLevels=levelRanks,maxRank=5 if typ!='Unlock' else 1,costs=[1,1,1,2,3] if typ!='Unlock' else [1],effect=key,maxEffect=v,implementation=status,detail=e,module=mod,prerequisites=valid_pre,enabled=i in F,cooldown=90 if key=='lastStand' else 0,duration=8 if key=='lastStand' else 0))
def lua(v):
 if isinstance(v,bool):return 'true' if v else 'false'
 if isinstance(v,str):return json.dumps(v,ensure_ascii=False)
 if isinstance(v,(float,int)):return str(v)
 if isinstance(v,list):return '{'+','.join(map(lua,v))+'}'
 if isinstance(v,dict):return '{'+','.join(k+'='+lua(x) for k,x in v.items())+'}'
 raise TypeError(v)
(ROOT/'scripts/lib/fieldkit_talent_catalog.luau').write_text('-- Generated original FieldKit talent registry; editable data.\nreturn {categories='+lua(cats)+',definitions={\n'+',\n'.join(lua(d) for d in defs)+'\n}}\n')
(ROOT/'docs/TALENT_CATALOG.json').write_text(json.dumps({'categories':cats,'definitions':defs},indent=2,ensure_ascii=False))
with (ROOT/'docs/TALENT_STATUS.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['ID','Name','Category','Level','Status','Effect','Module','Prerequisites']);w.writerows([d['id'],d['name'],d['category'],d['level'],d['implementation'],d['detail'],d['module'],','.join(map(str,d['prerequisites']))] for d in defs)
# Original icon family, category-specific marks and a unique talent monogram +
# encoded geometric motif. Individual PNGs rendered at high resolution.
folder=ROOT/'scripts/fieldkit_assets/talents';folder.mkdir(exist_ok=True)
palette=['#F47383','#79D8A4','#D3A0F4','#E9AE65','#7EDBE1','#EAC774','#78ADF1','#B5A4E8','#A2DF75','#E986B9','#6FDFE7','#75D9B8','#D6AA7E','#EBA6CE','#F5C962']
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',23)
small=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',10)
for d in defs:
 idx=cats.index(d['category']);c=palette[idx];n=d['id'];im=Image.new('RGBA',(96,96),(0,0,0,0));g=ImageDraw.Draw(im)
 g.rounded_rectangle((3,3,92,92),radius=13,fill='#172326',outline=c,width=3)
 g.polygon([(48,9),(78,25),(78,61),(48,78),(18,61),(18,25)],outline=c,width=2)
 # Category insignia: rotating number of points, ring or shield. Inner monogram individualized.
 k=3+idx%6;ang=math.pi/2+idx*.27
 pts=[(48+29*math.cos(ang+2*math.pi*j/k),43+29*math.sin(ang+2*math.pi*j/k)) for j in range(k)]
 g.line(pts+[pts[0]],fill=c,width=2)
 for b in range(9):
  if (n>>b)&1:
   a=b*math.pi*2/9; x=48+35*math.cos(a);y=42+35*math.sin(a)
   g.ellipse((x-2.5,y-2.5,x+2.5,y+2.5),fill=c)
 parts=re.findall(r'[A-Za-z]+',d['name']);abbr=(''.join(x[0] for x in parts[:3]) if len(parts)>1 else parts[0][:3]).upper()
 g.rounded_rectangle((19,29,77,57),radius=6,fill='#10181B')
 g.text((48,43),abbr,font=font,fill=c,anchor='mm')
 g.rounded_rectangle((23,69,73,85),radius=4,fill='#10181B')
 g.text((48,77),f'{n:03}',font=small,fill='#D4E1DD',anchor='mm')
 im.save(folder/f"t{n:03}.png")
print(f'{len(defs)} talent definitions, {len(F)} usable, {len(cats)} categories, {len(list(folder.glob("*.png")))} logos')
