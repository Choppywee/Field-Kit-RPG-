-- Fictional environmental hazard. Only the shared backpack owns dose/filter stock.
-- No unverified weather hashes, native clothing hashes, or independent save file.
local R={step=5,limit=10000,relief=3500,masks={
 {hash=0x7F010401,name="Civilian respirator",capacity=180,price=1800,art="rad_mask1"},
 {hash=0x7F010402,name="Responder gas mask",capacity=360,price=7500,art="rad_mask2"},
 {hash=0x7F010403,name="Hazmat gas mask",capacity=600,price=25000,art="rad_mask3"},
 {hash=0x7F010404,name="LAZARUS sealed respirator",capacity=900,price=90000,art="rad_mask4"},
}}
R.byId={}
for i,m in ipairs(R.masks) do m.index=i;m.id=tostring(m.hash);R.byId[m.id]=m end
R.goods={
 {id="rad_filter",label="Respirator filter",kind="misc",weight=180,max=30,price=350,sell=125,heal=0,detail="Restores equipped gas mask filter to 100%",art="rad_filter"},
 {id="rad_pill",label="Anti-Rad pills",kind="medical",weight=35,max=30,price=600,sell=200,heal=0,detail="Removes 35 percentage points of accumulated radiation",art="rad_pill"}
}
local function int(v,a,b)return type(v)=="number" and v==math.floor(v) and v>=a and v<=b end
function R.register(B)
 for _,d in ipairs(R.goods) do d.radiation=true;table.insert(B.supplies,d) end
end
function R.state(p)
 return p and p.radiation or {dose=0,filters={}}
end
function R.copy(p,n)
 if p.radiation then n.radiation={dose=p.radiation.dose,filters=table.clone(p.radiation.filters)} end
end
function R.encode(p,lines)
 local s=p.radiation
 if not s then return end
 lines[#lines+1]="RD,"..s.dose
 for i,m in ipairs(R.masks) do
  local f=s.filters[i]
  if f~=nil then lines[#lines+1]="RF,"..i..","..f end
 end
end
function R.decode(p,line)
 if line:sub(1,3)=="RD," then
  local d=tonumber(line:match("^RD,(%d+)$"))
  if p.radiation or not int(d,0,R.limit) then return false end
  p.radiation={dose=d,filters={}};return true
 end
 local s=p.radiation
 local i,f=line:match("^RF,(%d+),(%d+)$");i,f=tonumber(i),tonumber(f)
 local m=R.masks[i]
 if not s or not m or not int(f,0,m.capacity) or s.filters[i]~=nil then return false end
 s.filters[i]=f;return true
end
function R.remaining(p,m)
 if not m then return 0 end
 local f=R.state(p).filters[m.index]
 if f==nil then return m.capacity end
 return f
end
-- One five-second elapsed gameplay quantum, including partially depleted filter.
-- Capacity is in base-intensity exposure seconds, not real-world respirator life.
function R.advance(p,B,m,intensity)
 intensity=math.clamp(math.floor(intensity or 1),1,5)
 local n=B.copy(p);n.radiation=n.radiation or R.state(nil)
 local used=math.min(R.remaining(p,m),R.step*intensity)
 if m then n.radiation.filters[m.index]=R.remaining(p,m)-used end
 local exposed=1-used/(R.step*intensity)
 n.radiation.dose=math.min(R.limit,n.radiation.dose+math.floor(250*intensity*exposed+.5))
 return n,exposed
end
function R.treat(p,B,id,m)
 if id~="rad_pill" and id~="rad_filter" then return nil,"Unknown item" end
 local n=B.copy(p);n.radiation=n.radiation or R.state(nil)
 if id=="rad_filter" then
  if not m then return nil,"Equip a respirator first" end
  if R.remaining(p,m)>=m.capacity then return nil,"Filter already full" end
  n.radiation.filters[m.index]=m.capacity
 elseif n.radiation.dose==0 then return nil,"No accumulated radiation"
 else n.radiation.dose=math.max(0,n.radiation.dose-R.relief) end
 if not B.take(n,"supply",id,1) then return nil,"Supply unavailable" end
 return n
end
function R.new(host,B,call,cb)
 local r={elapsed=0,clock=0,weatherAt=0,status="OFF",active=false,owned=false,victims={},victimCount=0,npcAt=0,scanAt=0}
 function r:mask()
  local g=cb.gear();local id=g and g.equipped.facemask
  return id and g.owned[id] and R.byId[id] or nil
 end
 function r:maskInfo()
  local m=self:mask();local p=cb.get()
  if not m then return "NO MASK",0 end
  if not p then return "FILTER --",0 end
  local f=R.remaining(p,m)
  return string.format("FILTER %d%%",math.floor(f/m.capacity*100+.5)),f/m.capacity
 end
 function r:detail(item)
  if item and item.id then
   for _,d in ipairs(R.goods) do if d.id==item.id then return d.detail end end
   local m=R.byId[item.id]
   if m then return "Filter life: "..math.floor(m.capacity/60).." min at intensity 1" end
  end
 end
 function r:use(id)
  if id~="rad_pill" and id~="rad_filter" then return false end
  local p=cb.get()
  if not p or p.pending then cb.notice("Radiation supplies unavailable");return true end
  local n,why=R.treat(p,B,id,self:mask())
  if n and cb.commit(n) then cb.notice(id=="rad_pill" and "Radiation reduced to "..math.floor(n.radiation.dose/100).."%" or "Respirator filter replaced")
  else cb.notice(why or "Radiation supply save refused") end
  return true
 end
 -- Existing 1.0/1.1 presets remain supported. VISE 1.2 also exposes
 -- actual loaded weather hashes. A live list supersedes guessed names.
 function r:weatherChoice(severe)
  local fallback=severe and "thunder" or "fog"
  local names=severe and {"hurricane","thunderstorm","thunder","hail","rain","overcast"} or {"smog","foggy","fog","misty","overcast"}
  if not host.native or not host.native.resolve then return fallback end
  for _,name in ipairs({"VISE::_WEATHER_TYPE_COUNT","VISE::_WEATHER_TYPE_AT"}) do
   local ok,v=pcall(host.native.resolve,name);if not ok or not v or v==0 then return fallback end
  end
  local ok,count=call("VISE::_WEATHER_TYPE_COUNT","->i32")
  if not ok or not int(count,1,64) then return fallback end
  local loaded={}
  for i=0,count-1 do
   local yes,h=call("VISE::_WEATHER_TYPE_AT","i32->u32",i)
   if not yes or not int(h,1,4294967295) then return fallback end
   loaded[h]=true
  end
  for _,name in ipairs(names) do if loaded[host.joaat(name)] then return name end end
  return nil
 end
 function r:releaseWeather()
  if self.owned then
   local yes=call("MISC::CLEAR_OVERRIDE_WEATHER","->")
   local persist=call("MISC::CLEAR_WEATHER_TYPE_PERSIST","->")
   if yes and persist then self.owned=false;self.weatherName=nil;self.severe=nil end
  end
  local o=cb.outbreak();if o then o.radiationWeather=self.owned end
 end
 function r:suspend()
  self.active=false;self.elapsed=0;self.envAt=0;self.outdoors=false;self.status="OFF";self:releaseWeather();self.weatherAt=0
  self.npcBatch=nil;self.npcAt=0;self.scanAt=0
  -- Fatality ledger survives toggle/story changes so a radiation corpse
  -- cannot resurrect merely because the player disabled radiation.
 end
 function r:weather(c)
  if not c.radDust then self:releaseWeather();self.weatherAt=0;return end
  local severe=c.radSevere==true
  if self.owned and self.severe~=severe then
   self:releaseWeather();self.weatherAt=0
  end
  if self.clock<self.weatherAt or self.owned then return end
  local o=cb.outbreak()
  if o and o.weatherOwned then self.weatherAt=self.clock+2;return end
  self.weatherAt=self.clock+15
  local a,overridden=call("MISC::_IS_WEATHER_TYPE_OVERRIDDEN","->b")
  -- Do not take ownership of a preexisting override.
  if a and overridden==false and type(host.joaat)=="function" then
   local name=self:weatherChoice(severe)
   if name then
    self.owned=call("MISC::SET_WEATHER_TYPE","u32,b,b,b,f32,b,b->",host.joaat(name),false,true,true,4.0,false,false)==true
    if self.owned then self.weatherName=name;self.severe=severe end
   end
   if o then o.radiationWeather=self.owned end
  end
 end
 function r:attach(X)
  self.X=X;X.outbreak.radiation=self
  X.progress.environmentalDeath=function(h)return self:isVictim(h) end
 end
 local function valid(h)
  return type(h)=="string" and #h==16 and host.native and host.native.handle_valid and host.native.handle_valid(h)
 end
 local function position(h)
  local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
  if ok and type(x)=="number" and type(y)=="number" and type(z)=="number" and math.abs(x)<1000000 and math.abs(y)<1000000 and math.abs(z)<1000000 then return {x=x,y=y,z=z} end
 end
 local function dist2(a,b)return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
 function r:forget(h)
  if self.victims[h] then self.victims[h]=nil;self.victimCount=math.max(0,self.victimCount-1) end
 end
 function r:isVictim(h)
  local v=self.victims[h]
  if not v then return false end
  if not valid(h) then self:forget(h);return false end
  local ok,m=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
  if ok and m~=v.model then self:forget(h);return false end
  -- A corpse stays marked while the same entity exists. A later genuine
  -- revival or refused lethal hit does not stigmatize a living actor forever.
  if self.clock-v.at>=2 then
   local a,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",h)
   local b,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
   if a and dead==false and b and int(hp,1,2147483647) then self:forget(h);return false end
  end
  return true
 end
 function r:mark(h,model)
  if not self.victims[h] then self.victimCount+=1 end
  self.victims[h]={model=model,at=self.clock}
  local o=cb.outbreak()
  if o then o.seenHumans[h]=nil;o.risePending[h]=nil;o.riseReady[h]=nil end
 end
 function r:protectedContract(h)
  local c=self.X and self.X.contracts
  if not c then return false end
  if c.rescue and c.rescue.h==h then return true end
  for _,t in pairs(c.targets or {}) do if t.h==h then return true end end
  return false
 end
 function r:npcPulse(h,ped,pp,c)
  local o=cb.outbreak()
  if h==ped or self:isVictim(h) or self:protectedContract(h) or not o or not o.radiationCandidate then return end
  local pos=o:radiationCandidate(h,ped)
  if not pos or dist2(pos,pp)>(c.radNpcRadius or 55)^2 then return end
  local a,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
  local b,max=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",h,false)
  local k,model=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
  if not a or not b or not k or not int(hp,1,2147483647) or not int(max,1,2147483647) or not (type(model)=="string" and model:match("^0[xX]%x+$") and not model:match("^0[xX]0+$")) then return end
  if self.victimCount>=256 then return end -- no untracked radiation deaths
  local intensity=math.clamp(math.floor(c.radIntensity or 1),1,5)
  local target=math.max(0,hp-math.max(1,math.floor(max*(.08+.03*(intensity-1))+.5)))
  -- Lethal attempt marked before death detection can observe it.
  if target==0 then self:mark(h,model) end
  local wrote=call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,target,"0x0000000000000000","0x0000000000000000",true,false)
  local yes,after=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
  local checked,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",h)
  if checked and dead==true and (wrote or target==0) then self:mark(h,model)
  elseif target==0 and checked and dead==false and yes and int(after,1,2147483647) then self:forget(h) end
  if wrote and yes and int(after,0,hp) and after<hp then
   -- Remove only confirmed environmental damage from RPG combat deltas.
   local prev=self.X and self.X.progress and self.X.progress.seen and self.X.progress.seen[h]
   if prev and type(prev.hp)=="number" then prev.hp=math.max(after,prev.hp-(hp-after)) end
  end
 end
 function r:npcTick(ped,c,gameplay)
  if not c.radNpcDamage or not gameplay or not self.X then self.npcBatch=nil;return end
  local X=self.X
  if self.clock>=self.scanAt then
   self.scanAt=self.clock+1
   if X.scanHost and X.scanHost.events and X.scanHost.events.emit then X.scanHost.events.emit("fieldkit.progress.scan") end
  end
  if not self.npcBatch and self.clock>=self.npcAt then
   self.npcAt=self.clock+R.step
   for h in pairs(self.victims) do self:isVictim(h) end
   local list=X.tradePeds;local pp=position(ped)
   if not pp or (X.tradeAge or 99)>1.5 or type(list)~="table" or #list>64 then return end
   self.npcBatch={list=table.clone(list),at=1,seen={},ped=ped}
  end
  local b=self.npcBatch
  if not b or b.ped~=ped then self.npcBatch=nil;return end
  local pp=position(ped);if not pp then self.npcBatch=nil;return end
  for _=1,4 do
   local h=b.list[b.at];b.at+=1
   if not h then self.npcBatch=nil;break end
   if not b.seen[h] then b.seen[h]=true;self:npcPulse(h,ped,pp,c) end
  end
 end
 function r:tick(dt,ped,allowed,gameplay,c,key)
  if not c.radiation or not c.enabled or not c.backpack or not allowed or not ped then self:suspend();return end
  local p=cb.get()
  if not p then self:suspend();self.status="SAVE NOT READY";return end
  if self.key~=key or self.ped~=ped then self.elapsed=0;self.envAt=0;self.npcBatch=nil;self.npcAt=0;self.key=key;self.ped=ped end
  self.active=true;self.clock=self.clock+dt
  -- Expensive interior natives are polled at most once a second.
  if self.clock>=(self.envAt or 0) then
   self.envAt=self.clock+1
   local ok,id=call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",ped)
   local yes,inside=false,nil
   if ok and type(id)=="number" then yes,inside=call("INTERIOR::IS_VALID_INTERIOR","i32->b",id) end
   self.outdoors=yes and inside==false
   self.unknown=not yes or type(inside)~="boolean"
  end
  self:weather(c)
  self:npcTick(ped,c,gameplay and not p.pending)
  local m=c.clothing and self:mask() or nil
  self.status=self.unknown and "ENVIRONMENT UNVERIFIED" or not self.outdoors and "SHELTERED" or (m and R.remaining(p,m)>0) and "PROTECTED" or "EXPOSED"
  if not gameplay or p.pending or not self.outdoors then return end
  self.elapsed=self.elapsed+dt
  if self.elapsed<R.step then return end
  self.elapsed=self.elapsed-R.step
  local a,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
  local b,max=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",ped,false)
  if not a or not b or not int(hp,1,2147483647) or not int(max,1,2147483647) then return end
  local n,exposed=R.advance(p,B,m,c.radIntensity)
  if (not p.radiation or n.radiation.dose~=p.radiation.dose or m and R.remaining(n,m)~=R.remaining(p,m)) and not cb.commit(n) then self.status="SAVE REFUSED";return end
  if m and R.remaining(p,m)>0 and R.remaining(n,m)==0 then self.status="EXPOSED";cb.notice("Respirator filter exhausted") end
  if exposed>0 then
   -- Bounded environmental HP loss; user-selected intensity accelerates dose,
   -- not arbitrary native HP values. No limb injury is generated for radiation.
   local frac=(.02+.04*n.radiation.dose/R.limit)*exposed
   local target=math.max(0,hp-math.max(1,math.floor(max*frac+.5)))
   if call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",ped,target,"0x0000000000000000","0x0000000000000000",false,false) then
    local yes,after=call("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
    if yes and after==target then cb.strain(ped,hp,after) else self.status="HEALTH READBACK UNCONFIRMED" end
   else self.status="HEALTH WRITE REFUSED" end
  end
 end
 function r:summary()
  local p=cb.get();return p and string.format("RADIATION %.1f%%",R.state(p).dose/100) or "RADIATION --"
 end
 function r:drawMeter(rect,txt,p,x,y,w)
  local pack=cb.get();local dose=pack and R.state(pack).dose or nil
  local col=dose and dose>=7000 and {1,.31,.24,1} or dose and dose>=3500 and {1,.68,.25,1} or {.72,.84,.43,1}
  local val=dose and string.format("%.1f%%",dose/100) or "--"
  txt(x,y,"RADIATION  /  "..self.status,13,col,true)
  txt(x+w,y,val,13,col,true,2)
  rect(x,y+20,w,8,p.dark,3)
  if dose and dose>0 then rect(x,y+20,w*dose/R.limit,8,col,3) end
 end
 function r:profile(X,info,p,rect,txt,line,palette)
local unknown="Not exposed by game API"
local function pair(a,b)
if a==nil or b==nil then return unknown end
return string.format("%.1f / %.1f",a,b)
end
local profileRows={
{"Karma",p and X.Progress.karmaLabel(p.karma) or unknown},
{"Alignment",X.ascensionPath() or "Neutral"},
{"Pocket cash",info.cash and "$"..info.cash or unknown},
{"Height",info.height and info.height.." cm" or unknown},
{"Weight",info.weightRank and ("Rank "..info.weightRank.." (kg unavailable)") or unknown},
{"Sleep",unknown},{"Nutrition",unknown},{"Calories",unknown},{"Body shape",unknown},
{"Muscle",info.muscle and ("Rank "..info.muscle.."/100") or unknown},
{"Body fat",unknown},
{"Health",pair(info.health,info.maxHealth)},
{"Stamina",pair(info.stamina,info.maxStamina)},
{"Focus meter",info.focusMeter and string.format("%.1f / 100",info.focusMeter) or "Locked / unavailable"},
{"Health / stamina rank",(info.healthRank and tostring(info.healthRank) or "-").." / "..(info.staminaRank and tostring(info.staminaRank) or "-")},
}
for i,row in ipairs(profileRows) do
local y=231+(i-1)*30
txt(135,y,row[1]:upper(),13,palette.muted,true)
txt(689,y,row[2],13,i<=2 and palette.accent or palette.text,true,2)
line(135,y+24,554,palette.border)
end
self:drawMeter(rect,txt,palette,135,684,554)
if p then X.Progress.karmaBar(rect,txt,palette,135,738,554,p.karma) end
 end
 function r:hud(rect,txt,p,c)
  if not self.active then return end
  if not c.radHUD then return end
  rect(1192,690,352,73,{.045,.045,.025,.85},5)
  self:drawMeter(rect,txt,p,1204,700,328)
  local label,f=self:maskInfo()
  txt(1204,737,label,12,f<=.15 and p.warning or p.muted,true)
 end
 return r
end
function R.codex(rect,txt,p)
 txt(96,230,"RADIATION / DUST EXPOSURE",27,p.accent,true)
 txt(96,267,"Enable in Settings / General. Disabled by default. Fictional survival mechanics, not real protective equipment guidance.",16,p.text)
 for i,m in ipairs(R.masks) do
  local y=305+(i-1)*65
  rect(96,y,1408,58,p.panel,5);txt(112,y+10,m.name,19,p.accent,true)
  txt(112,y+34,"Filter life "..(m.capacity/60).." min at intensity 1   /   $ "..m.price,15,p.text)
 end
 txt(96,582,"Shop / Equipment: buy a mask. Inventory / Loadout: equip FACE MASK.",17,p.text,true)
 txt(96,615,"Replace spent filters from your backpack. A working respirator blocks outdoor exposure.",16,p.text)
 txt(96,648,"Unprotected exposure increases radiation and reduces native HP every five seconds.",16,p.text)
 txt(96,681,"Verified interiors stop exposure. Anti-Rad pills remove 35 percentage points of accumulated radiation.",16,p.text)
 txt(96,714,"Native fog or severe storm, environmental intensity, NPC exposure and HUD are adjustable.",16,p.muted)
 txt(96,747,"Non-infected outdoor NPCs can die without reanimation. Dose and filter life persist; protected scenes are safe.",15,p.muted)
end
return R
