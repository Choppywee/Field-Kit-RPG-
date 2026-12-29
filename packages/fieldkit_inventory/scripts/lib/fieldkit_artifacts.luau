-- Persistent original artifacts. Discoveries shared; one slot per character.
local A={}
-- Effects describe implemented gameplay; alternatives are explicit, not promises of unknown natives.
local defs={
{"Heart of Lazarus","M","Full heal at 15% HP or lower; 5-minute cooldown.","A sealed pulse against the final dark.",{rescue=300,threshold=.15}},
{"Lucifer's Eye","L","Double firearm damage with a Demonic ascended weapon.","The abyss looks back.",{demonic=1}},
{"Seraph's Tear","L","Regenerate 5% maximum health per second.","A drop of mercy in the ruined city.",{regen=.05}},
{"Broken Halo","L","Double firearm damage with an Angelic ascended weapon.","Light refuses to die.",{angelic=1}},
{"Eternal Bond","M","Survivors: +300% base HP; +100% damage on observed hits.","Together, always.",{partyHP=3,partyDamage=1}},
{"Bloodstone","L","Restore 15% maximum health per confirmed player kill.","The stone drinks the darkness.",{killHeal=.15}},
{"Chronos Fragment","M","Nearby infected move 60% slower.","Time fractures in its presence.",{slow=.6}},
{"Void Crystal","L","Double FieldKit jump impulse; +50% climbing speed.","A shard from beyond the world.",{jump=1,climb=.5}},
{"Tomas’s Shoe","L","+45% running speed (combined movement cap applies).","Nobody ever managed to catch Tomas.",{run=.45}},
{"Atlas's Spine","M","+500 kg backpack capacity; item limits still apply.","Carry the weight of a fallen world.",{carry=500000}},
{"Titan's Heart","M","+300% maximum health, within native limits.","A heartbeat like thunder.",{maxHealth=3}},
{"Aegis of Eternity","M","75% incoming damage resistance.","Even the grave cannot breach it.",{resist=.75}},
{"Infinite Magazine","M","Refill drawn firearm below 30 rounds, up to verified capacity (300 max).","An impossible supply of ammunition.",{ammo=300}},
{"Reaper's Hand","L","+200% extra damage on observed player hits to infected.","Harvest the fallen.",{infectedDamage=2}},
{"Phoenix Feather","M","Full heal at 25% HP or lower; 2-minute cooldown.","Rise again before death takes hold.",{rescue=120,threshold=.25}},
{"Hermes' Crown","L","Zero native stamina depletion.","The roads belong to you.",{staminaUse=1}},
{"Midas Coin","L","+300% cash generated from ordinary infected loot.","Gold in the ashes.",{cash=3}},
{"Scholar's Relic","L","+300% ordinary progression XP.","Knowledge is a weapon.",{xp=3}},
{"Pandora's Key","M","Triple high-rarity ordinary randomized weapon loot odds (95% cap).","Some doors should stay closed.",{rare=3}},
{"Ghost's Veil","L","80% shorter normal infected player-detection range.","Walk unseen through the dead.",{detect=.8}},
{"Thunder God's Fang","M","30% chance to arc damage to nearby infected on observed player hits.","A storm bound in bone.",{chain=.3}},
{"Infernal Core","M","Extinguish detected burns, refund observed burn damage and ignite nearby infected.","The fire inside never dies.",{fire=true}},
{"Frostbound Soul","L","Observed player hits slow infected by 70% for 6 seconds.","Winter in a land of neon.",{frost=.7}},
{"Leviathan's Scale","L","2x swim movement-rate request; regenerate 5% HP/s while swimming.","The sea remembers its own.",{swim=1}},
{"Gravity Anchor","M","85% damage resistance while falling.","The earth loosens its grip.",{fall=.85}},
{"Beastmaster's Fang","L","Pets: +500% base HP and triple passive damage contribution.","No creature walks alone.",{petHP=5,petDamage=2}},
{"Architect's Sigil","L","+50% maximum build placement distance; construction remains free.","Build where others cannot reach.",{build=.5}},
{"The First Infection","M","+100% HP, firearm and melee damage, stamina rank and ordinary XP.","The beginning of everything.",{maxHealth=1,damage=1,melee=1,maxStamina=1,xp=1}},
}
A.catalog={};A.pools={L={},M={}}
A.colors={L={1,.77,.28,1},M={1,.30,.39,1}}
for i,d in ipairs(defs) do local e={id=i,name=d[1],tier=d[2],effect=d[3],lore=d[4],mods=d[5],art=string.format("a%02d",i)};A.catalog[i]=e;table.insert(A.pools[e.tier],i) end
local keys={normal="artifactNormal",fast="artifactFast",elite="artifactElite",boss="artifactBoss",hunt="artifactHunt"}
local defaults={normal=.25,fast=.5,elite=3,boss=15,hunt=25}
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1000000 end
local function posOK(p)return type(p)=="table" and finite(p.x) and finite(p.y) and finite(p.z) and (p.x~=0 or p.y~=0 or p.z~=0) end
local function distance(a,b)return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
function A.roll(kind,cfg,rng)
 if cfg.artifactDrops==false then return nil end
 rng=rng or math.random;kind=keys[kind] and kind or "normal"
 if rng(1,10000)>math.floor(math.max(0,math.min(100,tonumber(cfg[keys[kind]]) or defaults[kind]))*100+.5) then return nil end
 local pool=A.pools[rng(1,100)<=15 and "M" or "L"];return pool[rng(1,#pool)]
end
local KEY="fieldkit.artifacts.v1"
local function copy(t)local n={};for k,v in pairs(t) do n[k]=v end;return n end
local function decode(s)
 if s==nil then return {owned={},drops={},slots={},cool={}} end
 if type(s)~="string" or #s>20000 or s:sub(1,7)~="FKART1\n" then return end
 local r={owned={},drops={},slots={},cool={}}
 for line in s:sub(8):gmatch("[^\n]+") do
  local id,n=line:match("^O (%d+) (%d+)$")
  if id then id,n=tonumber(id),tonumber(n);if not A.catalog[id] or n<1 or n>99999 or r.owned[id] then return end;r.owned[id]=n
  else
   local c,a=line:match("^E (%d+) (%d+)$")
   if c then c,a=tonumber(c),tonumber(a);if c>4294967295 or not A.catalog[a] or r.slots[c] then return end;r.slots[c]=a
   else
    c,a=line:match("^T (%d+) (%d+)$")
    if c then c,a=tonumber(c),tonumber(a);if c>4294967295 or a>4102444800 or r.cool[c] then return end;r.cool[c]=a
    else
     local i,x,y,z=line:match("^D (%d+) ([^ ]+) ([^ ]+) ([^ ]+)$");local g={id=tonumber(i),x=tonumber(x),y=tonumber(y),z=tonumber(z)}
     if not A.catalog[g.id] or not posOK(g) or #r.drops>=96 then return end;r.drops[#r.drops+1]=g
    end
   end
  end
 end
 for _,i in pairs(r.slots) do if not r.owned[i] then return end end
 return r
end
local function encode(s)
 local lines={"FKART1"}
 for i=1,28 do if s.owned[i] then lines[#lines+1]="O "..i.." "..s.owned[i] end end
 for k,v in pairs(s.slots) do lines[#lines+1]=string.format("E %d %d",k,v) end
 for k,v in pairs(s.cool) do lines[#lines+1]=string.format("T %d %d",k,v) end
 for _,g in ipairs(s.drops) do lines[#lines+1]=string.format("D %d %.6f %.6f %.6f",g.id,g.x,g.y,g.z) end
 return table.concat(lines,"\n").."\n"
end
local function clone(s)return {owned=copy(s.owned),drops=copy(s.drops),slots=copy(s.slots),cool=copy(s.cool)} end
local function hp(call,h)
 local ok,n=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h);local a,m=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",h,false)
 if not a or type(m)~="number" or m<=0 then a,m=call("PED::GET_PED_MAX_HEALTH","h->i32",h) end
 if ok and a and finite(n) and finite(m) and n>0 and m>0 then return n,m end
end
local function setHP(call,h,n)return call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,math.max(0,math.floor(n+.5)),"0x0000000000000000","0x0000000000000000",false,false) end
local function coords(call,h)
 local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true);local p={x=x,y=y,z=z};if ok and posOK(p) then return p end
end
function A.new(host,notice,call)
 local r={state={owned={},drops={},slots={},cool={}},cursor=1,markers={},clock=0,pulse=0,ready=false,nextLoad=0,mods={},time=0,rescueRetry={}}
 function r:load()
  if self.ready then return true end
  if self.time<self.nextLoad then return false end;self.nextLoad=self.time+3
  local ok,s=pcall(host.storage.get,KEY);if not ok then return false end
  local v=decode(s);if not v then self.corrupt=true;return false end
  self.state=v;self.ready=true;return true
 end
 function r:save(s)
  local ok,w=pcall(host.storage.set,KEY,encode(s));if not ok or w~=true then return false end
  self.state=s;return true
 end
 -- VISE time.now is Unix seconds, matching existing FKART1 T records.
 -- Do not use the unavailable standard Lua OS library or a session-relative clock.
 function r:now()
  local ok,t=pcall(function()return host.time.now() end)
  if ok and type(t)=="number" and t==t and t>=1 and t<=4102444500 then return math.floor(t) end
 end
 function r:recoveryStatus(e)
  if not self.ready or not self.char then return "RECOVERY DATA UNAVAILABLE" end
  local now=self:now();if not now then return "RECOVERY CLOCK UNAVAILABLE" end
  local left=math.max(0,(self.state.cool[self.char] or 0)-now)
  if left>0 then return string.format("RECOVERY COOLDOWN  %d:%02d",math.floor(left/60),left%60) end
  return self.state.slots[self.char]==e.id and "RECOVERY READY" or "EQUIP TO ACTIVATE RECOVERY"
 end
 function r:recoveryWarning(message)
  if self.time>=(self.nextRescueNotice or 0) then self.nextRescueNotice=self.time+10;notice(message) end
 end
 function r:recover(ped,n,max,m)
  local char=self.char
  if not char or self.time<(self.rescueRetry[char] or 0) then return false end
  local now=self:now()
  if not now then
   self.rescueRetry[char]=self.time+2;self:recoveryWarning("Artifact recovery unavailable: VISE clock not ready");return false
  end
  if now<(self.state.cool[char] or 0) then return false end
  -- Persist the reservation before healing so a reload cannot repeat a rescue.
  local previous=self.state;local s=clone(previous);s.cool[char]=now+m.rescue
  if not self:save(s) then
   self.rescueRetry[char]=self.time+2;self:recoveryWarning("Artifact recovery deferred: save refused");return false
  end
  local accepted=setHP(call,ped,max)
  local ok,after=call("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
  if accepted and ok and finite(after) and after>=max then
   local e=self:equipped();notice((e and e.name or "Artifact").." emergency recovery activated");return true
  end
  self.rescueRetry[char]=self.time+2
  -- A confirmed unchanged HP means no recovery was delivered; restore the old
  -- deadline. Ambiguous/partial readbacks retain the durable reservation.
  if ok and finite(after) and after==n and self:save(previous) then
   self:recoveryWarning("Artifact recovery not applied; cooldown restored")
  else self:recoveryWarning("Artifact recovery unconfirmed; cooldown retained") end
  return false
 end
 function r:equipped()return self.char and A.catalog[self.state.slots[self.char]] or nil end
 function r:bind(char,allowed)
  self.char=type(char)=="number" and char>=0 and char<=4294967295 and char or nil
  self:load();local e=self:equipped();self.mods=allowed and self.ready and e and e.mods or {}
  return self.mods
 end
 function r:equip(i)
  if not self.char or not self.ready or not self.state.owned[i] then return false end
  local s=clone(self.state);s.slots[self.char]=i
  -- Lua's and/or cannot represent nil for a toggled slot.
  if self.state.slots[self.char]==i then s.slots[self.char]=nil end
  if not self:save(s) then notice("Artifact save refused");return false end
  notice(s.slots[self.char] and ("Equipped "..A.catalog[i].name) or "Artifact unequipped");return true
 end
 function r:drop(p,kind,cfg,rng)
  if not posOK(p) or not self:load() or #self.state.drops>=96 then return false end
  local i=A.roll(kind,cfg,rng);if not i then return false end
  local s=clone(self.state);s.drops[#s.drops+1]={id=i,x=p.x,y=p.y,z=p.z};return self:save(s)
 end
 function r:collect(p)
  if not self.ready or not posOK(p) then return 0 end
  local s=clone(self.state);s.drops={};local n,last=0,nil
  for _,g in ipairs(self.state.drops) do
   if distance(p,g)<=9 and (s.owned[g.id] or 0)<99999 then s.owned[g.id]=(s.owned[g.id] or 0)+1;n=n+1;last=g.id
   else s.drops[#s.drops+1]=g end
  end
  if n==0 or not self:save(s) then return 0 end
  self.toast={id=last,left=5,n=n};notice("Artifact discovered: "..A.catalog[last].name);return n
 end
 function r:tick(dt,ped,enabled,records,dropsEnabled)
  self.time=self.time+dt
  if self.toast then self.toast.left=self.toast.left-dt;if self.toast.left<=0 then self.toast=nil end end
  self.clock=self.clock+dt;if self.clock<.33 then return end
  local elapsed=self.clock;self.clock=0;self.markers={};if not self:load() or not enabled then self.lastHP=nil;return end
  local m=self.mods;if not next(m) and #self.state.drops==0 then self.lastHP=nil;return end;local p=coords(call,ped);if not p then return end
  if dropsEnabled~=false and #self.state.drops>0 then
   self:collect(p);local nearby={}
   for _,g in ipairs(self.state.drops) do local d=distance(p,g);if d<=625 then nearby[#nearby+1]={g=g,d=d} end end
   table.sort(nearby,function(a,b)return a.d<b.d end)
   for j=1,math.min(4,#nearby) do local g=nearby[j].g;local a,b=buffer.create(4),buffer.create(4);local ok,v=call("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD","v3,buf,buf->b",g.x,g.y,g.z+.3,a,b)
    if ok and v then local x,y=buffer.readf32(a,0),buffer.readf32(b,0);if x>=0 and x<=1 and y>=0 and y<=1 then self.markers[#self.markers+1]={id=g.id,x=x,y=y,d=math.sqrt(nearby[j].d)} end end
   end
  end
  if not next(m) then self.lastHP=nil;return end
  local n,max=hp(call,ped);if not n then self.lastHP=nil;return end
  if self.lastPed~=ped or self.lastMods~=m then self.lastHP=nil;self.lastPed=ped;self.lastMods=m;self.regenCarry=0 end
  local heal=m.regen or 0
  if m.swim then local ok,swimming=call("PED::IS_PED_SWIMMING","h->b",ped);if ok and swimming then heal=.05 end end
  if heal>0 and n<max then self.regenCarry=(self.regenCarry or 0)+max*heal*elapsed;local whole=math.floor(self.regenCarry);self.regenCarry=self.regenCarry-whole;if whole>0 then setHP(call,ped,math.min(max,n+whole)) end end
  if m.rescue and n/max<=m.threshold and self:recover(ped,n,max,m) then n=max end
  if m.fire then
   local ok,b=call("FIRE::IS_ENTITY_ON_FIRE","h->b",ped)
   if ok and b==true then call("FIRE::STOP_ENTITY_FIRE","h,b,b->",ped,false,false);if self.lastHP and n<self.lastHP then setHP(call,ped,math.min(max,self.lastHP)) end end
   self.pulse=self.pulse+elapsed
   if self.pulse>=1 then self.pulse=0;local count=0;for h,z in pairs(records or {}) do if count>=12 then break end;if z.role=="zombie" and posOK(z.pos) and distance(p,z.pos)<=16 and hp(call,h) then call("FIRE::START_ENTITY_FIRE","h,f32,i32,i32->",h,0,0,0);count=count+1 end end end
  end
  self.lastHP=n
 end
 function r:kill(ped)
  local m=self.mods;if not m.killHeal then return end;local n,max=hp(call,ped);if n and n<max then setHP(call,ped,math.min(max,n+max*m.killHeal)) end
 end
 function r:hit(ped,h,loss,src,records,party)
  local m=self.mods;if not next(m) or loss<=0 then return 0 end
  local z=records[h];local infected=z and z.role=="zombie"
  local extra=src==ped and infected and (m.infectedDamage or 0) or (m.partyDamage and party and party.byHandle[src] and m.partyDamage or 0)
  -- Only affect living targets; never turn an observed kill into a second kill.
  local n=hp(call,h);local dealt=0
  if n and extra>0 then dealt=math.min(n,math.floor(loss*extra));if not setHP(call,h,n-dealt) then dealt=0 end end
  if n and infected and src==ped and m.frost then z.artifactFrost=(self.time or 0)+6 end
  if n and infected and src==ped and m.chain and math.random(1,100)<=m.chain*100 and posOK(z.pos) then
   local count=0;for other,o in pairs(records) do if count>=3 then break end;if other~=h and o.role=="zombie" and posOK(o.pos) and distance(z.pos,o.pos)<100 then local v=hp(call,other);if v then call("MISC::_FORCE_LIGHTNING_STRIKE_AT_COORDS","v3->",o.pos.x,o.pos.y,o.pos.z);setHP(call,other,math.max(0,v-loss));count=count+1 end end end
  end
  return dealt
 end
 function r:input(X,readOnly)
  local b=X.bind;local d=b("left") and -1 or b("right") and 1 or b("up") and -4 or b("down") and 4 or b("pageup") and -8 or b("pagedown") and 8 or 0
  self.cursor=math.max(1,math.min(28,self.cursor+d));if not readOnly and b("confirm") then if not self:equip(self.cursor) then notice("Discover this artifact before equipping") end end
 end
 function r:draw(rect,txt,p,img)
  self:load();local n=0;for _ in pairs(self.state.owned) do n=n+1 end
  txt(100,220,"ARTIFACTS OF LAZARUS",24,p.accent,true);txt(1500,224,n.." / 28 DISCOVERED",16,p.muted,true,2)
  rect(100,255,1400,6,p.dark,3);if n>0 then rect(100,255,1400*n/28,6,p.accent,3) end
  local first=math.floor((self.cursor-1)/8)*8+1;local equipped=self:equipped()
  for i=first,math.min(first+7,28) do
   local e=A.catalog[i];local count=self.state.owned[i];local x=100+(i-first)%4*218;local y=278+math.floor((i-first)/4)*230
   local c=count and A.colors[e.tier] or p.muted;rect(x,y,207,218,i==self.cursor and p.selected or p.panel,6);rect(x,y,207,3,c,1)
   if count then img(e.art,x+40,y+12,126,126) else rect(x+40,y+12,126,126,p.dark,4);txt(x+103,y+48,"?",40,p.muted,true,1) end
   txt(x+10,y+150,count and e.name or "Undiscovered",14,c,true);txt(x+10,y+177,string.format("#%02d",i),13,p.muted,true)
   if count then txt(x+197,y+177,equipped==e and "EQUIPPED" or ("x"..count),12,c,true,2) end
  end
  local e=A.catalog[self.cursor];local unlocked=self.state.owned[e.id];local c=unlocked and A.colors[e.tier] or p.muted
  rect(988,278,512,448,p.panel,6);rect(988,278,512,4,c,1)
  if unlocked then img(e.art,1133,290,222,222) else rect(1133,290,222,222,p.dark,5);txt(1244,374,"?",68,p.muted,true,1) end
  txt(1244,525,unlocked and e.name or "Unknown artifact",24,c,true,1)
  txt(1244,561,unlocked and (e.tier=="M" and "MYTHIC" or "LEGENDARY") or "DISCOVER FROM INFECTED",15,c,true,1)
  local function wrap(str,y)
   local line="";for word in str:gmatch("%S+") do if #line+#word>54 then txt(1010,y,line,14,p.text,false);line="";y=y+19 end;line=line..word.." " end;txt(1010,y,line,14,p.text,false)
  end
  if unlocked then wrap(e.effect,596);wrap(e.lore,653) else wrap("Approach an artifact drop to claim it permanently.",596) end
  if unlocked and e.mods.rescue then txt(1244,700,self:recoveryStatus(e),14,p.accent,true,1) end
  txt(100,765,"PAGE "..(math.floor((first-1)/8)+1).." / 4  |  SLOT: "..(equipped and equipped.name or "EMPTY"),16,p.accent,true)
  txt(1500,765,self.ready and "ENTER / A  EQUIP OR UNEQUIP" or "STORAGE UNAVAILABLE",14,p.muted,true,2)
  txt(800,814,"Q E / LT RT SECTION     ARROWS / D-PAD SELECT     ENTER / A EQUIP     TAB / LB RB MAIN TAB",14,p.accent,true,1)
 end
 function r:hud(rect,txt,w,h,p,img)
  for _,v in ipairs(self.markers) do local c=A.colors[A.catalog[v.id].tier];local x,y=v.x*w,v.y*h;rect(x-5,y-16,10,10,c,3);txt(x,y,"ARTIFACT  "..math.floor(v.d).."m",13,c,true,1) end
  if self.toast then local e=A.catalog[self.toast.id];local c=A.colors[e.tier];local x=w-320;rect(x,197,300,80,p.panel,5);rect(x,197,4,80,c,1);img(e.art,x+10,204,64,64);txt(x+85,208,"ARTIFACT DISCOVERED",13,c,true);txt(x+85,231,e.name,16,p.text,true) end
 end
 return r
end
return A
