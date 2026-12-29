-- Character telemetry: native readbacks, applied requests and conditional modifiers.
local S={}
local P=require("@/fieldkit_progress")
local I=require("@/fieldkit_implants")
local E=require("@/fieldkit_equipment_talents")
local B=require("@/fieldkit_backpack")
local function num(v) return type(v)=="number" and v==v and math.abs(v)<1e12 end
local function fmt(v) return num(v) and string.format("%.1f",v) or "--" end
local function pct(v) return num(v) and string.format("%+.1f%%",v*100) or "--" end
local function pair(a,b) return fmt(a).." / "..fmt(b) end
-- Original line icons (16x16 normalized canvas). Drawn with the existing
-- native line renderer, so they stay crisp in every language and resolution.
local icons={
 heart={{8,14,2,8,1,5,3,2,6,2,8,5,10,2,13,2,15,5,14,8,8,14}},
 bolt={{9,1,3,9,7,9,6,15,13,6,9,6,9,1}},
 target={{8,1,8,4},{8,12,8,15},{1,8,4,8},{12,8,15,8},{5,5,11,5,11,11,5,11,5,5}},
 shield={{8,1,14,4,13,10,8,15,3,10,2,4,8,1},{8,4,8,11},{5,7,11,7}},
 fist={{3,7,3,3,5,3,5,6,5,2,7,2,7,6,7,2,9,2,9,6,11,3,13,3,13,11,9,15,5,14,2,10,3,7}},
 pulse={{1,8,4,8,6,3,9,13,11,8,15,8}},
 eye={{1,8,4,4,8,3,12,4,15,8,12,12,8,13,4,12,1,8},{6,6,10,6,10,10,6,10,6,6}},
 wheel={{8,1,13,3,15,8,13,13,8,15,3,13,1,8,3,3,8,1},{2,6,8,8,14,6},{8,8,8,14}},
 shoe={{2,2,6,2,7,8,11,10,15,10,15,14,2,14,2,2},{2,11,15,11},{7,5,9,5},{7,7,10,7}},
 burst={{8,1,10,5,15,5,12,9,14,14,8,12,2,14,4,9,1,5,6,5,8,1}},
 blade={{2,14,13,2,15,1,14,6,5,15},{2,10,7,15}},
 bag={{5,4,5,2,11,2,11,4},{3,4,13,4,15,14,1,14,3,4},{5,8,11,8,11,12,5,12,5,8}},
 cash={{2,3,14,3,14,13,2,13,2,3},{10,5,6,5,5,8,11,8,10,11,6,11},{8,4,8,12}},
 scale={{8,1,8,15},{3,15,13,15},{2,4,14,4},{3,4,1,10,5,10,3,4},{13,4,11,10,15,10,13,4}},
 ruler={{4,1,12,1,12,15,4,15,4,1},{4,4,8,4},{4,8,9,8},{4,12,8,12}},
 wing={{8,13,2,8,1,2,5,6,8,9,11,6,15,2,14,8,8,13}},
 arrow={{8,15,8,2,3,7},{8,2,13,7}},
 drop={{8,1,13,8,14,11,11,15,5,15,2,11,3,8,8,1}},
 bone={{2,3,4,1,6,3,12,9,14,9,15,11,13,14,11,15,9,13,3,7,1,6,2,3}},
 wave={{1,5,4,3,7,5,10,3,15,5},{1,10,4,8,7,10,10,8,15,10}},
 chip={{3,3,13,3,13,13,3,13,3,3},{6,6,10,6,10,10,6,10,6,6},{6,1,6,3},{10,1,10,3},{6,13,6,15},{10,13,10,15},{1,6,3,6},{13,10,15,10}},
 cross={{6,1,10,1,10,6,15,6,15,10,10,10,10,15,6,15,6,10,1,10,1,6,6,6,6,1}},
 clock={{8,1,13,3,15,8,13,13,8,15,3,13,1,8,3,3,8,1},{8,3,8,8,11,10}},
}
local attrIcons={"fist","pulse","target","heart","bolt","eye","shield","wheel","shoe"}
local function statIcon(name)
 local n=name:lower()
 for i,a in ipairs(P.attributes) do if n==a:lower() then return attrIcons[i] end end
 for _,v in ipairs({{"focus","target"},{"stamina","bolt"},{"health","heart"},{"regeneration","heart"},{"armor","shield"},{"resistance","shield"},{"critical","burst"},{"weapon","blade"},{"melee","fist"},{"run","shoe"},{"jump","arrow"},{"flight","wing"},{"spread","target"},{"noise","eye"},{"xp","burst"},{"swim","wave"},{"climb","arrow"},{"vehicle","wheel"},{"backpack","bag"},{"cash","cash"},{"alignment","scale"},{"height","ruler"},{"weight","scale"},{"muscle","fist"},{"bleed","drop"},{"blood","drop"},{"fracture","bone"},{"hydration","drop"},{"medical","cross"},{"trauma","cross"},{"radiation","burst"},{"outbreak","shield"},{"hunger","pulse"},{"infection","shield"},{"talent","burst"}}) do
  if n:find(v[1],1,true) then return v[2] end
 end
 return "chip"
end
function S.critical(p,pack,level,implants)
 local rank=p and p.attrs[6] or 1
 local optics=implants and I.active(pack,2) or 0
 local bonus=optics>0 and (I.stats(2,optics,I.level(pack,2,optics)).damage or 0) or 0
 return math.clamp(.05+P.bonus(rank)*.2+(level or 0)*.00001+bonus*.05,0,.35),math.clamp(1.5+P.bonus(rank)*.4+(level or 0)*.00004+bonus*.15,1.5,2.5)
end
function S.new(call,notify)
 local r={page=1,offset=0,focus="details",time=0,hits=0,bonusDamage=0,shot=-99,record={},chance=.05,mult=1.5}
 function r:prepare(p,pack,level,gun,ped,enabled,gameplay,dt,implants)
  self.time+=dt
  self.chance,self.mult=S.critical(p,pack,level,implants)
  self.enabled=enabled and gun~=nil
  if self.ped~=ped then self.hits=0;self.bonusDamage=0;self.talentCache=nil;self.offset=0 end
  if self.ped~=ped or self.gun~=gun or not gameplay or not self.enabled then self.shot=-99 end
  self.ped=ped;self.gun=gun;self.ready=self.enabled and gameplay
  if self.ready then local ok,v=call("PED::IS_PED_SHOOTING","h->b",ped);if ok and v==true then self.shot=self.time end end
 end
 -- Upstream sampler confirms direct player attribution and actual health loss.
 -- No synthetic finishing blow; native kill attribution and loot stay authoritative.
 function r:hit(h,loss,roll)
  if not self.ready or self.time-self.shot>1.5 or not num(loss) or loss<=0 or (roll or math.random())>=self.chance or h==self.ped then return 0 end
  local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
  if not ok or not num(hp) or hp<=1 then return 0 end
  local target=math.max(1,hp-math.floor(loss*(self.mult-1)))
  if target>=hp then return 0 end
  if not call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,target,"0x0000000000000000","0x0000000000000000",false,false) then return 0 end
  local a,after=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
  if not a or after~=target then return 0 end
  self.hits+=1;self.bonusDamage+=hp-after
  if self.time-(self.lastNotice or -99)>.8 then self.lastNotice=self.time;notify("Critical hit +"..(hp-after)) end
  return hp-after
 end
 function r:open()
  self.focus="details";self.offset=0
 end
 function r:input(X,review)
  if review then self.focus="details" end
  if X.bind("context") then
   if not review then self.focus=self.focus=="details" and "attributes" or "details" end
   return true
  end
  if X.bind("pageup") or (X.statsScrollPad and X.statsScrollPad("prev")) then self.offset=math.max(0,self.offset-12);self.focus="details";return true end
  if X.bind("pagedown") or (X.statsScrollPad and X.statsScrollPad("next")) then self.offset+=12;self.focus="details";return true end
  if self.focus=="details" then
   if X.bind("left") then self.page=(self.page-2)%5+1;self.offset=0;return true end
   if X.bind("right") then self.page=self.page%5+1;self.offset=0;return true end
   if X.bind("up") then self.offset=math.max(0,self.offset-1);return true end
   if X.bind("down") then self.offset+=1;return true end
   if X.bind("confirm") then if not review then self.focus="attributes" end;return true end
  end
  return false
 end
 function r:draw(X,p,pack,worn,who,cfg,rect,txt,line,pal,fit,note,stroke)
  local info=X.progress.profile or {};local e=X.progress.effects;local v=self.record or {};local protected=X.review or not v.valid
  if protected then v={} end
  local m=v.mods or {};local am=v.am or {}; local stat=v.stat or {};local eq=v.eq or {}
  local function t(x,y,s,z,c,b,a,w)
   s=tostring(s);txt(x,y,s,math.max(8,fit(s,z,w or 540)),c,b,a)
  end
  local green={.42,.93,.59,1}
  local details=self.focus=="details" or X.review
  local function card(x,y,w,h,selected,good)
   rect(x,y,w,h,selected and pal.accent or good and {.20,.45,.32,1} or pal.border,4)
   rect(x+1,y+1,w-2,h-2,selected and pal.selected or pal.card,3)
  end
  local function glyph(name,x,y,c)
   rect(x-3,y-3,22,22,pal.dark,4)
   if not stroke then return end
   for _,path in ipairs(icons[name] or icons.chip) do for i=1,#path-2,2 do
    stroke(x+path[i],y+path[i+1],x+path[i+2],y+path[i+3],c,1.55)
   end end
  end
  rect(90,66,1420,766,pal.background,7);rect(90,66,1420,4,pal.accent)
  t(116,88,"FIELDKIT / CHARACTER",26,pal.accent,true)
  t(1482,91,who and who.name or "Character unavailable",24,pal.text,true,2)
  t(116,126,"LIVE CHARACTER PROFILE",15,protected and pal.warning or green,true)
  t(1482,127,protected and "LAST KNOWN / PROTECTED" or "Native readback / calculated / conditional",14,protected and pal.warning or pal.muted,true,2)
  rect(112,158,650,595,details and pal.accent or pal.border,5);rect(113,159,648,593,pal.panel,5);rect(776,158,712,595,not details and pal.accent or pal.border,5);rect(777,159,710,593,pal.panel,5)
  local tabs={"VITALS","COMBAT","EQUIPMENT","TALENTS","STATUS"}
  for i,name in ipairs(tabs) do
   local x=124+(i-1)*125;card(x,172,119,32,i==self.page and details,false);if i==self.page then rect(x+5,199,109,2,pal.accent,1) end
   t(x+59,180,name,12,i==self.page and pal.accent or pal.muted,true,1,112)
  end
  local rows={}
  local function add(name,value,good,frac) rows[#rows+1]={name,value,good,frac} end
  local function fraction(a,b) if num(a) and num(b) and b>0 then return math.clamp(a/b,0,1) end end
  local function delta(i,value)
   if protected then return "" end
   local old=e.props[i];local base=old and (i==2 and old.capacity or old.base)
   return num(base) and num(value) and value>base and ("  +"..fmt(value-base)) or ""
  end
  local function mod(name,value,suffix)
   if num(value) and value~=0 then add(name,suffix and (fmt(value)..suffix) or pct(value),value>0) end
  end
  if self.page==1 then
   local hdelta=info.entityMaxHealth and delta(4,info.maxHealth) or ""
   add("Health / capacity",pair(info.health,info.maxHealth)..hdelta,hdelta~="",fraction(info.health,info.maxHealth))
   local requested=not protected and e.props[4] and e.props[4].target
   add("Health cap requested",fmt(requested),requested~=nil and info.entityMaxHealth==requested)
   if not info.entityMaxHealth or (info.pedMaxHealth and info.pedMaxHealth~=info.maxHealth) then add("Ped health cap / separate",fmt(info.pedMaxHealth)) end
   add("Stamina / capacity",pair(info.stamina,info.maxStamina)..delta(2,info.maxStamina),delta(2,info.maxStamina)~="",fraction(info.stamina,info.maxStamina))
   add("Focus / capacity",info.focusMeter~=nil and pair(info.focusMeter,100) or "Meter unavailable",false,fraction(info.focusMeter,100))
   add("Focus availability",info.focusEnabled==true and "Enabled" or info.focusEnabled==false and "Locked" or "Unknown")
   add("Armor points (native)",fmt(info.armor))
   add("Health / stamina game ranks",pair(info.healthRank,info.staminaRank))
   add("Stamina depletion (native)",info.staminaUse and string.format("%.2fx",info.staminaUse) or "--",info.staminaUse and info.staminaUse<1)
   add("Focus recharge / sec (eligible)",protected and "Paused" or (m.angel and "Full while eligible" or fmt((p and (math.min(p.attrs[3],1000)-1)*.002+math.max(0,p.attrs[3]-1000)*.0002 or 0)+(m.focus or 0))))
   add("Maximum health gear bonus",protected and "--" or pct(m.maxHealth),(m.maxHealth or 0)>0)
   add("Stamina rank gear bonus",protected and "--" or pct(m.maxStamina),(m.maxStamina or 0)>0)
   add("Backpack load / capacity",pack and pair(B.weight(pack)/1000,B.capacityNow(pack)/1000).." kg" or "--")
   add("Pocket cash",info.cash and "$"..info.cash or "--")
   add("Alignment",p and P.karmaLabel(p.karma) or "--")
   add("Height",info.height and info.height.." cm" or "--")
   add("Weight rank",fmt(info.weightRank));add("Muscle rank",fmt(info.muscle))
  elseif self.page==2 then
   add("Incoming damage resistance (requested)",v.armorApplied~=nil and pct(1-v.armorApplied) or (protected and "--" or "No modifier confirmed"),v.armorApplied and v.armorApplied<1)
   add("Armor contribution (calculated)",pct(stat.armor),(stat.armor or 0)>0)
   add("Weapon damage (calculated)",v.weaponMultiplier and string.format("%.2fx",v.weaponMultiplier) or "--",v.weaponMultiplier and v.weaponMultiplier>1)
   add("Critical chance",not protected and self.enabled and string.format("%.1f%%",self.chance*100) or "Inactive",self.enabled and not protected)
   add("Critical total damage",not protected and self.enabled and string.format("%.2fx",self.mult) or "Inactive",self.enabled and not protected)
   add("Confirmed critical hits / extra HP",self.hits.." / "..self.bonusDamage)
   add("Melee factor (unarmed)",stat.punch and string.format("%.2fx",stat.punch) or "--",stat.punch and stat.punch>1)
   add("Run speed bonus (eligible)",pct(v.run),(v.run or 0)>0)
   add("Jump vertical target",stat.jump and stat.jump>0 and fmt(stat.jump).." m/s" or "Stock",(stat.jump or 0)>0)
   add("Flight upgrade",v.flightStatus or "Unavailable",stat.flight)
   add("Shot spread (last requested)",e.global[6] and string.format("%.2fx",e.global[6]) or "Stock / unknown",e.global[6] and e.global[6]<1)
   add("Movement noise (last requested)",e.global[7] and string.format("%.2fx",e.global[7]) or "Stock / unknown",e.global[7] and e.global[7]<1)
   mod("Infection resistance (gear)",am.infection);if not protected and X.outbreak.infectionResistance then add("Infection resistance / combined",pct(X.outbreak:infectionResistance()),X.outbreak:infectionResistance()>0) end;mod("Bleed resistance (gear)",am.bleed);mod("Fracture resistance (gear)",am.fracture)
   mod("Regeneration / second (max HP fraction)",am.regen)
   mod("Swim speed",am.swim);mod("Climbing assistance",am.climb);mod("Vehicle torque bonus",m.torque)
   mod("Equipment XP",eq.xp);mod("Artifact / implant / research XP",am.xp)
  elseif self.page==3 then
   add("Held weapon",v.weapon or "--")
   add("Weapon workshop level",tostring(v.weaponLevel or 0),(v.weaponLevel or 0)>0)
   add("Weapon ascension",v.path or "None")
   for _,item in ipairs(worn or {}) do
    local up=pack and pack.upgrades[item.kit]
    add(item.kind,(item.label or item.kind)..(up and (" / Lv "..up.level) or ""),up~=nil)
   end
   if pack then for i,s in ipairs(I.slots) do local tier=I.active(pack,i)
    if tier>0 then add(s[1],s[3][tier].." / Lv "..I.level(pack,i,tier),cfg.implants);add("  "..I.tiers[tier],I.description(i,tier,I.level(pack,i,tier)),cfg.implants) end
   end end
   local art=X.artifacts:equipped();add("Artifact",art and art.name or "Empty",art~=nil)
   for _,name in ipairs({"Eternal Covenant","Black Lazarus"}) do add(name,X.gear:setCount(name).."/3 equipped",X.gear:setCount(name)>=2) end
  elseif self.page==4 then
   local cached=self.talentCache
   if cached and cached.protected==protected and self.time-cached.at<.5 then rows=cached.rows else
   local body=v.body or {};local ctx=v.ctx or {}
   for _,source in ipairs({{"Weapon","weapon",v.weaponLevel or 0},{"Vest","armor",body.vestLevel or 0},{"Helmet","armor",body.helmetLevel or 0}}) do
    local list=E[source[2]]
    for i,d in ipairs(list) do local n=E.stacks(source[3],i,#list)
     if n>0 then local active=E.active(d,ctx)
      add(source[1].." / "..d.name.." x"..n,(active and "ACTIVE " or "CONDITIONAL ")..E.labels[d.stat].." "..pct(d.value*n)..(d.stat2 and (" / "..E.labels[d.stat2].." "..pct(d.value2*n)) or ""),active)
     end
    end
   end
   if p and p.talents then local modules=X.talentModules()
    for _,d in ipairs(X.Talent.definitions) do local rank=p.talents.ranks[d.id]
     if rank then add(d.name.." / Lv "..rank.rank,(modules[d.module] and "UNLOCKED" or "MODULE OFF").." / "..d.effect.." "..fmt(d.maxEffect*math.min(d.maxRank,rank.rank)/d.maxRank),modules[d.module]) end
    end
   end
   self.talentCache={protected=protected,at=self.time,rows=rows}
   end
  else
   for _,a in pairs(X.effects.active or {}) do add(a.d.name or a.d.label or a.d.channel,fmt(math.max(0,a.finish-X.effects.time)).."s / "..a.d.channel.." +"..a.d.power.."%"..(cfg.sideEffects and a.d.penalty>0 and (" / -"..a.d.penalty.."%") or ""),true) end
   if v.path then add(v.path.." ascension","Equipped weapon / conditional",true) end
   for i,s in ipairs(I.slots) do local tier=I.active(pack,i);if tier>0 then add(s[3][tier],cfg.implants and "PASSIVE / equipped" or "Implants disabled",cfg.implants) end end
   add("Advanced medical",cfg.trauma and "Enabled" or "See Medical")
   mod("Injury movement penalty",X.med.slow);mod("Injury melee penalty",X.med.melee)
   add("Radiation",cfg.radiation and "See exposure meter" or "See Radiation settings")
   add("Outbreak",X.outbreak.active and "ACTIVE" or "Inactive")
   for _,k in ipairs({"exposure","hunger","hydration"}) do if num(X.outbreak[k]) then add(k,fmt(X.outbreak[k]).."%") end end
   if pack and cfg.trauma then
    local bleed,fracture,lost=0,0,0;for _,v in pairs(pack.injuries or {}) do if v.bleed>0 then bleed+=1 end;if v.fracture then fracture+=1 end;if v.hp==0 then lost+=1 end end
    add("Bleeding / fractured / lost regions",bleed.." / "..fracture.." / "..lost)
    if cfg.traumaExpanded then local v=pack.medical or {blood=1000,skill=0,concussion=0,organ=0};add("Blood volume",fmt(v.blood/10).."%");add("Concussion / organ trauma",pair(v.concussion,v.organ));add("Medical proficiency",v.skill.."/100") end
   end
   for i,s in pairs(e.status or {}) do add(P.attributes[i].." native",s,s=="LIVE") end
   if not protected then
    local keys={};for k in pairs(X.talentMods or {}) do keys[#keys+1]=k end;table.sort(keys)
    for _,k in ipairs(keys) do local n=X.talentMods[k];if num(n) and n~=0 then add("Talent aggregate / "..k,fmt(n).." (configured)",n>0) end end
   end
  end
  if #rows==0 then add("No entries","Equip or unlock items to populate") end
  self.offset=math.min(self.offset,math.max(0,#rows-12))
  for n=self.offset+1,math.min(#rows,self.offset+12) do local y=216+(n-self.offset-1)*36;local a=rows[n]
   card(124,y,626,32,false,a[3])
   glyph(statIcon(a[1]),132,y+7,a[3] and green or pal.accent)
   if a[4] then rect(157,y+27,585,3,pal.dark,1);if a[4]>0 then rect(157,y+27,585*a[4],3,a[4]<.3 and pal.warning or green,1) end end
   t(160,y+7,a[1],13,pal.muted,true,nil,275);t(740,y+7,a[2],13,a[3] and green or pal.text,true,2,290)
  end
  t(136,653,"DETAIL "..(self.offset+1).."–"..math.min(#rows,self.offset+12).." / "..#rows,13,pal.muted,true)
  X.radiation:drawMeter(rect,txt,pal,136,682,600)
  if p then P.karmaBar(rect,txt,pal,136,737,600,p.karma) end
  if not X.progress.ready or not p then t(800,186,"Character data unavailable / syncing",19,pal.warning,true)
  else
   local lv=P.level(p.xp);local req=P.required(lv);local into=p.xp-P.threshold[lv]
   t(798,179,"LEVEL "..lv,27,pal.text,true)
   t(1466,185,"AVAILABLE POINTS "..P.points(p),18,pal.accent,true,2)
   rect(798,219,668,8,pal.dark,3);local frac=req==0 and 1 or math.clamp(into/req,0,1)
   if frac>0 then rect(798,219,668*frac,8,pal.accent,3) end
   t(798,235,req==0 and "MAX LEVEL" or into.." / "..req.." XP TO NEXT LEVEL",12,pal.muted,true)
   t(1466,235,p.xp.." TOTAL XP",12,pal.muted,true,2)
   for i,name in ipairs(P.attributes) do
    local y=264+(i-1)*43;local selected=not details and X.characterIndex==i
    card(790,y,684,40,selected,p.attrs[i]>1)
    glyph(attrIcons[i],803,y+12,p.attrs[i]>1 and green or pal.accent)
    t(835,y+11,name,15,pal.text,true,nil,138)
    t(982,y+3,P.effectText(i,p.attrs[i]),12,p.attrs[i]>1 and green or pal.muted,true,nil,250)
    t(982,y+20,e.status[i] or (i==9 and "ON FOOT / RUNNING" or "Attribute rank bonus"),10,pal.muted,true,nil,250)
    t(1258,y+10,"−",18,p.attrs[i]>1 and pal.accent or pal.muted,true,1)
    t(1353,y+10,p.attrs[i].." / "..P.cap,15,pal.text,true,1)
    t(1453,y+10,"+",18,P.points(p)>0 and p.attrs[i]<P.cap and green or pal.muted,true,1)
   end
   card(790,654,684,34,not details and X.characterIndex>#P.attributes,false)
   glyph("burst",803,663,pal.accent)
   local art=X.artifacts:equipped();t(835,662,"ARTIFACT SLOT",14,pal.accent,true);t(1465,662,art and art.name or "EMPTY / ENTER TO OPEN",13,pal.text,true,2)
   t(798,699,"KILLS "..p.kills.."  /  DAMAGE "..p.damage.."  /  QUESTS "..p.quests,13,pal.muted,true)
   t(798,722,X.progress.missionPending and "Confirm quest XP / Cancel" or "2 points per level",12,pal.accent,true)
  end
  line(116,766,1366,pal.border)
  t(116,780,details and "LEFT / RIGHT: DETAIL TABS" or "UP / DOWN: SELECT ATTRIBUTE",14,pal.accent,true,nil,550)
  t(116,800,details and "UP / DOWN: SCROLL DETAILS" or "LEFT REFUND / RIGHT SPEND",12,pal.text,true,nil,560)
  if not X.review then
   t(1478,780,(details and "SWITCH TO ATTRIBUTES" or "SWITCH TO DETAILS")..": "..X.bindName("context"),13,pal.text,true,2,680)
   if details then t(1478,800,"EDIT ATTRIBUTES: "..X.bindName("confirm"),12,pal.muted,true,2,650) end
  end
  if note and note~="" then t(1478,818,note,10,pal.warning,true,2,1260) end
 end
 return r
end
return S
